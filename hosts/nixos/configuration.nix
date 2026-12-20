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

  # ---- Wayland デスクトップ: labwc + greetd/regreet ----
  # GNOME/GDM → niri (スクロールタイル型) → labwc (スタッキング / オーバーラップ型) と移行。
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

  # ---- labwc (スタッキング型 Wayland コンポジタ) ----
  # programs.labwc モジュールが以下をまとめて有効化する:
  #   - environment.systemPackages = [ labwc ] (labwc.desktop を
  #     /run/current-system/sw/share/wayland-sessions に露出 → regreet の
  #     セッション一覧に出る)
  #   - security.pam.services.swaylock / polkit / dconf / xwayland /
  #     services.graphical-desktop
  #   - xdg-desktop-portal-wlr + wlroots 環境向け portal 設定 (wlr, gtk)
  #   - services.xserver.desktopManager.runXdgAutostartIfNone (WM 単体セッション
  #     でも /etc/xdg/autostart を実行 — labwc 自体も XDG autostart を読む)
  # labwc は起動時に graphical-session.target を自力で有効化し、dbus の
  # activation environment も更新する (niri での niri-session 相当の wrapper 不要)。
  programs.labwc.enable = true;

  # wayland-sessions を regreet から検出させるために必須 (niri 時代から継続)。
  environment.pathsToLink = [ "/share/wayland-sessions" ];

  # swaylock の PAM 認証 (programs.labwc 側でも有効化されるが、依存を明示するため
  # 残しておく。二重指定は無害)。
  security.pam.services.swaylock = { };

  # GNOME 削除後も XWayland アプリを使う
  programs.xwayland.enable = true;

  # xdg-desktop-portal (ファイルピッカー等の权限ダイアログ)。
  # labwc では ScreenCapture / Screenshot は wlr ポータル (xdg-desktop-portal-wlr,
  # programs.labwc が有効化) が担う。labwc パッケージ同梱の labwc-portals.conf
  # (default=wlr;*) が labwc 環境で優先されるため、
  # niri 時代に検討した xdg-desktop-portal-gnome は不要。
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

  # 日本語入力 (fcitx5 + Mozc)。labwc も input-method-v2 をネイティブサポート
  # しているため、セッション内で fcitx5 が起動していれば動作する
  # (autostart は labwc 本体 + runXdgAutostartIfNone が処理する)。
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
    # labwc 本体は programs.labwc.enable (上記) が入れる。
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
