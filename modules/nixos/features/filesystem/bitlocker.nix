{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.features.filesystem.bitlocker;
  mountOptions = [
    "rw"
    "noatime"
    "uid=1000"
    "gid=100"
    "discard"
    "iocharset=utf8"
    "nofail"
    "force"
  ];
in
{
  options.features.filesystem.bitlocker = {
    enable = lib.mkEnableOption "BitLocker declarative unlock.";
    keyFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Path to the decrypted secret key file provided by agenix.";
    };
    drives = lib.mkOption {
      default = { };
      type = lib.types.attrsOf lib.types.str;
      description = "Mapping of BitLocker drive names to encrypted block device paths.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.keyFile != null;
        message = "features.filesystem.bitlocker.keyFile must be set when BitLocker unlock is enabled.";
      }
    ];

    boot.supportedFilesystems.ntfs = true;

    # Declarative per-drive systemd unlock units using cryptsetup
    systemd.services = lib.mapAttrs' (
      name: device:
      lib.nameValuePair "bitlk-${name}" {
        description = "Unlock BitLocker drive ${name}";
        wantedBy = [ "multi-user.target" ];
        path = with pkgs; [
          coreutils
          cryptsetup
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          tr -d '\r\n' < ${lib.escapeShellArg cfg.keyFile} \
            | cryptsetup open --type bitlk ${lib.escapeShellArg device} bitlk-${name} || true
        '';
        preStop = ''
          cryptsetup close bitlk-${name} || true
        '';
      }
    ) cfg.drives;

    # Declarative NixOS fileSystems mount points
    fileSystems = lib.mapAttrs' (
      name: _:
      lib.nameValuePair "/${name}" {
        device = "/dev/mapper/bitlk-${name}";
        fsType = "ntfs3";
        options = mountOptions;
      }
    ) cfg.drives;
  };
}
