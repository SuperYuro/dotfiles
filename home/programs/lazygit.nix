# lazygit — 旧 dotfiles-old/config/config/lazygit/config.yml。
# 配色 (theme) は catppuccin.lazygit モジュールが LG_CONFIG_FILE で公式
# frappe/mauve テーマを読み込むため、旧 latte 自作 theme は削除 (theme.nix 参照)。
{
  programs.lazygit = {
    enable = true;

    settings = {
      gui = {
        showIcons = true;
        nerdFontsVersion = "3";
        border = "single";
      };
    };
  };
}
