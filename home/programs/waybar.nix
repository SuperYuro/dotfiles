# waybar — labwc 対応のステータスバー
#
# HM の waybar モジュールが systemd user service も定義する (graphical-session.target
# 経由で labwc から自動起動)。
#
# niri 時代の niri/workspaces / niri/window は使えない:
#   - ワークスペース → wlr/workspaces (ext-workspace-manager-v1。labwc 実装済み、
#     waybar 0.16 組み込み)
#   - 窓情報        → wlr/taskbar (zwlr-foreign-toplevel-management-v1。同上)。
#     タスクバー形式なのでタスククリックで activate / 最小化切替が可能。
{ ... }:
{
  programs.waybar = {
    enable = true;
    settings = {
      main = {
        layer = "top";
        position = "top";
        height = 34; # 30 だと "less than the minimum height: 34 required by the modules" 警告
        modules-left = [ "wlr/workspaces" "wlr/taskbar" ];
        modules-right = [ "tray" "pulseaudio" "cpu" "memory" "clock" ];

        "wlr/workspaces" = {
          # labwc のワークスペース OSD (labwc 側で描画) と二重表示にならないよう
          # 表示はコンパクトに。クリックで切替可能。
          format = "{name}";
          sort-by-name = true;
          on-click = "activate";
        };
        "wlr/taskbar" = {
          # アイコンのみ (タイトルはツールチップ表示)。app 名も出したい場合は
          # format に {app_name} を足す。
          icon-size = 18;
          spacing = 6;
          format = "{icon}";
          "on-click" = "activate";
          "on-click-middle" = "close";
          "on-click-right" = "minimize-raise";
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
    # labwc が graphical-session.target を有効化するのでこちらに紐付ける
    # (niri 時代と同じ理由)。がないと waybar が起動せず、tray 頼みの
    # nm-applet 等も即終了してしまう。
    systemd.targets = [ "graphical-session.target" ];
    style = ../files/waybar/style.css; # この HM リビジョンでは styleFile ではなく style
  };
}
