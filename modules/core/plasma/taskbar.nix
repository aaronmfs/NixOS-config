{...}: {
  programs.plasma.panels = [
    {
      location = "top";
      height = 40;
      floating = true;

      widgets = [
        "org.kde.plasma.kickoff"

        {
          name = "org.kde.plasma.icontasks";
          config = {
            General = {
              launchers = [
                "applications:kitty.desktop"
                "applications:org.kde.dolphin.desktop"
                "applications:mullvad-browser.desktop"
                "applications:firefox.desktop"
              ];
            };
          };
        }

        "org.kde.plasma.marginsseparator"

        "org.kde.plasma.systemtray"

        {
          name = "org.kde.plasma.digitalclock";
          config = {
            Appearance = {
              use24hFormat = 2; # 0 = 12h, 1 = 24h, 2 = regional default
              showDate = true;
            };
          };
        }
      ];
    }
  ];
}
