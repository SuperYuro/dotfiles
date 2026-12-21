# 基本設定 — 旧 plugin/{options,keymaps,autocmds,clipboard,commands,modes}.lua
# と after/ftplugin/{help,qf}.lua の移植
{ lib, ... }:
let
  inherit (lib.nixvim) mkRaw;

  # q でウィンドウを閉じる (最後に残ったらバッファ削除)。
  # 旧 after/ftplugin/{help,qf}.lua。q はグローバルに :w へマップされているため
  # help / quickfix では buffer ローカルに上書きする。
  closeWithQ = mkRaw ''
    function(ev)
      vim.keymap.set("n", "q", function()
        if not pcall(vim.cmd.close) then
          vim.cmd.bdelete()
        end
      end, { buffer = ev.buf, silent = true, desc = "Close window" })
    end
  '';
in
{
  globals = {
    mapleader = " ";
    # netrw は telescope-file-browser を使うため無効化
    loaded_netrw = 1;
    loaded_netrwPlugin = 1;
  };

  clipboard = {
    register = "unnamedplus";
    providers.wl-copy.enable = true;
  };

  opts = {
    fileencoding = "utf-8";

    number = true;
    relativenumber = true;

    title = true;
    showmode = false; # モードは cursorline の色で表示 (extraConfigLua の mode 配色)
    cmdheight = 1;

    # 浮動ウィンドウ (LSP hover 等) の角丸枠
    winborder = "rounded";

    expandtab = true;
    scrolloff = 10;
    updatetime = 200; # CursorHold 間隔 (LSP reference highlight)
    backupskip = "/etc/*,/usr/bin/*,/usr/share/*,/usr/src/*";
    inccommand = "split";
    ignorecase = true;
    breakindent = true;
    shiftwidth = 2;
    tabstop = 2;
    smartindent = true;
    wrap = true;

    # 既定値への追加は vim.opt の "+=" 記法 (nixvim の opts はそのまま vim.opt に渡される)
    path = [ "+=**" ]; # 再帰検索
    wildignore = [
      "+=*/node_modules/*"
      "+=*/venv/*"
      "+=*/.venv/*"
    ];


    cursorline = true;
    termguicolors = true;
    winblend = 0;
    wildoptions = "pum";
    pumblend = 5;
    background = "light";

    # which-key のポップアップ表示までの待ち
    timeout = true;
    timeoutlen = 300;

    # グローバルステータスライン / 常時タブライン (lualine)
    laststatus = 3;
    showtabline = 2;
  };

  # 旧 plugin/keymaps.lua
  keymaps = [
    # Emacs 風カーソル移動 (insert)
    { mode = "i"; key = "<C-f>"; action = "<Right>"; }
    { mode = "i"; key = "<C-b>"; action = "<Left>"; }
    { mode = "i"; key = "<C-p>"; action = "<Up>"; }
    { mode = "i"; key = "<C-n>"; action = "<Down>"; }
    { mode = "i"; key = "<C-a>"; action = "<Home>"; }
    { mode = "i"; key = "<C-e>"; action = "<End>"; }
    { mode = "i"; key = "<A-f>"; action = "<C-Right>"; }
    { mode = "i"; key = "<A-b>"; action = "<C-Left>"; }

    # スプリット
    { mode = "n"; key = "ss"; action = "<cmd>split<CR>"; }
    { mode = "n"; key = "sv"; action = "<cmd>vsplit<CR>"; }
    { mode = "n"; key = "sh"; action = "<C-w>h"; }
    { mode = "n"; key = "sj"; action = "<C-w>j"; }
    { mode = "n"; key = "sk"; action = "<C-w>k"; }
    { mode = "n"; key = "sl"; action = "<C-w>l"; }

    # タブ
    { mode = "n"; key = "te"; action = "<cmd>tabedit %<CR>"; }
    { mode = "n"; key = "<Tab>"; action = "gt"; }
    { mode = "n"; key = "<S-Tab>"; action = "gT"; }

    # redo
    { mode = "n"; key = "U"; action = "<C-r>"; }

    # x で yank しない
    { mode = "n"; key = "x"; action = ''"_x''; }

    # q = 保存 (help / quickfix では buffer ローカルで「閉じる」に再定義)
    { mode = "n"; key = "q"; action = "<cmd>w<CR>"; }

    # terminal: Esc で normal へ
    { mode = "t"; key = "<Esc>"; action = "<C-\\><C-n>"; }
  ];

  autoCmd = [
    # terminal を開いたら insert へ
    {
      event = "TermOpen";
      pattern = "*";
      command = "startinsert";
    }

    # 保存時に存在しない親ディレクトリを作成 (scp:// 等はスキップ)
    {
      event = "BufWritePre";
      callback = mkRaw ''
        function(ev)
          if ev.match:match("^%w%w+:[\\/][\\/]") then
            return
          end
          local file = vim.uv.fs_realpath(ev.match) or ev.match
          vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
        end
      '';
    }

    # help / quickfix を q で閉じる
    {
      event = "FileType";
      pattern = [
        "help"
        "qf"
      ];
      callback = closeWithQ;
    }

    # カーソル配下の参照をハイライト (LSP)
    {
      event = "LspAttach";
      callback = mkRaw ''
        function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if not client or not client:supports_method("textDocument/documentHighlight", ev.buf) then
            return
          end

          local group = vim.api.nvim_create_augroup("lsp_document_highlight_" .. ev.buf, { clear = true })
          vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
            group = group,
            buffer = ev.buf,
            callback = vim.lsp.buf.document_highlight,
          })
          vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufLeave" }, {
            group = group,
            buffer = ev.buf,
            callback = vim.lsp.buf.clear_references,
          })
        end
      '';
    }
  ];

  # 旧 plugin/commands.lua — :T で下段に terminal
  userCommands.T = {
    command = mkRaw ''
      function(opts)
        vim.cmd("split | wincmd j | resize 20")
        vim.cmd("terminal " .. opts.args)
      end
    '';
    nargs = "*";
  };

  # 旧 after/plugin/lsp.lua の diagnostics 部
  diagnostic.settings = {
    virtual_text = {
      prefix = "\uf49a "; # nf-oct-bell
      source = true;
    };
    float.source = true;
    signs = false;
    underline = true;
    update_in_insert = true;
    severity_sort = false;
  };

  # Neovim 0.12 の実験的 UI (メッセージウィンドウ)。対応版でなければ noop。
  # formatoptions: flag オプションは vim.opt の "+=" 記法を使えないため append で追加
  extraConfigLuaPre = ''
    -- ブロックコメントの続行に * を付ける
    vim.opt.formatoptions:append("r")

    pcall(function()
      require("vim._core.ui2").enable({ msg = { targets = "msg" } })
    end)
  '';

  # 旧 plugin/modes.lua — モードに応じて cursorline の色を変える
  # (nixvim に同等の機能がないため Lua をそのまま移植。唯一の独自ブロック)
  extraConfigLuaPost = ''
    local alpha = 0.25

    local function to_hex(n) return n and string.format("#%06x", n) end

    -- 2つの "#rrggbb" をブレンド
    local function blend(fg, bg)
      local function channel(c, i) return tonumber(c:sub(i, i + 1), 16) end
      local out = {}
      for _, i in ipairs({ 2, 4, 6 }) do
        out[#out + 1] = math.floor(channel(fg, i) * alpha + channel(bg, i) * (1 - alpha) + 0.5)
      end
      return string.format("#%02x%02x%02x", unpack(out))
    end

    local function mode_color(mode)
      local palette = require("catppuccin.palettes").get_palette("frappe")
      local first = mode:sub(1, 1)

      if mode:sub(1, 2) == "no" then
        local operator = vim.v.operator
        if operator == "y" then
          return palette.yellow
        elseif operator == "d" or operator == "c" then
          return palette.red
        end
        return nil
      elseif first == "i" then
        return palette.blue
      elseif first == "R" then
        return palette.sky
      elseif first == "v" or first == "V" or first == "\22" or first == "s" or first == "S" or first == "\19" then
        return palette.lavender
      end
      return nil
    end

    local default = {}

    local function save_default()
      default.line = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false })
      default.nr = vim.api.nvim_get_hl(0, { name = "CursorLineNr", link = false })
    end

    local function apply(mode)
      if not default.line then
        save_default()
      end

      local color = mode_color(mode)
      local bg = to_hex(vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg)
      if not color or not bg then
        vim.api.nvim_set_hl(0, "CursorLine", default.line)
        vim.api.nvim_set_hl(0, "CursorLineNr", default.nr)
        return
      end

      vim.api.nvim_set_hl(0, "CursorLine", { bg = blend(color, bg) })
      vim.api.nvim_set_hl(0, "CursorLineNr", vim.tbl_extend("force", default.nr, { fg = color }))
    end

    local group = vim.api.nvim_create_augroup("mode_cursorline", { clear = true })

    vim.api.nvim_create_autocmd("ModeChanged", {
      group = group,
      callback = function(ev) apply(ev.match:match(":(.*)$") or vim.fn.mode(true)) end,
    })

    vim.api.nvim_create_autocmd("ColorScheme", {
      group = group,
      callback = function()
        save_default()
        apply(vim.fn.mode(true))
      end,
    })
  '';
}
