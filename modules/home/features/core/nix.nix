{
  config,
  nixCaches,
  ...
}:
{
  nix = {
    settings = nixCaches;
    extraOptions = config.rika.utils.nixAccessTokens;
  };

  programs.nh = {
    enable = true;
    flake = "${config.rika.utils.configurationRoot}/private";
    clean = {
      enable = true;
      extraArgs = "--keep 4 --keep-since 8d";
    };
  };
}
