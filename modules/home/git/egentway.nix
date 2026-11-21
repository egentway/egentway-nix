{
  flake.modules.homeManager.git-egentway = {config, ...}: {
    programs.git.settings.user = {
      name = "Emanuele Gentiletti";
      email = config.consts.workEmail;
    };
  };
}
