# lsd — Catppuccin Latte カスタムカラーテーマ
#
# lsd モジュール既定のエイリアス (ls/la/lt/lla/llt) は使わず、
# 旧 dotfiles と同じエイリアスを shells 側で定義する。
{
  programs.lsd = {
    enable = true;
    enableBashIntegration = false;
    enableZshIntegration = false;
    enableFishIntegration = false;

    settings.color.theme = "custom";
    colors = ../files/lsd/colors.yaml;
  };
}
