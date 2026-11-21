let
  nixBinaryCacheClientFactory = {
    cacheUrl,
    publicKey,
    sshUserHost,
    sshPort ? 22,
    autoPush ? true,
    failOnUploadError ? false,
  }: {
    lib,
    pkgs,
    ...
  }: let
    sshStore = "ssh-ng://${sshUserHost}";
    sshTarget =
      if sshPort == 22
      then sshStore
      else "${sshStore}:${toString sshPort}";
    postBuildScript = pkgs.writeShellScript "nix-binary-cache-push" (
      ''
        set -u
        set -f
        export IFS=' '

        ${pkgs.nix}/bin/nix copy --no-check-sigs --to "${sshTarget}" $OUT_PATHS
      ''
      + lib.optionalString (!failOnUploadError) ''
        status=$?
        if [ "$status" -ne 0 ]; then
          echo "warning: failed to upload build outputs to ${sshTarget}" >&2
        fi
        exit 0
      ''
    );
  in {
    nix.settings = lib.mkMerge [
      {
        extra-substituters = [cacheUrl];
        extra-trusted-public-keys = [publicKey];
      }
      (lib.mkIf autoPush {
        post-build-hook = postBuildScript;
      })
    ];
  };

  weaselBinaryCache = nixBinaryCacheClientFactory {
    cacheUrl = "http://192.168.2.73:4567";
    publicKey = "nix-binary-cache:5jMxG7ia2mIVmcP7CCrjqyFAiIoVmonk7FESw6XpWtE=";
    sshUserHost = "builder@weasel-builder";
    sshPort = 2222;
  };
in {
  flake.lib.nixBinaryCacheClientFactory = nixBinaryCacheClientFactory;

  flake.modules.generic.weaselBinaryCache = weaselBinaryCache;
}
