{...}: {
  programs.bash = {
    enable = true;
    enableCompletion = true;
    initExtra = ''
      # Starship & Zoxide prompt
      eval "$(starship init bash)"
      eval "$(zoxide init bash)"

      # Quick navigation
      alias ..="cd .."
      alias ...="cd ../.."
      alias ....="cd ../../.."

      # File mgmt
      alias cat="bat"
      alias grep="rg"
      alias top="btop"
      alias du="ncdu"
    '';
    shellAliases = {
      sv = "sudo nvim";
      v = "nvim";
      ncg = "nix-collect-garbage --delete-old && sudo nix-collect-garbage -d && sudo /run/current-system/bin/switch-to-configuration boot";
    };
  };
}
