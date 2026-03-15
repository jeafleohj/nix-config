{ homeDir, lib, ... }:
let
  tilesize = 60;
  largesize = (tilesize * 3) / 2;
in
{
  system.defaults.dock.autohide = false;
  system.defaults.dock.show-process-indicators = true;
  system.defaults.dock.show-recents = false;
  system.defaults.dock.largesize = largesize;
  system.defaults.dock.tilesize = tilesize;
  system.defaults.dock.expose-group-apps = true;
  system.defaults.dock.magnification = true;
  system.defaults.dock.launchanim = true;
  system.defaults.dock.mineffect = "genie";
  system.defaults.dock.mouse-over-hilite-stack = true;

  system.defaults.dock.persistent-apps = [
    {
      app = "/System/Cryptexes/App/System/Applications/Safari.app";
    }
    {
      app = "/System/Applications/Calendar.app";
    }
    {
      app = "/System/Applications/Maps.app";
    }
    {
      app = "/System/Applications/App Store.app";
    }
    {
      app = "/Applications/Discord.app";
    }
    {
      app = "/Applications/WhatsApp.app";
    }
    {
      app = "/Applications/Spotify.app";
    }
    {
      app = "/System/Applications/System Settings.app";
    }
    {
      app = "/Applications/ChatGPT.app";
    }
    {
      app = "/Applications/ChatGPT Atlas.app";
    }
    {
      app = "/Applications/Codex.app";
    }
    {
      app = "${homeDir}/Applications/Home Manager Apps/Alacritty.app";
    }
    {
      app = "${homeDir}/Applications/Home Manager Apps/Emacs.app";
    }
  ];

  system.defaults.dock.persistent-others = [
    {
      folder = {
        path = "${homeDir}/Downloads";
        arrangement = "date-added";
        displayas = "stack";
        showas = "fan";
      };
    }
  ];
}
