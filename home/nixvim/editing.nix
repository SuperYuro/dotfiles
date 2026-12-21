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
