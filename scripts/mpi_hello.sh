#!/bin/bash

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

export EXP_NAME="mpi_hello"
mkdir -p logs/${EXP_NAME}

export PLATFORM=H20
PARTITION=debug
NNODES=1
NPROC_PER_NODE=2
# export MASTER_ADDR="localhost"
export MASTER_PORT=12581

SRUN_SCRIPT="srun \
    --mpi=pmi2 \
    --partition=${PARTITION} \
    --nodes=${NNODES} \
    --ntasks-per-node=${NPROC_PER_NODE} \
"

export MPICH_DBG_CLASS=PMI
export MPICH_DBG_LEVEL=VERBOSE

set -x
$SRUN_SCRIPT \
./build/mpi_hello \
2>&1 | tee logs/${EXP_NAME}/output_${TIMESTAMP}.log

# hostname \
set +x