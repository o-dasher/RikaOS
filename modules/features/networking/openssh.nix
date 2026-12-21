{
  flake.aspects.networking._.openssh.nixos =
    { lib, ... }:
    {
      services.openssh = {
        enable = true;
        openFirewall = lib.mkDefault false;
        settings = {
          PasswordAuthentication = lib.mkDefault false;
          KbdInteractiveAuthentication = lib.mkDefault false;
        };
      };
    };
}
