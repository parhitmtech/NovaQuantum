// --nova-outline-kernels: the kernel of each nova.fused, and the calls that launch it (docs/FUSION.md).
//
// A kernel goes over the elements of the result. For element i it loads element i of each input, computes every op of the
// group on those numbers, and stores one. The same code is written twice around one body (elements, below):
//   - for the CPU, a function nova_kernel_0(from, to, slots), a loop, whose arguments are in an array of 8-byte slots;
//   - for a GPU, a gpu.func of the same name that takes the slots as its arguments, each thread every so many elements.
// The program carries both, so one compiled file links with either runtime.
//
// The slots: the number of elements, the columns, the result; for each tensor its elements and whether it is whole (else
// it is a row, the same for every row of the result); then the numbers. Shapes are known only at run time, so in place of
// the nova.fused the program asks the runtime for them, op by op (nova_kernel_shape: the same errors, at the same lines, as
// the ops on their own), gives it the inputs, and has it allocate the result and launch the kernel (nova_kernel_run).
#include "Nova/Lines.h"
#include "Nova/NovaOps.h"
#include "Nova/Passes.h"
#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/Dialect/GPU/IR/GPUDialect.h"
#include "mlir/Dialect/LLVMIR/LLVMDialect.h"
#include "mlir/Dialect/LLVMIR/NVVMDialect.h"
#include "mlir/Dialect/Math/IR/Math.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/IR/IRMapping.h"
#include "mlir/Pass/Pass.h"
#include "mlir/Target/LLVM/NVVM/Target.h"
#include "mlir/Target/LLVMIR/Dialect/Builtin/BuiltinToLLVMIRTranslation.h"
#include "mlir/Target/LLVMIR/Dialect/GPU/GPUToLLVMIRTranslation.h"
#include "mlir/Target/LLVMIR/Dialect/LLVMIR/LLVMToLLVMIRTranslation.h"
#include "mlir/Target/LLVMIR/Dialect/NVVM/NVVMToLLVMIRTranslation.h"

using namespace mlir;

namespace
{
    constexpr StringRef PtxName = "nova_kernels_ptx";

    // A kernel's arguments, as values inside it
    struct Slots
    {
        Value count, cols, result;
        llvm::DenseMap<Value, Value> data, whole;  // by the body's tensor argument
        llvm::DenseMap<Value, Value> numbers;      // by its number argument
        llvm::DenseMap<Operation*, Value> scales;  // an mse_loss_grad's 2 / size
    };

    // The types of group's slots, in order: the order unpack reads them in, and launch gives them in
    SmallVector<Type> slotTypes(nova::FusedOp group)
    {
        Builder b(group.getContext());
        Type i64 = b.getI64Type(), f64 = b.getF64Type(), ptr = LLVM::LLVMPointerType::get(group.getContext());
        SmallVector<Type> types{i64, i64, ptr};
        for (Value v : group.getInputs())
        {
            if (isa<nova::TensorType>(v.getType())) types.append({ptr, i64});
        }
        for (Value v : group.getInputs())
        {
            if (!isa<nova::TensorType>(v.getType())) types.push_back(f64);
        }
        types.append(llvm::range_size(group.getBody().getOps<nova::MseLossGradOp>()), f64);
        return types;
    }

    Slots unpack(nova::FusedOp group, ValueRange values)
    {
        Slots s;
        s.count = values[0], s.cols = values[1], s.result = values[2];
        size_t at = 3;
        for (BlockArgument a : group.getBody().getArguments())
        {
            if (isa<nova::TensorType>(a.getType())) s.data[a] = values[at++], s.whole[a] = values[at++];
        }
        for (BlockArgument a : group.getBody().getArguments())
        {
            if (!isa<nova::TensorType>(a.getType())) s.numbers[a] = values[at++];
        }
        for (auto op : group.getBody().getOps<nova::MseLossGradOp>()) s.scales[op] = values[at++];
        return s;
    }

    // One kernel's body
    class Body
    {
        public:
            Body(OpBuilder& b, nova::FusedOp group, Slots slots) : b(b), loc(group.getLoc()), group(group), s(std::move(slots)) {}

