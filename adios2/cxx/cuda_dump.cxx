#include <adios2.h>
#include <cuda_runtime.h>
#include <iostream>
#include <vector>

#define CK(x) do { cudaError_t e = (x); if (e != cudaSuccess) { \
  std::cerr << "CUDA error: " << cudaGetErrorString(e) << "\n"; return 2; } } while (0)

int main()
{
    const size_t N = 1024;
    std::vector<float> host(N), back(N, -1.f);
    for (size_t i = 0; i < N; ++i) host[i] = float(i);

    float *dev = nullptr;
    CK(cudaMalloc(&dev, N * sizeof(float)));
    CK(cudaMemcpy(dev, host.data(), N * sizeof(float), cudaMemcpyHostToDevice));

    try
    {
        adios2::ADIOS adios;

        // Write directly from device memory
        adios2::IO wio = adios.DeclareIO("w");
        wio.SetEngine("BP5");
        auto var = wio.DefineVariable<float>("x", {N}, {0}, {N});
        var.SetMemorySpace(adios2::MemorySpace::GPU); // use ::CUDA on ADIOS2 <= 2.9
        adios2::Engine w = wio.Open("cuda_test.bp", adios2::Mode::Write);
        w.BeginStep();
        w.Put(var, dev);
        w.EndStep();
        w.Close();

        // Read back on host
        adios2::IO rio = adios.DeclareIO("r");
        rio.SetEngine("BP5");
        adios2::Engine r = rio.Open("cuda_test.bp", adios2::Mode::Read);
        r.BeginStep();
        r.Get(rio.InquireVariable<float>("x"), back.data(), adios2::Mode::Sync);
        r.EndStep();
        r.Close();
    }
    catch (std::exception &e)
    {
        std::cerr << "ADIOS2 CUDA test FAILED: " << e.what() << "\n";
        return 1;
    }
    cudaFree(dev);

    for (size_t i = 0; i < N; ++i)
        if (back[i] != host[i]) { std::cerr << "Mismatch at " << i << "\n"; return 1; }

    std::cout << "ADIOS2 CUDA test PASSED\n";
    return 0;
}
