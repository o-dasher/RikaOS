{
  flake.aspects.hardware._.laptop.nixos =
    { pkgs, ... }:
    {
      rika.hardware.laptop = true;

      services = {
        upower.enable = true;
        udev.packages = [ pkgs.brightnessctl ];
      };
    };
}
