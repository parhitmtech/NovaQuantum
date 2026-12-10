// The tile dialect's type and ops (docs/KERNELS.md)
#ifndef TILE_OPS
#define TILE_OPS

include "Tile/TileDialect.td"
include "mlir/IR/BuiltinTypes.td"

// !tile.ptr<f32>: a pointer to a tensor's elements in GPU memory, a kernel's argument
def Tile_PtrType : TypeDef<Tile_Dialect, "Ptr"> {
    let mnemonic = "ptr";
    let summary = "a pointer to elements in GPU memory";
    let parameters = (ins "::mlir::Type":$pointee);
    let assemblyFormat = "`<` $pointee `>`";
}

// %pid = tile.program_id 0 : this program's index on the launch grid's axis 0, 1 or 2
def Tile_ProgramIdOp : Tile_Op<"program_id", [Pure]> {
    let summary = "the program's index on an axis of the launch grid";
    let arguments = (ins I32Attr:$axis);
    let results = (outs I32:$id);
    let assemblyFormat = "$axis attr-dict";
}

// %r = tile.arange 0 to 1024 : tensor<1024xi32> : the ints start..end-1, a block
def Tile_ArangeOp : Tile_Op<"arange", [Pure]> {
    let summary = "a block of consecutive ints";
    let arguments = (ins I32Attr:$start, I32Attr:$end);
    let results = (outs RankedTensorOf<[I32]>:$result);
    let assemblyFormat = "$start `to` $end attr-dict `:` type($result)";
    let hasVerifier = 1;
}

// %b = tile.splat %x : i32 -> tensor<1024xi32> : a scalar in every lane
def Tile_SplatOp : Tile_Op<"splat", [Pure]> {
    let summary = "a scalar as a block, the same in every lane";
    let arguments = (ins AnyType:$src);
    let results = (outs AnyRankedTensor:$result);
    let assemblyFormat = "$src attr-dict `:` type($src) `->` type($result)";
    let hasVerifier = 1;
}

// %v = tile.load %x[%offsets] mask %m : ... : the elements at x + offsets, 0 where the mask is false
def Tile_LoadOp : Tile_Op<"load", [MemoryEffects<[MemRead]>]> {
    let summary = "a block of elements through a pointer at a block of offsets";
    let arguments = (ins Tile_PtrType:$ptr, RankedTensorOf<[I32]>:$offsets, Optional<RankedTensorOf<[I1]>>:$mask);
    let results = (outs AnyRankedTensor:$result);
    let assemblyFormat = [{
        $ptr `[` $offsets `]` (`mask` $mask^)? attr-dict `:` qualified(type($ptr)) `,` type($offsets)
        (`,` type($mask)^)? `->` type($result)
    }];
    let hasVerifier = 1;
}

// tile.store %x[%offsets], %v mask %m : ... : the block's elements written at x + offsets where the mask is true
def Tile_StoreOp : Tile_Op<"store", [MemoryEffects<[MemWrite]>]> {
    let summary = "a block of elements written through a pointer at a block of offsets";
    let arguments = (ins Tile_PtrType:$ptr, RankedTensorOf<[I32]>:$offsets, AnyRankedTensor:$value,
                         Optional<RankedTensorOf<[I1]>>:$mask);
    let assemblyFormat = [{
        $ptr `[` $offsets `]` `,` $value (`mask` $mask^)? attr-dict `:` qualified(type($ptr)) `,` type($offsets) `,`
        type($value) (`,` type($mask)^)?
    }];
    let hasVerifier = 1;
}

#endif  // TILE_OPS
