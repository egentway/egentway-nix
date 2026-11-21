{inputs, ...}: {
  flake-file.inputs = {
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };
  flake.modules.nixos.home-manager = {
    imports = [
      inputs.home-manager.nixosModules.home-manager
    ];
    home-manager = {
      backupFileExtension = ".bck";
      useGlobalPkgs = true;
      useUserPackages = true;
    };
  };
  flake.modules.homeManager.home-manager = {
    programs.home-manager.enable = true;
  };
}
