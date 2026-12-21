{
  flake.aspects.ai.homeManager =
    { lib, pkgs, ... }:
    let
      browserMcp = lib.getExe pkgs.playwright-mcp;
      stdio = [ "--stdio" ];
      mkLsp = args: fileExtensions: { inherit args fileExtensions; };
    in
    {
      home.packages = [ pkgs.antigravity-hub ];

      programs = {
        codex = {
          enable = true;
          enableMcpIntegration = true;
        };

        antigravity-cli = {
          enable = true;
          enableMcpIntegration = true;
        };

        github-copilot-cli = {
          enable = true;
          enableMcpIntegration = true;
          lspServers = lib.mapAttrs (name: spec: { command = name; } // spec) {
            bash-language-server = mkLsp [ "start" ] {
              ".sh" = "shellscript";
              ".bash" = "shellscript";
            };
            clangd = mkLsp [ ] {
              ".c" = "c";
              ".cpp" = "cpp";
              ".h" = "c";
              ".hpp" = "cpp";
            };
            lua-language-server = mkLsp [ ] { ".lua" = "lua"; };
            nixd = mkLsp [ ] { ".nix" = "nix"; };
            phpactor = mkLsp [ "language-server" ] { ".php" = "php"; };
            pyright-langserver = mkLsp stdio { ".py" = "python"; };
            rust-analyzer = mkLsp [ ] { ".rs" = "rust"; };
            svelteserver = mkLsp stdio { ".svelte" = "svelte"; };
            tailwindcss-language-server = mkLsp stdio { ".css" = "css"; };
            typescript-language-server = mkLsp stdio {
              ".ts" = "typescript";
              ".tsx" = "typescriptreact";
              ".js" = "javascript";
              ".jsx" = "javascriptreact";
            };
            vscode-css-language-server = mkLsp stdio { ".css" = "css"; } // {
              command = "vscode-css-languageserver";
            };
            vscode-html-language-server = mkLsp stdio { ".html" = "html"; } // {
              command = "vscode-html-languageserver";
            };
            vscode-json-language-server = mkLsp stdio { ".json" = "json"; } // {
              command = "vscode-json-languageserver";
            };
            texlab = mkLsp [ ] { ".tex" = "latex"; };
            tinymist = mkLsp [ "lsp" ] { ".typ" = "typst"; };
            yaml-language-server = mkLsp stdio {
              ".yaml" = "yaml";
              ".yml" = "yaml";
            };
          };
        };

        mcp = {
          enable = true;
          servers.cdp = {
            command = browserMcp;
            args = [ "--cdp-endpoint=http://127.0.0.1:9222" ];
          };
        };

        # ACP (Agent Client Protocol) agent servers & MCP context servers for Zed
        zed-editor = {
          enableMcpIntegration = true;
          userSettings.agent_servers.copilot = {
            args = [ "--acp" ];
            command = lib.getExe pkgs.github-copilot-cli;
            type = "custom";
          };
        };
      };
    };
}
