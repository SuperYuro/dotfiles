# Telescope — 旧 after/plugin/telescope.lua
{ lib, pkgs, ... }:
let
  inherit (lib.nixvim) mkRaw;
in
{
  plugins.telescope = {
    enable = true;

    settings = {
      defaults.mappings = {
        # insert / normal の閉じるキー
        i = {
          "<C-g>" = mkRaw "require('telescope.actions').close";
        };
        n = {
          "q" = mkRaw "require('telescope.actions').close";
        };
      };

      pickers = {
        find_files = {
          find_command = [
            "rg"
            "--files"
            "--hidden"
            "--glob"
            "!**/.git/*"
          ];
        };
        oldfiles.theme = "dropdown";
        buffers.mappings.i = {
          # delete_buffer + move_to_top の合成アクション
          "<C-d>" = mkRaw "(require('telescope.actions').delete_buffer + require('telescope.actions').move_to_top)";
        };
      };

      extensions = {
        emoji = {
          action = mkRaw ''
            function(emoji)
              vim.fn.setreg("*", emoji.value)
              print([[Press p or "*p to paste this emoji]] .. emoji.value)
              vim.api.nvim_put({ emoji.value }, "c", false, true)
            end
          '';
        };
      };
    };

    # nixvim が既知の拡張 (enable で load_extension も行われる)
    extensions = {
      file-browser = {
        enable = true;
        settings = {
          theme = "ivy";
          hijack_netrw = false;
          initial_mode = "normal";
        };
      };
      undo.enable = true;
    };

    keymaps = {
      ";f" = {
        action = "<cmd>Telescope find_files<cr>";
        options.desc = "Telescope find files";
      };
      ";g" = {
        action = "<cmd>Telescope live_grep<cr>";
        options.desc = "Telescope live grep";
      };
      ";b" = {
        action = "<cmd>Telescope buffers<cr>";
        options.desc = "Telescope buffers";
      };
      ";c" = {
        action = "<cmd>Telescope command_history<cr>";
        options.desc = "Telescope command history";
      };
      ";;" = {
        action = "<cmd>Telescope file_browser path=%:p:h select_buffer=true<cr>";
        options.desc = "Telescope file browser";
      };
      ";u" = {
        action = "<cmd>Telescope undo<cr>";
        options.desc = "Telescope history";
      };
      ";e" = {
        action = "<cmd>Telescope emoji<cr>";
        options.desc = "Telescope emoji";
      };
      "<leader>ar" = {
        action = "<cmd>Telescope aerial<cr>";
        options.desc = "Telescope aerial";
      };
    };
  };

  # nixvim 拡張リストに無いもの: telescope-emoji は直接追加。
  # aerial の telescope 連携は aerial プラグイン側が登録する。
  extraPlugins = [ pkgs.vimPlugins.telescope-emoji-nvim ];

  extraConfigLua = ''
    require("telescope").load_extension("emoji")
    require("telescope").load_extension("aerial")
  '';
}
