# Catppuccin Frappe — 環境全体の配色統一 (flake: github:catppuccin/nix)
#
# flake.nix の catppuccin input から HM モジュールを import している
# (home-manager.users.yuro.imports)。ここでは flavor とポートの on/off だけ宣言する。
#
# 分担:
#   - この flake の公式モジュールでテーマ生成するアプリ
#       alacritty / bat / btop / cursors / delta / fish / foot / fuzzel /
#       GTK アイコン / lazygit / lsd / mako / starship / swaylock
#     → 各アプリ側の raw な色指定 (latte 版) は削除済み。色はこの flake 由来。
#   - 公式モジュールがない / 独自デザインを維持するアプリ
#       tmux / waybar (自作 style.css) / labwc (自作 themerc) / fzf /
#       zsh (autosuggest) / emacs / NixVim
#     → 各設定ファイルで Latte → Frappe の同名パレット色へ手動置換している
#       (base #303446, text #c6d0f5, overlay0 #737994, blue #8caaee,
#        mauve #ca9ee6, red #e78284, peach #ef9f76, lavender #babbf1 …)。
#
# 既定値 (autoEnable = catppuccin.enable) を明示してから、不要ポートを false で
# 止めている。無効化には生成物との競合 / 適用順序の理由があるためコメント参照。
{
  catppuccin = {
    enable = true;
    autoEnable = true; # 将来の仕様変更 (enable と分離) に備えて明示
    flavor = "frappe";
    # accent は既定の mauve のまま (waybar / labwc / fuzzel 等の既定アクセントと一致)

    # ---- 色を委譲しているポート ----
    alacritty.enable = true; # settings.general.import へ catppuccin-frappe.toml を mkBefore
    bat.enable = true; # "Catppuccin Frappe" テーマ導入 + config.theme 設定
    btop.enable = true; # btop/themes/catppuccin_frappe.theme を配置し color_theme も設定
    cursors.enable = true; # home.pointerCursor = catppuccin-frappe-mauve-cursors
    delta.enable = true; # features = catppuccin-frappe + [delta "catppuccin-frappe"] を git include
    fish.enable = true; # fish/themes へ frappe テーマ配置 + shellInit で theme choose
    foot.enable = true; # main.include = catppuccin-frappe.ini (公式 port)
    fuzzel.enable = true; # main.include で frappe 配色
    gtk.icon.enable = true; # Papirus (catppuccin-papirus-folders frappe/mauve, Dark 系)
    lazygit.enable = true; # LG_CONFIG_FILE で公式 frappe/mauve テーマを後読み
    lsd.enable = true; # lsd/colors.yaml (frappe) + color.theme = custom
    mako.enable = true; # settings.include で公式テーマ (urgency 上書きは mako.nix 側に残す)
    starship.enable = true; # palette = catppuccin_frappe (toml 側の named color が変換される)
    swaylock.enable = true; # programs.swaylock.settings を公式 frappe.conf で差し替え

    # ---- 無効化 (理由あり) ----
    waybar.enable = false; # 自作 style.css を使用。prependImport は文字列 style 前提で path と相性が悪い
    tmux.enable = false; # 自作ステータスバー。有効化すると tmq (catppuccin/tmux) プラグインが入る
    nvim.enable = false; # Neovim は NixVim 側 (nixvim/ui.nix colorschemes.catppuccin) で管理
    fcitx5.enable = false; # fcitx5 は NixOS 側 i18n.inputMethod の package で動くため HM から差し替え不可
    zsh-syntax-highlighting.enable = false; # source 順序 (950) が HM の z-s-h 読込より早く無効化され得る
    fzf.enable = false; # programs.fzf ではなく生 package。FZF_DEFAULT_OPTS は packages.nix で frappe 化
  };

  # catppuccin.cursors は home.pointerCursor の name/package しか設定せず、
  # この HM リビジョンでは enable 明示警告が出るため補う
  # (XCURSOR_THEME は labwc/environment 側で同じテーマ名を指定済み)。
  home.pointerCursor.enable = true;

  # catppuccin.gtk.icon は gtk.iconTheme を設定するだけで、HM 側の gtk モジュールは
  # gtk.enable = true のときだけ settings.ini 生成 + アイコンパッケージを
  # home.packages に加える (有効化しないと Papirus-Dark が参照されない)。
  # frappe は dark なので colorScheme も dark (GTK アプリの prefers-color-scheme)。
  gtk = {
    enable = true;
    colorScheme = "dark";
  };
}
