# Clone repo
git clone git@github.com:oliverYoung2001/nccl-tests.git && git submodule update --init --recursive
# or
git clone git@github.com:oliverYoung2001/nccl-tests.git --recurse-submodules

# Add sumodule
git submodule add git@github.com:NVIDIA/nccl.git third_party/nccl

# install mpi4py with mpich
spack install mpich pmi=pmi2 ^slurm
spack load /qztejae # mpich with slurm with pmi2
# mpichversion  # check configuration info of mpich
# install openmpi with pmi2 with slurm
spack install openmpi +pmi +slurm

# build nccl
NCCL_PATH=./third_party/nccl
NVCC_GENCODE="-gencode=arch=compute_80,code=sm_80 -gencode=arch=compute_90,code=sm_90"  # both for A100 and H100
pushd $NCCL_PATH
# rm -r build
# git checkout master   # for debug
# git checkout v2.17.1-1
# git checkout v2.10.3-1      # 性能弱于latest
make -j src.build NVCC_GENCODE="${NVCC_GENCODE}"
popd
#   set env vars
# 2. 告诉编译器去哪里找 nccl.h; 3. 告诉链接器编译时去哪里找 libnccl.so; 4. 告诉程序运行时去哪里找 libnccl.so (防止运行时报错 cannot open shared object file)
export NCCL_HOME=/home/yanghy/yhy/llm/nccl-tests/third_party/nccl/build
# export PATH=$NCCL_HOME/bin:$PATH
# export CPATH=$NCCL_HOME/include:$CPATH
# export C_INCLUDE_PATH=$NCCL_HOME/include:$C_INCLUDE_PATH
# export CPLUS_INCLUDE_PATH=$NCCL_HOME/include:$CPLUS_INCLUDE_PATH
# export LIBRARY_PATH=$NCCL_HOME/lib:$LIBRARY_PATH
# export LD_LIBRARY_PATH=$NCCL_HOME/lib:$LD_LIBRARY_PATH

# build nccl-tests
NCCL_TESTS_PATH=./third_party/nccl-tests
pushd $NCCL_TESTS_PATH
make -j MPI=1 MPI_HOME=$(dirname `which mpicxx`)/.. CUDA_HOME=$(dirname `which nvcc`)/.. NCCL_HOME=${NCCL_HOME} # NCCL_HOME needs a absolute path
export LD_LIBRARY_PATH=${NCCL_HOME}/lib:$(dirname `which mpicxx`)/../lib:$(dirname `which nvcc`)/../targets/x86_64-linux/lib:$LD_LIBRARY_PATH
popd