// --nova-graph-loops (docs/GRAPH_IR.md, R4): captured graphs compiled to loops, in place of calls to the runtime.
//
// Each graph whose sizes are all numbers becomes a function of its own, @nova_graph_N, called where its first export
// was. It takes the tensors the graph imports and the numbers it uses, and returns its exports, new tensors. Inside,
// nova.elements gives a tensor's numbers where they are, as a memref: an import is read in place, with no copy, and the
// loops that compute an export write its elements straight into its tensor. The graph ops in between are left for
// buildGraphLoopsPipeline (--convert-graph-to-linalg, --graph-fuse, --graph-tile, buffers), so the function is loops by
// the time --convert-nova-to-runtime lowers the rest.
//
// The border is the one --convert-graph-to-nova keeps (GraphToNova.cpp), and the call makes it simpler:
//   - the graph reads its imports where the call is, so it is compiled only if nothing between an import and the call
//     can write a tensor (a captured graph never has such a write: capture cuts at each one);
//   - every export is a new tensor, so no one can tell it from the value: changing it changes nothing else.
// A graph that is not compiled (a size known only at run time, a value that is not a matrix of doubles where it meets
// Nova, an import after its first export) stays as it is, for --convert-graph-to-nova.
//
// Nova's reference counting needs nothing new: the call is a call, its arguments alive until it returns, and its
// results the function's new tensors.
#include "Graph/GraphOps.h"
#include "Nova/NovaOps.h"
#include "Nova/Passes.h"
#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Arith/Transforms/BufferizableOpInterfaceImpl.h"
#include "mlir/Dialect/Bufferization/IR/Bufferization.h"
#include "mlir/Dialect/Bufferization/Pipelines/Passes.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/Dialect/Linalg/Transforms/BufferizableOpInterfaceImpl.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include "mlir/Dialect/SCF/Transforms/BufferizableOpInterfaceImpl.h"
#include "mlir/Dialect/Tensor/Transforms/BufferizableOpInterfaceImpl.h"
#include "mlir/IR/Dominance.h"
#include "mlir/IR/IRMapping.h"
#include "mlir/IR/SymbolTable.h"
#include "mlir/Pass/Pass.h"
#include "mlir/Pass/PassManager.h"

using namespace mlir;

namespace
{
    bool isGraphOp(Operation* op) { return llvm::isa<graph::GraphDialect>(op->getDialect()); }

    // A matrix of doubles of sizes known: what a Nova tensor holds, as a graph sees it
    bool matrix(Type t)
    {
        auto tensor = llvm::dyn_cast<RankedTensorType>(t);
        return tensor && tensor.getRank() == 2 && tensor.hasStaticShape() && tensor.getElementType().isF64();
    }

    // A Nova tensor of doubles, as the runtime holds
    bool f64Tensor(Type t)
    {
        auto tensor = llvm::dyn_cast<nova::TensorType>(t);
        return tensor && tensor.getElementType().isF64();
    }

    // The graphs of f: each the graph ops its values connect (callSite puts them in the order of their block). Only graph
    // values connect: a tensor one graph exports and another imports is a Nova tensor between two graphs, not in one.
    SmallVector<SmallVector<Operation*>> graphsOf(func::FuncOp f)
    {
        SmallVector<SmallVector<Operation*>> graphs;
        llvm::DenseSet<Operation*> seen;
        f.walk([&](Operation* op) {
            if (!isGraphOp(op) || !seen.insert(op).second) return;
            SmallVector<Operation*> graph{op};
            for (size_t k = 0; k < graph.size(); k++)
            {
                for (Value v : graph[k]->getOperands())
                {
                    Operation* from = v.getDefiningOp();
                    if (from && llvm::isa<RankedTensorType>(v.getType()) && isGraphOp(from) && seen.insert(from).second)
                        graph.push_back(from);
                }
                for (Value r : graph[k]->getResults())
                {
                    if (!llvm::isa<RankedTensorType>(r.getType())) continue;
                    for (Operation* user : r.getUsers())
                    {
                        if (isGraphOp(user) && seen.insert(user).second) graph.push_back(user);
                    }
                }
            }
            graphs.push_back(std::move(graph));
        });
        return graphs;
    }

    struct GraphLoops : PassWrapper<GraphLoops, OperationPass<ModuleOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(GraphLoops)

        GraphLoops() = default;
        explicit GraphLoops(bool deviceMath) : deviceMath(deviceMath) {}
        bool deviceMath = true;  // false: on a GPU without CUDA's exp and the like, so no graph that needs them

