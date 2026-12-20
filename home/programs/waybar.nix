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
        height = 34; # 30 だと "less than the minimum height: 34 required by the modules" 警告
        modules-left = [ "niri/workspaces" ];
        modules-center = [ "niri/window" ];
        modules-right = [ "tray" "pulseaudio" "cpu" "memory" "clock" ];

        "niri/workspaces" = {
          format = "{name}";
        };
        "niri/window" = {
          format = "{app_id} - {title}"; # sway と違い app_name ではなく app_id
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
    # デフォルトの target は tray.target のみ (sway/hyprland 前提)。
    # niri では graphical-session.target を生やすのは niri.service だけなので
    # こちらに紐付ける。がないと waybar が起動せず、tray 頼みの
    # nm-applet 等も即終了してしまう。
    systemd.targets = [ "graphical-session.target" ];
    style = ../files/waybar/style.css; # この HM リビジョンでは styleFile ではなく style
  };
}
