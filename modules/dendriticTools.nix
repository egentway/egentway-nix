{inputs, ...}: {
  flake-file.inputs = {
    flake-file.url = "github:vic/flake-file";
  };
  flake-file.formatter = {pkgs, ...}: pkgs.alejandra;
  perSystem = {pkgs, ...}: {
    formatter = pkgs.alejandra;
  };
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.flake-parts.flakeModules.modules
  ];
  systems = [
    "aarch64-linux"
    "x86_64-linux"
  ];
}
