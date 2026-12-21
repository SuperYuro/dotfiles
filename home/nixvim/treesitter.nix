# Treesitter — 旧 after/plugin/treesitter.lua
#
# パーサは nixpkgs 提供 (既定で全 grammar をインストール)。実行時ビルドが
# 不要になるため、旧構成の gcc / TSUpdate / FileType で vim.treesitter.start()
# する自前 autocmd はすべて廃止。
{
  plugins = {
    treesitter = {
      enable = true;
      # 必要最少構成にしたい場合は以下で絞る (既定 = nixpkgs の全パーサ)
      # nixpkgsGrammars = [ "c" "cpp" "lua" "go" "rust" "typescript" ... ];
    };

    treesitter-context.enable = true;

    # <leader>ar (Telescope) と lualine breadcrumbs のシンボル源
    aerial = {
      enable = true;
      settings.backends = [
        "lsp"
        "treesitter"
        "markdown"
        "asciidoc"
        "man"
      ];
    };
  };
}
