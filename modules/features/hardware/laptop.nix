{
  flake.modules.nixos.laptop =
    { pkgs, ... }:
    {
      rika.hardware.laptop = true;

      services = {
        upower.enable = true;
        udev.packages = [ pkgs.brightnessctl ];
      };
    };
}
