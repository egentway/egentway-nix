{inputs, ...}: {
  flake-file.inputs = {
    vscode-server.url = "github:nix-community/nixos-vscode-server";
  };
  flake.modules.nixos.vscodeserver = {
    imports = [
      inputs.vscode-server.nixosModules.default
    ];

    services.vscode-server.enable = true;
  };
}
