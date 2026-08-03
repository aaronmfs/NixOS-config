{pkgs, ...}: {
  programs.starship = {
    enable = true;
    settings = {
      add_newline = true;
      format = "$username$hostname$directory$git_branch$git_state$git_status$package$nix_shell$memory_usage$cmd_duration$line_break$jobs$battery$time$character";
      right_format = "";
      character = {
        success_symbol = "[❯](green)";
        error_symbol = "[❯](red)";
      };
      directory = {
        truncation_length = 3;
        truncation_symbol = "…/";
      };
      git_branch = {
        format = "on [$symbol$branch]($style) ";
        style = "bold purple";
      };
      nix_shell = {
        format = "via [$state( \($name\))]($style) ";
        impure_msg = "impure";
        pure_msg = "pure";
      };
      cmd_duration = {
        format = "took [$duration]($style) ";
        style = "bold yellow";
      };
      time = {
        disabled = false;
        format = "at [$time]($style) ";
        style = "bold blue";
        time_format = "T%R";
      };
    };
  };
}
