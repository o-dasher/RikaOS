{
  lib,
  config,
  pkgs,
  ...
}:
let
  minute = 60;
  mkReadOnly =
    type: description: default:
    lib.mkOption {
      inherit type default description;
      readOnly = true;
    };
in
{
  options.rika.utils = {
    configurationRoot = lib.mkOption {
      type = lib.types.str;
      default = "/shared/.config";
      description = "Root directory containing public and private RikaOS repositories.";
    };

    idleTimers = {
      lock = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 5 * minute;
        description = "Idle timeout in seconds before locking the session.";
      };
      dpms = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 10 * minute;
        description = "Idle timeout in seconds before powering off displays.";
      };
      suspend = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 30 * minute;
        description = "Idle timeout in seconds before suspending the system.";
      };
    };

    hasSecrets = mkReadOnly lib.types.bool "Whether Agenix secrets are configured." (
      config.age.secrets != { }
    );

    nixAccessTokens =
      mkReadOnly lib.types.str "Nix extraOptions snippet including decrypted access tokens."
        (
          lib.optionalString (config.age.secrets ? nix-access-tokens) ''
            !include ${config.age.secrets.nix-access-tokens.path}
          ''
        );

    mkAutostartApp =
      mkReadOnly lib.types.raw "Create an XDG autostart desktop entry wrapped with app2unit."
        (
          {
            pkg,
            args ? "",
          }:
          let
            pkgName = lib.getName pkg;
            desktopItem = pkgs.makeDesktopItem {
              name = pkgName;
              desktopName = pkgName;
              exec = "${lib.getExe pkgs.app2unit} -- ${lib.getExe pkg}${
                lib.optionalString (args != "") " ${args}"
              }";
              terminal = false;
              type = "Application";
              noDisplay = true;
            };
          in
          "${desktopItem}/share/applications/${pkgName}.desktop"
        );

    wrapPackage =
      mkReadOnly lib.types.raw "Wrap package binaries with makeWrapper arguments via symlinkJoin."
        (
          {
            pkg,
            args ? [ ],
            bins ? [ (pkg.meta.mainProgram or (lib.getName pkg)) ],
            name ? pkg.name,
          }:
          pkgs.symlinkJoin {
            inherit name;
            inherit (pkg) meta;
            paths = [ pkg ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = lib.concatMapStringsSep "\n" (
              bin: "wrapProgram \"$out/bin/${bin}\" ${lib.escapeShellArgs args}"
            ) bins;
          }
        );
  };
}
