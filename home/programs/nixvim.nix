# Neovim — NixVim 構成 (旧 home/files/nvim の vim.pack 構成からの移行)
#
# 設定本体は ../nixvim/ 配下。programs.nixvim.imports 経由で読み込むため、
# それらのファイルは nixvim スコープ (オプション prefix なし / pkgs は
# nixvim 自身の nixpkgs インスタンス) で書ける。
#
# LSP サーバー・フォーマッタは nixpkgs 提供版 (Mason は使わない)。
{
  programs.nixvim = {
    enable = true;

    # 旧構成にも入っていた以下のプラグインは nixpkgs 上のライセンスが
    # unfree (非商用) のため、許可リストに明示的に登録して受け入れている。
    # 不要なら git.nix / telescope.nix の該当プラグインを無効化すること。
    nixpkgs.config.allowUnfreePackages = [
      "git-conflict.nvim"
      "telescope-emoji.nvim"
    ];

    imports = [
      ../nixvim/core.nix
      ../nixvim/ui.nix
      ../nixvim/completion.nix
      ../nixvim/editing.nix
      ../nixvim/git.nix
      ../nixvim/lsp.nix
      ../nixvim/treesitter.nix
      ../nixvim/telescope.nix
      ../nixvim/test.nix
      ../nixvim/statusline.nix
    ];
  };
}
