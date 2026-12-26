// The graph dialect (docs/GRAPH_IR.md): TableGen's generated definitions, each op's shape rule, the checks ODS cannot
// express, and the rewrites that leave every value the same, bit for bit.
#include "Graph/GraphOps.h"

#include "mlir/IR/Builders.h"
#include "mlir/IR/OpImplementation.h"

#include "Nova/NovaTypes.h"

using namespace mlir;
using namespace graph;

#include "Graph/GraphOpsDialect.cpp.inc"

#define GET_OP_CLASSES
#include "Graph/GraphOps.cpp.inc"

void GraphDialect::initialize()
{
    addOperations<
#define GET_OP_LIST
#include "Graph/GraphOps.cpp.inc"
        >();
}

// ─── Shape rules ────────────────────────────────────────────────────────────
// Each works out the result's type from the operands' (InferTypeOpAdaptor). When parsing, the result's type is this one;
// when verifying, the result's type must be it. A shape that cannot fit is an error here, when compiling.

static LogicalResult fail(std::optional<Location> location, const Twine& message)
{
    if (location) emitError(*location) << message;
    return failure();
}

// One dimension's size, from two that must agree: the one known, if either is
static std::optional<int64_t> join(int64_t a, int64_t b)
{
    if (ShapedType::isDynamic(a)) return b;
    if (ShapedType::isDynamic(b) || a == b) return a;
    return std::nullopt;
}

static std::string size(int64_t n) { return ShapedType::isDynamic(n) ? "?" : std::to_string(n); }

// A matrix of floats: what matmul, transpose and the rest take
static FailureOr<RankedTensorType> matrix(std::optional<Location> location, StringRef op, Value value)
{
    auto type = llvm::dyn_cast<RankedTensorType>(value.getType());
    if (!type || type.getRank() != 2) return fail(location, "graph." + op + " needs matrices (rank 2)");
    return type;
}

// Two operands of one shape, and the shape they have together: tensor<4x?xf64> and tensor<?x8xf64> give tensor<4x8xf64>
static FailureOr<RankedTensorType> sameShape(std::optional<Location> location, StringRef op, Value lhs, Value rhs)
{
    auto a = llvm::cast<RankedTensorType>(lhs.getType());
    auto b = llvm::cast<RankedTensorType>(rhs.getType());
    if (a.getElementType() != b.getElementType()) return fail(location, "graph." + op + " needs one element type");
    if (a.getRank() != b.getRank())
        return fail(location, "graph." + op + " needs operands of one rank, not " + Twine(a.getRank()) + " and " +
                                  Twine(b.getRank()));
    SmallVector<int64_t> shape;
    for (int64_t d = 0; d < a.getRank(); d++)
    {
        std::optional<int64_t> n = join(a.getDimSize(d), b.getDimSize(d));
        if (!n)
            return fail(location, "graph." + op + ": sizes " + size(a.getDimSize(d)) + " and " + size(b.getDimSize(d)) +
                                      " differ in dimension " + Twine(d));
        shape.push_back(*n);
    }
    return RankedTensorType::get(shape, a.getElementType());
}

// add, sub, mul and div: one shape in, the same out
static LogicalResult inferBinary(std::optional<Location> location, StringRef op, Value lhs, Value rhs,
                                 SmallVectorImpl<Type>& types)
{
    FailureOr<RankedTensorType> type = sameShape(location, op, lhs, rhs);
    if (failed(type)) return failure();
    types.push_back(*type);
    return success();
}

LogicalResult AddOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                     SmallVectorImpl<Type>& types)
{
    return inferBinary(location, "add", adaptor.getLhs(), adaptor.getRhs(), types);
}

LogicalResult SubOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                     SmallVectorImpl<Type>& types)
{
    return inferBinary(location, "sub", adaptor.getLhs(), adaptor.getRhs(), types);
}

LogicalResult MulOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                     SmallVectorImpl<Type>& types)
{
    return inferBinary(location, "mul", adaptor.getLhs(), adaptor.getRhs(), types);
}

LogicalResult DivOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                     SmallVectorImpl<Type>& types)
{
    return inferBinary(location, "div", adaptor.getLhs(), adaptor.getRhs(), types);
}

