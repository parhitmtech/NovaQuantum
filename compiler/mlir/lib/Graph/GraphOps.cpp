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

// m x k by k x n is m x n
LogicalResult MatmulOp::inferReturnTypes(MLIRContext*, std::optional<Location> location, Adaptor adaptor,
                                         SmallVectorImpl<Type>& types)
{
    FailureOr<RankedTensorType> a = matrix(location, "matmul", adaptor.getLhs());
    FailureOr<RankedTensorType> b = matrix(location, "matmul", adaptor.getRhs());
    if (failed(a) || failed(b)) return failure();
    if (a->getElementType() != b->getElementType()) return fail(location, "graph.matmul needs one element type");
    if (!join(a->getDimSize(1), b->getDimSize(0)))
        return fail(location, "graph.matmul: a " + size(a->getDimSize(0)) + "x" + size(a->getDimSize(1)) + " matrix by a " +
                                  size(b->getDimSize(0)) + "x" + size(b->getDimSize(1)) + " one");
    types.push_back(RankedTensorType::get({a->getDimSize(0), b->getDimSize(1)}, a->getElementType()));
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
