# Alacritty — 設定は files/alacritty/alacritty.toml をパースして使用 (Catppuccin Latte)。
#
# 旧設定の [terminal.shell] = /opt/local/bin/fish は macOS 用の绝对パスのため除去。
# デフォルト (ログインシェル = zsh) を使う。
let
  base = builtins.fromTOML (builtins.readFile ../files/alacritty/alacritty.toml);
in
{
  programs.alacritty = {
    enable = true;

    settings = base // {
      terminal = builtins.removeAttrs (base.terminal or { }) [ "shell" ];
    };
  };
}
