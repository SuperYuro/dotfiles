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

    # action は Telescope のサブコマンド名のみ記述する。
    # nixvim 側で <cmd>Telescope <action><cr> にラップされるため、フルコマンド
    # 文字列を渡すと <cmd>Telescope <cmd>Telescope find_files<cr><cr> と
    # 二重ラップされて壊れる。
    keymaps = {
      ";f" = {
        action = "find_files";
        options.desc = "Telescope find files";
      };
      ";g" = {
        action = "live_grep";
        options.desc = "Telescope live grep";
      };
      ";b" = {
        action = "buffers";
        options.desc = "Telescope buffers";
      };
      ";c" = {
        action = "command_history";
        options.desc = "Telescope command history";
      };
      ";;" = {
        action = "file_browser path=%:p:h select_buffer=true";
        options.desc = "Telescope file browser";
      };
      ";u" = {
        action = "undo";
        options.desc = "Telescope history";
      };
      ";e" = {
        action = "emoji";
        options.desc = "Telescope emoji";
      };
      "<leader>ar" = {
        action = "aerial";
        options.desc = "Telescope aerial";
      };
    };
  };

  # nixvim 拡張リストに無いもの: telescope-emoji は直接追加。
  # aerial の telescope 連携は aerial プラグイン側が登録する。
  # nvim-spectre は telescope とは無関係だが検索・置換系なのでここに同居
  # (ripgrep ベースのプロジェクト横断検索・置換。telescope には置換がない)
  extraPlugins = [
    pkgs.vimPlugins.telescope-emoji-nvim
    pkgs.vimPlugins.nvim-spectre
  ];

  keymaps = [
    {
      mode = "n";
      key = "<leader>r";
      action.__raw = ''require("spectre").open'';
      options.desc = "Spectre: project search & replace";
    }
  ];

  extraConfigLua = ''
    require("telescope").load_extension("emoji")
    require("telescope").load_extension("aerial")
  '';
}
