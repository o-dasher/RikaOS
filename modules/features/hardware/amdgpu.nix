{
  flake.aspects.hardware._.amdgpu.nixos = {
    rika.hardware.amdgpu = true;
    services.lact.enable = true;
    environment.sessionVariables.ENABLE_LAYER_MESA_ANTI_LAG = "1";

    hardware.amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
      overdrive.enable = true;
    };
  };
}
