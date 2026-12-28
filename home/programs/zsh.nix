# Zsh — 旧 dotfiles-old/config/config/zsh を Home Manager へ変換。
#
#   - 補完スクリプト (_gh / _uv / _mise) は Nix 提供のものを使うため不要
#     (enableCompletion + home.packages のパッケージが fpath に入る)。
#   - zsh-autosuggestions / zsh-syntax-highlighting は HM がインストールする
#     (旧 .zshrc の /usr/share 探索ハックは不要)。
#   - プロンプトは自作の files/prompt.zsh を使用 (starship は fish のみ)。
{ lib, pkgs, config, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    defaultKeymap = "emacs"; # fish 風のキーバインド (emacs)

    autosuggestion = {
      enable = true;
      # 補完候補のグレー (fish 風の淡い表示 / Catppuccin Frappe の overlay0)
      highlight = "fg=#737994";
    };

    syntaxHighlighting.enable = true;

    history = {
      path = "${config.home.homeDirectory}/.zsh_history";
      size = 50000;
      save = 50000;
      share = true; # share_history
      ignoreAllDups = true; # hist_ignore_all_dups
      ignoreSpace = true; # hist_ignore_space
    };

    setOptions = [
      "HIST_REDUCE_BLANKS"
      "AUTO_CD"
      "INTERACTIVE_COMMENTS"
      "NO_BEEP"
    ];

    sessionVariables = {
      # tmux の default-shell が参照する
      TMUX_SHELL = "${pkgs.zsh}/bin/zsh";
    };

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

      rl = "exec zsh";
      gl = "ghq-tmux";
      pyvenv = "goto-venv";
      lg = "lazygit";
    };

    initContent = lib.mkMerge [
      # compinit (order 570) より前に fpath を登録する
      (
        lib.mkOrder 560 ''
          # 自作関数 (ghq-tmux / open-tmux / goto-venv)
          fpath+=("${config.xdg.configHome}/zsh/functions")
          autoload -Uz "${config.xdg.configHome}/zsh/functions"/*(:t)

          # 保管済みの補完スクリプト (更新は home/scripts/update-zsh-completions)
          fpath+=("${config.xdg.configHome}/zsh/completions")
        ''
      )

      (
        lib.mkOrder 620 ''
          # ↑↓ で入力中の文字列から始まる履歴を検索 (fish と同じ挙動)
          autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
          zle -N up-line-or-beginning-search
          zle -N down-line-or-beginning-search
          bindkey '^[[A' up-line-or-beginning-search
          bindkey '^[[B' down-line-or-beginning-search
          bindkey '^P' up-line-or-beginning-search
          bindkey '^N' down-line-or-beginning-search

          zstyle ':completion:*' menu select
          zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
          zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
        ''
      )

      # syntax-highlighting (order 1200) より前に ZLE ウィジェットを定義する
      (
        lib.mkOrder 1000 ''
          # ============================================================================
          # 略語 (fish の abbr 相当)
          #   コマンド位置 (行頭 / | ; & の直後) で入力してスペースか Enter を押すと展開される
          #   Ctrl+Space で展開せずにスペースを入力
          # ============================================================================
          typeset -gA abbrs=(
              wcl 'wc -l'
              dp  'docker compose'
              da  'direnv allow'
          )

          _abbr_expand() {
              local word=''${LBUFFER##*[[:space:]|;&]}
              [[ -z $word || -z ''${abbrs[$word]} ]] && return
              local before=''${LBUFFER[1,$(( $#LBUFFER - $#word ))]}
              if [[ $before =~ '(^[[:space:]]*|[|;&][[:space:]]*)$' ]]; then
                  LBUFFER=''${before}''${abbrs[$word]}
              fi
          }
          _abbr_space() { _abbr_expand; zle self-insert }
          _abbr_enter() { _abbr_expand; zle accept-line }
          zle -N _abbr_space
          zle -N _abbr_enter
          bindkey ' ' _abbr_space
          bindkey '^M' _abbr_enter
          bindkey '^ ' magic-space
          bindkey -M isearch ' ' self-insert
        ''
      )

      # 自作プロンプト (starship 不要)
      (lib.mkOrder 1050 (builtins.readFile ../files/prompt.zsh))
    ];
  };

  # 自作 zsh 関数
  xdg.configFile = {
    "zsh/functions/ghq-tmux".source = ../files/zsh/functions/ghq-tmux;
    "zsh/functions/open-tmux".source = ../files/zsh/functions/open-tmux;
    "zsh/functions/goto-venv".source = ../files/zsh/functions/goto-venv;
  };
}
