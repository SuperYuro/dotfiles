# ステータスライン / タブライン — 旧 plugin/{statusline,tabline}.lua
#
# 自作 Lua 実装は廃止し lualine へ (方針2)。対応関係:
#   branch / filename            → "branch" / "filename" コンポーネント
#   aerial breadcrumbs           → extensions = [ "aerial" ]
#   LSP クライアント表示          → raw 関数コンポーネント
#   (旧 statusline の LSP progress 文字列は lualine 標準にないため非対応)
#   tabline → "tabs" + fmt (タブ番号 + アイコン + ファイル名 + 変更マーク)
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

      # タブ番号 + アイコン + ファイル名 + 変更マーク。左寄せ (lualine_c) で視認性を確保
      tabline = {
        lualine_a = [ ];
        lualine_b = [ ];
        lualine_c = [
          {
            __unkeyed-1 = "tabs";
            # mode 0 (既定) は fmt の出力を捨ててタブ番号のみ表示するため mode 1 を使う。
            # (lualine/components/tabs/tab.lua の render() 参照)
            mode = 1;
            # 既定の変更マーク "[+]" は fmt の前に接頭辞として付くので、
            # fmt 内で末尾に ● を出す側に統一する
            show_modified_status = false;
            # fmt の第1引数はラベル文字列 (:t 適用済み、空ファイルは "[No Name]")、
            # 第2引数は tab.tabnr などを持つ Tab オブジェクト
            fmt.__raw = ''
              function(name, tab)
                -- 変更マーク: タブ内のいずれかのバッファが modified か
                -- (lualine 本体の show_modified_status と同じ意味)
                local modified = false
                for _, b in ipairs(vim.fn.tabpagebuflist(tab.tabnr)) do
                  if vim.fn.getbufvar(b, "&mod") == 1 then
                    modified = true
                    break
                  end
                end

                local ok, devicons = pcall(require, "nvim-web-devicons")
                local icon = ok and devicons.get_icon(name, nil, { default = true }) or ""

                return string.format(" %d %s %s%s ", tab.tabnr, icon, name, modified and " ●" or "")
              end
            '';
          }
        ];
        lualine_x = [ ];
        lualine_y = [ ];
        lualine_z = [ ];
      };

      # 非アクティブウィンドウにも incline があるため极简
      extensions = [ "aerial" ];
    };
  };
}
