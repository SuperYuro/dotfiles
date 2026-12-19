# Neovim — vim.pack 構成のため、生ファイルをまるごと symlink する例外領域。
#
# プラグインは実行時に nvim 本体 (vim.pack) がインストールする。
# パーサのビルドには gcc が必要 (packages.nix で導入)。
{ pkgs, ... }:

{
  home.packages = [ pkgs.neovim ];

  xdg.configFile."nvim".source = ../files/nvim;
}
