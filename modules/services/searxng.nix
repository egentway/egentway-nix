{
  flake.modules.nixos.searxng = {
    lib,
    pkgs,
    ...
  }: {
    services.searx = {
      enable = true;
      package = pkgs.searxng;
      openFirewall = false;
      settings = {
        use_default_settings = lib.mkDefault true;
        plugins = {};
        server = {
          bind_address = lib.mkDefault "0.0.0.0";
          port = lib.mkDefault 8888;
          secret_key = "$SEARX_SECRET_KEY";
        };
      };
    };
  };
}
