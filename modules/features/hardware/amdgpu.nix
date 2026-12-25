{
  flake.aspects.hardware._.amdgpu.nixos =
    let
      gpuId = "1002:73DF-1002:0636-0000:03:00.0";
      fanSettings =
        #yaml
        ''
          mode: curve
          temperature_key: junction
          interval_ms: 500
          spindown_delay_ms: 5000
          change_threshold: 2
          curve:
            45: 0.3
            60: 0.45
            75: 0.6
            90: 0.75
            100: 0.85
            105: 0.9
        '';
    in
    {
      rika.hardware.amdgpu = true;
      services.lact.enable = true;

      hardware.amdgpu = {
        initrd.enable = true;
        opencl.enable = true;
        overdrive.enable = true;
      };

      # Use raw YAML because Nix attrset keys serialize as strings,
      # while LACT's serde_yaml deserializer requires integer keys for `curve`.
      environment.etc."lact/config.yaml".text =
        #yaml
        ''
          version: 7
          apply_settings_timer: 5
          auto_switch_profiles: false
          daemon:
            log_level: info
            admin_group: wheel
            disable_clocks_cleanup: false
          gpus:
            ${gpuId}:
              fan_control_enabled: true
              power_cap: 200.0
              performance_level: manual
              voltage_offset: -40
              power_profile_mode_index: 0
              fan_control_settings:
                ${builtins.replaceStrings [ "\n" ] [ "\n      " ] fanSettings}
          profiles:
            Gaming:
              gpus:
                ${gpuId}:
                  fan_control_enabled: true
                  power_cap: 200.0
                  performance_level: manual
                  voltage_offset: -40
                  power_profile_mode_index: 0
                  fan_control_settings:
                    ${builtins.replaceStrings [ "\n" ] [ "\n          " ] fanSettings}
              rule:
                type: or
                filter: []
        '';
    };
}
