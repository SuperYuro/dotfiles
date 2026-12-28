# labwc (スタッキング / オーバーラップ型 Wayland コンポジタ) — ユーザー設定
#
# Home Manager に programs.labwc モジュールは存在しないため (niri と同じ状況)、
# 設定ファイルは xdg.configFile / xdg.dataFile で symlink する (本 repo の
# files/ 方式に従う)。
#
# labwc 本体 (labwc / labwc.desktop) と、それを取り巻く既定 (swaylock PAM、
# xdg-desktop-portal-wlr、runXdgAutostartIfNone 等) は NixOS 側の
# programs.labwc で有効化 (hosts/nixos/configuration.nix 参照)。
#
# バー (waybar wlr/taskbar + wlr/workspaces) / 通知 (mako) / ランチャー (fuzzel) /
# ロック (swaylock+swayidle) / 壁紙 (swaybg) / クリップボード (cliphist) は
# 既存の programs/*.nix がそのまま graphical-session.target 経由で起動する。
{
  xdg.configFile = {
    "labwc/rc.xml".source = ../files/labwc/rc.xml;
    "labwc/menu.xml".source = ../files/labwc/menu.xml;
    "labwc/environment".source = ../files/labwc/environment;
  };

  # Openbox 互換テーマ (labwc-theme(5))。rc.xml の <theme><name> と一致させる。
  # 配色は Catppuccin Frappe (手書き themerc。catppuccin/nix に labwc モジュールは
  # ないため frappe パレット色へ直接置き換え。theme.nix 参照)。
  xdg.dataFile."themes/Catppuccin-Frappe/openbox-3/themerc".source =
    ../files/labwc/themes/Catppuccin-Frappe/openbox-3/themerc;
}
