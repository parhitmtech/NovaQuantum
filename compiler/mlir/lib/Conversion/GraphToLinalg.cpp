// --convert-graph-to-linalg (docs/GRAPH_IR.md, R3 and R4): the graph's primitives as MLIR's linalg, tensor and math
// ops, which MLIR's own passes bufferize and lower to loops and LLVM, for f32 and f64 alike. Each graph op becomes one
// linalg op, or a tensor op that only moves elements; an op that only moves elements is not made at all where a loop can
// read through it (R4). No tiling yet. Where Nova's runtime has an op (relu, sigmoid, a product's sum), the arithmetic is
// the runtime's, in its order; the rest is IEEE arithmetic, element by element.
//
// The values stay tensors, so nothing here allocates or frees: --one-shot-bufferize later decides which results can
// reuse their inputs' memory, and the ownership-based deallocation frees the rest.
#include "Graph/GraphOps.h"
#include "Nova/Passes.h"
#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Arith/Utils/Utils.h"
#include "mlir/Dialect/ControlFlow/IR/ControlFlowOps.h"
#include "mlir/Dialect/Linalg/IR/Linalg.h"
#include "mlir/Dialect/Math/IR/Math.h"
#include "mlir/Dialect/Tensor/IR/Tensor.h"
#include "mlir/Dialect/Utils/ReshapeOpsUtils.h"
#include "mlir/Dialect/Utils/StaticValueUtils.h"
#include "mlir/IR/PatternMatch.h"
#include "mlir/Pass/Pass.h"

#include <cmath>

using namespace mlir;

namespace
{
    using Body = function_ref<Value(OpBuilder&, Location, ValueRange)>;
    using Source = std::pair<Value, int64_t>;  // a tensor and one of its dimensions: where a size known at run time is

    RankedTensorType typeOf(Value v) { return llvm::cast<RankedTensorType>(v.getType()); }

    // Every dimension of like, in order
    SmallVector<Source> dimsOf(Value like)
    {
        SmallVector<Source> from;
        for (int64_t d = 0; d < typeOf(like).getRank(); d++) from.push_back({like, d});
        return from;
    }

    // A tensor of type to write into, each size known only at run time that of from[d]
    Value empty(OpBuilder& b, Location loc, RankedTensorType type, ArrayRef<Source> from)
    {
        SmallVector<Value> sizes;
        for (int64_t d = 0; d < type.getRank(); d++)
        {
            if (type.isDynamicDim(d)) sizes.push_back(b.create<tensor::DimOp>(loc, from[d].first, from[d].second));
        }
        return b.create<tensor::EmptyOp>(loc, type, sizes);
    }

    // init filled with one number
    Value fill(OpBuilder& b, Location loc, Value init, double value)
    {
        Value v = b.create<arith::ConstantOp>(loc, b.getFloatAttr(typeOf(init).getElementType(), value));
        return b.create<linalg::FillOp>(loc, v, init).getResult(0);
    }

    // place, a position in the row of the elements of the dimensions dims of type, as an index into each of them
    void split(AffineExpr place, ArrayRef<int64_t> dims, RankedTensorType type, SmallVectorImpl<AffineExpr>& in)
    {
        int64_t stride = 1;
        for (int64_t d : dims) stride *= type.getDimSize(d);
        for (auto [i, d] : llvm::enumerate(dims))
        {
            stride /= type.getDimSize(d);
            AffineExpr e = stride == 1 ? place : place.floorDiv(stride);
            in[d] = i == 0 ? e : e % type.getDimSize(d);
        }
    }