        StringRef getArgument() const override { return "nova-graph-loops"; }
        StringRef getDescription() const override
        {
            return "Captured graphs whose sizes are numbers as functions of their own, to be compiled to loops that "
                   "read and write the tensors' elements in place";
        }
        void getDependentDialects(DialectRegistry& registry) const override
        {
            registry.insert<bufferization::BufferizationDialect, memref::MemRefDialect, arith::ArithDialect>();
            // How each op the functions will hold is given buffers, for --one-shot-bufferize
            arith::registerBufferizableOpInterfaceExternalModels(registry);
            linalg::registerBufferizableOpInterfaceExternalModels(registry);
            scf::registerBufferizableOpInterfaceExternalModels(registry);
            tensor::registerBufferizableOpInterfaceExternalModels(registry);
        }

        void runOnOperation() override
        {
            ModuleOp m = getOperation();
            SymbolTable symbols(m);
            SmallVector<func::FuncOp> functions(m.getOps<func::FuncOp>());
            for (func::FuncOp f : functions)
            {
                DominanceInfo dominance(f);
                for (SmallVector<Operation*>& graph : graphsOf(f))
                {
                    Operation* at = callSite(graph, dominance);
                    if (at) outline(graph, at, f, symbols);
                }
            }
        }

        // Where the graph's call goes, its first export, or null if it cannot be compiled
        Operation* callSite(SmallVector<Operation*>& graph, DominanceInfo& dominance)
        {
            Block* block = graph.front()->getBlock();
            if (llvm::any_of(graph, [&](Operation* op) { return op->getBlock() != block; })) return nullptr;
            llvm::sort(graph, [](Operation* a, Operation* b) { return a->isBeforeInBlock(b); });
            auto exports = llvm::make_filter_range(graph, [](Operation* op) { return llvm::isa<graph::ExportOp>(op); });
            if (exports.empty()) return nullptr;
            Operation* at = *exports.begin();
            Operation* first = nullptr;  // the first import
            llvm::DenseMap<Value, Type> imported;
            for (Operation* op : graph)
            {
                for (Type t : op->getResultTypes())
                {
                    auto tensor = llvm::dyn_cast<RankedTensorType>(t);
                    if (tensor && !tensor.hasStaticShape()) return nullptr;
                }
                if (!deviceMath && llvm::isa<graph::SigmoidOp, graph::TanhOp, graph::ExpOp, graph::RsqrtOp, graph::SiluOp,
                                               graph::SoftmaxOp, graph::RmsNormOp>(op))
                    return nullptr;
                if (auto import = llvm::dyn_cast<graph::ImportOp>(op))
                {
                    if (!matrix(import.getType()) || at->isBeforeInBlock(op)) return nullptr;
                    auto [it, added] = imported.try_emplace(import.getTensor(), import.getType());
                    if (!added && it->second != import.getType()) return nullptr;
                    if (!first) first = op;
                    continue;
                }
                if (auto e = llvm::dyn_cast<graph::ExportOp>(op))
                {
                    if (!matrix(e.getValue().getType()) || !f64Tensor(e.getType())) return nullptr;
                    continue;
                }
                for (Value v : op->getOperands())
                {
                    Operation* from = v.getDefiningOp();
                    if (from && isGraphOp(from)) continue;
                    if (llvm::isa<nova::TensorType>(v.getType()) || !dominance.properlyDominates(v, at)) return nullptr;
                }
            }
            // The tensors are read at the call: nothing in between may change them
            if (first)
            {
                llvm::DenseSet<Operation*> inside(graph.begin(), graph.end());
                for (Operation* op = first->getNextNode(); op != at; op = op->getNextNode())
                {
                    if (!inside.contains(op) && nova::mayWriteTensors(op)) return nullptr;
                }
            }
            return at;
        }

