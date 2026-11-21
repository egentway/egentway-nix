{inputs, ...}: {
  flake.modules.nixos.user-nixos-wsl = {config, ...}: {
    imports = with inputs.self.modules.nixos; [
      home-manager
      sops
    ];

    home-manager.users.nixos = {
      imports = with inputs.self.modules.homeManager; [
        user-nixos-wsl
        exportEnvFile
      ];

      exportEnvFile.paths = [config.sops.secrets."nixos/env".path];

      programs.mcp.servers.hindsight.url = "http://localhost:8899/mcp";
    };

    sops = {
      defaultSopsFile = ../../secrets/weasel.yaml;
      secrets = {
        "nixos/env" = {
          owner = "nixos";
          mode = "0400";
        };
      };
    };

    users.users.nixos = {
      isNormalUser = true;
      linger = true;
      home = "/home/nixos";
      extraGroups = ["wheel" "docker" "input"];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKpKLzHm19gPYSSodOpkS+Ga/OlQhe4NTD3P3mEs95Np"
        config.consts.sshPublicKeys.sysadmin
      ];
      uid = 1000;
    };
  };

  flake.modules.homeManager.user-nixos-wsl = {
    imports = with inputs.self.modules.homeManager; [
      base
      catppuccin
      git-egentway
      zsh
      llm-agents
      nixCats
      devTools
    ];

    home.username = "nixos";
    home.homeDirectory = "/home/nixos";
    home.sessionPath = ["/home/nixos/.local/bin" "/home/nixos/.bun/bin/"];

    programs.bash.enable = true;
  };
}