            // for (i = from; i < to; i += step) result[i] = the group's value there
            void loop(Value from, Value to, Value step)
            {
                // 2 / size * the loss's gradient: one number for the whole kernel
                for (auto op : group.getBody().getOps<nova::MseLossGradOp>())
                {
                    s.scales[op] = b.create<arith::MulFOp>(loc, s.scales[op], load(s.data[op.getGrad()], integer(0)));
                }
                // Which inputs are rows is known only when the kernel runs. Usually none is, and then no element needs its
                // column: so a loop for each case.
                Value all;
                for (BlockArgument a : group.getBody().getArguments())
                {
                    if (!isa<nova::TensorType>(a.getType()) || !perElement(a)) continue;
                    all = all ? b.create<arith::AndIOp>(loc, all, s.whole[a]) : s.whole[a];
                }
                bool rows = llvm::any_of(group.getBody().front(), [](Operation& op) {
                    return isa<nova::AddOp, nova::SubOp, nova::BroadcastRowsOp>(op);
                });
                if (!rows) return elements(from, to, step, false);
                Value yes = b.create<arith::CmpIOp>(loc, arith::CmpIPredicate::ne, all, integer(0));
                auto either = b.create<scf::IfOp>(loc, yes, /*withElseRegion=*/true);
                OpBuilder::InsertionGuard guard(b);
                b.setInsertionPointToStart(either.thenBlock());
                elements(from, to, step, false);
                b.setInsertionPointToStart(either.elseBlock());
                elements(from, to, step, true);
            }

            Value integer(int64_t v) { return b.create<arith::ConstantOp>(loc, b.getI64IntegerAttr(v)); }

        private:
            Value number(double v) { return b.create<arith::ConstantOp>(loc, b.getF64FloatAttr(v)); }

            Value address(Value data, Value i)
            {
                return b.create<LLVM::GEPOp>(loc, data.getType(), b.getF64Type(), data, ValueRange{i});
            }
            Value load(Value data, Value i) { return b.create<LLVM::LoadOp>(loc, b.getF64Type(), address(data, i)); }

            // Whether the kernel reads a at every element: not if it is only a loss's gradient, or only a shape
            bool perElement(BlockArgument a)
            {
                return llvm::any_of(a.getUses(), [](OpOperand& use) {
                    if (isa<nova::MseLossGradOp>(use.getOwner())) return use.getOperandNumber() != 0;
                    if (isa<nova::BroadcastRowsOp>(use.getOwner())) return use.getOperandNumber() == 0;
                    return true;
                });
            }

            void elements(Value from, Value to, Value step, bool rows)
            {
                auto loop = b.create<scf::ForOp>(loc, from, to, step);
                OpBuilder::InsertionGuard guard(b);
                b.setInsertionPointToStart(loop.getBody());
                Value i = loop.getInductionVar();
                at.clear();
                if (rows) column = b.create<arith::RemUIOp>(loc, i, s.cols);
                for (Operation& op : group.getBody().front().without_terminator()) at[op.getResult(0)] = compute(op, i, rows);
                Value yielded = cast<nova::YieldOp>(group.getBody().front().back()).getValue();
                b.create<LLVM::StoreOp>(loc, element(yielded, i, rows), address(s.result, i));
            }

            // Element i of a tensor of the group: computed already, or loaded the first time it is needed
            Value element(Value t, Value i, bool rows)
            {
                Value& v = at[t];
                if (v) return v;
                Value index = i;
                if (rows)
                {
                    Value whole = b.create<arith::CmpIOp>(loc, arith::CmpIPredicate::ne, s.whole[t], integer(0));
                    index = b.create<arith::SelectOp>(loc, whole, i, column);
                }
                return v = load(s.data[t], index);
            }

