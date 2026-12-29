# direnv — 旧 packages.nix の生 package 運用から Home Manager モジュールへ移行。
#
#   - 旧構成では zsh / fish のどちらにも direnv フックが無く、cd 時の自動
#     有効化が効いていなかった (da = direnv allow のアブブリベーションだけ
#     存在)。モジュール既定のシェル統合 (zsh / fish) でフックが自動注入され、
#     .envrc を置いたディレクトリへ cd すると自動で eval される。
#   - nix-direnv は flake.nix / shell.nix の再評価を ~/.local/share/direnv に
#     キャッシュして高速化する。
#   - zsh / fish の da アブブリベーションと git の .direnv 無視設定は維持。
{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
