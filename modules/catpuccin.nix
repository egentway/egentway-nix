{inputs, ...}: {
  flake-file.inputs = {
    catppuccin.url = "github:catppuccin/nix";
    catppuccin.inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.homeManager.catppuccin = {pkgs, ...}: {
    imports = [
      inputs.catppuccin.homeModules.catppuccin
    ];

    catppuccin.flavor = "mocha";
    catppuccin.enable = true;
    catppuccin.autoEnable = true;
    catppuccin.nvim.enable = false;
    catppuccin.ghostty.enable = false;
    catppuccin.sources = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system}.overrideScope (final: prev: {
      whiskers = pkgs.catppuccin-whiskers;
    });
  };
}
