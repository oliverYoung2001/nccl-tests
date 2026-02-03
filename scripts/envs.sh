#!/bin/bash

# CUDA
spack load cuda@12.8.1
# numactl
spack load numactl@2.0.18
# install mpi4py with mpich
# spack install mpich pmi=pmi2 ^slurm
# spack load /qztejae # mpich with slurm with pmi2
# Conda
conda deactivate && conda deactivate && conda activate linear
