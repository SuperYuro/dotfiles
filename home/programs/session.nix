# セッション常駐サービス — ロック / 自動電源管理 / クリップボード履歴 /
# 壁紙 / polkit / tray アプレット / ユーティリティスクリプト
#
# labwc は起動時に自力で graphical-session.target を有効化し、dbus の activation
# environment も更新する (Wayland 単体 WM では珍しく systemd 統合内蔵)。
# ここでのサービスはすべてその target に紐付く。
{ pkgs, ... }:
{
  # ---- 環境変数 ----
  # pi の web_search (pi-skills 拡張 searxng-search) が参照するエンドポイント。
  # システム側 hosts/nixos/searx.nix の待ち受け (127.0.0.1:8080) と一致させる。
  home.sessionVariables.SEARXNG_URL = "http://127.0.0.1:8080";

  # ---- swaylock ----
  # PAM 認証にはシステム側の security.pam.services.swaylock が必要
  # (hosts/nixos/configuration.nix で設定済み)。
  # キーボード入力の見た目は catppuccin-latte、背景は dark のマーカー盤。
  programs.swaylock = {
    enable = true;
    settings = {
      color = "313244";
      "bs-hl-color" = "f5c2e7";
      "caps-lock-bs-hl-color" = "dc8a78";
      "caps-lock-key-hl-color" = "bcc0cc";
      "key-hl-color" = "8839EF";
      "ring-color" = "9ca0b0";
      "ring-ver-color" = "8839EF";
      "ring-wrong-color" = "d20f39";
      "inside-color" = "31324400";
      "inside-ver-color" = "8839EF";
      "inside-wrong-color" = "d20f39";
      "line-color" = "6c6f85";
      "text-color" = "cdd0de";
      "separator-color" = "6c6f85";
      "show-failed-attempts" = true;
      "indicator-idle-visible" = true;
    };
  };

  # ---- swayidle: 5 分放置でロック、10 分でモニター電源 OFF ----
  # labwc の ext-idle-notify / ext-session-lock に対応。
  # モニター電源は labwc が wlr-output-power-management-v1 を実装しており、
  # そのクライアント wlopm で ON/OFF する (rc.xml の W-S-p も同じ)。
  systemd.user.services.swayidle = {
    Unit = {
      Description = "Idle manager (swayidle) — lock & DPMS for labwc";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = ''
        ${pkgs.swayidle}/bin/swayidle -w \
          timeout 300 '${pkgs.swaylock}/bin/swaylock -f' \
          timeout 600 'monitor-power off' \
          resume 'monitor-power on' \
          before-sleep '${pkgs.swaylock}/bin/swaylock -f'
      '';
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- cliphist: クリップボード履歴 (wl-clipboard 連携) ----
  # 履歴ピッカーは labwc の C-A-v (scripts/clipboard-picker)。
  # cliphist 0.7 には `daemon` サブコマンドがない (store|list|decode|…)
  # ため、公式ドキュメント通り wl-paste --watch でストアを起動する。
  systemd.user.services.cliphist = {
    Unit = {
      Description = "Clipboard history store (cliphist via wl-paste --watch)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --watch ${pkgs.cliphist}/bin/cliphist store";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- 壁紙 (swaybg, 単色) ----
  # 画像に切り替える場合: ExecStart = swaybg -i /path/to/img.png -m fill
  systemd.user.services.swaybg = {
    Unit = {
      Description = "Wallpaper (swaybg)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.swaybg}/bin/swaybg -c '#eff1f5'";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- polkit 認証エージェント (ネットワーク接続変更等のパスワードダイアログ) ----
  systemd.user.services.polkit-gnome = {
    Unit = {
      Description = "polkit authentication agent (polkit-gnome)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- パッケージ同梱の xdg autostart を無効化 ----
  # nm-applet / blueman の各パッケージは自前の *.desktop を同梱しており、
  # home.packages に入れるとユーザープロファイル (/etc/profiles/.../etc/xdg/
  # autostart) 経由でセッションの xdg-desktop-autostart に拾われてしまう。
  # (ly + labwc では xdg-desktop-autostart.target が起動されないので実際には
  # 拾われないが、DE/X11 セッションに戻った場合に備えて殺しておく)。
  # 特に nm-applet は autostart 版 (素モード, SNI 登録なしでトレイに出ない)
  # が GtkApplication のユニーク名を握るため、下の --indicator サービスが
  # 「セカンダリインスタンス」として毎回 exit 0 する。
  # → Hidden=true の override で autostart 側を殺ぎ、サービス側に統一する。
  xdg.configFile."autostart/nm-applet.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=nm-applet
    Hidden=true
  '';
  xdg.configFile."autostart/blueman.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=blueman
    Hidden=true
  '';

  # ---- tray アプレット ----
  # nm-applet --indicator は tray (StatusNotifier host = waybar) がないと
  # 即正常終了してしまうため、waybar の後に起動する。
  systemd.user.services.nm-applet = {
    Unit = {
      Description = "NetworkManager tray applet";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" "waybar.service" ];
      Wants = [ "waybar.service" ];
    };
    Service = {
      # waybar の StatusNotifierWatcher 登録に数十 ms 勝てないと exit 0 で
      # 終わるため、正常終了でも再起動する (通常 1 リトライで着地)。
      ExecStart = "${pkgs.networkmanagerapplet}/bin/nm-applet --indicator";
      Restart = "always";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.blueman-applet = {
    Unit = {
      Description = "Bluetooth tray applet (blueman)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.blueman}/bin/blueman-applet";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- ユーティリティスクリプト (~/.local/bin に公開) ----
  home.file.".local/bin/screenshot" = {
    source = ../scripts/screenshot;
    executable = true;
  };
  home.file.".local/bin/clipboard-picker" = {
    source = ../scripts/clipboard-picker;
    executable = true;
  };
  home.file.".local/bin/monitor-power" = {
    source = ../scripts/monitor-power;
    executable = true;
  };
}
