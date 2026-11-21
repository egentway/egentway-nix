{
  flake.modules.homeManager.cliTools = {pkgs, ...}: {
    home.packages = with pkgs; [viddy];

    programs.delta = {
      enable = true;
      enableGitIntegration = true;
    };

    programs.fd.enable = true;

    programs.fzf = {
      enable = true;
      defaultOptions = [
        "--layout=reverse"
      ];
    };

    programs.bat.enable = true;

    programs.btop = {
      enable = true;
      settings = {
        vim_keys = true;
        proc_sorting = "memory";
      };
    };

    programs.eza = {
      enable = true;
      git = true;
      icons = "auto";
    };

    programs.ripgrep.enable = true;
    programs.starship.enable = true;
    programs.zoxide.enable = true;

    programs.bash = {
      enable = true;
    };

    programs.zellij = {
      enable = true;
      settings = {
        theme = "catppuccin-mocha";
      };
    };
  };
}