    // An op that only moves elements (permute, transpose, broadcast, a reshape of known shapes, slice), as the map from an
    // index of its result to the index of its tensor that holds the same element; none for any other op
    std::optional<AffineMap> movement(Operation* op)
    {
        MLIRContext* c = op->getContext();
        if (!llvm::isa<graph::PermuteOp, graph::TransposeOp, graph::BroadcastOp, graph::ReshapeOp, graph::SliceOp>(op))
            return std::nullopt;
        RankedTensorType to = typeOf(op->getResult(0)), from = typeOf(op->getOperand(0));
        int64_t r = to.getRank();
        auto dim = [&](int64_t d) { return getAffineDimExpr(d, c); };
        SmallVector<AffineExpr> in(from.getRank());
        if (isa<graph::PermuteOp, graph::TransposeOp>(op))
        {
            SmallVector<int64_t> perm{1, 0};
            if (auto p = dyn_cast<graph::PermuteOp>(op)) perm.assign(p.getPerm().begin(), p.getPerm().end());
            for (int64_t i = 0; i < r; i++) in[perm[i]] = dim(i);  // the tensor's dimension perm[i] is index i
        }
        else if (isa<graph::BroadcastOp>(op))
        {
            for (int64_t d = 0; d < r; d++)
                in[d] = from.getDimSize(d) == 1 && to.getDimSize(d) != 1 ? getAffineConstantExpr(0, c) : dim(d);
        }
        else if (auto s = dyn_cast<graph::SliceOp>(op))
        {
            for (int64_t d = 0; d < r; d++) in[d] = d == int64_t(s.getAxis()) ? dim(d) + int64_t(s.getStart()) : dim(d);
        }
        else  // a reshape: what each group of dimensions it splits or joins is in the other shape
        {
            std::optional<SmallVector<ReassociationIndices>> groups =
                to.getRank() == from.getRank() ? std::nullopt : getReassociationIndicesForReshape(from, to);
            if (groups && to.getRank() > from.getRank())  // a split: the tensor's dimension j is its group's place
            {
                for (auto [j, group] : llvm::enumerate(*groups))
                {
                    AffineExpr place = getAffineConstantExpr(0, c);
                    for (int64_t d : group) place = place * to.getDimSize(d) + dim(d);
                    in[j] = place;
                }
            }
            else if (groups)  // a join: index g is a place in its group of the tensor's dimensions
            {
                for (auto [g, group] : llvm::enumerate(*groups)) split(dim(g), group, from, in);
            }
            else  // neither: the element's place in the row of all of them, then that place in the tensor's shape
            {
                AffineExpr place = getAffineConstantExpr(0, c);
                for (int64_t d = 0; d < r; d++) place = place * to.getDimSize(d) + dim(d);
                ReassociationIndices all;
                for (int64_t d = 0; d < from.getRank(); d++) all.push_back(d);
                split(place, all, from, in);
            }
        }
        return AffineMap::get(r, 0, in, c);
    }

    // Whether a map only multiplies, adds and offsets indices: no floordiv or mod, which a join or a flatten needs
    bool linear(AffineMap map)
    {
        bool divides = false;
        for (AffineExpr e : map.getResults())
        {
            e.walk([&](AffineExpr sub) {
                AffineExprKind k = sub.getKind();
                divides |= k == AffineExprKind::FloorDiv || k == AffineExprKind::CeilDiv || k == AffineExprKind::Mod;
            });
        }
        return !divides;
    }

    // Where the elements of v are: the tensor they are read from, and the map from v's index to that tensor's, through
    // the element-moving graph ops in between. A loop that reads v through it needs no copy of the moved elements. It
    // stops at a move whose map divides (a join): a loop read through a floordiv or a mod could not be tiled (R4,
    // GraphTile.cpp), so that move is made, as a copy of what is before it and a free collapse_shape.
    std::pair<Value, AffineMap> source(Value v)
    {
        AffineMap map = AffineMap::getMultiDimIdentityMap(typeOf(v).getRank(), v.getContext());
        while (Operation* op = v.getDefiningOp())
        {
            std::optional<AffineMap> step = movement(op);
            if (!step || !linear(*step)) break;
            map = simplifyAffineMap(step->compose(map));
            v = op->getOperand(0);
        }
        return {v, map};
    }

