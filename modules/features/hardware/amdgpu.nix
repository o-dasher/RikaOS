{
  flake.aspects.hardware._.amdgpu.nixos = {
    rika.hardware.amdgpu = true;

    hardware.amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
    };
  };
}
