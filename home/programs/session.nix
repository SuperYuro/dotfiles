# セッション常駐サービス — ロック / 自動電源管理 / クリップボード履歴 /
# 壁紙 / polkit / tray アプレット / ユーティリティスクリプト
#
# labwc は起動時に自力で graphical-session.target を有効化し、dbus の activation
# environment も更新する (Wayland 単体 WM では珍しく systemd 統合内蔵)。
# ここでのサービスはすべてその target に紐付く。
{ config, pkgs, ... }:
{
  # ---- 環境変数 ----
  # pi の web_search (pi-skills 拡張 searxng-search) が参照するエンドポイント。
  # システム側 hosts/nixos/searx.nix の待ち受け (127.0.0.1:8080) と一致させる。
  home.sessionVariables.SEARXNG_URL = "http://127.0.0.1:8080";

  # Firefox: 動画再生時のアイドル抑制に Wayland idle-inhibit プロトコルを強制使用。
  # 未指定だと Firefox は D-Bus 系 (org.freedesktop.ScreenSaver / portal の Inhibit)
  # を先に試す。labwc では wlr portal に Inhibit が無いため gtk portal に
  # フォールバックするが、その gtk portal は実際に何も抑制しないのに「成功」を
  # 返すため、Firefox は Wayland idle-inhibitor に到達せず、YouTube 再生中に
  # swayidle がロック発動してしまう (参考: labwc discussion #1503 /
  # Firefox widget/gtk/WakeLockListener.cpp の MOZ_WAKE_LOCK_TYPE)。
  # WaylandIdleInhibit を指定すると Firefox が自窓のサーフェースにインヒビタを
  # 作成し、labwc (src/idle.c) 経由で wlr_idle_notifier_v1 へ伝播 → 再生中は
  # 下記の swayidle タイマー (300s ロック / ロック後 +60s モニター OFF) がリセットされる。
  # 注意: この変数はプロセス起動時に読まれる。変更後はログインセッションの
  # 再作成 (ログアウト→ログイン) または新しいターミナルからの Firefox 再起動が
  # 必要。waybar 経由で起動した Firefox には届かない (waybar は
  # home.sessionVariables を持たない) ため、将来 waybar にランチャーを足す場合
  # は代替として xdg.portal の Inhibit=none (hosts/nixos/configuration.nix) を
  # 検討する。
  home.sessionVariables.MOZ_WAKE_LOCK_TYPE = "WaylandIdleInhibit";

  # ---- swaylock ----
  # PAM 認証にはシステム側の security.pam.services.swaylock が必要
  # (hosts/nixos/configuration.nix で設定済み)。
  # 配色は catppuccin.swaylock モジュールが公式 frappe.conf を丸ごと設定する
  # (theme.nix 参照)。frappe は dark なので背景 dark のマーカー盤の意図とも一致。
  # 公式設定にない挙動系のみここで上書きする。
  programs.swaylock = {
    enable = true;
    # 注意: swaylock 1.8.6 には DPMS 系オプションが無い。存在しないキーを
    # settings に入れると config が長いオプションとして解釈され、
    # 「unrecognized option」で swaylock が usage を出力して終了する (ロック自体が
    # 壊れる) ので、swaylock に無いキーは追加しないこと。
    settings = {
      "show-failed-attempts" = true;
      "indicator-idle-visible" = true;
    };
  };

  # ---- swayidle: 5 分放置でロック → さらに 60s (経過 360s) でモニター OFF ----
  # labwc の ext-idle-notify / ext-session-lock に対応。
  # 注意: swayidle の timeout は入れ子ではなく、すべて「無操作開始からの
  # 絶対経過時間」で ext-idle-notify に並列登録される (main.c の
  # enable_timeouts が各 timeout を個別に register する)。したがって
  # 「ロック (300s) 後 60s」は timeout 360 と書く。360 > 300 なので
  # タイマー由来のモニター OFF は常にロック中のみ。ロック前 (0-300s) は
  # モニターは消えない。
  # 復帰は resume (入力で monitor-power on。キーストロークは swaylock にも
  # 届くのでそのまま解錠される)。手動 OFF は rc.xml の W-S-p のまま。
  # monitor-power は ~/.local/bin の home.file スクリプト。swayidle のコマンド
  # は sh 経由で PATH 依存になるため、過去に「command not found」実績あり。
  # 絶対パスで書く。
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
          timeout 360 '${config.home.homeDirectory}/.local/bin/monitor-power off' \
            resume '${config.home.homeDirectory}/.local/bin/monitor-power on' \
          before-sleep '${pkgs.swaylock}/bin/swaylock -f'
      '';
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- cliphist: クリップボード履歴 (wl-clipboard 連携) ----
  # 履歴ピッカーは labwc の W-v (scripts/clipboard-picker)。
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
      ExecStart = "${pkgs.swaybg}/bin/swaybg -c '#303446'"; # Catppuccin Frappe base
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
  home.file.".local/bin/run" = {
    source = ../scripts/run;
    executable = true;
  };
}
