// --graph-fuse and --graph-tile (docs/GRAPH_IR.md, R4).
//
// --graph-fuse merges element-wise loops into the loops that read them, as linalg's own fusion does, but only where
// nothing is computed twice: a loop is merged into a reader only if the reader uses each of its values once, its map
// for it naming every parallel loop of the reader. Merged into a product, silu(u) would be computed once for every
// column of the result.
//
// --graph-tile: the loops --convert-graph-to-linalg makes, in tiles that fit the cache. Each chain's last loop is cut
// into tiles of its last two parallel dimensions (tile x tile, the dimensions before them one at a time), and every loop
// that only it reads is computed tile by tile inside it, so their results are never written out whole. A product's sum
// is then cut into steps of tile along k, kept in order, so the numbers are the same to the bit.
//
// What tile is best depends on the machine: three tiles of 32 x 32 floats are 12 KB, in any core's L1 cache, while at
// 64 x 64 they are 48 KB and the gain is gone (R7 chooses it).
#include "Nova/Passes.h"
#include "mlir/Dialect/Affine/IR/AffineOps.h"
#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/Dialect/Linalg/IR/Linalg.h"
#include "mlir/Dialect/Linalg/Transforms/TilingInterfaceImpl.h"
#include "mlir/Dialect/Linalg/Transforms/Transforms.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/Dialect/SCF/Transforms/TileUsingInterface.h"
#include "mlir/Dialect/Tensor/IR/Tensor.h"
#include "mlir/IR/PatternMatch.h"
#include "mlir/Pass/Pass.h"
#include "mlir/Transforms/GreedyPatternRewriteDriver.h"

using namespace mlir;

namespace
{
    // Whether every input of op is read through a linear map: loops, multiples of them, sums and constants. Tiling
    // reads, of an input, the block from its map at the tile's first index to its map at the last, and only for a
    // linear map is that the block the tile reads. A floordiv or a mod (grouped heads, a join, rope's partner) can wrap
    // or skip, so an op with one is computed whole, neither tiled nor in another's tiles.
    bool linear(linalg::LinalgOp op)
    {
        for (OpOperand* input : op.getDpsInputOperands())
        {
            for (AffineExpr e : op.getMatchingIndexingMap(input).getResults())
            {
                bool divides = false;
                e.walk([&](AffineExpr sub) {
                    AffineExprKind k = sub.getKind();
                    divides |= k == AffineExprKind::FloorDiv || k == AffineExprKind::CeilDiv || k == AffineExprKind::Mod;
                });
                if (divides) return false;
            }
        }
        return true;
    }

    // The size of each tile along each of op's loops: tile for the last two parallel ones (no more than the loop is
    // long), 1 for the parallel ones before them, and reduce for each reduction loop (0: not cut)
    SmallVector<OpFoldResult> tileSizes(OpBuilder& b, linalg::LinalgOp op, int64_t tile, int64_t reduce)
    {
        SmallVector<utils::IteratorType> iterators = op.getIteratorTypesArray();
        SmallVector<int64_t> ranges = op.getStaticLoopRanges();
        SmallVector<OpFoldResult> sizes(iterators.size(), b.getIndexAttr(0));
        int64_t inner = 0;
        for (int64_t d = int64_t(iterators.size()) - 1; d >= 0; d--)
        {
            int64_t n = ranges[d];
            int64_t size = iterators[d] == utils::IteratorType::reduction ? reduce : inner++ < 2 ? tile : 1;
            if (size > 0 && !ShapedType::isDynamic(n)) size = std::min(size, n);
            sizes[d] = b.getIndexAttr(size);
        }
        return sizes;
    }

    bool hasReduction(linalg::LinalgOp op) { return op.getNumReductionLoops() > 0; }

    // Whether reader uses each element of the value it reads at use once: its map for it names every parallel loop
    bool usedOnce(OpOperand& use)
    {
        auto reader = llvm::dyn_cast<linalg::LinalgOp>(use.getOwner());
        if (!reader) return false;
        AffineMap map = reader.getMatchingIndexingMap(&use);
        SmallVector<utils::IteratorType> iterators = reader.getIteratorTypesArray();
        for (auto [d, kind] : llvm::enumerate(iterators))
        {
            if (kind == utils::IteratorType::parallel && !map.isFunctionOfDim(d)) return false;
        }
        return true;
    }

    struct GraphFuse : PassWrapper<GraphFuse, OperationPass<ModuleOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(GraphFuse)

        StringRef getArgument() const override { return "graph-fuse"; }
        StringRef getDescription() const override
        {
            return "Element-wise linalg loops merged into their readers, where nothing is computed twice";
        }
        void getDependentDialects(DialectRegistry& registry) const override
        {
            registry.insert<linalg::LinalgDialect, tensor::TensorDialect>();
        }

