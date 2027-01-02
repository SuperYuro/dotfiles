# LSP・フォーマッタ — 旧 after/plugin/{lsp,conform}.lua
#
# Mason は廃止し、サーバー/フォーマッタはすべて nixpkgs 提供版 (方針1)。
# nixvim は lsp.servers.<name>.package で各サーバーを nvim ラッパーの
# PATH に含むため、実行時ダウンロードは不要。
{ lib, ... }:
let
  inherit (lib.nixvim) mkRaw;

  # 旧 conform.lua の web_formatters と同じ挙動:
  # Prettier の設定があれば Prettier、無ければ Biome。加えて Tailwind
  # プロジェクトでは rustywind。
  # (排他選択は静的リストで表現できないため関数のまま移植)
  webFormatters = mkRaw ''
    function(bufnr)
      local conform = require("conform")
      local function available(name)
        return conform.get_formatter_info(name, bufnr).available
      end

      local formatters = {}
      if available("prettier") then
        formatters[#formatters + 1] = "prettier"
      elseif available("biome") then
        formatters[#formatters + 1] = "biome"
      end
      if available("rustywind") then
        formatters[#formatters + 1] = "rustywind"
      end
      return formatters
    end
  '';

  webFiletypes = [
    "html"
    "css"
    "scss"
    "javascript"
    "javascriptreact"
    "typescript"
    "typescriptreact"
    "svelte"
    "astro"
    "vue"
  ];
in
{
  # flutter-tools の debugger 有効化に nvim-dap が必要
  plugins.dap.enable = true;

  # dap の UI (controls / breakpoints / scopes)。キーマップは未定義なので
  # 必要になれば :lua require('dap-ui').open('controls') 等で起動し、
  # 使うようになってから追加する
  plugins.dap-ui.enable = true;

  plugins.lsp = {
    enable = true;

    # 旧 lsp.lua の ensure_installed.lsp + configure_lsp 分
    # (vue_ls は元々除外されていたので有効化しない)
    servers = {
      clangd.enable = true;
      # cargo / rustc は mise 提供版を PATH 経由で使用するため NixVim 側では入れない
      rust_analyzer = {
        enable = true;
        installCargo = false;
        installRustc = false;
      };
      lua_ls.enable = true;
      gopls.enable = true;

      dockerls.enable = true;
      docker_compose_language_service.enable = true;

      html.enable = true;
      cssls.enable = true;
      vtsls.enable = true;
      svelte.enable = true;
      astro.enable = true;
      tailwindcss.enable = true;

      biome.enable = true;
      eslint.enable = true;

      pyrefly.enable = true;
      ruff.enable = true;

      taplo.enable = true;

      gleam.enable = true;

      # 旧 roslyn.nvim (実行時ダウンロード) → nixpkgs roslyn-ls + lspconfig
      roslyn_ls = {
        enable = true;
        settings = {
          "csharp|inlay_hints" = {
            csharp_enable_inlay_hints_for_implicit_object_creation = true;
            csharp_enable_inlay_hints_for_implicit_variable_types = true;
          };
          "csharp|code_lens".dotnet_enable_references_code_lens = true;
        };
      };
    };

    # 旧 plugin/autocmds.lua の LspAttach keymaps
    keymaps = {
      lspBuf = {
        K = "hover";
        "<leader>rn" = "rename";
        "<leader>ca" = "code_action";
        gd = "definition";
        gD = "type_definition";
      };
      diagnostic = {
        "<leader>e" = "open_float";
      };
      # 文字列アクションで表現できないもの (raw 関数 / telescope 連携)
      extra = [
        {
          mode = "n";
          key = "<C-j>";
          action.__raw = ''
            function()
              vim.diagnostic.jump({ count = 1, float = true })
            end
          '';
          options.desc = "Goto next diagnostics";
        }
        {
          mode = "n";
          key = "<leader>lf";
          action.__raw = "require('telescope.builtin').lsp_references";
          options.desc = "References";
        }
      ];
    };
  };

  plugins.lazydev = {
    enable = true;
    settings.library = [
      # vim.uv が現れたら luvit 型定義を読み込む
      {
        path = "\${3rd}/luv/library";
        words = [ "vim%.uv" ];
      }
    ];
  };

  plugins.flutter-tools = {
    enable = true;
    settings = {
      fvm = true;
      debugger.enable = true;
    };
  };

  # 旧 conform.lua。autoInstall により formatters_by_ft に挙げたツールは
  # nixpkgs パッケージが nvim ラッパーの PATH に自動で含まれる。
  plugins.conform-nvim = {
    enable = true;
    settings = {
      formatters_by_ft =
        {
          c = [ "clang-format" ];
          cpp = [ "clang-format" ];

          lua = [ "stylua" ];

          toml = [ "taplo" ];
          yaml = [ "yamlfmt" ];

          fish = [ "fish_indent" ];
          sh = [ "beautysh" ];
        }
        // lib.genAttrs webFiletypes (_: webFormatters);

      format_on_save = {
        timeout_ms = 10000;
        lsp_fallback = true;
      };

      formatters = {
        # プロジェクトに設定ファイルがある場合のみ使用
        prettier = {
          require_cwd = true;
        };
        biome = {
          require_cwd = true;
        };
        rustywind = {
          condition.__raw = ''
            function(_, ctx)
              local configs = { "tailwind.config.js", "tailwind.config.mjs", "tailwind.config.ts" }
              return vim.fs.root(ctx.dirname, configs) ~= nil
            end
          '';
        };
      };
    };
  };
}