            // Each op on numbers, by the runtime's formulas (nova_runtime.c), in their order, so the bits are the same
            Value compute(Operation& op, Value i, bool rows)
            {
                auto of = [&](unsigned k) { return element(op.getOperand(k), i, rows); };
                auto add = [&](Value x, Value y) -> Value { return b.create<arith::AddFOp>(loc, x, y); };
                auto sub = [&](Value x, Value y) -> Value { return b.create<arith::SubFOp>(loc, x, y); };
                auto mul = [&](Value x, Value y) -> Value { return b.create<arith::MulFOp>(loc, x, y); };
                auto div = [&](Value x, Value y) -> Value { return b.create<arith::DivFOp>(loc, x, y); };
                auto positive = [&](Value x, Value then) -> Value {
                    Value yes = b.create<arith::CmpFOp>(loc, arith::CmpFPredicate::OGT, x, number(0));
                    return b.create<arith::SelectOp>(loc, yes, then, number(0));
                };
                // The operands read at every element, in order: a loss's gradient is a number, and broadcast_rows's second
                // operand only a shape
                bool loss = isa<nova::MseLossGradOp>(op);
                Value x = of(loss ? 1 : 0), y;
                if (loss || (op.getNumOperands() == 2 && isa<nova::TensorType>(op.getOperand(1).getType()) &&
                             !isa<nova::BroadcastRowsOp>(op))) y = of(loss ? 2 : 1);
                if (isa<nova::AddOp>(op)) return add(x, y);
                if (isa<nova::SubOp>(op)) return sub(x, y);
                if (isa<nova::MulOp>(op)) return mul(x, y);
                if (isa<nova::DivOp>(op)) return div(x, y);
                if (isa<nova::ScaleOp>(op)) return mul(x, s.numbers[op.getOperand(1)]);
                if (isa<nova::AddScalarOp>(op)) return add(x, s.numbers[op.getOperand(1)]);
                if (isa<nova::ReluOp>(op)) return positive(x, x);
                if (isa<nova::TanhOp>(op)) return b.create<math::TanhOp>(loc, x);
                if (isa<nova::ReluGradOp>(op)) return positive(y, x);
                if (isa<nova::BroadcastRowsOp>(op)) return x;
                if (loss) return mul(s.scales[&op], sub(x, y));
                Value one = number(1);
                if (isa<nova::SigmoidOp>(op))
                {
                    Value e = b.create<math::ExpOp>(loc, b.create<arith::NegFOp>(loc, x));
                    return div(one, add(one, e));
                }
                if (isa<nova::SigmoidGradOp>(op))
                {
                    Value gy = mul(x, y);
                    return mul(gy, sub(one, y));
                }
                if (isa<nova::TanhGradOp>(op)) return mul(x, sub(one, mul(y, y)));
                llvm_unreachable("an op --nova-fuse does not fuse");
            }

            OpBuilder& b;
            Location loc;
            nova::FusedOp group;
            Slots s;
            Value column;                     // i's
            llvm::DenseMap<Value, Value> at;  // the numbers of this element, by tensor
    };

    struct OutlineKernels : PassWrapper<OutlineKernels, OperationPass<ModuleOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(OutlineKernels)

        OutlineKernels() = default;
        OutlineKernels(const OutlineKernels& other) : PassWrapper(other) {}
        explicit OutlineKernels(std::string given) { arch = std::move(given); }
        Option<std::string> arch{*this, "arch", llvm::cl::desc("The GPU to write kernels for too, as sm_80")};

        StringRef getArgument() const override { return "nova-outline-kernels"; }
        StringRef getDescription() const override { return "Write each nova.fused as a kernel, and the calls that launch it"; }
        void getDependentDialects(DialectRegistry& registry) const override
        {
            registry.insert<arith::ArithDialect, func::FuncDialect, gpu::GPUDialect, LLVM::LLVMDialect, math::MathDialect,
                            NVVM::NVVMDialect, scf::SCFDialect>();
        }

        void runOnOperation() override
        {
            ModuleOp module = getOperation();
            SmallVector<nova::FusedOp> groups;
            module.walk([&](nova::FusedOp f) { groups.push_back(f); });
            if (groups.empty()) return;
            OpBuilder top = OpBuilder::atBlockEnd(module.getBody());
            gpu::GPUModuleOp kernels;
            if (!arch.empty())
            {
                auto target = NVVM::NVVMTargetAttr::get(&getContext(), /*optLevel=*/3, "nvptx64-nvidia-cuda", arch);
                kernels = top.create<gpu::GPUModuleOp>(module.getLoc(), "nova_kernels", top.getArrayAttr({target}));
                // The PTX, which --nova-embed-kernels fills in
                top.create<LLVM::GlobalOp>(module.getLoc(), LLVM::LLVMArrayType::get(top.getI8Type(), 1), /*isConstant=*/true,
                                           LLVM::Linkage::Internal, PtxName, top.getStringAttr(StringRef("\0", 1)));
                module->setAttr(gpu::GPUDialect::getContainerModuleAttrName(), top.getUnitAttr());
            }
            for (auto [k, group] : llvm::enumerate(groups))
            {
                std::string name = "nova_kernel_" + std::to_string(k);
                func::FuncOp host = writeForCpu(group, name);
                if (kernels) writeForGpu(kernels, group, name);
                launch(group, host, name);
            }
        }

