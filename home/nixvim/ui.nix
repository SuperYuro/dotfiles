# テーマ & エディタ装飾 — 旧 after/plugin/{colorscheme,ui,incline}.lua
{
  pkgs,
  lib,
  ...
}:
{
  colorscheme = "catppuccin";

  colorschemes.catppuccin = {
    enable = true;
    # settings は freeform。旧 after/plugin/colorscheme.lua の設定をそのまま渡す
    # (flavour は環境統一のため frappe。flake の catppuccin.nvim は使わず
    #  NixVim 側で管理 — theme.nix の catppuccin.nvim.enable = false 参照)
    settings = {
      flavour = "frappe";
      float = {
        transparent = false;
        solid = true;
      };
      styles = {
        comments = [ "italic" ];
        conditionals = [ ];
        loops = [ ];
        functions = [ "bold" "italic" ];
        keywords = [ "bold" ];
        strings = [ ];
        variables = [ "italic" ];
        numbers = [ ];
        booleans = [ ];
        properties = [ ];
        types = [ ];
        operators = [ ];
      };
      lsp_styles = {
        virtual_text = {
          errors = [ "italic" ];
          hints = [ "italic" ];
          warnings = [ "italic" ];
          information = [ "italic" ];
          ok = [ "italic" ];
        };
        underlines = {
          errors = [ "undercurl" ];
          hints = [ "undercurl" ];
          warnings = [ "undercurl" ];
          information = [ "undercurl" ];
          ok = [ "undercurl" ];
        };
        inlay_hints.background = true;
      };
      auto_integrations = true;
    };
  };

  # タブライン / telescope 等のアイコン表示に必要 (statusline.nix の fmt で使用)
  plugins.web-devicons.enable = true;

  plugins.indent-blankline.enable = true;
  plugins.rainbow-delimiters.enable = true;
  plugins.todo-comments.enable = true;
  plugins.which-key.enable = true;

  # nixvim モジュールが存在しないプラグイン (設定は setup 呼び出しのみ)
  extraPlugins = with pkgs.vimPlugins; [
    # 右端スクロールバー (旧 nvim-scrollbar)
    nvim-scrollbar
    # / 検索の位置表示 (旧構成でも setup なし = 他プラグイン連携用)
    nvim-hlslens
    # 各ウィンドウ上部にファイル名・diagnostics・git diff を表示
    incline-nvim
  ];

  extraConfigLua = ''
    require("scrollbar").setup({})

    -- incline: 自作 render は廃止し、内蔵 render (ファイル名 + diagnostics +
    -- git diff 件数) を使用。旧 after/plugin/incline.lua のレイアウト設定のみ引き継ぐ
    require("incline").setup({
      hide = {
        cursorline = true,
        focused_win = false,
        only_win = false,
      },
      window = {
        padding = 0,
        margin = { horizontal = 0, vertical = 1 },
        overlap = {
          winbar = true,
        },
      },
    })
  '';
}
