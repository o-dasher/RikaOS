{
  flake.modules.nixos.virtualization = {
    programs.virt-manager.enable = true;

    virtualisation = {
      spiceUSBRedirection.enable = true;
      libvirtd.enable = true;
      podman = {
        enable = true;
        dockerCompat = true;
        dockerSocket.enable = true;
        defaultNetwork.settings.dns_enabled = true;
        autoPrune = {
          enable = true;
          dates = "weekly";
          flags = [ "--all" ];
        };
      };
    };
  };
}