        void outline(ArrayRef<Operation*> graph, Operation* at, func::FuncOp f, SymbolTable& symbols)
        {
            // What it takes: the tensors it imports, each once, then the numbers its ops use
            llvm::SetVector<Value> tensors, numbers;
            SmallVector<graph::ExportOp> exports;
            for (Operation* op : graph)
            {
                if (auto import = llvm::dyn_cast<graph::ImportOp>(op)) tensors.insert(import.getTensor());
                else if (auto e = llvm::dyn_cast<graph::ExportOp>(op)) exports.push_back(e);
                else
                {
                    for (Value v : op->getOperands())
                    {
                        Operation* from = v.getDefiningOp();
                        if (!from || !isGraphOp(from)) numbers.insert(v);
                    }
                }
            }
            SmallVector<Type> inputs, results;
            for (Value v : tensors) inputs.push_back(v.getType());
            for (Value v : numbers) inputs.push_back(v.getType());
            for (graph::ExportOp e : exports) results.push_back(e.getType());

            Location loc = at->getLoc();
            OpBuilder top(f);
            top.setInsertionPointAfter(f);
            auto callee = top.create<func::FuncOp>(loc, "nova_graph", top.getFunctionType(inputs, results));
            callee.setPrivate();
            callee->setAttr("nova.graph_loops", top.getUnitAttr());  // for --convert-graph-to-nova to leave
            symbols.insert(callee);  // nova_graph_0, nova_graph_1, ...: renamed if the name is taken
            Block* body = callee.addEntryBlock();
            OpBuilder b = OpBuilder::atBlockBegin(body);
            IRMapping map;

            // The exports' tensors first, of the sizes proved, each with its line for the runtime's errors
            SmallVector<Value> outs;
            for (graph::ExportOp e : exports)
            {
                auto type = llvm::cast<RankedTensorType>(e.getValue().getType());
                Value rows = b.create<arith::ConstantIndexOp>(e.getLoc(), type.getDimSize(0));
                Value cols = b.create<arith::ConstantIndexOp>(e.getLoc(), type.getDimSize(1));
                outs.push_back(b.create<nova::ZerosOp>(e.getLoc(), e.getType(), ValueRange{rows, cols}));
            }
            // Each import, the tensor's elements in place, read only (restrict: no other tensor is made of them here)
            llvm::DenseMap<Value, Value> values;
            for (auto [k, t] : llvm::enumerate(tensors))
            {
                Value arg = body->getArgument(k);
                for (Operation* op : graph)
                {
                    auto import = llvm::dyn_cast<graph::ImportOp>(op);
                    if (!import || import.getTensor() != t) continue;
                    if (!values.count(t))
                    {
                        auto type = llvm::cast<RankedTensorType>(import.getType());
                        auto memref = MemRefType::get(type.getShape(), type.getElementType());
                        Value elements = b.create<nova::ElementsOp>(import.getLoc(), memref, arg);
                        values[t] = b.create<bufferization::ToTensorOp>(import.getLoc(), type, elements, /*restrict=*/true);
                    }
                    map.map(import.getResult(), values[t]);
                }
            }
            for (auto [k, v] : llvm::enumerate(numbers)) map.map(v, body->getArgument(tensors.size() + k));
            for (Operation* op : graph)
            {
                if (!llvm::isa<graph::ImportOp, graph::ExportOp>(op)) b.clone(*op, map);
            }
            // Each export's value written into its tensor's elements, which --eliminate-empty-tensors makes the last
            // loop's own buffer
            for (auto [e, out] : llvm::zip(exports, outs))
            {
                auto type = llvm::cast<RankedTensorType>(e.getValue().getType());
                auto memref = MemRefType::get(type.getShape(), type.getElementType());
                Value elements = b.create<nova::ElementsOp>(e.getLoc(), memref, out);
                b.create<bufferization::MaterializeInDestinationOp>(e.getLoc(), Type(), map.lookup(e.getValue()), elements,
                                                                    /*restrict=*/true, /*writable=*/true);
            }
            b.create<func::ReturnOp>(loc, outs);

            // The call, where the first export was
            SmallVector<Value> args(tensors.begin(), tensors.end());
            args.append(numbers.begin(), numbers.end());
            OpBuilder here(at);
            auto call = here.create<func::CallOp>(loc, callee, args);
            for (auto [e, r] : llvm::zip(exports, call.getResults())) e.getResult().replaceAllUsesWith(r);
            for (Operation* op : llvm::reverse(graph)) op->erase();
        }
    };

    // MLIR's deallocation, on the functions --nova-graph-loops wrote and no others: it needs every op to say what it
    // does to memory, and a Nova function's nova.print does not
    struct GraphBuffers : PassWrapper<GraphBuffers, OperationPass<func::FuncOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(GraphBuffers)

        GraphBuffers() { bufferization::buildBufferDeallocationPipeline(deallocate, {}); }
        GraphBuffers(const GraphBuffers& other) : PassWrapper(other) { deallocate = other.deallocate; }

        StringRef getArgument() const override { return "nova-graph-buffers"; }
        StringRef getDescription() const override
        {
            return "In the functions --nova-graph-loops wrote, each buffer freed after its last use";
        }
        void getDependentDialects(DialectRegistry& registry) const override { deallocate.getDependentDialects(registry); }

        void runOnOperation() override
        {
            if (!getOperation()->hasAttr("nova.graph_loops")) return;
            if (failed(runPipeline(deallocate, getOperation()))) signalPassFailure();
        }

        OpPassManager deallocate{func::FuncOp::getOperationName()};
    };
}  // namespace

std::unique_ptr<Pass> nova::createGraphLoopsPass(bool deviceMath) { return std::make_unique<GraphLoops>(deviceMath); }
std::unique_ptr<Pass> nova::createGraphBuffersPass() { return std::make_unique<GraphBuffers>(); }