    // A linalg.generic writing into init: the inputs read through their maps, body given their elements and the result's.
    // An input that element-moving ops made is read where its elements are (source).
    Value generic(OpBuilder& b, Location loc, Value init, ValueRange values, ArrayRef<AffineMap> inputMaps,
                  AffineMap outputMap, ArrayRef<utils::IteratorType> iterators, Body body)
    {
        SmallVector<Value> inputs;
        SmallVector<AffineMap> maps;
        for (auto [v, m] : llvm::zip_equal(values, inputMaps))
        {
            auto [from, map] = source(v);
            inputs.push_back(from);
            maps.push_back(map.isIdentity() ? m : simplifyAffineMap(map.compose(m)));  // as written where nothing moved
        }
        maps.push_back(outputMap);
        auto op = b.create<linalg::GenericOp>(loc, TypeRange{init.getType()}, inputs, ValueRange{init}, maps, iterators,
                                              [&](OpBuilder& nested, Location at, ValueRange args) {
                                                  nested.create<linalg::YieldOp>(at, body(nested, at, args));
                                              });
        return op.getResult(0);
    }

    // Element by element: every input of the result's shape, the sizes known at run time the first input's
    Value elementwise(OpBuilder& b, Location loc, RankedTensorType type, ValueRange inputs, Body body)
    {
        AffineMap same = b.getMultiDimIdentityMap(type.getRank());
        SmallVector<AffineMap> maps(inputs.size(), same);
        SmallVector<utils::IteratorType> parallel(type.getRank(), utils::IteratorType::parallel);
        return generic(b, loc, empty(b, loc, type, dimsOf(inputs.front())), inputs, maps, same, parallel, body);
    }

    // The sum, or the largest, along axis into a tensor with that axis of size 1
    Value reduce(OpBuilder& b, Location loc, Value x, int64_t axis, RankedTensorType type, bool largest)
    {
        int64_t r = type.getRank();
        Value init = fill(b, loc, empty(b, loc, type, dimsOf(x)), largest ? -INFINITY : 0.0);
        SmallVector<AffineExpr> out;
        SmallVector<utils::IteratorType> iterators;
        for (int64_t d = 0; d < r; d++)
        {
            out.push_back(d == axis ? b.getAffineConstantExpr(0) : b.getAffineDimExpr(d));
            iterators.push_back(d == axis ? utils::IteratorType::reduction : utils::IteratorType::parallel);
        }
        AffineMap outMap = AffineMap::get(r, 0, out, b.getContext());
        return generic(b, loc, init, x, b.getMultiDimIdentityMap(r), outMap, iterators,
                       [&](OpBuilder& n, Location at, ValueRange a) -> Value {
                           if (largest) return n.create<arith::MaximumFOp>(at, a[0], a[1]);
                           return n.create<arith::AddFOp>(at, a[1], a[0]);
                       });
    }

    // Dimension i of the result is dimension perm[i] of x
    Value permute(OpBuilder& b, Location loc, Value x, ArrayRef<int64_t> perm, RankedTensorType type)
    {
        int64_t r = type.getRank();
        SmallVector<AffineExpr> in(r);
        SmallVector<Source> from;
        for (int64_t i = 0; i < r; i++)
        {
            in[perm[i]] = b.getAffineDimExpr(i);  // x's dimension perm[i] is loop i
            from.push_back({x, perm[i]});
        }
        SmallVector<utils::IteratorType> parallel(r, utils::IteratorType::parallel);
        return generic(b, loc, empty(b, loc, type, from), x, AffineMap::get(r, 0, in, b.getContext()),
                       b.getMultiDimIdentityMap(r), parallel, [](OpBuilder&, Location, ValueRange a) { return a[0]; });
    }

    // x repeated along its dimensions of size 1 where the result's are not
    Value broadcast(OpBuilder& b, Location loc, Value x, RankedTensorType type)
    {
        RankedTensorType from = typeOf(x);
        int64_t r = type.getRank();
        SmallVector<AffineExpr> in;
        for (int64_t d = 0; d < r; d++)
        {
            bool repeated = from.getDimSize(d) == 1 && type.getDimSize(d) != 1;
            in.push_back(repeated ? b.getAffineConstantExpr(0) : b.getAffineDimExpr(d));
        }
        SmallVector<utils::IteratorType> parallel(r, utils::IteratorType::parallel);
        return generic(b, loc, empty(b, loc, type, dimsOf(x)), x, AffineMap::get(r, 0, in, b.getContext()),
                       b.getMultiDimIdentityMap(r), parallel, [](OpBuilder&, Location, ValueRange a) { return a[0]; });
    }

