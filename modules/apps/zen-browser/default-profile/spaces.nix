{
  flake.homeModules.zenBrowser = { config, ... }: {
    programs.zen-browser.profiles.default.spaces = {
      Personal = {
        position = 1000;
        icon = "🏠";
        container = config.programs.zen-browser.profiles.default.containers.Personal.id;
      };
      Work = {
        position = 2000;
        icon = "💼";
        container = config.programs.zen-browser.profiles.default.containers.Work.id;
      };
      KV = {
        position = 3000;
        icon = "💼";
        container = config.programs.zen-browser.profiles.default.containers.KV.id;
      };
    };
  };
}