// (batch..., m, k) by (batch..., k, n) is (batch..., m, n): two matrices, or two batches of them with one batch shape
LogicalResult MatmulOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                         SmallVectorImpl<Type>& types)
{
    auto a = llvm::dyn_cast<RankedTensorType>(adaptor.getLhs().getType());
    auto b = llvm::dyn_cast<RankedTensorType>(adaptor.getRhs().getType());
    if (!a || !b || a.getRank() < 2 || a.getRank() != b.getRank())
        return fail(location, "graph.matmul needs matrices (rank 2), or batches of them of one rank");
    if (a.getElementType() != b.getElementType()) return fail(location, "graph.matmul needs one element type");
    int64_t r = a.getRank();
    SmallVector<int64_t> shape;
    for (int64_t d = 0; d < r - 2; d++)
    {
        std::optional<int64_t> n = join(a.getDimSize(d), b.getDimSize(d));
        if (!n)
            return fail(location, "graph.matmul: batches of " + size(a.getDimSize(d)) + " and " + size(b.getDimSize(d)) +
                                      " in dimension " + Twine(d) + " (graph.broadcast one first)");
        shape.push_back(*n);
    }
    if (!join(a.getDimSize(r - 1), b.getDimSize(r - 2)))
        return fail(location, "graph.matmul: a " + size(a.getDimSize(r - 2)) + "x" + size(a.getDimSize(r - 1)) +
                                  " matrix by a " + size(b.getDimSize(r - 2)) + "x" + size(b.getDimSize(r - 1)) + " one");
    shape.push_back(a.getDimSize(r - 2));
    shape.push_back(b.getDimSize(r - 1));
    types.push_back(RankedTensorType::get(shape, a.getElementType()));
    return success();
}

// m x n becomes n x m
LogicalResult TransposeOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                            SmallVectorImpl<Type>& types)
{
    FailureOr<RankedTensorType> a = matrix(location, "transpose", adaptor.getTensor());
    if (failed(a)) return failure();
    types.push_back(RankedTensorType::get({a->getDimSize(1), a->getDimSize(0)}, a->getElementType()));
    return success();
}

// m x n becomes 1 x n
LogicalResult SumRowsOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                          SmallVectorImpl<Type>& types)
{
    FailureOr<RankedTensorType> a = matrix(location, "sum_rows", adaptor.getTensor());
    if (failed(a)) return failure();
    types.push_back(RankedTensorType::get({1, a->getDimSize(1)}, a->getElementType()));
    return success();
}

// Two tensors of one shape give a 1 x 1
LogicalResult MseLossOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                          SmallVectorImpl<Type>& types)
{
    FailureOr<RankedTensorType> both = sameShape(location, "mse_loss", adaptor.getPred(), adaptor.getTarget());
    if (failed(both)) return failure();
    types.push_back(RankedTensorType::get({1, 1}, both->getElementType()));
    return success();
}

// A 1 x n row and an m x n tensor give m x n
LogicalResult BroadcastRowsOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                                SmallVectorImpl<Type>& types)
{
    FailureOr<RankedTensorType> row = matrix(location, "broadcast_rows", adaptor.getRow());
    FailureOr<RankedTensorType> like = matrix(location, "broadcast_rows", adaptor.getLike());
    if (failed(row) || failed(like)) return failure();
    if (row->getDimSize(0) != 1) return fail(location, "graph.broadcast_rows needs a row, 1 x n, not " + size(row->getDimSize(0)) + " x n");
    if (row->getElementType() != like->getElementType()) return fail(location, "graph.broadcast_rows needs one element type");
    std::optional<int64_t> cols = join(row->getDimSize(1), like->getDimSize(1));
    if (!cols)
        return fail(location, "graph.broadcast_rows: a row of " + size(row->getDimSize(1)) + " to rows of " +
                                  size(like->getDimSize(1)));
    types.push_back(RankedTensorType::get({like->getDimSize(0), *cols}, row->getElementType()));
    return success();
}

// ─── Language models (R3) ───────────────────────────────────────────────────

