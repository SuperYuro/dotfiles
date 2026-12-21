# ステータスライン / タブライン — 旧 plugin/{statusline,tabline}.lua
#
# 自作 Lua 実装は廃止し lualine へ (方針2)。対応関係:
#   branch / filename            → "branch" / "filename" コンポーネント
#   aerial breadcrumbs           → extensions = [ "aerial" ]
#   LSP クライアント表示          → raw 関数コンポーネント
#   (旧 statusline の LSP progress 文字列は lualine 標準にないため非対応)
#   tabline (アイコン + ファイル名, クリック可) → "tabs" + fmt
{
  plugins.lualine = {
    enable = true;

    settings = {
      options = {
        globalstatus = true;
        icons_enabled = true;
      };

      sections = {
        # 旧 statusline と同じ構成: branch | filename + breadcrumbs | LSP
        lualine_a = [ ];
        lualine_b = [ "branch" ];
        lualine_c = [ "filename" ];
        lualine_x = [
          {
            __unkeyed-1.__raw = ''
              function()
                local clients = vim.lsp.get_clients({ bufnr = 0 })
                if #clients == 0 then
                  return ""
                end
                local names = {}
                for _, client in ipairs(clients) do
                  names[#names + 1] = client.name
                end
                return table.concat(names, ", ")
              end
            '';
            icon = "";
          }
        ];
        lualine_y = [ ];
        lualine_z = [ ];
      };

      inactive_sections = {
        lualine_a = [ ];
        lualine_b = [ ];
        lualine_c = [ ];
        lualine_x = [ ];
        lualine_y = [ ];
        lualine_z = [ ];
      };

      # タブごとにアクティブバッファのアイコン + ファイル名 (クリックで切替)
      tabline = {
        lualine_a = [ ];
        lualine_b = [ ];
        lualine_c = [ ];
        lualine_x = [ ];
        lualine_y = [ ];
        lualine_z = [
          {
            __unkeyed-1 = "tabs";
            fmt.__raw = ''
              function(tabnr)
                local buflist = vim.fn.tabpagebuflist(tabnr)
                local buf = buflist[vim.fn.tabpagewinnr(tabnr)]
                local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
                if name == "" then
                  name = "[No Name]"
                end

                local ok, devicons = pcall(require, "nvim-web-devicons")
                local icon = ok and devicons.get_icon(name, nil, { default = true }) or ""

                return string.format(" %s %s ", icon, name)
              end
            '';
          }
        ];
      };

      # 非アクティブウィンドウにも incline があるため极简
      extensions = [ "aerial" ];
    };
  };
}
