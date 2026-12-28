# Fish — 旧 dotfiles-old/config/config/fish を Home Manager へ変換。
#
#   - 補完 (pnpm / mise) は Nix パッケージ提供の vendor completions を使用。
#     proto はツール一覧から無くなっているため廃止。
#   - プロンプトは starship。fish 自体の配色 (構文色) は catppuccin.fish
#     モジュールが frappe テーマを配置し shellInit で theme choose するため、
#     旧 latte テーマファイルと手動 choose は削除済み (theme.nix 参照)。
#     switch 後、初回の fish 起動時に catppuccin-frappe へ UV が更新される。
{ pkgs, ... }:

{
  programs.fish = {
    enable = true;
    # generateCompletions (既定 true) によりインストール済みパッケージの
    # 補完が自動生成される。pnpm / mise は Nix 提供の補完も使える。

    shellAliases = {
      ls = "lsd";
      lt = "lsd --tree";
      cat = "bat";

      l = "ls -1a";
      ll = "ls -lh";
      la = "ls -lha";

      c = "cd";
      th = "touch";
      md = "mkdir";

      g = "git";
      v = "nvim";
      vt = "nvim -c :terminal";

      tm = "open-tmux";
      copy = "xsel --input --clipboard";

      rl = "exec fish";
      gl = "ghq-tmux";
      pyvenv = "goto-venv";
      lg = "lazygit";
    };

    shellAbbrs = {
      wcl = "wc -l";
      dp = "docker compose";
      da = "direnv allow";
    };

    functions = {
      open-tmux.body = ''
        if test (count $argv) -eq 0
            tmux new-session -A -s (basename (pwd))
        else
            tmux new-session -A -s $argv[1]
        end
      '';

      ghq-tmux.body = ''
        set -l repository (ghq root)/(ghq list | fzf --layout=reverse)

        if test -z "$repository"
            return 0
        end

        set -l session_name (basename $repository)

        # 新しいセッションを作成（作業ディレクトリを指定）
        tmux new-session -A -s $session_name -c $repository
      '';

      goto-venv.body = ''
        set -l venv_dirs ".venv" venv

        for dir in $venv_dirs
            if test -e "$dir/bin/activate.fish"
                # 仮想環境をアクティブにする
                source "$dir/bin/activate.fish"

                # 新しいシェルインスタンスを開始
                fish

                # シェルインスタンスが終了したら仮想環境を終了する
                deactivate
                return 0
            end
        end

        echo "No venv script files are found."
        return 1
      '';
    };

    interactiveShellInit = ''
      set -x EDITOR nvim
      set -x TMUX_SHELL (command -v fish)

      # starship 自体は programs.starship.enableFishIntegration が初期化する
      # (テーマ choose は catppuccin.fish の shellInit が担う)
    '';
  };
}