    // (batch..., m, k) by (batch..., k, n): each element the sum over k, from k = 0 up, as the runtime adds
    Value matmul(OpBuilder& b, Location loc, Value x, Value y, RankedTensorType type)
    {
        int64_t r = type.getRank();  // loops: the batch, then m, n and k
        SmallVector<AffineExpr> lhs, rhs, out;
        for (int64_t d = 0; d < r - 2; d++)
        {
            for (auto* e : {&lhs, &rhs, &out}) e->push_back(b.getAffineDimExpr(d));
        }
        AffineExpr m = b.getAffineDimExpr(r - 2), n = b.getAffineDimExpr(r - 1), k = b.getAffineDimExpr(r);
        lhs.append({m, k});
        rhs.append({k, n});
        out.append({m, n});
        SmallVector<Source> from = dimsOf(x);
        from[r - 1] = {y, r - 1};
        SmallVector<utils::IteratorType> iterators(r, utils::IteratorType::parallel);
        iterators.push_back(utils::IteratorType::reduction);
        MLIRContext* c = b.getContext();
        Value init = fill(b, loc, empty(b, loc, type, from), 0.0);
        return generic(b, loc, init, ValueRange{x, y}, {AffineMap::get(r + 1, 0, lhs, c), AffineMap::get(r + 1, 0, rhs, c)},
                       AffineMap::get(r + 1, 0, out, c), iterators, [](OpBuilder& o, Location at, ValueRange a) -> Value {
                           Value product = o.create<arith::MulFOp>(at, a[0], a[1]);
                           return o.create<arith::AddFOp>(at, a[2], product);
                       });
    }

    // The same elements in another shape, both known. Where the new shape only splits dimensions, or only joins
    // neighbours ([5, 16] to [5, 4, 4]), one tensor.expand_shape or collapse_shape that says which: what fusion can move
    // through the loops on either side. Otherwise all in one row, then in the new shape.
    Value reshape(OpBuilder& b, Location loc, Value x, RankedTensorType type)
    {
        RankedTensorType from = typeOf(x);
        if (type.getRank() > from.getRank())
        {
            if (auto groups = getReassociationIndicesForReshape(from, type))
                return b.create<tensor::ExpandShapeOp>(loc, type, x, *groups);
        }
        if (type.getRank() < from.getRank())
        {
            if (auto groups = getReassociationIndicesForReshape(from, type))
                return b.create<tensor::CollapseShapeOp>(loc, type, x, *groups);
        }
        auto all = [](int64_t rank) {
            ReassociationIndices group;
            for (int64_t d = 0; d < rank; d++) group.push_back(d);
            return SmallVector<ReassociationIndices>{group};
        };
        Value row = x;
        if (from.getRank() != 1) row = b.create<tensor::CollapseShapeOp>(loc, x, all(from.getRank()));
        if (type.getRank() == 1) return row;
        return b.create<tensor::ExpandShapeOp>(loc, type, row, all(type.getRank()));
    }

    // Elements start to end - 1 along axis
    Value slice(OpBuilder& b, Location loc, graph::SliceOp op)
    {
        Value x = op.getTensor();
        int64_t axis = op.getAxis();
        SmallVector<OpFoldResult> offsets, sizes, strides;
        for (int64_t d = 0; d < typeOf(x).getRank(); d++)
        {
            offsets.push_back(b.getIndexAttr(d == axis ? int64_t(op.getStart()) : 0));
            sizes.push_back(d == axis ? b.getIndexAttr(int64_t(op.getEnd()) - int64_t(op.getStart()))
                                      : tensor::getMixedSize(b, loc, x, d));
            strides.push_back(b.getIndexAttr(1));
        }
        return b.create<tensor::ExtractSliceOp>(loc, op.getType(), x, offsets, sizes, strides);
    }

