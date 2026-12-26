// --graph-decompose (docs/GRAPH_IR.md, R3): the ops models are written in (softmax, rms_norm, silu, rope), as the
// primitives --convert-graph-to-linalg lowers. Each is written the way PyTorch's reference computes it (Hugging Face's
// Llama), so its numbers are the ones to compare against. They broadcast reduced values back over the shape, and a
// broadcast repeats to a known size only, so their shapes must be known (R3).
#include "Graph/GraphOps.h"
#include "Nova/Passes.h"
#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Pass/Pass.h"
#include "mlir/Transforms/GreedyPatternRewriteDriver.h"

using namespace mlir;

namespace
{
    RankedTensorType typeOf(Value v) { return llvm::cast<RankedTensorType>(v.getType()); }

    // v repeated to the type to
    Value broadcast(PatternRewriter& rewriter, Location loc, Value v, RankedTensorType to)
    {
        if (v.getType() == to) return v;
        return rewriter.create<graph::BroadcastOp>(loc, to, v);
    }

    // v, a tensor of positions x features or of features, with 1s in front to the rank of to, then repeated to it
    Value spread(PatternRewriter& rewriter, Location loc, Value v, RankedTensorType to)
    {
        RankedTensorType type = typeOf(v);
        SmallVector<int64_t> shape(to.getRank() - type.getRank(), 1);
        llvm::append_range(shape, type.getShape());
        auto ones = RankedTensorType::get(shape, type.getElementType());
        Value reshaped = ones == type ? v : rewriter.create<graph::ReshapeOp>(loc, ones, v).getResult();
        return broadcast(rewriter, loc, reshaped, to);
    }

    // silu(x) = x * sigmoid(x)
    struct Silu : OpRewritePattern<graph::SiluOp>
    {
        using OpRewritePattern::OpRewritePattern;
        LogicalResult matchAndRewrite(graph::SiluOp op, PatternRewriter& rewriter) const override
        {
            Value x = op.getTensor();
            Value s = rewriter.create<graph::SigmoidOp>(op.getLoc(), x.getType(), x);
            rewriter.replaceOpWithNewOp<graph::MulOp>(op, x, s);
            return success();
        }
    };

    // softmax(x) = e / sum(e), e = exp(x - max(x)), along the axis
    struct Softmax : OpRewritePattern<graph::SoftmaxOp>
    {
        using OpRewritePattern::OpRewritePattern;
        LogicalResult matchAndRewrite(graph::SoftmaxOp op, PatternRewriter& rewriter) const override
        {
            Location loc = op.getLoc();
            Value x = op.getTensor();
            RankedTensorType type = typeOf(x);
            int64_t axis = op.getAxis();
            if (ShapedType::isDynamic(type.getDimSize(axis))) return rewriter.notifyMatchFailure(op, "a size not known");
            Value largest = rewriter.create<graph::ReduceMaxOp>(loc, x, axis);
            Value shifted = rewriter.create<graph::SubOp>(loc, x, broadcast(rewriter, loc, largest, type));
            Value e = rewriter.create<graph::ExpOp>(loc, type, shifted);
            Value sum = rewriter.create<graph::ReduceSumOp>(loc, e, axis);
            rewriter.replaceOpWithNewOp<graph::DivOp>(op, e, broadcast(rewriter, loc, sum, type));
            return success();
        }
    };

