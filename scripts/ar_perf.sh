#!/bin/bash

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

export EXP_NAME="all_reduce_perf"
mkdir -p logs/${EXP_NAME}

WORLD_SIZE=1
WORLD_SIZE=2
# WORLD_SIZE=3
# WORLD_SIZE=8
# WORLD_SIZE=16
# WORLD_SIZE=32

export PLATFORM=H20
PARTITION=debug
# NODES="bjdb-h20-node-020"
if [ $WORLD_SIZE -le 8 ]; then
    NNODES=1
    NPROC_PER_NODE=$WORLD_SIZE
    NGPU_PER_NODE=$WORLD_SIZE
else
    NNODES=$((WORLD_SIZE/8))
    NPROC_PER_NODE=$WORLD_SIZE
    NGPU_PER_NODE=8
fi
# NNODES=2
# NPROC_PER_NODE=1
# NGPU_PER_NODE=1
# export MASTER_ADDR="localhost"
export MASTER_PORT=12581

# Envs
export CLUSTER_INFO="QC"
export FLA_USE_TMA=1
# export TB_DIR=./logs/tb/${EXP_NAME}_w${WORLD_SIZE}_${TIMESTAMP}
# mkdir -p $TB_DIR
export CUDA_DEVICE_MAX_CONNECTIONS=1    # Important for CC Overlap
# export CUDA_LAUNCH_BLOCKING=1   # [DEBUG]
# Specific settings on Fit
# export NVSHMEM_HCA_LIST=^mlx5_2
export NVSHMEM_HCA_LIST=mlx5_0,mlx5_3,mlx5_4,mlx5_7
export NCCL_IB_HCA=mlx5_0,mlx5_3,mlx5_4,mlx5_7
CPUS=208   # total 224, but 214 feasible (0-106,112-218). NUMA0: 0-55,112-167, NUMA1: 56-111,168-223
# CPU_PER_TASK=$((CPUS / NPROC_PER_NODE ))   # [NOTE]
# Network/NCCL Args
export NCCL_ALGO=Ring   # for allreduce barrier
export NCCL_DEBUG=INFO
export NCCL_DEBUG=WARN
# export NCCL_DEBUG=ERROR
# export NCCL_NET_GDR_LEVEL=5 # the same as 3
# export NCCL_NET_GDR_LEVEL=0   # Disable GDR
export NCCL_NET_GDR_LEVEL=1 # Best performance: NCCL_NET_GDR_LEVEL=1/2(default)
export NCCL_IB_DISABLE=0
export NCCL_DEBUG_SUBSYS=NET
export NCCL_NET=IB
# PROFILING Args
#   Nsight
USE_NSIGHT=True
# USE_NSIGHT=False
if [ $USE_NSIGHT == "True" ]; then
    NSYS_DIR=./logs/nsys
    mkdir -p $NSYS_DIR
    # NSIGHT_CMD="nsys profile --mpi-impl=openmpi -o ${NSYS_DIR}/${EXP_NAME}_w${WORLD_SIZE}_${TIMESTAMP}"
    NSIGHT_CMD="nsys profile --trace=cuda,nvtx,osrt,mpi,nvtx --mpi-impl=openmpi -o ${NSYS_DIR}/${EXP_NAME}_w${WORLD_SIZE}_${TIMESTAMP}"
    NSIGHT_CMD=""
fi
# End

SRUN_SCRIPT="srun \
    --mpi=pmi2 \
    --partition=${PARTITION} \
    --nodes=${NNODES} \
    --ntasks-per-node=${NPROC_PER_NODE} \
    --gpus-per-node=${NGPU_PER_NODE} \
"
if [ ! -z $NODES ]; then
    SRUN_SCRIPT+=" -w ${NODES} "
fi
if [ ! -z "$CPU_PER_TASK" ]; then
    SRUN_SCRIPT="$SRUN_SCRIPT \
        --cpus-per-task=$CPU_PER_TASK \
        --cpu-bind=none \
    "
fi
# $SRUN_SCRIPT nvidia-smi topo -m # NV18=450GB/s

set -x
${NSIGHT_CMD} \
$SRUN_SCRIPT \
./scripts/executor_qc.sh \
./build/all_reduce_perf -b 8 -e 4M -f 2 -g 1 \
2>&1 | tee logs/${EXP_NAME}/output_${TIMESTAMP}.log

# hostname \
set +x