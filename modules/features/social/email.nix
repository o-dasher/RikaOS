{
  flake.aspects.social._.email.homeManager = {
    key = "rika.social.email";
    imports = [
      (
        { config, lib, ... }:
        let
          thunderbirdProfile = "thiago-gmail";
        in
        lib.mkIf config.rika.utils.hasSecrets {
          programs.thunderbird = {
            enable = true;
            profiles.${thunderbirdProfile}.isDefault = true;
          };

          accounts.email = {
            maildirBasePath = "Mail";
            accounts.thiago-gmail = {
              primary = true;
              flavor = "gmail.com";
              imap = {
                host = "imap.gmail.com";
                authentication = lib.mkDefault "plain";
              };
              smtp = {
                host = "smtp.gmail.com";
                authentication = lib.mkDefault "plain";
              };
              thunderbird = {
                enable = true;
                profiles = [ thunderbirdProfile ];
              };
            };
          };
        }
      )
    ];
  };
}
