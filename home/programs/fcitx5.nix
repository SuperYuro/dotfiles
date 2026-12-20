# fcitx5 / Mozc — ユーザー側の設定ファイル。
#
# fcitx5 本体・mozc アドオン・IM 環境変数 (GTK_IM_MODULE 等) は
# システム側の i18n.inputMethod (hosts/nixos/configuration.nix) で有効化する。
#
# GDM 廃止により XDG autostart が効かなくなったため、セッション起動は
# 下の systemd user service (graphical-session.target = niri-session) で行う。
# niri は input-method-v2 をネイティブサポートしているため、fcitx5 が
# 起動していれば GTK/Qt/Wayland ネイティブアプリで日本語入力できる。
# XWayland アプリには XMODIFIERS (NixOS 側 env) 経由で連携する。
{ pkgs, ... }:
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
      ExecStart = "${pkgs.fcitx5}/bin/fcitx5";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
