#!/bin/bash

if [ -z $MASTER_ADDR ]
then
    if [ -z $SLURM_JOB_ID ]
    then
        export MASTER_ADDR=localhost
    else
        export MASTER_ADDR=$(scontrol show JobId=$SLURM_JOB_ID | grep BatchHost | tr '=' ' ' | awk '{print $2}')
    fi
fi
if [ -z $MASTER_PORT ]
then
    export MASTER_PORT=12580
fi

if [ ! -z $OMPI_COMM_WORLD_RANK ]   # OpenMPI
then
    export RANK=$OMPI_COMM_WORLD_RANK
    export WORLD_SIZE=$OMPI_COMM_WORLD_SIZE
    export LOCAL_RANK=$OMPI_COMM_WORLD_LOCAL_RANK
elif [ ! -z $SLURM_PROCID ] # SLURM
then
    export RANK=$SLURM_PROCID
    export WORLD_SIZE=$SLURM_NPROCS
    export LOCAL_RANK=$SLURM_LOCALID
    NTASKS_PER_NODE=$(echo $SLURM_TASKS_PER_NODE | cut -d'(' -f1 | cut -d',' -f1)
    RANK=$SLURM_PROCID
    NODE_ID=$SLURM_NODEID
    # export CUDA_VISIBLE_DEVICES=$SLURM_LOCALID
else
    export RANK=0
    export WORLD_SIZE=1
    export LOCAL_RANK=0
fi

# echo "NTASKS_PER_NODE: $NTASKS_PER_NODE"

if [ "$RANK" -eq 0  ]; then echo $(scontrol show JobId=$SLURM_JOB_ID); fi

# echo "MASTER_ADDR: $MASTER_ADDR, MASTER_PORT: $MASTER_PORT, RANK: $RANK, WORLD_SIZE: $WORLD_SIZE"
# echo "NCCL_AVOID_RECORD_STREAMS: $NCCL_AVOID_RECORD_STREAMS"

# # Bind core
# NUM_NUMA=2
if [ "$LOCAL_RANK" -le 3 ]; then numa=0; else numa=1; fi

# # #   Method1:
# if [ "$LOCAL_RANK" -le 3 ]; then cpus="0-55,112-167"; else cpus="56-103,168-215"; fi
if [ "$numa" -eq 0 ]; then cpus="0-55,112-167"; else cpus="56-103,168-215"; fi

# #   Method2
# cpus=$((LOCAL_RANK*8))-$(((LOCAL_RANK+1)*8-1)),$((LOCAL_RANK*8+64))-$(((LOCAL_RANK+1)*8-1+64))
# #   Method3
# if [ $((LOCAL_RANK/2)) == 1 ]; then
#     cpus=$((LOCAL_RANK*16+32))-$(((LOCAL_RANK%4+1)*16+31))
# elif [ $((LOCAL_RANK/2)) == 2 ]; then
#     cpus=$((LOCAL_RANK*16-32))-$(((LOCAL_RANK+1)*16-33))
# else
#     cpus=$((LOCAL_RANK*16))-$(((LOCAL_RANK+1)*16-1))
# fi
# Conclusion: Method1~3 are the same for performance.

# echo "RANK: ${RANK}, cpus: $cpus, numa: $numa $(cat /proc/self/status | grep Cpus_allowed_list)"

# set -x
# numactl --physcpubind=$cpus --membind=$numa \
$@