static LogicalResult axisIn(std::optional<Location> location, StringRef op, RankedTensorType type, int64_t axis)
{
    if (axis < 0 || axis >= type.getRank())
        return fail(location, "graph." + op + ": no axis " + Twine(axis) + " in a tensor of rank " + Twine(type.getRank()));
    return success();
}

// The axis stays, with size 1
static LogicalResult inferReduce(std::optional<Location> location, StringRef op, Value tensor, int64_t axis,
                                 SmallVectorImpl<Type>& types)
{
    auto type = llvm::cast<RankedTensorType>(tensor.getType());
    if (failed(axisIn(location, op, type, axis))) return failure();
    SmallVector<int64_t> shape(type.getShape());
    shape[axis] = 1;
    types.push_back(RankedTensorType::get(shape, type.getElementType()));
    return success();
}

LogicalResult ReduceSumOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                            SmallVectorImpl<Type>& types)
{
    return inferReduce(location, "reduce_sum", adaptor.getTensor(), adaptor.getAxis(), types);
}

LogicalResult ReduceMaxOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                            SmallVectorImpl<Type>& types)
{
    return inferReduce(location, "reduce_max", adaptor.getTensor(), adaptor.getAxis(), types);
}

// Dimension i of the result is dimension perm[i] of the tensor
LogicalResult PermuteOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                          SmallVectorImpl<Type>& types)
{
    auto type = llvm::cast<RankedTensorType>(adaptor.getTensor().getType());
    ArrayRef<int64_t> perm = adaptor.getPerm();
    SmallVector<bool> seen(type.getRank(), false);
    if (int64_t(perm.size()) != type.getRank())
        return fail(location, "graph.permute needs one number for each of the tensor's " + Twine(type.getRank()) +
                                  " dimensions");
    SmallVector<int64_t> shape;
    for (int64_t d : perm)
    {
        if (d < 0 || d >= type.getRank() || seen[d])
            return fail(location, "graph.permute needs each dimension once, 0 to " + Twine(type.getRank() - 1));
        seen[d] = true;
        shape.push_back(type.getDimSize(d));
    }
    types.push_back(RankedTensorType::get(shape, type.getElementType()));
    return success();
}

// end - start elements along the axis, the rest as they are
LogicalResult SliceOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                        SmallVectorImpl<Type>& types)
{
    auto type = llvm::cast<RankedTensorType>(adaptor.getTensor().getType());
    int64_t axis = adaptor.getAxis(), start = adaptor.getStart(), end = adaptor.getEnd();
    if (failed(axisIn(location, "slice", type, axis))) return failure();
    int64_t n = type.getDimSize(axis);
    if (start < 0 || end <= start || (!ShapedType::isDynamic(n) && end > n))
        return fail(location, "graph.slice: elements " + Twine(start) + " to " + Twine(end) + " of " + size(n));
    SmallVector<int64_t> shape(type.getShape());
    shape[axis] = end - start;
    types.push_back(RankedTensorType::get(shape, type.getElementType()));
    return success();
}

// The sizes along the axis add up; the others agree
LogicalResult ConcatOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                         SmallVectorImpl<Type>& types)
{
    ValueRange tensors = adaptor.getTensors();
    if (tensors.empty()) return fail(location, "graph.concat needs a tensor");
    auto first = llvm::cast<RankedTensorType>(tensors.front().getType());
    int64_t axis = adaptor.getAxis();
    if (failed(axisIn(location, "concat", first, axis))) return failure();
    SmallVector<int64_t> shape(first.getShape());
    for (Value t : tensors.drop_front())
    {
        auto type = llvm::cast<RankedTensorType>(t.getType());
        if (type.getRank() != first.getRank() || type.getElementType() != first.getElementType())
            return fail(location, "graph.concat needs tensors of one rank and element type");
        for (int64_t d = 0; d < first.getRank(); d++)
        {
            if (d == axis)
            {
                bool known = !ShapedType::isDynamic(shape[d]) && !ShapedType::isDynamic(type.getDimSize(d));
                shape[d] = known ? shape[d] + type.getDimSize(d) : ShapedType::kDynamic;
                continue;
            }
            std::optional<int64_t> n = join(shape[d], type.getDimSize(d));
            if (!n)
                return fail(location, "graph.concat: sizes " + size(shape[d]) + " and " + size(type.getDimSize(d)) +
                                          " differ in dimension " + Twine(d));
            shape[d] = *n;
        }
    }
    types.push_back(RankedTensorType::get(shape, first.getElementType()));
    return success();
}

