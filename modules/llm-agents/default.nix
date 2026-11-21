{
  inputs,
  lib,
  ...
}: {
  flake-file.inputs = {
    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  flake-file.nixConfig = {
    extra-substituters = ["https://cache.numtide.com"];
    extra-trusted-public-keys = ["niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="];
  };

  flake.modules.homeManager.llm-agents = {pkgs, ...}: let
    llm-agents-pkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  in {
    home.packages = with llm-agents-pkgs; [
      pkgs.herdr
      pkgs.tmux
      rtk
      zat
      pi
      omp
      pkgs.bun
      prime-agent
      codex
      claude-code
    ];

    xdg.configFile."herdr/config.toml".text = ''
      onboarding = false

      [ui]
      sidebar_width = 32
      show_agent_labels_on_pane_borders = true
      status_indicators = "symbols"

      [ui.toast]
      delivery = "terminal"

      [theme]
      name = "terminal"
      auto_switch = false
    '';

    programs.opencode = {
      enable = true;
      package = llm-agents-pkgs.opencode;

      enableMcpIntegration = true;

      settings = {
        plugin = [
          "@simonwjackson/opencode-direnv"
        ];
      };
    };

    programs.mcp = {
      enable = true;
      servers = {
        grep = {
          url = "https://mcp.grep.app";
        };
        exa = {
          url = "https://mcp.exa.ai/mcp";
          headers = {
            "x-api-key" = "{env:EXA_API_KEY}";
          };
        };
        deepwiki = {
          url = "https://mcp.deepwiki.com/mcp";
        };
      };
    };
  };
}