    // Each tensor written into the result after the ones before it along axis
    Value concat(OpBuilder& b, Location loc, graph::ConcatOp op)
    {
        ValueRange tensors = op.getTensors();
        RankedTensorType type = op.getType();
        int64_t axis = op.getAxis(), r = type.getRank();
        SmallVector<Value> sizes;
        for (int64_t d = 0; d < r; d++)
        {
            if (!type.isDynamicDim(d)) continue;
            Value n = b.create<tensor::DimOp>(loc, tensors.front(), d);
            for (Value t : tensors.drop_front())
            {
                if (d == axis) n = b.create<arith::AddIOp>(loc, n, b.create<tensor::DimOp>(loc, t, d));
            }
            sizes.push_back(n);
        }
        Value result = b.create<tensor::EmptyOp>(loc, type, sizes);
        OpFoldResult at = b.getIndexAttr(0);
        for (Value t : tensors)
        {
            SmallVector<OpFoldResult> offsets, extent, strides;
            for (int64_t d = 0; d < r; d++)
            {
                offsets.push_back(d == axis ? at : b.getIndexAttr(0));
                extent.push_back(tensor::getMixedSize(b, loc, t, d));
                strides.push_back(b.getIndexAttr(1));
            }
            result = b.create<tensor::InsertSliceOp>(loc, t, result, offsets, extent, strides);
            OpFoldResult n = extent[axis];
            std::optional<int64_t> a = getConstantIntValue(at), c = getConstantIntValue(n);
            if (a && c) at = b.getIndexAttr(*a + *c);
            else
                at = b.create<arith::AddIOp>(loc, getValueOrCreateConstantIndexOp(b, loc, at),
                                             getValueOrCreateConstantIndexOp(b, loc, n))
                         .getResult();
        }
        return result;
    }

    // For each id, its row of the table; an id outside the table stops the program
    Value gather(OpBuilder& b, Location loc, graph::GatherOp op)
    {
        Value table = op.getTable(), ids = op.getIds();
        RankedTensorType type = op.getType();
        int64_t k = typeOf(ids).getRank(), r = type.getRank();
        SmallVector<Source> from = dimsOf(ids);
        for (int64_t d = 1; d < typeOf(table).getRank(); d++) from.push_back({table, d});
        Value rows = b.create<tensor::DimOp>(loc, table, 0);
        Value zero = b.create<arith::ConstantIndexOp>(loc, 0);
        SmallVector<AffineExpr> in;
        for (int64_t d = 0; d < k; d++) in.push_back(b.getAffineDimExpr(d));
        SmallVector<utils::IteratorType> parallel(r, utils::IteratorType::parallel);
        return generic(b, loc, empty(b, loc, type, from), ids, AffineMap::get(r, 0, in, b.getContext()),
                       b.getMultiDimIdentityMap(r), parallel, [&](OpBuilder& n, Location at, ValueRange a) -> Value {
                           Value id = n.create<arith::IndexCastOp>(at, n.getIndexType(), a[0]);
                           Value low = n.create<arith::CmpIOp>(at, arith::CmpIPredicate::sge, id, zero);
                           Value high = n.create<arith::CmpIOp>(at, arith::CmpIPredicate::slt, id, rows);
                           Value inside = n.create<arith::AndIOp>(at, low, high);
                           n.create<cf::AssertOp>(at, inside, "graph.gather: an id outside the table");
                           SmallVector<Value> index{id};
                           for (int64_t d = k; d < r; d++) index.push_back(n.create<linalg::IndexOp>(at, d));
                           return n.create<tensor::ExtractOp>(at, table, index);
                       });
    }

