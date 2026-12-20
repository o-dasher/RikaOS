{ inputs, ... }:
{
  flake-file.inputs.agenix = {
    url = "github:ryantm/agenix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules = {
    nixos.secrets.imports = [ inputs.agenix.nixosModules.default ];

    homeManager = {
      secrets.imports = [ inputs.agenix.homeManagerModules.default ];

      development-secrets =
        { config, lib, ... }:
        let
          hasGeminiKey = config.age.secrets ? gemini-api-key;
          geminiKeyPath = config.age.secrets.gemini-api-key.path;
        in
        lib.mkIf hasGeminiKey {
          home.sessionVariablesExtra = ''
            if [ -r "${geminiKeyPath}" ]; then
              export GEMINI_API_KEY="$(cat "${geminiKeyPath}")"
            fi
          '';

          programs.fish.interactiveShellInit = # fish
            ''
              if test -r "${geminiKeyPath}"
                set -gx GEMINI_API_KEY (string trim < "${geminiKeyPath}")
              end
            '';
        };
    };
  };
}
