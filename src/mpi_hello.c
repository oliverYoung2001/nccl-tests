#include <mpi.h>
#include <stdio.h>
#include <unistd.h>

int main(int argc, char** argv) {
    MPI_Init(&argc, &argv);
    int rank, size;
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    char host[256];
    gethostname(host, 256);
    printf("Rank %d/%d is running on %s\n", rank, size, host);
    MPI_Finalize();
    return 0;
}