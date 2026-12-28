# foot — 旧 dotfiles-old/config/config/foot/foot.ini を Home Manager へ変換。
#
# 配色 (include) は catppuccin.foot モジュールが設定する (theme.nix 参照)。旧設定の include=/usr/share/foot/themes/catppuccin-latte は
# 配布パッケージ毎のパスのため廃止し、flake 公式テーマへ委譲した。
{
  programs.foot = {
    enable = true;

    settings = {
      main = {
        term = "xterm-256color";

        font = "PlemolJP Console NF:style=Text:size=12";
        line-height = "13.75";

        initial-window-size-pixels = "1920x1080";
      };

      security.osc52 = "enabled";

      desktop-notifications.command = ''
        notify-send --wait --app-name ''${app-id} --icon ''${app-id} --category ''${category} --urgency ''${urgency} --expire-time ''${expire-time} --hint STRING:image-path:''${icon} --hint BOOLEAN:suppress-sound:''${muted} --hint STRING:sound-name:''${sound-name} --replace-id ''${replace-id} ''${action-argument} --print-id -- ''${title} ''${body}
      '';

      url.launch = ''xdg-open ''${url}'';
    };
  };
}
