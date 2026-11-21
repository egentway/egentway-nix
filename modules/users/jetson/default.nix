{inputs, ...}: {
  flake.homeConfigurations = inputs.self.lib.mkHomeManager "aarch64-linux" "jetson";

  flake.modules.homeManager.jetson = {
    pkgs,
    config,
    ...
  }: {
    imports = with inputs.self.modules.homeManager; [
      base
      git-egentway
      devTools
      exportEnvFile
      llm-agents
      nixCats
      weaselBinaryCache
    ];

    home.username = "jetson";
    home.homeDirectory = "/home/jetson";
    home.packages = with pkgs; [
      uv
      moor
    ];

    nix.package = pkgs.nix;
    nix.settings = {
      experimental-features = ["nix-command" "flakes"];
      trusted-users = ["root" "jetson"];
      build-users-group = "nixbld";
      builders-use-substitutes = true;
    };

    exportEnvFile.paths = [
      "${config.xdg.configHome}/jetsonenv/.env"
    ];

    home.shellAliases = {
      mempurge = "sudo sync && echo 3 | sudo tee /proc/sys/vm/drop_caches";
      killnix = "pkill -9 nixd";
      memprepare = "killnix && mempurge";
    };

    programs.zellij = {
      enable = true;
      settings = {
        show_startup_tips = false;
        session_serialization = false;
      };
      layouts.tina = ./tina.kdl;
    };

    services.ssh-agent.enable = true;

    systemd.user.services.llama-cpp = {
      Unit = {
        Description = "llama.cpp OpenAI-compatible server";
        After = ["network-online.target"];
        Wants = ["network-online.target"];
      };

      Service = {
        Type = "simple";
        WorkingDirectory = "/home/jetson/llama_cpp_orin_nano";
        ExecStart = "${pkgs.nix}/bin/nix run /home/jetson/llama_cpp_orin_nano";
      };

      Install = {
        WantedBy = ["default.target"];
      };
    };

    systemd.user.services.tina = {
      Unit = {
        Description = "Tina voice assistant";
        After = [
          "llama-cpp.service"
          "network-online.target"
          "pipewire.service"
          "wireplumber.service"
        ];
        Wants = [
          "llama-cpp.service"
          "network-online.target"
          "pipewire.service"
          "wireplumber.service"
        ];
      };

      Service = {
        Type = "simple";
        WorkingDirectory = "/home/jetson/tina";

        Environment = [
          "XDG_RUNTIME_DIR=%t"
          "PULSE_SERVER=unix:%t/pulse/native"
          "PIPEWIRE_RUNTIME_DIR=%t"
        ];

        ExecStart = "${config.home.profileDirectory}/bin/direnv exec /home/jetson/tina python -m tina.bots.demo --local";
      };

      Install = {
        WantedBy = ["default.target"];
      };
    };
  };
}
