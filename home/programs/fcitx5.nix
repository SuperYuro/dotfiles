# fcitx5 / Mozc — ユーザー側の設定ファイル。
#
# fcitx5 本体・mozc アドオン・IM 環境変数 (GTK_IM_MODULE 等) は
# システム側の i18n.inputMethod (hosts/nixos/configuration.nix) で有効化する。
#
# セッション起動は xdg autostart (org.fcitx.Fcitx5.desktop) が担う。
# labwc は XDG autostart を自分で読む上、NixOS の programs.labwc が
# services.xserver.desktopManager.runXdgAutostartIfNone も有効化するため、
# ここで改めて systemd user service を定義する必要はない
# (二重起動した側は「既存インスタンスあり」で exit 0 する)。
# labwc も input-method-v2 をネイティブサポートしているため、fcitx5 が
# 起動していれば GTK/Qt/Wayland ネイティブアプリで日本語入力できる。
# XWayland アプリには XMODIFIERS (NixOS 側 env) 経由で連携する。
{
  xdg.configFile = {
    "fcitx5/profile".source = ../files/fcitx5/profile;
    "fcitx5/conf/mozc.conf".source = ../files/fcitx5/conf/mozc.conf;
    "fcitx5/conf/notifications.conf".source = ../files/fcitx5/conf/notifications.conf;

    # Mozc 学習ユーザー辞書
    "mozc/config1.db".source = ../files/mozc/config1.db;
  };
}