        func::FuncOp writeForCpu(nova::FusedOp group, StringRef name)
        {
            OpBuilder b = OpBuilder::atBlockEnd(getOperation().getBody());
            Location loc = group.getLoc();
            Type i64 = b.getI64Type(), ptr = LLVM::LLVMPointerType::get(&getContext());
            auto f = b.create<func::FuncOp>(loc, name, b.getFunctionType({i64, i64, ptr}, {}));
            f.setPrivate();
            b.setInsertionPointToStart(f.addEntryBlock());
            SmallVector<Value> values;
            for (auto [k, type] : llvm::enumerate(slotTypes(group)))
            {
                Value from = b.create<LLVM::GEPOp>(loc, ptr, i64, f.getArgument(2), ArrayRef<LLVM::GEPArg>{int32_t(k)});
                values.push_back(b.create<LLVM::LoadOp>(loc, type, from));
            }
            Body body(b, group, unpack(group, values));
            body.loop(f.getArgument(0), f.getArgument(1), body.integer(1));
            b.create<func::ReturnOp>(loc);
            return f;
        }

        // Thread t of all takes elements t, t + all, t + 2 all, ...
        void writeForGpu(gpu::GPUModuleOp kernels, nova::FusedOp group, StringRef name)
        {
            OpBuilder b = OpBuilder::atBlockEnd(kernels.getBody());
            Location loc = group.getLoc();
            auto f = b.create<gpu::GPUFuncOp>(loc, name, b.getFunctionType(slotTypes(group), {}));
            f->setAttr(gpu::GPUDialect::getKernelFuncAttrName(), b.getUnitAttr());
            b.setInsertionPointToStart(&f.getBody().front());
            auto x = gpu::Dimension::x;
            auto i64 = [&](Value v) -> Value { return b.create<arith::IndexCastOp>(loc, b.getI64Type(), v); };
            Value block = i64(b.create<gpu::BlockIdOp>(loc, x)), threads = i64(b.create<gpu::BlockDimOp>(loc, x));
            Value thread = i64(b.create<gpu::ThreadIdOp>(loc, x)), blocks = i64(b.create<gpu::GridDimOp>(loc, x));
            Value first = b.create<arith::AddIOp>(loc, b.create<arith::MulIOp>(loc, block, threads), thread);
            Value all = b.create<arith::MulIOp>(loc, blocks, threads);
            Slots slots = unpack(group, f.getArguments());
            Value count = slots.count;
            Body(b, group, std::move(slots)).loop(first, count, all);
            b.create<gpu::ReturnOp>(loc);
        }

        // The calls in place of the nova.fused
        void launch(nova::FusedOp group, func::FuncOp host, StringRef name)
        {
            OpBuilder b(group);
            Location loc = group.getLoc();
            Type tensor = group.getResult().getType(), ptr = LLVM::LLVMPointerType::get(&getContext());
            auto i32 = [&](int32_t v) -> Value { return b.create<arith::ConstantOp>(loc, b.getI32IntegerAttr(v)); };

            // Each tensor's shape, as a tensor of the program that has it
            IRMapping shape;
            shape.map(group.getBody().getArguments(), group.getInputs());
            SmallVector<Value> scales;
            for (Operation& op : group.getBody().front().without_terminator())
            {
                Value of = shape.lookup(op.getOperand(0));
                if (isa<nova::AddOp, nova::SubOp, nova::MulOp, nova::DivOp>(op))
                {
                    char sign = isa<nova::AddOp>(op) ? '+' : isa<nova::SubOp>(op) ? '-' : isa<nova::MulOp>(op) ? '*' : '/';
                    of = call(b, loc, "nova_kernel_shape", tensor,
                              {i32(nova::line_of(op.getLoc())), i32(sign), of, shape.lookup(op.getOperand(1))});
                }
                else if (isa<nova::ReluGradOp, nova::SigmoidGradOp, nova::TanhGradOp, nova::BroadcastRowsOp, nova::MseLossGradOp>(op))
                {
                    of = shape.lookup(op.getOperand(1));
                }
                if (isa<nova::MseLossGradOp>(op))
                {
                    Value size = b.create<arith::SIToFPOp>(loc, b.getF64Type(), call(b, loc, "nova_kernel_size", b.getI64Type(), {of}));
                    Value two = b.create<arith::ConstantOp>(loc, b.getF64FloatAttr(2));
                    scales.push_back(b.create<arith::DivFOp>(loc, two, size));
                }
                shape.map(op.getResult(0), of);
            }
            for (Value v : group.getInputs())
            {
                if (isa<nova::TensorType>(v.getType())) call(b, loc, "nova_kernel_tensor", {}, {v});
            }
            for (Value v : group.getInputs())
            {
                if (!isa<nova::TensorType>(v.getType())) call(b, loc, "nova_kernel_number", {}, {v});
            }
            for (Value v : scales) call(b, loc, "nova_kernel_number", {}, {v});

            Value ptx = arch.empty() ? Value(b.create<LLVM::ZeroOp>(loc, ptr)) : Value(b.create<LLVM::AddressOfOp>(loc, ptr, PtxName));
            Value text = LLVM::createGlobalString(loc, b, (name + "_name").str(), (name + StringRef("\0", 1)).str(), LLVM::Linkage::Internal);
            Value code = b.create<func::ConstantOp>(loc, host.getFunctionType(), host.getSymName());
            Value yielded = cast<nova::YieldOp>(group.getBody().front().back()).getValue();
            Value result = call(b, loc, "nova_kernel_run", tensor,
                                {i32(nova::line_of(loc)), shape.lookup(yielded), code, ptx, text});
            group.getResult().replaceAllUsesWith(result);
            group.erase();
        }

