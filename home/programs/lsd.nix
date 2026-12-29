# lsd — 配色 catppuccin-frappe は catppuccin.lsd モジュールが供給する
# lsd/colors.yaml (公式テーマ) と color.theme = "custom" を設定するため、
# 旧 files/lsd/colors.yaml (latte 自作) は削除済み (theme.nix 参照)。
#
# シェル統合 (モジュール既定 true) を有効にし、旧 dotfiles 側で自作定義していた
# ls 系エイリアスをモジュール既定へ置き換える:
#   ls = lsd / ll = lsd -l / la = lsd -A / lt = lsd --tree
#   lla = lsd -lA / llt = lsd -l --tree
#   (旧 la = ls -lha 相当の「長距離+全表示」は lla / llt が担う)
# ※ 統合はエイリアス注入のみで、補完は fpath (site-functions の _lsd) 経由。
#    l = ls -1a はモジュールに無いため home.shellAliases に残す。
{
  programs.lsd = {
    enable = true;
  };
}
