// The tile dialect: TableGen's generated definitions, registration, and the ops' verifiers (docs/KERNELS.md)
#include "Tile/TileDialect.h"

#include "mlir/IR/Builders.h"
#include "mlir/IR/DialectImplementation.h"
#include "mlir/IR/OpImplementation.h"
#include "llvm/ADT/TypeSwitch.h"

#include "Tile/TileOps.h"

using namespace mlir;
using namespace tile;

#include "Tile/TileOpsDialect.cpp.inc"

#define GET_TYPEDEF_CLASSES
#include "Tile/TileOpsTypes.cpp.inc"

#define GET_OP_CLASSES
#include "Tile/TileOps.cpp.inc"

void TileDialect::initialize()
{
    addTypes<
#define GET_TYPEDEF_LIST
#include "Tile/TileOpsTypes.cpp.inc"
        >();
    addOperations<
#define GET_OP_LIST
#include "Tile/TileOps.cpp.inc"
        >();
}

// A block's size is a power of two, as Triton's must be (its layouts split it evenly over threads)
static bool powerOfTwo(int64_t n) { return n > 0 && (n & (n - 1)) == 0; }

LogicalResult ArangeOp::verify()
{
    auto type = getResult().getType();
    int64_t n = int64_t(getEnd()) - int64_t(getStart());
    if (type.getRank() != 1 || type.getDimSize(0) != n)
        return emitOpError("gives ") << n << " ints, so its type is tensor<" << n << "xi32>";
    if (!powerOfTwo(n)) return emitOpError("is ") << n << " ints long: a block's size is a power of two";
    return success();
}

LogicalResult SplatOp::verify()
{
    if (getResult().getType().getElementType() != getSrc().getType())
        return emitOpError("makes a block of its operand's type");
    return success();
}

// The offsets, the mask and the values: blocks of one shape
static LogicalResult sameShape(Operation* op, Value offsets, Value other, const char* what)
{
    if (!other) return success();
    auto a = cast<RankedTensorType>(offsets.getType()), b = cast<RankedTensorType>(other.getType());
    if (a.getShape() != b.getShape()) return op->emitOpError("has offsets and ") << what << " of different shapes";
    return success();
}

LogicalResult LoadOp::verify()
{
    auto pointee = cast<PtrType>(getPtr().getType()).getPointee();
    if (getResult().getType().getElementType() != pointee)
        return emitOpError("loads ") << pointee << " elements through its pointer";
    if (failed(sameShape(*this, getOffsets(), getResult(), "result"))) return failure();
    return sameShape(*this, getOffsets(), getMask(), "mask");
}

LogicalResult StoreOp::verify()
{
    auto pointee = cast<PtrType>(getPtr().getType()).getPointee();
    if (cast<RankedTensorType>(getValue().getType()).getElementType() != pointee)
        return emitOpError("stores ") << pointee << " elements through its pointer";
    if (failed(sameShape(*this, getOffsets(), getValue(), "values"))) return failure();
    return sameShape(*this, getOffsets(), getMask(), "mask");
}
