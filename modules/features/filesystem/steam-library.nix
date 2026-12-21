{
  flake.aspects.filesystem._.steam-library.nixos =
    { config, lib, ... }:
    let
      cfg = config.rika.steamLibrary;
      path = "/shared/SteamGames";
      group = "steam-gamers";
      steamDirs = [
        "common"
        "downloading"
        "shadercache"
        "workshop"
        "temp"
      ];
    in
    {
      options.rika.steamLibrary.users = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Users to add to the shared Steam group.";
      };

      config = {
        users.groups.${group}.members = cfg.users;

        systemd = {
          tmpfiles.settings.steam-library =
            let
              libraryPaths = [
                path
                "${path}/steamapps"
              ]
              ++ map (d: "${path}/steamapps/${d}") steamDirs;
            in
            lib.genAttrs libraryPaths (_: {
              d = {
                inherit group;
                mode = "2775";
                user = "root";
              };
              "a+".argument = "g:${group}:rwx,d:g:${group}:rwx";
            });

          user.tmpfiles.rules = [
            "d %h/.steam/shared/steamapps 0755 - - -"
            "d %h/.local/share/Steam/steamapps/compatdata 0755 - - -"
            "L+ %h/.steam/shared/steamapps/compatdata - - - - %h/.local/share/Steam/steamapps/compatdata"
          ]
          ++ map (d: "L+ %h/.steam/shared/steamapps/${d} - - - - ${path}/steamapps/${d}") steamDirs;

          timers.steam-library-cleanup = {
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnCalendar = "weekly";
              Persistent = true;
            };
          };

          services.steam-library-cleanup = {
            description = "Prune uninstalled game leftovers from shared Steam library";
            serviceConfig.Type = "oneshot";
            script =
              let
                userSteamApps = map (u: "${config.users.users.${u}.home}/.steam/shared/steamapps") cfg.users;
              in
              # bash
              ''
                shopt -s nullglob

                dl=("${path}/steamapps/downloading"/*)
                (( ''${#dl[@]} == 0 )) || exit 0

                declare -A keep_appids=() keep_dirs=()

                for dir in ${lib.escapeShellArgs userSteamApps}; do
                  for manifest in "$dir"/appmanifest_*.acf; do
                    appid=''${manifest##*/appmanifest_}
                    keep_appids[''${appid%.acf}]=1
                    while IFS= read -r line; do
                      if [[ $line =~ \"installdir\"[[:space:]]+\"([^\"]+)\" ]]; then
                        keep_dirs[''${BASH_REMATCH[1]}]=1
                        break
                      fi
                    done < "$manifest"
                  done
                done

                (( ''${#keep_appids[@]} > 0 )) || exit 0

                prune_dirs() {
                  local -n keep=$2
                  for entry in "$1"/*; do
                    [[ -d $entry && ! -L $entry ]] || continue
                    [[ -n ''${keep[''${entry##*/}]+x} ]] || rm -rf -- "$entry"
                  done
                }

                prune_dirs "${path}/steamapps/common" keep_dirs
                prune_dirs "${path}/steamapps/shadercache" keep_appids
                prune_dirs "${path}/steamapps/workshop/content" keep_appids

                for entry in "${path}/steamapps/workshop"/appworkshop_*.acf*; do
                  appid=''${entry##*/appworkshop_}
                  [[ -n ''${keep_appids[''${appid%%.acf*}]+x} ]] || rm -f -- "$entry"
                done

                rm -rf -- "${path}/steamapps/compatdata"
              '';
          };
        };
      };
    };
}
