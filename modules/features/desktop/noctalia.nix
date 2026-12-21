{
  flake.aspects.desktop._.noctalia = {
    nixos =
      { config, lib, ... }:
      let
        colors = config.lib.stylix.colors;
        inherit (config.rika.utils) idleTimers;
      in
      {
        # WORKAROUND: Fix non-functioning TTY switching under Wayland compositors.
        # Compositors forward VT switch requests to systemd-logind via DBus
        # (org.freedesktop.login1.chvt). Logind denies these requests by default
        # for the greeter session and unprivileged users, causing Ctrl+Alt+Fx
        # shortcuts to fail. This rule permits VT switching for greeter and regular users (UID >= 1000).
        security.polkit.extraConfig = # js
          ''
            polkit.addRule(function(action, subject) {
              if ((action.id == "org.freedesktop.login1.chvt" || action.id == "org.freedesktop.login1.chvt-own-session") &&
                  (subject.user == "greeter" || subject.uid >= 1000)) {
                return polkit.Result.YES;
              }
            });
          '';

        services.displayManager.noctalia-greeter = {
          enable = true;

          cursorTheme = {
            inherit (config.stylix.cursor) name package;
          };

          settings = {
            session.default = "umbriel";
            idle.timeout = idleTimers.dpms;
            cursor.size = config.stylix.cursor.size;
            output.refresh_rate = 999;
            user.default = lib.findFirst (n: config.users.users.${n}.isNormalUser) null (
              builtins.attrNames config.users.users
            );
          }
          // lib.optionalAttrs config.stylix.enable {
            appearance = {
              scheme = "Synced";
              theme_mode = config.stylix.polarity;
              font_family = config.stylix.fonts.sansSerif.name;

              wallpaper = {
                path = "${config.stylix.image}";
                fill_mode = "crop";
              };

              palette = {
                primary = "#${colors.base0D}";
                on_primary = "#${colors.base00}";
                secondary = "#${colors.base0E}";
                on_secondary = "#${colors.base00}";
                tertiary = "#${colors.base0C}";
                on_tertiary = "#${colors.base00}";
                error = "#${colors.base08}";
                on_error = "#${colors.base00}";
                surface = "#${colors.base00}";
                on_surface = "#${colors.base05}";
                surface_variant = "#${colors.base01}";
                on_surface_variant = "#${colors.base04}";
                outline = "#${colors.base03}";
                shadow = "#${colors.base00}";
                hover = "#${colors.base02}";
                on_hover = "#${colors.base05}";
              };
            };
          };
        };
      };

    homeManager = {
      key = "rika.desktop.noctalia.home";
      imports = [
        (
          {
            config,
            lib,
            pkgs,
            osConfig ? null,
            ...
          }:
          let
            hasAmdgpu = osConfig != null && osConfig.rika.hardware.amdgpu;
            isLaptop = osConfig != null && osConfig.rika.hardware.laptop;
            inherit (config.rika.utils) idleTimers;
            mkCapsuleGroup =
              attrs:
              {
                enabled = true;
                accordion = false;
                accordion_direction = "end";
                border = "primary";
                fill = "surface";
                opacity = config.stylix.opacity.desktop;
                padding = 6.0;
              }
              // attrs;
            mkSysmon = stat: {
              inherit stat;
              type = "sysmon";
              visualization = "none";
              show_value = true;
              show_glyph = true;
              font_family = config.stylix.fonts.monospace.name;
            };
          in
          {
            home.packages = with pkgs; [
              brightnessctl
              cliphist
              ddcutil
              libnotify
              wlsunset
            ];

            programs.noctalia = {
              enable = true;
              systemd.enable = true;

              customPalettes.stylix.dark = with config.lib.stylix.colors.withHashtag; {
                mSecondary = lib.mkForce base0C;
                mSurfaceVariant = lib.mkForce base02;
                mHover = lib.mkForce base02;
                mOnHover = lib.mkForce base05;
              };

              settings = {
                dock.enabled = false;
                desktop_widgets.enabled = false;
                location.auto_locate = true;

                shell = {
                  setup_wizard_enabled = false;
                  polkit_agent = true;
                  clipboard_enabled = true;
                  disable_mipmaps = true;
                  animation.enabled = false;
                  time_format = "%H:%M:%S";
                  date_format = "%A, %d/%m";
                  shadow.alpha = 0.0;
                  session = {
                    power = {
                      suspend = "systemctl suspend-then-hibernate";
                      reboot = "systemctl reboot";
                      shutdown = "systemctl poweroff";
                    };
                    actions = [
                      {
                        action = "lock";
                      }
                      {
                        action = "logout";
                        command = "umbriel msg session-quit skip-confirmation";
                      }
                      {
                        action = "suspend";
                      }
                      {
                        action = "reboot";
                        command = "systemctl reboot";
                      }
                      {
                        action = "shutdown";
                        command = "systemctl poweroff";
                      }
                    ];
                  };
                  panel = {
                    transparency_mode = "glass";
                    control_center_placement = "floating";
                    borders = true;
                    shadow = false;
                  };
                  launcher = {
                    categories = true;
                    show_icons = true;
                    sort_by_usage = true;
                  };
                  screenshot = {
                    save_to_file = true;
                    copy_to_clipboard = true;
                    freeze_screen = true;
                    filename_pattern = "screenshot_%Y%m%d_%H%M%S";
                  };
                };

                bar.default = {
                  position = "top";
                  enabled = true;
                  compositor_blur = true;
                  thickness = 24;
                  scale = 1.0;
                  background_opacity = 0.0;
                  margin_edge = 4;
                  margin_ends = 4;
                  padding = 0;
                  widget_spacing = 2;
                  shadow = false;
                  capsule = true;
                  capsule_thickness = 0.96;
                  capsule_fill = "surface";
                  capsule_border = "primary";
                  capsule_opacity = config.stylix.opacity.desktop;

                  monitor.fallback = {
                    match = "FALLBACK";
                    enabled = false;
                  };

                  start = [ "workspaces" ];
                  center = [ "group:g4" ];
                  end = [
                    "group:g1"
                    "group:g3"
                    "group:g2"
                    "control-center"
                  ];

                  capsule_group = [
                    (mkCapsuleGroup {
                      id = "g1";
                      members = lib.intersperse "Separator" (
                        [
                          "temp"
                          "cpu"
                        ]
                        ++ lib.optionals hasAmdgpu [
                          "gpu_usage"
                          "gpu_temp"
                        ]
                        ++ [ "ram" ]
                        ++ lib.optionals isLaptop [ "battery" ]
                      );
                    })
                    (mkCapsuleGroup {
                      id = "g2";
                      widget_spacing = 8;
                      members = lib.intersperse "Separator" [
                        "input_volume"
                        "output_volume"
                      ];
                    })
                    (mkCapsuleGroup {
                      id = "g3";
                      members = lib.intersperse "Separator" [
                        "caffeine"
                        "network"
                        "bluetooth"
                        "tray"
                      ];
                    })
                    (mkCapsuleGroup {
                      id = "g4";
                      members = [
                        "clock"
                        "notifications"
                      ];
                    })
                  ];
                };

                widget = {
                  network.show_label = false;
                  bluetooth.show_label = false;
                  notifications.hide_when_no_unread = false;

                  Separator = {
                    type = "text";
                    text = "|";
                  };

                  workspaces = {
                    hide_when_empty = true;
                    show_labels = true;
                    label_source = "id";
                    style = "regular";
                    focused_color = "primary";
                    occupied_color = "surface_container";
                    empty_color = "surface";
                    urgent_color = "error";
                    pill_scale = 1.0;
                    active_pill_size = 2.0;
                  };

                  clock = {
                    format = "%H:%M | %a %b %d |";
                    tooltip_format = "%Y-%m-%d %H:%M:%S";
                  };

                  cpu = mkSysmon "cpu_usage";

                  temp = mkSysmon "cpu_temp" // {
                    capsule = true;
                  };

                  ram = mkSysmon "ram_used";

                  output_volume = {
                    type = "volume";
                    device = "output";
                    show_label = true;
                  };

                  input_volume = {
                    type = "volume";
                    device = "input";
                    show_label = true;
                  };

                  tray = {
                    drawer = false;
                    hide_passive = false;
                  };
                }
                // lib.optionalAttrs hasAmdgpu {
                  gpu_usage = mkSysmon "gpu_usage";
                  gpu_temp = mkSysmon "gpu_temp";
                }
                // lib.optionalAttrs isLaptop {
                  battery = {
                    display_mode = "glyph";
                    show_label = true;
                    label_content = "percent";
                  };
                };

                notification = {
                  enable_daemon = true;
                  position = "top_right";
                  border = true;
                  max_visible = 5;
                };

                osd = {
                  enabled = true;
                  position = "top_right";
                  border = true;
                };

                lockscreen = {
                  enabled = true;
                  lock_before_suspend = true;
                  blurred_desktop = true;
                  blur_intensity = 0.75;
                  tint_intensity = 0.25;
                  transition = [ "fade" ];
                };

                idle = {
                  pre_action_fade_seconds = 5.0;
                  behavior_order = [
                    "lock"
                    "screen-off"
                    "suspend"
                  ];
                  behavior = {
                    lock = {
                      enabled = true;
                      timeout = idleTimers.lock;
                      action = "lock";
                    };
                    screen-off = {
                      enabled = true;
                      timeout = idleTimers.dpms;
                      action = "screen_off";
                    };
                    suspend = {
                      enabled = true;
                      timeout = idleTimers.suspend;
                      action = "command";
                      command = "systemctl suspend-then-hibernate";
                    };
                  };
                };

                wallpaper = {
                  enabled = true;
                  fill_mode = "crop";
                  transition_duration = 800.0;
                  transition = [ "fade" ];
                  monitor.fallback = {
                    match = "FALLBACK";
                    enabled = false;
                  };
                };
              }
              // lib.optionalAttrs isLaptop {
                battery.warning_threshold = 25;
              };
            };

            systemd.user.services.noctalia = {
              Unit = {
                StartLimitIntervalSec = 30;
                StartLimitBurst = 5;
              };
              Service.RestartSec = "2s";
            };
          }
        )
      ];
    };
  };
}
