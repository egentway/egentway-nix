{
  flake.modules.homeManager.zsh = {
    config,
    lib,
    ...
  }: {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      defaultKeymap = "emacs";
      dotDir = "${config.xdg.configHome}/zsh";
      shellAliases = {
        deploy-rs = "deploy";
      };
      syntaxHighlighting = {
        enable = true;
      };
      history = {
        append = true;
        extended = true;
      };
      historySubstringSearch = {
        enable = true;
      };
      initContent = lib.mkBefore ''
        autoload edit-command-line
        zle -N edit-command-line
        bindkey '^X^e' edit-command-line

        for _f in ${config.xdg.configHome}/herdr/plugins/github/herdr-automatic-rename-*/shell/hook.zsh(N); do
          source $_f; break
        done
      '';
    };
  };
}