// ids' shape, then the table's after its first dimension: a row for each id
LogicalResult GatherOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                         SmallVectorImpl<Type>& types)
{
    auto table = llvm::cast<RankedTensorType>(adaptor.getTable().getType());
    auto ids = llvm::cast<RankedTensorType>(adaptor.getIds().getType());
    if (table.getRank() < 1) return fail(location, "graph.gather needs a table with rows");
    SmallVector<int64_t> shape(ids.getShape());
    llvm::append_range(shape, table.getShape().drop_front());
    types.push_back(RankedTensorType::get(shape, table.getElementType()));
    return success();
}

// The tensor's type; the weight has one number for each element of the last axis
LogicalResult RmsNormOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                          SmallVectorImpl<Type>& types)
{
    auto type = llvm::cast<RankedTensorType>(adaptor.getTensor().getType());
    auto weight = llvm::cast<RankedTensorType>(adaptor.getWeight().getType());
    if (type.getRank() < 1 || weight.getRank() != 1 || type.getElementType() != weight.getElementType() ||
        !join(type.getShape().back(), weight.getDimSize(0)))
        return fail(location, "graph.rms_norm needs a weight of one dimension, as long as the tensor's last, of its "
                              "element type");
    types.push_back(type);
    return success();
}

// The tensor's type; cos and sin are positions x the last axis, the positions the tensor's axis before the last
LogicalResult RopeOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                       SmallVectorImpl<Type>& types)
{
    auto type = llvm::cast<RankedTensorType>(adaptor.getTensor().getType());
    auto cos = llvm::cast<RankedTensorType>(adaptor.getCos().getType());
    auto sin = llvm::cast<RankedTensorType>(adaptor.getSin().getType());
    int64_t r = type.getRank();
    if (r < 2 || cos.getRank() != 2 || sin != cos || cos.getElementType() != type.getElementType() ||
        !join(cos.getDimSize(0), type.getDimSize(r - 2)) || !join(cos.getDimSize(1), type.getDimSize(r - 1)))
        return fail(location, "graph.rope needs cos and sin of one type, positions x the tensor's last axis");
    int64_t d = type.getDimSize(r - 1);
    if (!ShapedType::isDynamic(d) && d % 2 != 0) return fail(location, "graph.rope rotates pairs: an even last axis");
    types.push_back(type);
    return success();
}

// ─── Checks ─────────────────────────────────────────────────────────────────

// A Nova tensor of the value's element type, as a matrix. A size in the type is a promise, as tensor.cast's is: nothing
// checks it when the program runs, so only --nova-capture-graphs, which proves it, gives one.
LogicalResult ImportOp::verify()
{
    auto from = llvm::dyn_cast<nova::TensorType>(getTensor().getType());
    auto to = getResult().getType();
    if (!from) return emitOpError("imports a Nova tensor, not ") << getTensor().getType();
    if (from.getElementType() != to.getElementType()) return emitOpError("cannot change the element type");
    if (to.getRank() != 2) return emitOpError("gives a matrix, as Nova's tensors are");
    return success();
}

LogicalResult ExportOp::verify()
{
    auto to = llvm::dyn_cast<nova::TensorType>(getResult().getType());
    if (!to) return emitOpError("exports to a Nova tensor, not ") << getResult().getType();
    if (to.getElementType() != getValue().getType().getElementType()) return emitOpError("cannot change the element type");
    return success();
}

// One index for each size the type leaves to run time
static LogicalResult verifyFill(Operation* op, ValueRange sizes, RankedTensorType type)
{
    if (int64_t(sizes.size()) != type.getNumDynamicDims())
        return op->emitOpError("needs ") << type.getNumDynamicDims() << " sizes, one for each ? in " << type << ", not "
                                         << sizes.size();
    return success();
}

