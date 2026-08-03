{...}: {
  programs.plasma.kwin.nightLight = {
    enable = true;
    mode = "constant";
    temperature.night = 4000;
  };
}
