{lib, ...}: {
  flake.modules.nixos.builder = {config, ...}: let
    cfg = config.builder;
  in {
    options.builder = {
      name = lib.mkOption {
        type = lib.types.str;
        default = "builder";
      };

      description = lib.mkOption {
        type = lib.types.str;
        default = "Dedicated Nix Remote Builder";
      };

      authorizedKeys = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
      };
    };

    config = {
      nix.settings.trusted-users = [cfg.name];

      users.users.${cfg.name} = {
        isNormalUser = true;
        description = cfg.description;
        hashedPassword = "!";
        openssh.authorizedKeys.keys = cfg.authorizedKeys;
      };
    };
  };
}
