// --tile-to-ttir: a module's kernels as Triton IR, the text Triton's compiler reads (docs/KERNELS.md).
//
// Triton is built on its own copy of MLIR and LLVM, pinned to versions of its own; linking its dialects into Nova's
// MLIR would tie Nova to them. So Nova writes Triton IR as text, as a frontend writes C, and Triton's compiler
// (triton.compile on a .ttir file) parses it with its own dialects and takes it to Triton GPU IR, LLVM IR and PTX.
// The forms written are Triton's own (as compiler/kernels/triton/ir/*.ttir show them): tt.func with !tt.ptr arguments,
// tt.get_program_id, tt.make_range, tt.splat, tt.addptr, tt.load, tt.store, and arith as it is.
//
// A tile.load or tile.store through a pointer at a block of offsets becomes Triton's form: the pointer splat to a
// block of pointers, tt.addptr the offsets, then tt.load or tt.store on the block of pointers. A masked load reads 0
// where its mask is false (tt.load's 'other'), so a block past a tensor's end holds zeros, not whatever memory held.
#include "Tile/TileOps.h"

#include <string>

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/IR/BuiltinOps.h"
#include "llvm/ADT/DenseMap.h"
#include "llvm/Support/raw_ostream.h"

using namespace mlir;

namespace
{
class Writer
{
    public:
        explicit Writer(llvm::raw_ostream& out) : out(out) {}

        LogicalResult kernel(func::FuncOp f)
        {
            names.clear();
            next = 0;
            out << "  tt.func public @" << f.getSymName() << "(";
            for (auto [i, arg] : llvm::enumerate(f.getArguments()))
            {
                std::string name = "%arg" + std::to_string(i);
                names[arg] = name;
                out << (i ? ", " : "") << name << ": " << type(arg.getType());
                if (isa<tile::PtrType>(arg.getType())) out << " {tt.divisibility = 16 : i32}";  // torch aligns its data
            }
            out << ") attributes {noinline = false} {\n";
            for (Operation& op : f.getBody().front())
                if (failed(write(op))) return failure();
            out << "  }\n";
            return success();
        }

    private:
        llvm::raw_ostream& out;
        llvm::DenseMap<Value, std::string> names;
        int next = 0;

        std::string fresh() { return "%" + std::to_string(next++); }
        std::string name(Value v) { return names.lookup(v); }
        std::string define(Value v)
        {
            std::string n = fresh();
            names[v] = n;
            return n;
        }

        // Types as Triton writes them: !tt.ptr<f32>, and a block of pointers tensor<1024x!tt.ptr<f32>>
        static std::string type(Type t)
        {
            std::string s;
            llvm::raw_string_ostream os(s);
            if (auto p = dyn_cast<tile::PtrType>(t)) os << "!tt.ptr<" << p.getPointee() << ">";
            else os << t;
            return s;
        }
        static std::string pointers(RankedTensorType shape, Type pointee)
        {
            std::string s = "tensor<";
            for (int64_t d : shape.getShape()) s += std::to_string(d) + "x";
            llvm::raw_string_ostream os(s);
            os << "!tt.ptr<" << pointee << ">>";
            return s;
        }

        // The block of pointers ptr + offsets: tt.splat, then tt.addptr
        std::string address(Value ptr, Value offsets)
        {
            auto shape = cast<RankedTensorType>(offsets.getType());
            Type pointee = cast<tile::PtrType>(ptr.getType()).getPointee();
            std::string blockType = pointers(shape, pointee);
            std::string splat = fresh(), sum = fresh();
            out << "    " << splat << " = tt.splat " << name(ptr) << " : " << type(ptr.getType()) << " -> " << blockType
                << "\n";
            out << "    " << sum << " = tt.addptr " << splat << ", " << name(offsets) << " : " << blockType << ", "
                << type(shape) << "\n";
            return sum;
        }

