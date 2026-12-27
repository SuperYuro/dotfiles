# fcitx5 / Mozc — ユーザー側の設定ファイル。
#
# fcitx5 本体・mozc アドオン・IM 環境変数 (GTK_IM_MODULE 等) は
# システム側の i18n.inputMethod (hosts/nixos/configuration.nix) で有効化する。
#
# セッション起動は下の systemd user service が担う。
# i18n.inputMethod はパッケージ同梱の XDG autostart
# (org.fcitx.Fcitx5.desktop → /run/current-system/sw/etc/xdg/autostart.
# /etc/xdg/autostart は environment.etc 由来のものだけなので存在しない) を
# 提供するだけだが、ly + labwc セッションではそれを起動するものがいない:
#   - labwc は XDG autostart の desktop ファイルを読まない
#     (labwc の autostart は独自シェルスクリプトで、graphical-session.target
#      を起動するだけ。xdg-desktop-autostart.target は起動しない)。
#   - runXdgAutostartIfNone の xdg-autostart-if-no-desktop-manager.target は
#     X11 の desktopManager セッションでしか実行されない。
# → systemd-xdg-autostart-generator が app-org.fcitx.Fcitx5@autostart.service
#   を生成しても親ターゲットが起動しないため、結果として fcitx5 は起動しなかった。
# labwc は input-method-v2 をネイティブサポートしているため、fcitx5 が
# 起動していれば GTK/Qt/Wayland ネイティブアプリで日本語入力できる。
# XWayland アプリには XMODIFIERS (NixOS 側 env) 経由で連携する。
{ pkgs, ... }:
let
  # NixOS 側 i18n.inputMethod.fcitx5 が使う derivation
  # (qt6Packages.fcitx5-with-addons + addons = [ fcitx5-mozc ]) と同一。
  # mozc 込みの単一ラッパーバイナリを指すようにする。
  fcitx5-pkg = pkgs.qt6Packages.fcitx5-with-addons.override {
    addons = [ pkgs.fcitx5-mozc ];
  };

  # labwc の Wayland ソケット出現待ち (最大 20 秒)。
  # labwc は graphical-session.target を Wayland ソケット生成前に到達させる
  # ため、target 起動のサービスはソケットを待たずに走り得る。
  # インライン bash だと systemd が Exec 行の $(…) や ${VAR:-…} を
  # 先に展開してしまうので、スクリプト化している。
  waitForWaylandSocket = pkgs.writeShellScript "wait-wayland-socket" ''
    runtime="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    display="''${WAYLAND_DISPLAY:-wayland-0}"
    for _ in $(seq 1 200); do
      [ -S "$runtime/$display" ] && exit 0
      sleep 0.1
    done
    exit 0
  '';
in
{
  xdg.configFile = {
    "fcitx5/profile".source = ../files/fcitx5/profile;
    "fcitx5/conf/mozc.conf".source = ../files/fcitx5/conf/mozc.conf;
    "fcitx5/conf/notifications.conf".source = ../files/fcitx5/conf/notifications.conf;

    # Mozc 学習ユーザー辞書
    "mozc/config1.db".source = ../files/mozc/config1.db;
  };

  systemd.user.services.fcitx5 = {
    Unit = {
      Description = "fcitx5 input method framework";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      # foot で日本語入力できなかった原因:
      # labwc は graphical-session.target を自分の初期化途中 (Wayland ソケット
      # wayland-0 を作る前) で到達させるため、このサービスが即起動しても
      # wayland アドオンが "Failed to open wayland connection" で諦める。
      # fcitx5 本体は exit せずに動き続けるので Restart=on-failure も効かず、
      # waylandim (input-method-v2 の IM) が_compositor に登録されないままになる。
      # GTK/Qt アプリは GTK_IM_MODULE/QT_IM_MODULE → D-Bus frontend で繋がるため
      # 症状が出ず、text-input-v3 を使う foot だけ日本語入力不可に見えていた。
      # → ExecStartPre で Wayland ソケットの出現を待つ (最大 20 秒)。
      ExecStartPre = "${waitForWaylandSocket}";
      ExecStart = "${fcitx5-pkg}/bin/fcitx5";
      Restart = "on-failure";
    };
    # 万一 xdg-desktop-autostart.target が起動して二重起動になっても、
    # 後の getInstance は「既存インスタンスあり」で exit 0 する。
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