        void runOnOperation() override
        {
            RewritePatternSet patterns(&getContext());
            linalg::populateElementwiseOpsFusionPatterns(patterns, [](OpOperand* use) { return usedOnce(*use); });
            if (failed(applyPatternsGreedily(getOperation(), std::move(patterns)))) signalPassFailure();
        }
    };

    struct GraphTile : PassWrapper<GraphTile, OperationPass<ModuleOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(GraphTile)

        GraphTile() = default;
        explicit GraphTile(int64_t size) { tile = size; }
        GraphTile(const GraphTile& other) : PassWrapper(other) {}

        StringRef getArgument() const override { return "graph-tile"; }
        StringRef getDescription() const override
        {
            return "Linalg loops in tiles that fit the cache, each chain's loops fused into its last one's tiles";
        }
        void getDependentDialects(DialectRegistry& registry) const override
        {
            registry.insert<scf::SCFDialect, affine::AffineDialect, tensor::TensorDialect, arith::ArithDialect>();
            linalg::registerTilingInterfaceExternalModels(registry);  // how each linalg op is cut into tiles
        }

        void runOnOperation() override
        {
            IRRewriter rewriter(&getContext());
            getOperation().walk([&](func::FuncOp f) {
                if (failed(tileFunction(rewriter, f))) signalPassFailure();
            });
        }

        LogicalResult tileFunction(IRRewriter& rewriter, func::FuncOp f)
        {
            // What can be computed inside its reader's tiles: a loop whose one result has one reader, a loop too, and
            // whose inputs are read through linear maps
            SmallVector<linalg::LinalgOp> loops;
            f.walk([&](linalg::LinalgOp op) {
                if (op->getParentOfType<scf::ForOp>() == nullptr) loops.push_back(op);
            });
            llvm::DenseSet<Operation*> inside;
            for (linalg::LinalgOp op : loops)
            {
                if (op->getNumResults() == 1 && op->getResult(0).hasOneUse() && linear(op) &&
                    llvm::isa<linalg::LinalgOp>(*op->getResult(0).getUsers().begin()))
                    inside.insert(op);
            }

            // Each chain from its last loop: its tiles, with what only it reads computed in them. A loop that could have
            // been computed in its reader's tiles but was not (the reader uses its values more than once) is the last of
            // a chain of its own.
            llvm::DenseSet<Operation*> gone;
            for (linalg::LinalgOp op : llvm::reverse(loops))
            {
                if (gone.contains(op) || llvm::isa<linalg::FillOp>(op) || !linear(op)) continue;
                rewriter.setInsertionPoint(op);
                scf::SCFTilingOptions tiling;
                tiling.setTileSizes(tileSizes(rewriter, op, tile, 0));
                scf::SCFTileAndFuseOptions options;
                options.setTilingOptions(tiling);
                // A producer is computed in the tiles only where each tile uses its own part of it: one read whole
                // by every tile of a product (its left side, across the columns) is computed once, outside
                options.setFusionControlFn([&](tensor::ExtractSliceOp slice, OpResult producer, bool destination)
                                               -> std::optional<scf::SCFTileAndFuseOptions::ControlFnResult> {
                    if (!inside.contains(producer.getOwner())) return std::nullopt;
                    bool once = destination || llvm::all_of(slice->getUses(), [](OpOperand& use) { return usedOnce(use); });
                    if (!once) return std::nullopt;
                    return scf::SCFTileAndFuseOptions::ControlFnResult{};
                });
                auto tilingOp = llvm::cast<TilingInterface>(op.getOperation());
                FailureOr<scf::SCFTileAndFuseResult> result =
                    scf::tileConsumerAndFuseProducersUsingSCF(rewriter, tilingOp, options);
                if (failed(result)) return op->emitError("cannot be cut into tiles");
                for (OpResult r : op->getResults()) rewriter.replaceAllUsesWith(r, result->replacements.lookup(r));
                for (Operation* tiled : result->tiledAndFusedOps)
                {
                    auto loop = llvm::dyn_cast<linalg::LinalgOp>(tiled);
                    if (loop && hasReduction(loop) && failed(tileSum(rewriter, loop))) return failure();
                }
                gone.insert(op);
                rewriter.eraseOp(op);
                for (Operation* producer : result->fusedProducers)
                {
                    gone.insert(producer);
                    if (producer->use_empty()) rewriter.eraseOp(producer);
                }
            }
            return success();
        }

        // A tile's sum in steps of tile along its reduction loops, in order: the same additions in the same order
        LogicalResult tileSum(IRRewriter& rewriter, linalg::LinalgOp op)
        {
            SmallVector<OpFoldResult> sizes = tileSizes(rewriter, op, 0, tile);
            bool cut = llvm::any_of(sizes, [](OpFoldResult s) { return getConstantIntValue(s) != 0; });
            if (!cut) return success();
            rewriter.setInsertionPoint(op);
            scf::SCFTilingOptions tiling;
            tiling.setTileSizes(sizes);
            FailureOr<scf::SCFTilingResult> result =
                scf::tileUsingSCF(rewriter, llvm::cast<TilingInterface>(op.getOperation()), tiling);
            if (failed(result)) return op->emitError("cannot cut its sum into steps");
            rewriter.replaceOp(op, result->mergeResult.replacements);
            return success();
        }

        Option<int64_t> tile{*this, "tile", llvm::cl::desc("The size of a tile along each dimension cut"),
                             llvm::cl::init(32)};
    };
}  // namespace

std::unique_ptr<Pass> nova::createGraphTilePass(int64_t tile) { return std::make_unique<GraphTile>(tile); }
std::unique_ptr<Pass> nova::createGraphFusePass() { return std::make_unique<GraphFuse>(); }
