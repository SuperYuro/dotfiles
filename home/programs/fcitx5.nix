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
      ExecStart = "${fcitx5-pkg}/bin/fcitx5";
      Restart = "on-failure";
    };
    # 万一 xdg-desktop-autostart.target が起動して二重起動になっても、
    # 後の getInstance は「既存インスタンスあり」で exit 0 する。
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
