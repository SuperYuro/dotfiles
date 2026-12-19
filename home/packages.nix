# home.packages — 旧 dotfiles-old の mise で管理していたツールは Nix へ移行した。
# mise に残すのは言語ランタイム (node / go / rust) のみ → programs/mise.nix
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    pi # Pi コーディングエージェント (github:earendil-works/pi, overlay 経由)
    llama-cpp-vulkan # llama.cpp Vulkan バックエンド (RX 9070 XT / gfx1201 で GPU 推論)

    # --- CLI ツール ---
    claude-code
    direnv
    dust
    fd
    fzf
    ghq
    pnpm
    ripgrep
    sd
    tree-sitter # tree-sitter CLI (旧 cargo:tree-sitter-cli)
    uv

    # クリップボード (copy エイリアス / xsel は X11 用)
    xsel
    wl-clipboard

    # Neovim: vim.pack / treesitter パーサのビルドに必要
    gcc

    # フォント (alacritty / foot が "PlemolJP Console NF" を指定)
    plemoljp-nf
  ];

  # グローバルな環境変数 (旧 zshrc / config.fish より)
  home.sessionVariables = {
    EDITOR = "nvim";
    FZF_DEFAULT_OPTS = ''--color=bg+:#CCD0DA,bg:#EFF1F5,spinner:#DC8A78,hl:#D20F39 --color=fg:#4C4F69,header:#D20F39,info:#8839EF,pointer:#DC8A78 --color=marker:#7287FD,fg+:#4C4F69,prompt:#8839EF,hl+:#D20F39 --color=selected-bg:#BCC0CC --color=border:#9CA0B0,label:#4C4F69'';
  };

  home.sessionPath = [ "$HOME/.local/bin" ];
}
