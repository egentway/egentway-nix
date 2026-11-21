{...}: {
  flake.modules.homeManager.exportEnvFile = {
    config,
    lib,
    ...
  }: let
    cfg = config.exportEnvFile;
    sourcePath = path: let
      escapedPath = lib.escapeShellArg path;
    in ''
      if [ -f ${escapedPath} ]; then
        set -a
        source ${escapedPath}
        set +a
      else
        echo "Could not source env file ${escapedPath}: file not found."
      fi
    '';
    initContent = lib.concatMapStringsSep "\n" sourcePath cfg.paths;
  in {
    options.exportEnvFile = {
      paths = lib.mkOption {
        type = with lib.types; listOf str;
        default = [];
        example = [
          "/run/secrets/someuser/env"
        ];
        description = "Environment files to source in order.";
      };
      enableBash = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Source env files from bash initExtra.";
      };
      enableZsh = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Source env files from zsh initContent.";
      };
    };

    config = lib.mkIf (cfg.paths != []) {
      programs.bash.initExtra = lib.mkIf cfg.enableBash (lib.mkAfter initContent);
      programs.zsh.initContent = lib.mkIf cfg.enableZsh (lib.mkAfter initContent);
    };
  };
}
