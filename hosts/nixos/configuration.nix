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

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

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

  # 日本語入力 (fcitx5 + Mozc)。デスクトップ環境 (GNOME) は変更しない。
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
