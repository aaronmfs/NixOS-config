{pkgs, ...}: {
  services.displayManager.defaultSession = "plasma";
  services.desktopManager.plasma6.enable = true;
  programs.dconf.enable = true;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    okular
    khelpcenter
    konsole
    kmail
    korganizer
    kontact
    kaddressbook
    akregator
    kwallet
    kwalletmanager
    konqueror
    kate
    krdc
    krfb
    print-manager
    plasma-browser-integration
    juk
    dragon
    kolourpaint
    sweeper
    kweather
    ktimer
    markdownpart
    kamoso
    kbackup
  ];

  home-manager.users.aaronmfs.programs.plasma = {
    enable = true;
    configFile = {
      baloofilerc.General.dbVersion = 2;
      kwinrulesrc.General.rules = "";
      plasma-localerc.Formats.LANG = "en_US.UTF-8";
      kdeglobals.General.TerminalApplication = "kitty";
    };
  };
}
