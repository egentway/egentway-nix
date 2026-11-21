{inputs, ...}: {
  flake-file.inputs.worktrunk = {
    url = "github:max-sixty/worktrunk";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.homeManager.worktrunk = {
    pkgs,
    lib,
    config,
    ...
  }: let
    worktrunk = inputs.worktrunk.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
    home.packages = [worktrunk];

    programs.zsh.initContent = lib.mkIf config.programs.zsh.enable ''
      eval "$(command ${worktrunk}/bin/wt config shell init zsh)"
    '';

    programs.bash.initExtra = lib.mkIf config.programs.bash.enable ''
      eval "$(command ${worktrunk}/bin/wt config shell init bash)"
    '';
  };
}