    // rms_norm(x, w) = w * (x * rsqrt(mean(x * x) + eps)), the mean over the last axis
    struct RmsNorm : OpRewritePattern<graph::RmsNormOp>
    {
        using OpRewritePattern::OpRewritePattern;
        LogicalResult matchAndRewrite(graph::RmsNormOp op, PatternRewriter& rewriter) const override
        {
            Location loc = op.getLoc();
            Value x = op.getTensor();
            RankedTensorType type = typeOf(x);
            if (!type.hasStaticShape()) return rewriter.notifyMatchFailure(op, "a size not known");
            Type element = type.getElementType();
            int64_t last = type.getRank() - 1;
            Value squares = rewriter.create<graph::MulOp>(loc, x, x);
            Value sum = rewriter.create<graph::ReduceSumOp>(loc, squares, last);
            auto n = rewriter.create<arith::ConstantOp>(  // the mean divides, as PyTorch's does
                loc, DenseElementsAttr::get(typeOf(sum), rewriter.getFloatAttr(element, double(type.getDimSize(last)))));
            Value mean = rewriter.create<graph::DivOp>(loc, sum, n);
            Value eps = rewriter.create<arith::ConstantOp>(loc, rewriter.getFloatAttr(element, op.getEps().convertToDouble()));
            Value shifted = rewriter.create<graph::AddScalarOp>(loc, mean.getType(), mean, eps);
            Value scale = rewriter.create<graph::RsqrtOp>(loc, shifted.getType(), shifted);
            Value normed = rewriter.create<graph::MulOp>(loc, x, broadcast(rewriter, loc, scale, type));
            rewriter.replaceOpWithNewOp<graph::MulOp>(op, spread(rewriter, loc, op.getWeight(), type), normed);
            return success();
        }
    };

    // rope(x) = x * cos + rotate_half(x) * sin, rotate_half(x) = (-x2, x1) for x = (x1, x2) along the last axis
    struct Rope : OpRewritePattern<graph::RopeOp>
    {
        using OpRewritePattern::OpRewritePattern;
        LogicalResult matchAndRewrite(graph::RopeOp op, PatternRewriter& rewriter) const override
        {
            Location loc = op.getLoc();
            Value x = op.getTensor();
            RankedTensorType type = typeOf(x);
            if (!type.hasStaticShape() || !typeOf(op.getCos()).hasStaticShape())
                return rewriter.notifyMatchFailure(op, "a size not known");
            int64_t last = type.getRank() - 1, d = type.getDimSize(last);
            Value first = rewriter.create<graph::SliceOp>(loc, x, last, 0, d / 2);
            Value second = rewriter.create<graph::SliceOp>(loc, x, last, d / 2, d);
            Value negated = rewriter.create<graph::NegOp>(loc, second.getType(), second);
            Value rotated = rewriter.create<graph::ConcatOp>(loc, ValueRange{negated, first}, last);
            Value cos = rewriter.create<graph::MulOp>(loc, x, spread(rewriter, loc, op.getCos(), type));
            Value sin = rewriter.create<graph::MulOp>(loc, rotated, spread(rewriter, loc, op.getSin(), type));
            rewriter.replaceOpWithNewOp<graph::AddOp>(op, cos, sin);
            return success();
        }
    };

    struct GraphDecompose : PassWrapper<GraphDecompose, OperationPass<ModuleOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(GraphDecompose)

        StringRef getArgument() const override { return "graph-decompose"; }
        StringRef getDescription() const override { return "softmax, rms_norm, silu and rope, as the graph's primitives"; }
        void getDependentDialects(DialectRegistry& registry) const override { registry.insert<arith::ArithDialect>(); }

        void runOnOperation() override
        {
            RewritePatternSet patterns(&getContext());
            patterns.add<Silu, Softmax, RmsNorm, Rope>(&getContext());
            (void)applyPatternsGreedily(getOperation(), std::move(patterns));
            getOperation().walk([&](Operation* op) {
                if (llvm::isa<graph::SiluOp, graph::SoftmaxOp, graph::RmsNormOp, graph::RopeOp>(op))
                {
                    op->emitError() << op->getName() << " needs its shapes known to be written in the graph's primitives "
                                    << "(R3)";
                    signalPassFailure();
                }
            });
        }
    };
}  // namespace

std::unique_ptr<Pass> nova::createGraphDecomposePass() { return std::make_unique<GraphDecompose>(); }
