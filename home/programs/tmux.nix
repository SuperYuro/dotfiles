# tmux — 旧 dotfiles-old/config/config/tmux/tmux.conf を Home Manager へ変換。
{
  programs.tmux = {
    enable = true;

    prefix = "C-x";
    mouse = true;
    escapeTime = 1;
    historyLimit = 50000;
    baseIndex = 1;
    focusEvents = true;
    terminal = "tmux-256color";
    sensibleOnTop = false; # 旧設定のみで構成する

    extraConfig = ''
      # シェル (zsh / fish の設定で TMUX_SHELL を export している)
      set -g default-shell "''${TMUX_SHELL}"

      # ウィンドウ・ペインの番号を閉じたら詰める
      set -g renumber-windows on

      # 端末のタイトルにペインのタイトルを表示
      set -g set-titles on
      set -g set-titles-string '#T'

      # 端末機能: True color / 下線スタイル / 修飾キー付き入力
      set -as terminal-features ",*:RGB,*:usstyle,*:extkeys"

      # ============================================================================
      # Claude Code 向け
      # ============================================================================

      # Shift+Enter などの修飾キー付き入力をアプリに渡す (Claude Code の改行入力)
      set -s extended-keys on
      set -s extended-keys-format csi-u

      # 通知 (OSC 9/777) などのエスケープシーケンスを外側の端末へ通す
      set -g allow-passthrough on

      # OSC 52 でシステムのクリップボードにコピーできるようにする
      set -s set-clipboard on

      # ============================================================================
      # キーバインド
      # ============================================================================

      # 分割 (現在のディレクトリを引き継ぐ)
      bind-key v split-window -h -c "#{pane_current_path}"
      bind-key - split-window -v -c "#{pane_current_path}"

      # ペイン移動 (Vim 風)
      bind-key h select-pane -L
      bind-key j select-pane -D
      bind-key k select-pane -U
      bind-key l select-pane -R

      # 設定の再読み込み
      bind-key r source-file ~/.config/tmux/tmux.conf \; display-message "Reloaded tmux.conf"

      # ============================================================================
      # 見た目 (Catppuccin Frappe。latte 版と同じ役割の色へ置換:
      # text #c6d0f5 / mantle #292c3c / overlay0 #737994 / blue #8caaee / peach #ef9f76)
      # ============================================================================

      set -g mode-style "fg=#292c3c,bg=#c6d0f5"
      set -g message-style "fg=#292c3c,bg=#c6d0f5"
      set -g message-command-style "fg=#292c3c,bg=#c6d0f5"
      set -g pane-border-style "fg=#c6d0f5"
      set -g pane-active-border-style "fg=#8caaee"

      # ペインのタイトル: 上の枠線に番号とタイトルを表示 (アクティブなペインは青・太字)
      set -g pane-border-status top
      set -g pane-border-format "#{?pane_active,#[fg=#8caaee#,bold],#[fg=#737994]} #{pane_index} #{pane_title} "

      # ステータスバー: 背景なし・文字色のみ
      #   左: セッション名 (プレフィックス入力中はオレンジ)
      #   中央: ウィンドウ一覧 (現在のウィンドウは青・太字)
      #   右: ホスト名
      set -g status on
      set -g status-position bottom
      set -g status-justify centre
      set -g status-style "fg=#737994,bg=default"
      set -g status-left-length 50
      set -g status-right-length 50
      set -g status-left "#{?client_prefix,#[fg=#ef9f76],#[fg=#8caaee]}#[bold][ #S ]"
      set -g status-right "[ #H ]"

      setw -g window-status-separator "  "
      setw -g window-status-style "fg=#737994"
      setw -g window-status-current-style "fg=#8caaee,bold"
      setw -g window-status-activity-style "fg=#c6d0f5,underscore"
      setw -g window-status-format "#I #W"
      setw -g window-status-current-format "#I #W"
    '';
  };
}
