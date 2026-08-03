{
  host,
  config,
  ...
}: let
  inherit (import ../../../hosts/${host}/variables.nix) gitUsername gitEmail;
  inherit (config.lib.stylix.colors.withHashtag) base08 base0A base0B base0D;
in {
  programs.git = {
    enable = true;
    signing.format = null;

    settings = {
      user = {
        name = "${gitUsername}";
        email = "${gitEmail}";
      };

      # FOSS-friendly settings
      push.default = "simple"; # Match modern push behavior
      credential.helper = "cache --timeout=7200";
      init.defaultBranch = "main"; # Set default new branches to 'main'
      log.decorate = "full"; # Show branch/tag info in git log
      log.date = "iso"; # ISO 8601 date format
      # Conflict resolution style for readable diffs
      merge.conflictStyle = "diff3";

      # Optional: FOSS-friendly Git aliases
      alias = {
        br = "branch --sort=-committerdate";
        co = "checkout";
        df = "diff";
        com = "commit -a";
        gs = "stash";
        gp = "pull";
        lg = "log --graph --pretty=format:'%C(${base08})%h%Creset - %C(${base0A})%d%Creset %s %C(${base0B})(%cr)%C(bold ${base0D}) <%an>%Creset' --abbrev-commit";
        st = "status";
      };
    };
  };
}
