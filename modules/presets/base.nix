{inputs, ...}: {
  flake.modules.homeManager.base = {
    imports = with inputs.self.modules.homeManager; [
      consts
      cliTools
      direnv
      git-common
      stateVersion
      home-manager
    ];
  };
}
