{
  flake.modules = {
    nixos.system-cleanup = {
      # Clean /tmp directory on boot
      boot.tmp.cleanOnBoot = true;

      # Purge old temporary files and caches via systemd-tmpfiles
      systemd.tmpfiles.rules = [
        "d /tmp 1777 root root 8d"
        "d /var/tmp 1777 root root 16d"
        "e /var/cache - - - 16d -"
      ];

      # Limit journald log size to prevent unbounded growth
      services.journald.settings.Journal = {
        SystemMaxUse = "512M";
        SystemMaxFileSize = "128M";
        MaxRetentionSec = "16day";
      };
    };

    homeManager.system-cleanup = {
      systemd.user.tmpfiles.rules = [
        # Recursively clean stale files in ~/.cache older than 16 days
        "e %h/.cache - - - 16d -"
      ];
    };
  };
}
