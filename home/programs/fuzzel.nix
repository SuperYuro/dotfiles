# fuzzel — アプリランチャー / dmenu 互換ピッカー (catppuccin-latte)
#
# niri: Mod+D で起動。cliphist ピッカー (scripts/clipboard-picker) からも使う。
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
      colors = {
        background = "eff1f5f5";
        text = "4c4f69ff";
        match = "8839efff";
        selection = "bcc0ccff";
        "selection-text" = "4c4f69ff";
        border = "8839efff";
      };
      border = {
        radius = 8;
        width = 2;
      };
    };
  };
}
