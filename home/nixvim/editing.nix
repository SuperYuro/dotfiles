# 編集支援 — 旧 after/plugin/editor.lua
{
  plugins = {
    nvim-autopairs.enable = true;

    ts-autotag = {
      enable = true;
      settings.opts = {
        enable_close = true;
        enable_rename = true;
        enable_close_on_slash = true;
      };
    };

    hop.enable = true;

    # 囲み文字の追加/変更/削除 (ys / cs / ds)。setup なしでも既定値で動作するが
    # nixvim モジュールが setup を生成する
    nvim-surround.enable = true;
  };

  keymaps = [
    {
      mode = [
        "n"
        "v"
      ];
      key = "<C-Space>";
      action = "<cmd>HopWord<cr>";
      options.desc = "Hop word";
    }
  ];
}
