{
  flake.aspects.hardware._.amdgpu.nixos = {
    rika.hardware.amdgpu = true;

    # TODO: Temporary workaround for RX 6750 XT (Navi 22) GPU hangs / PCIe bus drops
    # in bursty DX11 workloads (e.g. ATS) on kernel 7.3.9; remove once resolved upstream.
    boot.kernelParams = [ "amdgpu.ppfeaturemask=0xfff7ffff" ];

    hardware.amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
    };
  };
}
