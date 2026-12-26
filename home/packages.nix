# home.packages — 旧 dotfiles-old の mise で管理していたツールは Nix へ移行した。
# mise に残すのは言語ランタイム (node / go / rust) のみ → programs/mise.nix
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    pi # Pi コーディングエージェント (github:earendil-works/pi, overlay 経由)
    llama-cpp-rocm # llama.cpp Vulkan バックエンド (RX 9070 XT / gfx1201 で GPU 推論)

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

    # --- Wayland セッション (labwc) 周辺 ---
    # 本体 (NixOS programs.labwc)、バー・通知・ランチャー・ロックは
    # programs/*.nix (waybar.nix, mako.nix, fuzzel.nix, session.nix) で有効化。
    # ここではセッションサービス / labwc から呼ぶバイナリのみ。
    grim                # スクショ (scripts/screenshot)
    slurp               # 範囲選択 (scripts/screenshot)
    wlopm               # モニター電源 (swayidle / rc.xml W-S-p)
    cliphist            # クリップボード履歴 (session.nix のサービス + ~/.local/bin/clipboard-picker)
    libnotify           # notify-send (mako はデーモン側のみ。scripts/screenshot から使用)
    swaybg              # 壁紙 (単色。session.nix のサービスから参照)
    networkmanagerapplet  # tray: Wi-Fi 等 (session.nix)
    blueman             # tray: Bluetooth (session.nix)

    # (旧 Neovim vim.pack / treesitter ビルド用の gcc は廃止。
    # NixVim はパーサを nixpkgs 提供のビルド済みバイナリで使う)

    # フォント (alacritty / foot が "PlemolJP Console NF" を指定)
    plemoljp-nf
  ];

  # グローバルな環境変数 (旧 zshrc / config.fish より)
  home.sessionVariables = {
    EDITOR = "nvim";
    # virsh 等のデフォルト接続をシステム接続に (virt-manager は NixOS 側の
    # dconf 設定で qemu:///system に自動接続済み。グループ反映と同様に
    # 新しいログインセッションで反映)
    LIBVIRT_DEFAULT_URI = "qemu:///system";
    FZF_DEFAULT_OPTS = ''--color=bg+:#CCD0DA,bg:#EFF1F5,spinner:#DC8A78,hl:#D20F39 --color=fg:#4C4F69,header:#D20F39,info:#8839EF,pointer:#DC8A78 --color=marker:#7287FD,fg+:#4C4F69,prompt:#8839EF,hl+:#D20F39 --color=selected-bg:#BCC0CC --color=border:#9CA0B0,label:#4C4F69'';
  };

  home.sessionPath = [ "$HOME/.local/bin" ];
}
