# home.packages — 旧 dotfiles-old の mise で管理していたツールは Nix へ移行した。
# mise に残すのは言語ランタイム (node / go / rust) のみ → programs/mise.nix
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    pi # Pi コーディングエージェント (github:earendil-works/pi, overlay 経由)
    llama-cpp-rocm # llama.cpp Vulkan バックエンド (RX 9070 XT / gfx1201 で GPU 推論)

    # ffmpeg — RX 9070 XT (RDNA4) 向けカスタマイズ。
    # VAAPI / Vulkan Video / AMF / V4L2 は既定の pkgs.ffmpeg で有効 (AMD 用
    # HW アクセラレーション) なので、この端末で使わない NVIDIA 要素を
    # 引き算し、FDK AAC を足す。
    (ffmpeg.override {
      # NVENC / CUVID / NVDEC / ffnvcodec 一式 (NVIDIA 専用)。アサートにより
      # withNvcodec 一つ落とせば NV 系は連動して無効化される。
      withNvcodec = false;
      # NVDEC 用 PTX JIT (cuda-llvm)。無効化するとビルド依存の clang も落ちる。
      withCudaLLVM = false;
      # NVIDIA 世代の legacy ビデオ出力。AMD は VA-API / Vulkan が主経路。
      withVdpau = false;
      # FDK AAC は GPL ビルドとの併存に unfree 許可が必要
      # (nixpkgs.config.allowUnfree = true は hosts/nixos/configuration.nix 設定済み)。
      withUnfree = true;
      withFdkAac = true; # 高音質 AAC エンコーダ
    })

    # --- CLI ツール ---
    # (fzf は programs/fzf.nix、direnv は programs/direnv.nix が管理)
    claude-code
    dust
    fd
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
    thunar              # ファイルマネージャ (labwc W-E / Windows の Win+E 相当)

    # --- GUI アプリ ---
    prismlauncher       # Minecraft ランチャー (Qt 製、複数インスタンス管理可)

    # (旧 Neovim vim.pack / treesitter ビルド用の gcc は廃止。
    # NixVim はパーサを nixpkgs 提供のビルド済みバイナリで使う)

    # フォント (alacritty / foot が "PlemolJP Console NF" を指定)
    plemoljp-nf
  ];

  # グローバルな環境変数 (旧 zshrc / config.fish より)
  # fzf の配色 (旧 FZF_DEFAULT_OPTS の frappe 手書き指定) は
  # catppuccin.fzf へ委譲済み (programs/fzf.nix / theme.nix 参照)。
  home.sessionVariables = {
    EDITOR = "nvim";
    # virsh 等のデフォルト接続をシステム接続に (virt-manager は NixOS 側の
    # dconf 設定で qemu:///system に自動接続済み。グループ反映と同様に
    # 新しいログインセッションで反映)
    LIBVIRT_DEFAULT_URI = "qemu:///system";
    # Claude Code の自動更新抑止 (Nix 管理版が Store 外で自己更新するのを防ぐ)。
    # 旧 programs/mise.nix の globalConfig.env から移動。
    DISABLE_AUTOUPDATER = "1";
  };

  home.sessionPath = [ "$HOME/.local/bin" ];
}
