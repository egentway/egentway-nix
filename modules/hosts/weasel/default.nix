{inputs, ...}: {
  flake.nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "weasel";

  flake.modules.nixos.weasel = {
    config,
    lib,
    pkgs,
    ...
  }: {
    imports = with inputs.self.modules.nixos; [
      builder
      consts
      nixBinaryCache
      nixconfig
      searxng
      sops
      user-nixos-wsl
      vscodeserver
      wsl
    ];

    home-manager.users.nixos.imports = [
      inputs.self.modules.homeManager.worktrunk
    ];

    services.pulseaudio.enable = false;
    services.pipewire.enable = false;

    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      glibc
    ];

    builder.authorizedKeys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF6zHX9/NRVgsh+ndPltpehO9zoiDwYVIDUzGR5rJhaw root@jetson"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDzAW6B19DFaI4bLFSUzFek+f+oED52kp1IFqbSn2mia jetson nix cache upload"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJkVcTlliWskoiRmT1l1gg/6+zqpnxhmNx9QPPey4C3n jetson-c nix cache upload"
    ];

    sops = {
      defaultSopsFile = ../../../secrets/weasel.yaml;
      secrets = {
        "searxng/env" = {
          owner = "searx";
          group = "searx";
        };
        "hindsight/env" = {};
        "newt/id" = {};
        "newt/secret" = {};
      };
      templates."newt.env" = {
        content = ''
          NEWT_ID=${config.sops.placeholder."newt/id"}
          NEWT_SECRET=${config.sops.placeholder."newt/secret"}
        '';
        restartUnits = ["newt.service"];
      };
    };

    services.searx.environmentFile = config.sops.secrets."searxng/env".path;

    services.newt = {
      enable = true;
      settings.endpoint = "https://pangolin.egent.dev";
      environmentFile = config.sops.templates."newt.env".path;
    };

    services.nixBinaryCache.publicKey = "nix-binary-cache:5jMxG7ia2mIVmcP7CCrjqyFAiIoVmonk7FESw6XpWtE=";

    environment.systemPackages = with pkgs; [
      openssl
      python3
      uv
      jq
      git
      usbutils
      kmod

      pulseaudio
      alsa-utils
      alsa-plugins
      pavucontrol
    ];

    environment.sessionVariables = {
      ALSA_PLUGIN_DIR = "${pkgs.alsa-plugins}/lib/alsa-lib";
    };

    services.openssh = {
      enable = true;
      ports = [2222];
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };

    virtualisation.oci-containers.backend = "docker";

    # TODO put this in a service module
    virtualisation.oci-containers.containers = {
      hindsight = {
        image = "ghcr.io/vectorize-io/hindsight:latest";
        autoStart = true;
        autoRemoveOnStop = false;
        pull = "always";
        ports = [
          "8899:8888"
          "9999:9999"
        ];
        volumes = [
          "${config.users.users.nixos.home}/.hindsight-docker:/home/hindsight/.pg0"
        ];
        environmentFiles = [config.sops.secrets."hindsight/env".path];
        environment = {
          HINDSIGHT_API_LLM_PROVIDER = "openrouter";
          HINDSIGHT_API_LLM_MODEL = "@preset/hindsight-default";
        };
        extraOptions = ["--restart=unless-stopped"];
      };
    };

    boot.binfmt.emulatedSystems = ["aarch64-linux"];
    nix.settings.extra-platforms = ["aarch64-linux"];

    networking.hostName = "nixos";
  };
}
