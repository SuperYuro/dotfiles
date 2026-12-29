# fuzzel — アプリランチャー / dmenu 互換ピッカー (catppuccin-frappe)。
#
# 配色は catppuccin.fuzzel モジュールの include 委譲 (theme.nix 参照)。
#
# labwc: W-s (検索) / W-d で起動。cliphist ピッカー (scripts/clipboard-picker) と
# 実行ダイアログ (scripts/run) からも使う。
{ ... }:
{
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        lines = 15;
        columns = 40;
        prompt = "❯ ";
        terminal = "foot";
      };
      font = {
        name = "PlemolJP Console NF:size=12";
      };
      border = {
        radius = 8;
        width = 2;
      };
    };
  };
}
