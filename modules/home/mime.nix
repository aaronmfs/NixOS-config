{...}: {
  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      # Browser
      "x-scheme-handler/http" = ["mullvad-browser.desktop"];
      "x-scheme-handler/https" = ["mullvad-browser.desktop"];
      "text/html" = ["mullvad-browser.desktop"];

      # PDF
      "application/pdf" = ["mullvad-browser.desktop"];

      # Images
      "image/jpeg" = ["org.kde.gwenview.desktop"];
      "image/png" = ["org.kde.gwenview.desktop"];
      "image/gif" = ["org.kde.gwenview.desktop"];
      "image/webp" = ["org.kde.gwenview.desktop"];
      "image/bmp" = ["org.kde.gwenview.desktop"];
      "image/svg+xml" = ["org.kde.gwenview.desktop"];

      # File manager
      "inode/directory" = ["org.kde.dolphin.desktop"];
    };

    associations.added = {
      "text/plain" = ["nvim.desktop"];
    };
  };
}
