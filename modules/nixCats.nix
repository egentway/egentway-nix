{inputs, ...}: {
  flake-file = {
    inputs = {
      nixCats.url = "git+https://git.egent.dev/egent/nyvim.git";
      nixCats.inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  flake.modules.homeManager.nixCats = {
    imports = [
      inputs.nixCats.homeModules.default
    ];

    programs.nyvim.enable = true;

    home.sessionVariables = {
      EDITOR = "nvim";
    };
  };
}