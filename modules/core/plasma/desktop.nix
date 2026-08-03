{...}: {
  programs.plasma = {
    desktop = {
      widgets = [];

      icons = {
        arrangement = "topToBottom"; # Rows
        alignment = "right"; # Right-to-Left flow
        sorting.mode = "name"; # Sort by Name, Ascending (default)
      };
    };
  };
}
