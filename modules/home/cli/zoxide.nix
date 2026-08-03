_: {
  programs = {
    zoxide = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
      options = [
        "--cmd cd"
      ];
    };
  };

  home.persistence."/persist".directories = [".local/share/zoxide"];
}
