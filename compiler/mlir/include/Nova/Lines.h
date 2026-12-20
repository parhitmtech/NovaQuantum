// The Nova line an op came from, which the runtime's error messages print
#ifndef NOVA_LINES_H
#define NOVA_LINES_H

#include "mlir/IR/Location.h"

namespace nova
{
// nova-lower gives every op its line; 0 if op has none
inline int32_t line_of(mlir::Location loc)
{
    if (auto file = llvm::dyn_cast<mlir::FileLineColLoc>(loc)) return int32_t(file.getLine());
    if (auto fused = llvm::dyn_cast<mlir::FusedLoc>(loc))  // CSE and canonicalize fuse the locations they merge
    {
        for (mlir::Location l : fused.getLocations())
            if (int32_t line = line_of(l)) return line;
    }
    return 0;
}
}  // namespace nova

#endif  // NOVA_LINES_H
