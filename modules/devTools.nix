{
  flake.modules.homeManager.devTools = {
    pkgs,
    config,
    ...
  }: {
    home.packages = with pkgs; [
      gh
      nodejs
      pnpm
      duckdb
      uv
      jq
      (python3.withPackages (pypkgs:
        with pypkgs; [
          ipython
          numpy
          pandas
          httpx
        ]))
    ];

    home.sessionVariables = {
      PNPM_HOME = "${config.home.homeDirectory}/.pnpm";
    };
    home.sessionPath = [
      "${config.home.sessionVariables.PNPM_HOME}/bin"
    ];
  };
}