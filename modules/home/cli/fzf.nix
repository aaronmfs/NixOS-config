{
  config,
  lib,
  ...
}: let
  inherit (config.lib.stylix.colors) base01 base05 base0A base0D;
in {
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    colors = lib.mkForce {
      bg = "-1";
      "bg+" = "#" + base01; # #3c3836
      fg = "#" + base05; # #ebdbb2
      "fg+" = "#" + base05;
      hl = "#" + base0A; # #fabd2f
      "hl+" = "#" + base0A;
      info = "#" + base0D; # #83a598
      marker = "#" + base0D;
      prompt = "#" + base0D;
      spinner = "#" + base0D;
      pointer = "#" + base0D;
      header = "#" + base0D;
    };
    defaultOptions = [
      "--margin=1"
      "--layout=reverse"
      "--border=none"
      "--info='hidden'"
      "--header=''"
      "--prompt='/ '"
      "-i"
      "--no-bold"
      "--bind='enter:execute(nvim {})'"
      "--preview='bat --style=numbers --color=always --line-range :500 {}'"
      "--preview-window=right:60%:wrap"
    ];
  };
}
