{...}: {
  security.sudo.extraRules = [
    {
      groups = ["wheel"];
      commands = [
        {
          command = "ALL";
          options = ["SETENV"];
        }
      ];
    }
  ];

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
}
