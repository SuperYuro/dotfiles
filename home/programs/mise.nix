# mise — 言語ランタイム管理用 (node / go / rust)。
#
# 旧構成で mise が入れていた CLI ツール (bat, neovim, fzf, tmux など) は
# Nix (home.packages / programs.*) へ移行済みなのでここでは管理しない。
{
  programs.mise = {
    enable = true;

    # `mise use --global` で追記できるよう、メインの設定ファイルは可変のままにする。
    # Home Manager の管理内容は conf.d/50-home-manager.toml に書き出される。
    mutableSettings = true;

    globalConfig = {
      tools = {
        node = "lts";
        go = "latest";
        rust = "latest";
        "cargo:tree-sitter-cli" = "latest";
      };

      env = {
        DISABLE_AUTOUPDATER = "1";
      };
    };
  };
}
