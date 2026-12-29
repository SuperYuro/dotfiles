# mise — 言語ランタイム管理用。
#
# ランタイム (node / go / rust など) はグローバル宣言せず、プロジェクトごとの
# mise.toml / .tool-versions + direnv (programs/direnv.nix, 2.33+ は mise ネイティブ
# 対応) で必要になったときインストールする。`mise use` (グローバル付けない) や
# `mise x -s -- <cmd>` で都度指定も可。
#
# 旧構成で mise が入れていた CLI ツール (bat, neovim, fzf, tmux など) は
# Nix (home.packages / programs.*) へ移行済みなのでここでは管理しない。
#
# シェル統合はモジュール既定 (enable と同時に有効) で注入される:
#   zsh: eval "$(mise activate zsh)" / fish: mise activate fish | source
#   (生成済み確認済み。シェル側での余計な init は不要)。
{
  programs.mise = {
    enable = true;

    # `mise use --global` で追記できるよう、メインの設定ファイルは可変のままにする。
    # Home Manager の管理内容は conf.d/50-home-manager.toml に書き出される。
    mutableSettings = true;
  };
}
