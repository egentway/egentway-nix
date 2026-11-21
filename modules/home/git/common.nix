{
  flake.modules.homeManager.git-common = {
    programs.git = {
      enable = true;

      settings = {
        init = {
          defaultBranch = "main";
        };
        alias = {
          graph = "log --oneline --graph --all --decorate";
          wtnew = "!f() { git worktree add \"$(git rev-parse --show-toplevel)/.worktrees/$1\" -b \"$1\"; }; f";
        };
      };

      lfs.enable = true;

      ignores = [
        ".DS_Store"
        ".vscode/"
        ".zed/"
        ".session.vim"
        "*.private.nix"
        ".omp/config.yml"
      ];
    };

    programs.delta = {
      enable = true;
      enableGitIntegration = true;
    };

    programs.lazygit = {
      enable = true;
      settings = {
        git = {
          paging = {
            colorArg = "always";
            pager = "delta --dark --paging=never";
          };
        };
      };
    };
  };
}