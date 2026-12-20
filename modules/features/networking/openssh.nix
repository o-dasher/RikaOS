{
  flake.modules.nixos.openssh =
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
