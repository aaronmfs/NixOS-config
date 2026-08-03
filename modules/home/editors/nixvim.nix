{
  inputs,
  pkgs,
  ...
}: {
  imports = [inputs.nixvim.homeModules.nixvim];

  programs.nixvim = {
    enable = true;
    nixpkgs.source = inputs.nixpkgs;
    viAlias = true;
    vimAlias = true;

    globals = {
      mapleader = " ";
      maplocalleader = " ";
    };

    opts = {
      number = true;
      relativenumber = true;
      shiftwidth = 2;
      tabstop = 2;
      expandtab = true;
      smartindent = true;
      wrap = false;
      swapfile = false;
      termguicolors = true;
      signcolumn = "yes";
      updatetime = 200;
      cursorline = true;
      clipboard = "unnamedplus";
      background = "dark";
    };

    colorschemes.gruvbox = {
      enable = true;
      settings.background = "dark";
    };

    plugins = {
      web-devicons.enable = true;
      lualine.enable = true;
      bufferline.enable = true;
      indent-blankline.enable = true;
      colorizer.enable = true;
      illuminate.enable = true;

      telescope.enable = true;
      treesitter.enable = true;

      todo-comments.enable = true;

      gitsigns.enable = true;
      diffview.enable = true;

      hop.enable = true;
      leap.enable = true;
      vim-surround.enable = true;
      comment.enable = true;
      which-key.enable = true;

      nvim-autopairs = {
        enable = true;
        settings = {
          check_ts = true;
          enable_check_bracket_line = false;
        };
      };

      toggleterm = {
        enable = true;
        settings.direction = "float";
      };

      trouble.enable = true;
      markdown-preview.enable = true;

      blink-cmp = {
        enable = true;
        settings = {
          keymap = {
            preset = "default";
            "<CR>" = ["accept" "fallback"];
            "<Tab>" = ["select_next" "fallback"];
            "<S-Tab>" = ["select_prev" "fallback"];
          };
          appearance.nerd_font_variant = "mono";
          completion.documentation = {
            auto_show = true;
            auto_show_delay_ms = 500;
          };
          sources.default = ["lsp" "path" "snippets" "buffer"];
        };
      };

      luasnip.enable = true;
      friendly-snippets.enable = true;

      lsp-signature.enable = true;

      lsp = {
        enable = true;
        servers = {
          # C / C++
          clangd.enable = true;

          # Python
          pyright.enable = true;
          ruff.enable = true;

          # Java
          jdtls.enable = true;

          # Nix & Markdown
          nil_ls = {
            enable = true;
            settings.nix.flake.autoArchive = true;
          };

          marksman.enable = true;
          ltex.enable = true;

          # Misc
          lua_ls.enable = true;
        };
        keymaps = {
          diagnostic = {
            "<leader>dl" = "open_float";
            "[d" = "goto_prev";
            "]d" = "goto_next";
          };
        };
      };

      conform-nvim = {
        enable = true;
        settings = {
          formatters_by_ft = {
            nix = ["alejandra"];
            lua = ["stylua"];
            c = ["clang-format"];
            cpp = ["clang-format"];
            python = ["ruff_format"];
            java = ["google-java-format"];
            sh = ["shfmt"];
          };
          format_on_save = {
            lsp_fallback = true;
          };
        };
      };
    };

    keymaps = [
      {
        key = "jk";
        mode = ["i"];
        action = "<ESC>";
        options.desc = "Exit insert mode";
      }
      {
        key = "<leader>ff";
        mode = ["n"];
        action = "<cmd>Telescope find_files<cr>";
        options.desc = "Find files";
      }
      {
        key = "<leader>fg";
        mode = ["n"];
        action = "<cmd>Telescope live_grep<cr>";
        options.desc = "Live grep";
      }
      {
        key = "<leader>fb";
        mode = ["n"];
        action = "<cmd>Telescope buffers<cr>";
        options.desc = "Find buffers";
      }
      {
        key = "<leader>fs";
        mode = ["n"];
        action = "<cmd>TodoTelescope<cr>";
        options.desc = "Todo";
      }
      {
        key = "<leader>fS";
        mode = ["n"];
        action = "<cmd>TodoTelescope keywords=TODO,FIX,FIXME<cr>";
        options.desc = "Todo/Fix/Fixme";
      }
      {
        key = "<leader>t";
        mode = ["n"];
        action = "<cmd>ToggleTerm<CR>";
        options.desc = "Toggle terminal";
      }
      {
        key = "<F1>";
        mode = ["n" "i" "v" "x" "s" "o" "t" "c"];
        action = "<Nop>";
        options.desc = "Disable F1 help";
      }
    ];

    extraPackages = with pkgs; [
      lazygit
      stylua
      shfmt
      bash-language-server
      alejandra
      google-java-format
    ];
  };
}
