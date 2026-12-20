# niri (スクロールタイル型 Wayland コンポジタ)
#
# Home Manager には programs.niri モジュールが存在しないため (upstream issue #7250)、
# 設定ファイルは xdg.configFile で symlink する (この repo の files/ 方式に従う)。
#
# niri 自体 (niri-session / niri.desktop) はシステム側の environment.systemPackages
# でインストールしている — regreet のセッション一覧に出すため。
# バー (waybar) / 通知 (mako) / ランチャー (fuzzel) / ロック (swaylock+swayidle) /
# 壁紙 (swaybg) / クリップボード (cliphist) は programs/waybar.nix 等々 を参照。
{
  xdg.configFile."niri/config.kdl".source = ../files/niri/config.kdl;
}