    // x * cos + rotate_half(x) * sin in one loop, rotate_half's halves as a read, not a tensor: element dd reads x[dd]
    // and its partner x[(dd + d/2) mod d], negated in the first half, and cos and sin at (its position, dd). The same
    // arithmetic as rope written in slices, a neg and a concat, so the same bits.
    Value rope(OpBuilder& b, Location loc, graph::RopeOp op)
    {
        Value x = op.getTensor();
        RankedTensorType type = op.getType();
        int64_t r = type.getRank(), d = type.getDimSize(r - 1);
        if (ShapedType::isDynamic(d))
        {
            op->emitError("graph.rope needs its last axis known, to pair its halves");
            return {};
        }
        MLIRContext* c = b.getContext();
        AffineMap same = b.getMultiDimIdentityMap(r);
        SmallVector<AffineExpr> partner(same.getResults());
        partner[r - 1] = (b.getAffineDimExpr(r - 1) + d / 2) % d;
        AffineMap table = AffineMap::get(r, 0, {b.getAffineDimExpr(r - 2), b.getAffineDimExpr(r - 1)}, c);
        Value half = b.create<arith::ConstantIndexOp>(loc, d / 2);
        SmallVector<utils::IteratorType> parallel(r, utils::IteratorType::parallel);
        return generic(b, loc, empty(b, loc, type, dimsOf(x)), ValueRange{x, x, op.getCos(), op.getSin()},
                       {same, AffineMap::get(r, 0, partner, c), table, table}, same, parallel,
                       [&](OpBuilder& n, Location at, ValueRange a) -> Value {
                           Value i = n.create<linalg::IndexOp>(at, r - 1);
                           Value first = n.create<arith::CmpIOp>(at, arith::CmpIPredicate::ult, i, half);
                           Value rotated = n.create<arith::SelectOp>(at, first, n.create<arith::NegFOp>(at, a[1]), a[1]);
                           Value cos = n.create<arith::MulFOp>(at, a[0], a[2]);
                           return n.create<arith::AddFOp>(at, cos, n.create<arith::MulFOp>(at, rotated, a[3]));
                       });
    }

    // The mean of (pred - target)^2 over every element, as a 1 x 1 tensor: the runtime's sum, then one division
    Value mseLoss(OpBuilder& b, Location loc, Value pred, Value target, RankedTensorType type)
    {
        MLIRContext* c = b.getContext();
        AffineMap all = b.getMultiDimIdentityMap(2);
        AffineMap one = AffineMap::get(2, 0, {b.getAffineConstantExpr(0), b.getAffineConstantExpr(0)}, c);
        Value init = fill(b, loc, b.create<tensor::EmptyOp>(loc, type, ValueRange{}), 0.0);
        Value sum = generic(b, loc, init, ValueRange{pred, target}, {all, all}, one,
                            {utils::IteratorType::reduction, utils::IteratorType::reduction},
                            [](OpBuilder& n, Location at, ValueRange a) -> Value {
                                Value d = n.create<arith::SubFOp>(at, a[0], a[1]);
                                return n.create<arith::AddFOp>(at, a[2], n.create<arith::MulFOp>(at, d, d));
                            });
        Value rows = b.create<tensor::DimOp>(loc, pred, 0), cols = b.create<tensor::DimOp>(loc, pred, 1);
        Value count = b.create<arith::IndexCastOp>(loc, b.getI64Type(), b.create<arith::MulIOp>(loc, rows, cols));
        Value n = b.create<arith::SIToFPOp>(loc, type.getElementType(), count);
        return elementwise(b, loc, type, sum,
                           [&](OpBuilder& o, Location at, ValueRange a) { return o.create<arith::DivFOp>(at, a[0], n); });
    }

    // An op whose body is one arith or math op on the inputs' elements (the last of a body's arguments is the result's)
    template <typename Op>
    Value apply(OpBuilder& b, Location loc, RankedTensorType type, ValueRange inputs)
    {
        return elementwise(b, loc, type, inputs, [](OpBuilder& n, Location at, ValueRange a) -> Value {
            return n.create<Op>(at, a.front().getType(), a.drop_back())->getResult(0);
        });
    }

