# lsd — 配色 catppuccin-frappe は catppuccin.lsd モジュールが供給する
# lsd/colors.yaml (公式テーマ) と color.theme = "custom" を設定するため、
# 旧 files/lsd/colors.yaml (latte 自作) は削除済み (theme.nix 参照)。
#
# lsd モジュール既定のエイリアス (ls/la/lt/lla/llt) は使わず、
# 旧 dotfiles と同じエイリアスを shells 側で定義する。
{
  programs.lsd = {
    enable = true;
    enableBashIntegration = false;
    enableZshIntegration = false;
    enableFishIntegration = false;
  };
}