        Value call(OpBuilder& b, Location loc, StringRef name, TypeRange results, ValueRange args)
        {
            ModuleOp module = getOperation();
            if (!module.lookupSymbol(name))
            {
                OpBuilder top = OpBuilder::atBlockBegin(module.getBody());
                top.create<func::FuncOp>(module.getLoc(), name, b.getFunctionType(args.getTypes(), results)).setPrivate();
            }
            auto made = b.create<func::CallOp>(loc, name, results, args);
            return made.getNumResults() ? made.getResult(0) : Value();
        }
    };

    struct EmbedKernels : PassWrapper<EmbedKernels, OperationPass<ModuleOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(EmbedKernels)

        StringRef getArgument() const override { return "nova-embed-kernels"; }
        StringRef getDescription() const override { return "Put the GPU kernels' PTX into the program, as a string"; }

        void runOnOperation() override
        {
            ModuleOp module = getOperation();
            auto binary = module.lookupSymbol<gpu::BinaryOp>("nova_kernels");
            auto global = module.lookupSymbol<LLVM::GlobalOp>(PtxName);
            if (!binary || !global) return;
            std::string ptx = cast<gpu::ObjectAttr>(binary.getObjects()[0]).getObject().getValue().str();
            if (ptx.empty() || ptx.back() != '\0') ptx.push_back('\0');
            OpBuilder b(global);
            b.create<LLVM::GlobalOp>(global.getLoc(), LLVM::LLVMArrayType::get(b.getI8Type(), ptx.size()), /*isConstant=*/true,
                                     LLVM::Linkage::Internal, PtxName, b.getStringAttr(ptx));
            global.erase();
            binary.erase();
            // A module that launches no other kernels (a graph's, --graph --gpu) is a plain module again
            if (module.getOps<gpu::BinaryOp>().empty()) module->removeAttr(gpu::GPUDialect::getContainerModuleAttrName());
        }
    };
}  // namespace

std::unique_ptr<Pass> nova::createOutlineKernelsPass(std::string arch)
{
    return std::make_unique<OutlineKernels>(std::move(arch));
}

std::unique_ptr<Pass> nova::createEmbedKernelsPass() { return std::make_unique<EmbedKernels>(); }

void nova::registerFusionPasses()
{
    registerPass([] { return nova::createFusePass(); });
    PassRegistration<OutlineKernels>();  // --nova-outline-kernels=arch=sm_80
    registerPass([] { return nova::createEmbedKernelsPass(); });
}

void nova::registerKernelTargets(DialectRegistry& registry)
{
    registry.insert<gpu::GPUDialect, LLVM::LLVMDialect, math::MathDialect, NVVM::NVVMDialect>();
    NVVM::registerNVVMTargetInterfaceExternalModels(registry);
    registerBuiltinDialectTranslation(registry);
    registerGPUDialectTranslation(registry);
    gpu::registerOffloadingLLVMTranslationInterfaceExternalModels(registry);  // a graph's kernels, loaded at their launch
    registerLLVMDialectTranslation(registry);
    registerNVVMDialectTranslation(registry);
}