    // The linalg, tensor and math ops for one graph op; none, with an error, for one this pass does not lower
    Value lower(OpBuilder& b, Operation* op)
    {
        Location loc = op->getLoc();
        auto type = llvm::dyn_cast<RankedTensorType>(op->getResult(0).getType());
        Type element = type ? type.getElementType() : Type();
        auto constant = [&](double v) -> Value { return b.create<arith::ConstantOp>(loc, b.getFloatAttr(element, v)); };
        auto each = [&](Body body) { return elementwise(b, loc, type, op->getOperands(), body); };
        ValueRange in = op->getOperands();

        if (isa<graph::AddOp>(op)) return apply<arith::AddFOp>(b, loc, type, in);
        if (isa<graph::SubOp>(op)) return apply<arith::SubFOp>(b, loc, type, in);
        if (isa<graph::MulOp>(op)) return apply<arith::MulFOp>(b, loc, type, in);
        if (isa<graph::DivOp>(op)) return apply<arith::DivFOp>(b, loc, type, in);
        if (isa<graph::ExpOp>(op)) return apply<math::ExpOp>(b, loc, type, in);
        if (isa<graph::TanhOp>(op)) return apply<math::TanhOp>(b, loc, type, in);
        if (isa<graph::RsqrtOp>(op)) return apply<math::RsqrtOp>(b, loc, type, in);
        if (isa<graph::NegOp>(op)) return apply<arith::NegFOp>(b, loc, type, in);
        if (isa<graph::ReluOp>(op))  // the runtime's: x where x > 0, else 0 (NaN too)
        {
            Value zero = constant(0.0);
            return each([&](OpBuilder& n, Location at, ValueRange a) -> Value {
                Value positive = n.create<arith::CmpFOp>(at, arith::CmpFPredicate::OGT, a[0], zero);
                return n.create<arith::SelectOp>(at, positive, a[0], zero);
            });
        }
        if (isa<graph::SigmoidOp>(op))  // the runtime's: 1 / (1 + e^-x)
        {
            Value one = constant(1.0);
            return each([&](OpBuilder& n, Location at, ValueRange a) -> Value {
                Value e = n.create<math::ExpOp>(at, n.create<arith::NegFOp>(at, a[0]));
                return n.create<arith::DivFOp>(at, one, n.create<arith::AddFOp>(at, one, e));
            });
        }
        if (auto scalar = dyn_cast<graph::MulScalarOp>(op))
        {
            Value k = scalar.getScalar();
            return elementwise(b, loc, type, scalar.getTensor(), [&](OpBuilder& n, Location at, ValueRange a) -> Value {
                return n.create<arith::MulFOp>(at, a[0], k);
            });
        }
        if (auto scalar = dyn_cast<graph::AddScalarOp>(op))
        {
            Value k = scalar.getScalar();
            return elementwise(b, loc, type, scalar.getTensor(), [&](OpBuilder& n, Location at, ValueRange a) -> Value {
                return n.create<arith::AddFOp>(at, a[0], k);
            });
        }
        if (auto convert = dyn_cast<graph::ConvertOp>(op))
        {
            Value x = convert.getTensor();
            if (x.getType() == type) return x;
            bool wider = element.getIntOrFloatBitWidth() > typeOf(x).getElementType().getIntOrFloatBitWidth();
            return elementwise(b, loc, type, x, [&](OpBuilder& n, Location at, ValueRange a) -> Value {
                if (wider) return n.create<arith::ExtFOp>(at, element, a[0]);
                return n.create<arith::TruncFOp>(at, element, a[0]);
            });
        }
        if (auto r = dyn_cast<graph::ReduceSumOp>(op)) return reduce(b, loc, r.getTensor(), r.getAxis(), type, false);
        if (auto r = dyn_cast<graph::ReduceMaxOp>(op)) return reduce(b, loc, r.getTensor(), r.getAxis(), type, true);
        if (auto s = dyn_cast<graph::SumRowsOp>(op)) return reduce(b, loc, s.getTensor(), 0, type, false);
        if (auto p = dyn_cast<graph::PermuteOp>(op)) return permute(b, loc, p.getTensor(), p.getPerm(), type);
        if (auto t = dyn_cast<graph::TransposeOp>(op)) return permute(b, loc, t.getTensor(), {1, 0}, type);
        if (auto c = dyn_cast<graph::BroadcastOp>(op)) return broadcast(b, loc, c.getTensor(), type);
        if (auto c = dyn_cast<graph::BroadcastRowsOp>(op))  // the row in every row of like's shape
        {
            Value row = c.getRow(), like = c.getLike();
            AffineMap rowMap = AffineMap::get(2, 0, {b.getAffineConstantExpr(0), b.getAffineDimExpr(1)}, b.getContext());
            return generic(b, loc, empty(b, loc, type, dimsOf(like)), row, rowMap, b.getMultiDimIdentityMap(2),
                           {utils::IteratorType::parallel, utils::IteratorType::parallel},
                           [](OpBuilder&, Location, ValueRange a) { return a[0]; });
        }
        if (auto m = dyn_cast<graph::MatmulOp>(op)) return matmul(b, loc, m.getLhs(), m.getRhs(), type);
        if (auto m = dyn_cast<graph::MseLossOp>(op)) return mseLoss(b, loc, m.getPred(), m.getTarget(), type);
        if (auto r = dyn_cast<graph::ReshapeOp>(op)) return reshape(b, loc, r.getTensor(), type);
        if (auto s = dyn_cast<graph::SliceOp>(op)) return slice(b, loc, s);
        if (auto c = dyn_cast<graph::ConcatOp>(op)) return concat(b, loc, c);
        if (auto g = dyn_cast<graph::GatherOp>(op)) return gather(b, loc, g);
        if (auto rp = dyn_cast<graph::RopeOp>(op)) return rope(b, loc, rp);
        if (isa<graph::ZerosOp, graph::OnesOp>(op))
        {
            Value init = b.create<tensor::EmptyOp>(loc, type, op->getOperands());
            return fill(b, loc, init, isa<graph::OnesOp>(op) ? 1.0 : 0.0);
        }
        if (isa<graph::SiluOp, graph::SoftmaxOp, graph::RmsNormOp>(op))
            op->emitError() << op->getName() << " is written in other graph ops first: --graph-decompose";
        else op->emitError() << op->getName() << " is the border with Nova's runtime: --convert-graph-to-nova";
        return {};
    }