        LogicalResult write(Operation& op)
        {
            if (auto c = dyn_cast<arith::ConstantOp>(op))
            {
                std::string value;
                llvm::raw_string_ostream os(value);
                c.getValue().print(os);  // "1024 : i32", "1.000000e+00 : f32", "dense<...> : tensor<...>"
                out << "    " << define(c) << " = arith.constant " << value << "\n";
                return success();
            }
            if (isa<arith::AddIOp, arith::SubIOp, arith::MulIOp, arith::DivSIOp, arith::RemSIOp, arith::AddFOp,
                    arith::SubFOp, arith::MulFOp, arith::DivFOp, arith::AndIOp, arith::OrIOp, arith::XOrIOp>(op))
            {
                std::string a = name(op.getOperand(0)), b = name(op.getOperand(1));
                out << "    " << define(op.getResult(0)) << " = " << op.getName() << " " << a << ", " << b << " : "
                    << type(op.getResult(0).getType()) << "\n";
                return success();
            }
            if (auto c = dyn_cast<arith::CmpIOp>(op))
            {
                out << "    " << define(c) << " = arith.cmpi " << arith::stringifyCmpIPredicate(c.getPredicate()) << ", "
                    << name(c.getLhs()) << ", " << name(c.getRhs()) << " : " << type(c.getLhs().getType()) << "\n";
                return success();
            }
            if (auto c = dyn_cast<arith::CmpFOp>(op))
            {
                out << "    " << define(c) << " = arith.cmpf " << arith::stringifyCmpFPredicate(c.getPredicate()) << ", "
                    << name(c.getLhs()) << ", " << name(c.getRhs()) << " : " << type(c.getLhs().getType()) << "\n";
                return success();
            }
            if (auto n = dyn_cast<arith::NegFOp>(op))
            {
                out << "    " << define(n) << " = arith.negf " << name(n.getOperand()) << " : " << type(n.getType()) << "\n";
                return success();
            }
            if (isa<arith::SIToFPOp, arith::FPToSIOp>(op))
            {
                std::string from = name(op.getOperand(0));
                out << "    " << define(op.getResult(0)) << " = " << op.getName() << " " << from << " : "
                    << type(op.getOperand(0).getType()) << " to " << type(op.getResult(0).getType()) << "\n";
                return success();
            }
            if (auto p = dyn_cast<tile::ProgramIdOp>(op))
            {
                if (p.getAxis() > 2) return op.emitError("a launch grid has axes 0, 1 and 2");
                out << "    " << define(p) << " = tt.get_program_id " << "xyz"[p.getAxis()] << " : i32\n";
                return success();
            }
            if (auto r = dyn_cast<tile::ArangeOp>(op))
            {
                out << "    " << define(r) << " = tt.make_range {end = " << r.getEnd() << " : i32, start = " << r.getStart()
                    << " : i32} : " << type(r.getType()) << "\n";
                return success();
            }
            if (auto s = dyn_cast<tile::SplatOp>(op))
            {
                out << "    " << define(s) << " = tt.splat " << name(s.getSrc()) << " : " << type(s.getSrc().getType())
                    << " -> " << type(s.getType()) << "\n";
                return success();
            }
            if (auto l = dyn_cast<tile::LoadOp>(op))
            {
                std::string at = address(l.getPtr(), l.getOffsets());
                std::string blockType = pointers(l.getOffsets().getType(), l.getType().getElementType());
                if (!l.getMask())
                {
                    out << "    " << define(l) << " = tt.load " << at << " : " << blockType << "\n";
                    return success();
                }
                std::string zero = fresh();  // where the mask is false: 0
                out << "    " << zero << " = arith.constant dense<0.000000e+00> : " << type(l.getType()) << "\n";
                out << "    " << define(l) << " = tt.load " << at << ", " << name(l.getMask()) << ", " << zero << " : "
                    << blockType << "\n";
                return success();
            }
            if (auto s = dyn_cast<tile::StoreOp>(op))
            {
                std::string at = address(s.getPtr(), s.getOffsets());
                std::string blockType = pointers(s.getOffsets().getType(), s.getPtr().getType().getPointee());
                out << "    tt.store " << at << ", " << name(s.getValue());
                if (s.getMask()) out << ", " << name(s.getMask());
                out << " : " << blockType << "\n";
                return success();
            }
            if (isa<func::ReturnOp>(op))
            {
                out << "    tt.return\n";
                return success();
            }
            return op.emitError("Triton IR has no form for this op in a kernel yet");
        }
};
}  // namespace

LogicalResult tile::exportTritonIR(ModuleOp module, llvm::raw_ostream& out)
{
    out << "module {\n";
    Writer writer(out);
    for (auto f : module.getOps<func::FuncOp>())
    {
        if (!f->hasAttr("tile.kernel")) continue;
        if (!llvm::hasSingleElement(f.getBody()))
            return f.emitError("a kernel is one block of straight-line code here (loops come with D2)");
        if (failed(writer.kernel(f))) return failure();
    }
    out << "}\n";
    return success();
}
