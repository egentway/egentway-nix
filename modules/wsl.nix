{inputs, ...}: {
  flake-file.inputs = {
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
  };

  flake.modules.nixos.wsl = {
    imports = [
      inputs.nixos-wsl.nixosModules.default
    ];
    wsl.enable = true;
    wsl.startMenuLaunchers = true;
    wsl.interop.register = true;
    wsl.ssh-agent.enable = true;

    programs.nix-ld.enable = true;

    system.stateVersion = "25.05";
  };
}
