# NixOS システム設定 (このリポジトリが唯一の真実)
{ config, pkgs, ... }:

{
  imports = [
    # インストーラが生成したハードウェア設定。
    # 再スキャン時は: sudo nixos-generate-config && sudo cp /etc/nixos/hardware-configuration.nix <このリポジトリ>/hosts/nixos/
    ./hardware-configuration.nix
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "hinotori";

  # Enable networking
  networking.networkmanager.enable = true;
  networking.networkmanager.dns = "systemd-resolved";
  services.resolved.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Tokyo";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ja_JP.UTF-8";
    LC_IDENTIFICATION = "ja_JP.UTF-8";
    LC_MEASUREMENT = "ja_JP.UTF-8";
    LC_MONETARY = "ja_JP.UTF-8";
    LC_NAME = "ja_JP.UTF-8";
    LC_NUMERIC = "ja_JP.UTF-8";
    LC_PAPER = "ja_JP.UTF-8";
    LC_TELEPHONE = "ja_JP.UTF-8";
    LC_TIME = "ja_JP.UTF-8";
  };

  # ---- Wayland デスクトップ: niri + greetd/regreet ----
  # GNOME/GDM は niri (スクロールタイル型 WM) に置き換え済み。
  # GNOME に戻す場合 (ロールバック):
  #   1. 下記の services.displayManager.regreet を削除/コメントアウト
  #   2. 以下を復活:
  #        services.displayManager.gdm.enable = true;
  #        services.desktopManager.gnome.enable = true;
  #   3. nixos-rebuild switch (詳細は MIGRATION.md)
  services.displayManager.regreet = {
    enable = true; # services.greetd + cage も自動的に有効化される
    font = {
      package = pkgs.plemoljp-nf;
      name = "PlemolJP Console NF";
      size = 14;
    };
    settings = {
      appearance.greeting_msg = "hinotori";
    };
  };

  # niri.desktop (/run/current-system/sw/share/wayland-sessions) を regreet の
  # セッション一覧に出すために必須。これがないと regreet がセッションを
  # 検出できず、niri-session 経由 (systemd / graphical-session.target 統合) で
  # 起動できなくなる。
  environment.pathsToLink = [ "/share/wayland-sessions" ];

  # swaylock が PAM 認証できるようにする (HM から入った swaylock 本体には
  # NixOS ではこのサービス定義が必要。niri の ext-session-lock 対応)。
  security.pam.services.swaylock = { };

  # GNOME 削除後も XWayland アプリを使う
  programs.xwayland.enable = true;

  # xdg-desktop-portal (ファイルピッカー等の权限ダイアログ)。
  # Firefox で画面共有 (Meet/Zoom) したい場合は extraPortals に
  # pkgs.xdg-desktop-portal-gnome を追加すること (niri 独自の実装はない。
  # niri wiki "Screencasting" 推奨。GNOME デスクトップ自体は復活しない)。
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    # portal 1.17+ : インターフェース別に辞書順で実装を探す。当面は gtk を
    # フォールバックとして広く許可する。
    config.common.default = "*";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Docker
  virtualisation.docker = {
    enable = true;
    # 使用していないイメージ・コンテナを週次で自動クリーンアップ
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  # zsh をシステム側でも有効化 (PATH への nix ディレクトリ導入のため。
  # ユーザー設定は Home Manager の programs.zsh)
  programs.zsh.enable = true;

  # 日本語入力 (fcitx5 + Mozc)。niri は input-method-v2 をネイティブサポート
  # しているため、セッション内で fcitx5 が起動していれば動作する
  # (autostart は HM 側: home/programs/fcitx5.nix)。
  # IM 環境変数 (XMODIFIERS / GTK_IM_MODULE / QT_IM_MODULE) はこのモジュールが設定する。
  # ユーザー側の profile / mozc.conf / 学習辞書は Home Manager (home/programs/fcitx5.nix)。
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = [ pkgs.fcitx5-mozc ];
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Define a user account.
  users.users."yuro" = {
    isNormalUser = true;
    description = "SuperYuro";
    shell = pkgs.zsh; # ログインシェル (設定は Home Manager の programs.zsh)
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # flakes を有効化 (nix.conf はこの設定から生成される)
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  environment.systemPackages = with pkgs; [
    # niri 本体。/run/current-system の wayland-sessions に niri.desktop を
    # 露出し、regreet のセッション一覧に出すため systemPackages に置く。
    niri
    git
    wget
    # Docker Compose (V2)。`docker compose` / `docker-compose` 両方の名前での実行可。
    docker-compose
  ];

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = true;

  security.sudo.wheelNeedsPassword = false;

  system.stateVersion = "26.11";
}
