# fzf — 旧 packages.nix の生 package 運用から Home Manager モジュールへ移行。
#
#   - シェル統合はモジュール既定 (enable と同時に有効) で zsh / fish に
#     キーバインドを注入する:
#       Ctrl+R 履歴検索 / Ctrl+T ファイルパス挿入 / Alt+C cd
#     (fish は fzf 同梱の key-bindings.fish を source。0.68 以降は source
#      時点で自動バインドされ、Tab 補完も fzf 経由になる)。
#   - 配色は catppuccin.fzf へ委譲 (theme.nix)。旧 packages.nix の
#     手書き FZF_DEFAULT_OPTS (frappe) は削除済み。
#   - layout = reverse は ghq-tmux 関数が呼び出し時に --layout=reverse を
#     渡すため、グローバル (settings) ではあえて設定しない。
{
  programs.fzf = {
    enable = true;
  };
}
