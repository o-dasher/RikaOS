{
  flake.aspects.hardware._.amdgpu.nixos = {
    rika.hardware.amdgpu = true;
    services.lact.enable = true;

    hardware.amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
      overdrive.enable = true;
    };
  };
}