LogicalResult ZerosOp::verify() { return verifyFill(*this, getSizes(), getResult().getType()); }
LogicalResult OnesOp::verify() { return verifyFill(*this, getSizes(), getResult().getType()); }

// Each dimension the same, or 1 and repeated to a known size (it has no other size to take)
LogicalResult BroadcastOp::verify()
{
    RankedTensorType from = getTensor().getType(), to = getResult().getType();
    if (from.getRank() != to.getRank() || from.getElementType() != to.getElementType())
        return emitOpError("keeps the rank and the element type: graph.reshape adds dimensions");
    for (int64_t d = 0; d < from.getRank(); d++)
    {
        int64_t a = from.getDimSize(d), b = to.getDimSize(d);
        if (a == b) continue;
        if (a != 1 || ShapedType::isDynamic(b))
            return emitOpError("repeats dimensions of size 1 to a known size; dimension ") << d << " is " << size(a)
                                                                                           << " to " << size(b);
    }
    return success();
}

// The same number of elements, both shapes known (R3)
LogicalResult ReshapeOp::verify()
{
    RankedTensorType from = getTensor().getType(), to = getResult().getType();
    if (!from.hasStaticShape() || !to.hasStaticShape()) return emitOpError("needs both shapes known");
    if (from.getElementType() != to.getElementType()) return emitOpError("keeps the element type");
    if (from.getNumElements() != to.getNumElements())
        return emitOpError("keeps the number of elements, not ") << from.getNumElements() << " to " << to.getNumElements();
    return success();
}

LogicalResult ConvertOp::verify()
{
    if (getTensor().getType().getShape() != getResult().getType().getShape()) return emitOpError("keeps the shape");
    return success();
}

LogicalResult SoftmaxOp::verify()
{
    return axisIn(getLoc(), "softmax", getTensor().getType(), getAxis());
}

// ─── Rewrites ───────────────────────────────────────────────────────────────
// Only those that give the same bits for every input, NaN and -0 included, since a program here must print what it
// prints without them. So x + 0.0 stays (-0.0 + 0.0 is +0.0), and (x * a) * b is not x * (a * b), which rounds once less.

// The transpose of a transpose is the matrix
OpFoldResult TransposeOp::fold(FoldAdaptor)
{
    if (auto inner = getTensor().getDefiningOp<TransposeOp>()) return inner.getTensor();
    return {};
}

// relu(relu(x)) is relu(x)
OpFoldResult ReluOp::fold(FoldAdaptor)
{
    if (getTensor().getDefiningOp<ReluOp>()) return getTensor();
    return {};
}

// x * 1.0 is x
OpFoldResult MulScalarOp::fold(FoldAdaptor adaptor)
{
    auto k = llvm::dyn_cast_or_null<FloatAttr>(adaptor.getScalar());
    if (k && k.getValue().isExactlyValue(1.0)) return getTensor();
    return {};
}

// x + -0.0 is x, for every x: -0.0 + -0.0 is -0.0, and +0.0 + -0.0 is +0.0
OpFoldResult AddScalarOp::fold(FoldAdaptor adaptor)
{
    auto k = llvm::dyn_cast_or_null<FloatAttr>(adaptor.getScalar());
    if (k && k.getValue().isZero() && k.getValue().isNegative()) return getTensor();
    return {};
}

// To its own type: the tensor
OpFoldResult BroadcastOp::fold(FoldAdaptor)
{
    if (getTensor().getType() == getResult().getType()) return getTensor();
    return {};
}

// To its own type: the tensor; of a reshape: of what that reshaped
OpFoldResult ReshapeOp::fold(FoldAdaptor)
{
    if (getTensor().getType() == getResult().getType()) return getTensor();
    if (auto inner = getTensor().getDefiningOp<ReshapeOp>())
    {
        getTensorMutable().assign(inner.getTensor());
        return getResult();
    }
    return {};
}

// The order as it is: the tensor
OpFoldResult PermuteOp::fold(FoldAdaptor)
{
    for (auto [i, d] : llvm::enumerate(getPerm()))
    {
        if (int64_t(i) != d) return {};
    }
    return getTensor();
}
