#!/bin/bash
# The all-reduce over several SOL nodes against NCCL's (docs/DISTRIBUTED.md, P5): from this directory,
# `sbatch run_nodes_sol.sh`, which asks for 2 nodes of 2 A100s. For another shape, on the command line:
#   sbatch --nodes=2 --gres=gpu:a100:4 run_nodes_sol.sh
# To test only that MPI starts on two nodes, without waiting for GPUs:
#   LAUNCH_ONLY=1 sbatch --partition=htc --gres=none --time=0-00:05:00 run_nodes_sol.sh
# One process a node, over MPI. MPI_MODULE names another Open MPI module (`module avail openmpi`). The output lands in
# nova-nodes-<job id>.out here.
#SBATCH --job-name=nova-nodes
#SBATCH --partition=public
#SBATCH --qos=public
#SBATCH --nodes=2
#SBATCH --ntasks-per-node=1
#SBATCH --gres=gpu:a100:2
#SBATCH --constraint=ib
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=0-00:30:00
#SBATCH --output=nova-nodes-%j.out
set -e
cd "${SLURM_SUBMIT_DIR:-.}"
module load "${CUDA_MODULE:-cuda-12.6.1-gcc-12.1.0}" 2>/dev/null || module load cuda 2>/dev/null || true
[ -n "$LAUNCH_ONLY" ] || command -v nvcc >/dev/null || { echo "no nvcc: set CUDA_MODULE to one of \`module avail cuda\`"; exit 1; }
# SOL's default Open MPI. Its 5.0.8 builds are for gcc 15 and other compilers, and CUDA 12.6 takes gcc up to 13.
module load "${MPI_MODULE:-openmpi/4.1.5}" || true
command -v mpicxx >/dev/null || { echo "no mpicxx: set MPI_MODULE to one of these"; module avail openmpi 2>&1; exit 1; }
mpirun --version | head -1
echo "compiler: $(mpicxx --version | head -1) ($(command -v mpicxx))"

# NCCL, from the pip package PyTorch depends on (nvidia-nccl-cu12), unless NCCL_LIB names one
if [ -z "$NCCL_LIB" ] && [ -x "$HOME/python3.10/bin/python3.10" ]; then
    NCCL_LIB=$("$HOME/python3.10/bin/python3.10" -c "import nvidia.nccl, os; print(os.path.join(os.path.dirname(nvidia.nccl.__file__), 'lib', 'libnccl.so.2'))" 2>/dev/null || true)
fi
export NCCL_LIB NCCL_DEBUG=INFO NCCL_DEBUG_SUBSYS=INIT,NET NCCL_DEBUG_FILE="$PWD/nccl-$SLURM_JOB_ID-%h.log"

# One process a node, started by srun with PMIx, as SOL's guide says for this module (docs.rc.asu.edu/mpi; mpirun's
# daemon does not start on the other node). Free to use all its cores: bound to one, MPI and NCCL's network threads
# would share it. srun does not take --cpus-per-task from the job by itself.
run() { srun --export=ALL --mpi="${MPI_TYPE:-pmix}" --nodes="$SLURM_JOB_NUM_NODES" --ntasks="$SLURM_JOB_NUM_NODES" --ntasks-per-node=1 --cpus-per-task="${SLURM_CPUS_PER_TASK:-8}" --cpu-bind=none "$@"; }

echo "== The nodes: $SLURM_JOB_NODELIST"
# Whether the processes find each other: without the right --mpi each would think it is alone
cat > launch_check.c <<'C'
#include <mpi.h>
#include <stdio.h>
int main(int argc, char **argv)
{
    int rank, size, sum, length;
    char name[MPI_MAX_PROCESSOR_NAME];
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    MPI_Get_processor_name(name, &length);
    MPI_Allreduce(&rank, &sum, 1, MPI_INT, MPI_SUM, MPI_COMM_WORLD);
    printf("process %d of %d on %s, ranks sum to %d\n", rank, size, name, sum);
    MPI_Finalize();
    return 0;
}
C
mpicc launch_check.c -o launch_check
if ! run ./launch_check | tee launch_check.out || ! grep -q "process 0 of $SLURM_JOB_NUM_NODES " launch_check.out; then
    echo "MPI did not start one process a node together. MPI_TYPE picks another of these:"; srun --mpi=list 2>&1
    exit 1
fi
[ -z "$LAUNCH_ONLY" ] || { echo "MPI starts"; exit 0; }
run bash -c 'echo "$(hostname): $(nvidia-smi -L | wc -l) GPUs; InfiniBand: $(for d in /sys/class/infiniband/*/ports/*/rate; do [ -f "$d" ] && echo -n "$(cut -d/ -f5 <<< "$d") $(cat "$d"); "; done)"'

echo; echo "== The schedules on the CPU"
make check
make clean >/dev/null; make nodes_bench ARCH="${ARCH:-sm_80}"
echo; echo "== $SLURM_JOB_NUM_NODES nodes"
status=0
run ./nodes_bench || status=1
echo; echo "== The network NCCL used"
grep -hE "NET/(IB|Socket) : Using|GPU Direct" nccl-"$SLURM_JOB_ID"-*.log 2>/dev/null | sed 's/.*NCCL INFO //' | sort | uniq -c | head -12 || true
exit $status
