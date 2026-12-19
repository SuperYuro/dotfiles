# Starship — 設定は files/starship.toml をそのままパースして使用。
#
# 注: zsh は自作プロンプト (files/prompt.zsh) を使うため zsh 統合は無効。
# fish でのみ starship を初期化する (旧構成と同じ挙動)。
{
  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    enableZshIntegration = false;

    settings = builtins.removeAttrs (
      builtins.fromTOML (builtins.readFile ../files/starship.toml)
    ) [ "$schema" ];
  };
}
