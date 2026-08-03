{...}: {
  programs.kitty = {
    enable = true;
    settings = {
      font_family = "JetBrainsMono Nerd Font";
      font_size = 14;
      window_padding_width = 6;
      confirm_os_window_close = 0;
      scrollback_lines = 10000;
      enable_audio_bell = false;
      mouse_hide_wait = 60;
      cursor_trail = 1;
      tab_bar_edge = "top";
      tab_bar_style = "powerline";
      enabled_layouts = "splits,stack";
      open_url_with_default = true;
      detect_urls = true;
      allow_remote_control = true;
    };

    shellIntegration.enableBashIntegration = true;
    extraConfig = ''
      # Splits
      map ctrl+shift+enter launch --location=hsplit
      map ctrl+shift+s     launch --location=vsplit
      map alt+n            new_window_with_cwd
      map alt+w            close_window

      # Tabs
      map ctrl+shift+t     new_tab
      map ctrl+shift+q     close_tab
      map ctrl+shift+right next_tab
      map ctrl+shift+left  previous_tab

      # Scrolling
      map ctrl+shift+up    scroll_line_up
      map ctrl+shift+down  scroll_line_down
      map ctrl+shift+h     show_scrollback

      # Font
      map ctrl+shift+up    increase_font_size
      map ctrl+shift+down  decrease_font_size
    '';
  };

  home.persistence."/persist".directories = [".cache/kitty"];
}
