# NixOS システム設定 (このリポジトリが唯一の真実)
{ config, lib, pkgs, ... }:

{
  imports = [
    # インストーラが生成したハードウェア設定。
    # 再スキャン時は: sudo nixos-generate-config --no-filesystems && sudo cp /etc/nixos/hardware-configuration.nix <このリポジトリ>/hosts/nixos/
    #   (--no-filesystems: fileSystems は disko 側が供給するため重複定義を防ぐ)
    ./hardware-configuration.nix
    # パーティション / ファイルシステム定義 (disko)。
    # インストール時のフォーマット手順は MIGRATION.md 参照。
    ./disko.nix
    # impermanence: 起動のたびに / をリセットし、宣言した状態のみ /persistent に永続化。
    # 段階導入中 (wipe は未有効)。手順は MIGRATION.md「impermanence 有効化」参照。
    ./impermanence.nix
    # SearXNG (メタ検索エンジン、localhost:8080 のみ) + キャッシュ用ローカル Redis。
    ./searx.nix
  ];

  # btrfs (/ ・/home・/nix・/var/log・/var/lib/docker サブボリューム) をマウント可能に
  boot.supportedFilesystems = [ "btrfs" ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # ---- パフォーマンス調整 ----
  # zram: スワップパーティションなし (disko) でも RAM 圧縮スワップで spike を吸収。
  # 動機: llama.cpp server が常時 ~83GiB RSS を使い、MemFree が 1GiB 割れまで
  # 詰まることがある (spike 時の OOM kill 防止)。サイズは zram-generator 自動
  # (既定: RAM/4 ≈ 32GiB)。圧縮は zstd (9950X なら CPU コストは無視できる程度で
  # lzo-rle より高圧縮)。
  # 注意: switch 時の再起動はユニット側でスキップ (restartIfChanged=false)。設定
  # 変更の反映は再起動時に。
  # zram モジュールは組み込みでなく .ko のため、generator 実行前にロード済みと
  # なるよう明示的に指定 (/dev/zram0 が無いと setup が "Device zram0 not found" で失敗)。
  boot.kernelModules = [ "zram" ];
  # セクション名はデバイス名そのまま ([zram0]) が必要 ([zram] は "Ignoring
  # section" で無視され、setup が "Device zram0 not found" で失敗する)。
  # zram-size 未指定の既定は min(ram/2, 4096MB) で小さいため明示 (128GiB -> 16GiB)。
  services.zram-generator = {
    enable = true;
    settings.zram0 = {
      compression-algorithm = "zstd";
      zram-size = "ram / 8";
    };
  };

  # CPU power profile (amd-pstate EPP) を powerprofilesctl で制御可能に。
  # 既定プロファイルは balanced。恒久 performance は `powerprofilesctl set performance`
  # (プロファイル選択は HW/ランタイム状態なので宣言しない)。TLP/auto-cpufreq は
  # 未導入のため衝突なし。
  services.power-profiles-daemon.enable = true;

  # NMI watchdog 無効化 (perf で使わない限り不要な割り込み overhead を削減)。
  boot.kernel.sysctl."kernel.nmi_watchdog" = 0;

  # journald 上限 (@log サブボリュームの肥大防止: 既定は FS サイズ比 15% で
  # 2TB だと数百 GB まで許容されてしまう)。26.11 では extraConfig 廃止に伴い
  # journald.conf を構造化設定する settings.Journal を使う。
  services.journald.settings.Journal.SystemMaxUse = "2G";

  # 起動時間短縮: network-online.target への待ち (+2.9s 実測、critical-chain の
  # docker -> multi-user -> graphical を阻塞) を廃止。NM 自体は起動後すぐ使える
  # ため、docker / resolved / SearXNG 等は待たなくても動作する。
  # 注意: 26.11 では networking.networkmanager.wait-online オプションが廃止され、
  # networkmanager.nix が wantedBy を無条件設定するため mkForce で .wants を外す
  # (ユニット自体は nm-online 用に残る)。
  systemd.services.NetworkManager-wait-online.wantedBy = lib.mkForce [ ];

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

  # ---- Wayland デスクトップ: labwc + ly ----
  # GNOME/GDM → niri + greetd/regreet → labwc + greetd/regreet → **ly** (TUI DM) と移行。
  # ly は greetd を使わない単体の display manager (services.greetd は無効化される)。
  #   - セッション一覧: sessionData (programs.labwc が登録する sessionPackages の
  #     labwc.desktop) を /etc/ly/config.ini の waylandsessions 経由で参照
  #   - PAM サービス "ly" / セッションラッパー (setup_cmd) はモジュール内蔵
  #   - tty1 固定。設定は services.displayManager.ly.settings (ini) から
  # GNOME に戻す場合 (ロールバック):
  #   1. 下記の services.displayManager.ly を削除/コメントアウト
  #   2. 以下を復活:
  #        services.displayManager.gdm.enable = true;
  #        services.desktopManager.gnome.enable = true;
  #   3. nixos-rebuild switch (詳細は MIGRATION.md)
  services.displayManager.ly = {
    enable = true;
    # X11 セッションは起動しない (XWayland は labwc 内で完結するため不要)
    x11Support = false;
  };

  # ---- labwc (スタッキング型 Wayland コンポジタ) ----
  # programs.labwc モジュールが以下をまとめて有効化する:
  #   - environment.systemPackages = [ labwc ] + services.displayManager.sessionPackages
  #     (labwc.desktop が greeter のセッション一覧に出る。
  #     ly は sessionData 経由で参照するため sessionPackages 側が本体)
  #   - sessionPackages は SDDM 等 DM 用だが、ly の /etc/ly/config.ini の
  #     waylandsessions も同じ sessionData ディレクトリを指す
  #   - security.pam.services.swaylock / polkit / dconf / xwayland /
  #     services.graphical-desktop
  #   - xdg-desktop-portal-wlr + wlroots 環境向け portal 設定 (wlr, gtk)
  #   - services.xserver.desktopManager.runXdgAutostartIfNone (WM 単体セッション
  #     でも /etc/xdg/autostart を実行 — labwc 自体も XDG autostart を読む)
  # labwc は起動時に graphical-session.target を自力で有効化し、dbus の
  # activation environment も更新する (niri での niri-session 相当の wrapper 不要)。
  programs.labwc.enable = true;

  # wayland-sessions をシステムプロファイルに露出 (greetd/regreet 時代の遺残。
  # ly は sessionData 参照なので必須ではないが、niri 環境へのロールバック時にも
  # 必要なので无害として維持)。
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
    # CapsLock と Ctrl を入れ替え (Wayland 側は home/files/labwc/environment の
    # XKB_DEFAULT_OPTIONS で別途指定)
    options = "ctrl:swapcaps";
  };

  # TTY / ly ログイン画面などのコンソールにも xkb 設定 (上記の入れ替え) を適用
  console.useXkbConfig = true;

  # Docker
  virtualisation.docker = {
    enable = true;
    # 使用していないイメージ・コンテナを週次で自動クリーンアップ
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  # データ置き場 (/var/lib/docker) は disko の @docker サブボリューム。
  # 起動時は local-fs.target 経由で順序付けされるが、nixos-rebuild switch
  # での初回有効化時にマウント前起動となるのを防ぐため明示的に順序付ける。
  # (マウントユニット名: /var/lib/docker -> var-lib-docker.mount)
  # (after のみ: ordering-only なので、マウントが存在しない環境でもエラーにならない)
  systemd.services.docker.after = [ "var-lib-docker.mount" ];

  # ---- libvirt / KVM (仮想マシン) ----
  # virsh / qemu / OVMF (UEFI ファームウェア) はこのモジュールが systemPackages に入れる。
  # デフォルト NAT ネットワークは下の libvirt-default-network で定義する。
  # libvirtd はソケットアクティベーション (virsh / virt-manager 初回接続で起動)。
  # libvirtd グループメンバーへの管理権限 (polkit: org.libvirt.unix.manage) もモジュール設定。
  virtualisation.libvirtd = {
    enable = true;
    # UEFI/TPM 必須ゲスト (Windows 11 等) 用のエミュレーション TPM。
    # vTPM の状態は /var/lib/libvirt/swtpm 配下 (impermanence 側の永続化対象に含む)。
    qemu.swtpm.enable = true;
  };

  # virt-manager GUI (qemu:///system 自動接続の設定も dconf に入る)。
  # SPICE/VNC 表示ウィンドウは XWayland 経由で labwc 上で動作 (programs.xwayland 有効済み)。
  programs.virt-manager.enable = true;

  # デフォルト NAT ネットワーク (virbr0 / 192.168.122.0/24)。
  # libvirtd の preStart が default.xml を /var/lib/libvirt/qemu/networks/ に
  # コピーするだけで、新規環境では「未定義・未起動」なので idempotent な
  # oneshot で定義 + 起動 + autostart を行う。定義自体は
  # /var/lib/libvirt/network/ に永続化され (impermanence 対象)、
  # 以降は libvirtd 起動時に autostart フラグで自動起動する。
  systemd.services.libvirt-default-network = {
    description = "Define and autostart the libvirt default NAT network";
    after = [ "libvirtd.service" ];
    requires = [ "libvirtd.service" ];
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.libvirt ];
    serviceConfig.Type = "oneshot";
    script = ''
      virsh net-info default >/dev/null 2>&1 \
        || virsh net-define /var/lib/libvirt/qemu/networks/default.xml
      # 既に active な場合の net-start はエラーになるため許容
      virsh net-start default || true
      virsh net-autostart default
    '';
  };

  # ---- PostgreSQL ----
  # データディレクトリ /var/lib/postgresql は disko の @postgres サブボリューム。
  # デフォルト (PG 18 / localhost:5432 / ピア認証中心)。DB・ロールの初期化はなし
  # (初回起動時に initdb のみ実行。以後は createuser / createdb で追加)。
  services.postgresql.enable = true;
  systemd.services.postgresql.after = [ "var-lib-postgresql.mount" ];

  # ---- Ollama ----
  # モデルデータ /var/lib/ollama は disko の @ollama サブボリューム。
  # GPU: AMD Radeon RX 9070 XT (gfx1201 / RDNA4) 向けに ROCm ビルドを明示。
  # 現行 ROCm は gfx1201 が公式サポート範囲のため rocmOverrideGfx は不要。
  # 待ち受けはデフォルトの 127.0.0.1:11434 (LAN 公開・ファイアウォール許可はしない)。
  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm;
    user = "ollama"; # 静的ユーザーを自動作成 (DynamicUser 無効化とセット)
  };
  # /var/lib/ollama は disko のマウントポイント。DynamicUser=true のままだと
  # systemd が public な /var/lib/ollama を /var/lib/private/ollama に
  # リネームしようとして EBUSY (status 238/STATE_DIRECTORY) で失敗するため、
  # 静的ユーザーで StateDirectory=ollama をそのまま /var/lib/ollama に使う。
  systemd.services.ollama.serviceConfig.DynamicUser = pkgs.lib.mkForce false;
  systemd.services.ollama.after = [ "var-lib-ollama.mount" ];
  # ReadWritePaths の /var/lib/ollama/models が存在しないと 226/NAMESPACE で失敗し、
  # root:root 755 のサブボリューム直下では ollama が書き込めないため、
  # tmpfiles でディレクトリと同所有者を宣言的に用意する。
  systemd.tmpfiles.rules = [
    "d /var/lib/ollama 0700 ollama ollama -"
    "d /var/lib/ollama/models 0700 ollama ollama -"
  ];

  # zsh をシステム側でも有効化 (PATH への nix ディレクトリ導入のため。
  # ユーザー設定は Home Manager の programs.zsh)
  programs.zsh.enable = true;

  # 非Nixビルドの動的リンク済みバイナリ (AppImage や手動配置のツール等) を
  # そのまま実行できるよう nix-ld を有効化。
  # 不足ライブラリが出たら programs.nix-ld.libraries に pkgs.xxx を追加する。
  programs.nix-ld.enable = true;

  # 日本語入力 (fcitx5 + Mozc)。labwc も input-method-v2 をネイティブサポート
  # しているため、セッション内で fcitx5 が起動していれば動作する。
  # なお i18n.inputMethod が同梱する XDG autostart (org.fcitx.Fcitx5.desktop) は
  # ly + labwc (Wayland) セッションでは起動されないため
  # (labwc は desktop ファイルを読まず、runXdgAutostartIfNone は X11 セッションのみ)、
  # fcitx5 本体の起動は Home Manager の systemd user service が担う。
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
    # パスワードハッシュはマシン上のファイル (@persistent 側) に置き、毎 activation で
    # 読み直される (update-users-groups.pl は hashedPasswordFile を実行時に read_file)。
    # 型は nullOr str なので Nix store にコピーされず、リポジトリにはパス文字列のみが残る。
    # 初回のみ一度生成して配置する:
    #   mkpasswd -m sha-512  (または openssl passwd -6。どちらも $6$... 形式)
    #   → /persistent/etc/yuro-pass-hash に 0600 root:root で保存
    # ファイル欠如時はパスワードが "!" (ロック) になりログイン不可になるため、
    # bootstrap 用の initialPassword はハッシュファイル配置済みにつき削除済み。
    hashedPasswordFile = "/persistent/etc/yuro-pass-hash";
    shell = pkgs.zsh; # ログインシェル (設定は Home Manager の programs.zsh)
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      # qemu:///system を root 無しで管理 (polkit 規則は libvirtd モジュールが入れる)。
      # 反映には再ログインが必要。
      "libvirtd"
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

  # GC: 30 日超の不要パスを週次で自動削除 (store 肥大防止)。
  # nix.optimise.auto = false のまま: auto-optimise-store はビルド毎に store
  # 全体をハッシュ照合するためビルドが遅くなる。間隔を空けて手動で
  # `nix store optimise` を実行する方が速い。
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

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
