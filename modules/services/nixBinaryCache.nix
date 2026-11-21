{
  flake.modules.nixos.nixBinaryCache = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.services.nixBinaryCache;
    signingKeyPath = config.sops.secrets."nix-binary-cache/signing-key".path;
  in {
    options.services.nixBinaryCache = {
      port = lib.mkOption {
        type = lib.types.port;
        default = 4567;
        description = "Port to serve the binary cache on.";
      };

      bindAddress = lib.mkOption {
        type = lib.types.str;
        default = "0.0.0.0";
        description = "Address to bind the cache server to.";
      };

      openFirewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to open the firewall for the cache server.";
      };

      hostName = lib.mkOption {
        type = lib.types.str;
        default = "weasel";
        description = "Hostname of the cache server for client configuration.";
      };

      publicKey = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Public key for clients to verify cache signatures.";
      };
    };

    config = {
      sops.secrets."nix-binary-cache/signing-key" = {
        owner = "root";
        group = "root";
      };

      services.nix-serve = {
        enable = true;
        package = pkgs.nix-serve-ng.overrideAttrs (old: {
          patches = (old.patches or []) ++ [./nix-serve-ng-disconnect.patch];
        });
        inherit (cfg) port bindAddress openFirewall;
      };

      systemd.services.nix-serve.serviceConfig.LoadCredential = lib.mkForce [
        "nix-cache-signing-key:${signingKeyPath}"
      ];

      systemd.services.nix-serve.environment = {
        NIX_SECRET_KEY_FILE = "%d/nix-cache-signing-key";
      };
    };
  };
}
