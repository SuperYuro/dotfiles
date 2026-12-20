# waybar — niri 対応のステータスバー
#
# HM の waybar モジュールが systemd user service も定義する (graphical-session.target
# 経由で niri-session から自動起動)。niri のワークスペース/ウィンドウ情報を
# niri IPC 経由で表示する。
{ ... }:
{
  programs.waybar = {
    enable = true;
    settings = {
      main = {
        layer = "top";
        position = "top";
        height = 30;
        modules-left = [ "niri/workspaces" ];
        modules-center = [ "niri/window" ];
        modules-right = [ "tray" "pulseaudio" "cpu" "memory" "clock" ];

        "niri/workspaces" = {
          format = "{name}";
        };
        "niri/window" = {
          format = "{app_name} - {title}";
          separate-outputs = true;
        };
        tray = {
          spacing = 10;
          icon-size = 18;
        };
        pulseaudio = {
          format = "♪ {volume}%";
          format-muted = "muted";
        };
        cpu = {
          format = "{usage}% CPU";
          interval = 5;
        };
        memory = {
          format = "{}% MEM";
        };
        clock = {
          format = "%a %H:%M";
          tooltip = true;
        };
      };
    };
    style = ../files/waybar/style.css; # この HM リビジョンでは styleFile ではなく style
  };
}
