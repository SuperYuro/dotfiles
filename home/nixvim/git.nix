# Git — 旧 after/plugin/git.lua
{
  # 注意: git-conflict はライセンス unfree (非商用)。許可リストは
  # ../programs/nixvim.nix の nixpkgs.config にある
  plugins = {
    gitsigns.enable = true;
    neogit.enable = true;
    diffview.enable = true;
    git-conflict.enable = true;
  };

  # mode 未指定だと生成コードが vim.keymap.set("", ...) となるため明示する
  keymaps = [
    {
      mode = "n";
      key = "<leader>ng";
      action = "<cmd>Neogit kind=tab<cr>";
      options.desc = "Launch neogit";
    }
  ];
}