    struct GraphToLinalg : PassWrapper<GraphToLinalg, OperationPass<ModuleOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(GraphToLinalg)

        StringRef getArgument() const override { return "convert-graph-to-linalg"; }
        StringRef getDescription() const override { return "Lower the graph's primitives to linalg, tensor and math ops"; }
        void getDependentDialects(DialectRegistry& registry) const override
        {
            registry.insert<linalg::LinalgDialect, tensor::TensorDialect, math::MathDialect, arith::ArithDialect,
                            cf::ControlFlowDialect>();
        }

        // Each op where it is, the last first: a loop is made while what it reads is still graph ops, so it can read
        // through those that only move elements (source). One of those that nothing reads any more needs no loop.
        // Operands and results are tensors before and after, so the order changes no type.
        void runOnOperation() override
        {
            SmallVector<Operation*> ops;
            getOperation().walk([&](Operation* op) {
                if (llvm::isa<graph::GraphDialect>(op->getDialect())) ops.push_back(op);
            });
            IRRewriter rewriter(&getContext());
            for (Operation* op : llvm::reverse(ops))
            {
                if (movement(op) && op->use_empty())
                {
                    rewriter.eraseOp(op);
                    continue;
                }
                rewriter.setInsertionPoint(op);
                Value value = lower(rewriter, op);
                if (!value) return signalPassFailure();
                rewriter.replaceOp(op, value);
            }
        }
    };
}  // namespace

std::unique_ptr<Pass> nova::createConvertGraphToLinalgPass() { return std::make_unique<GraphToLinalg>(); }
