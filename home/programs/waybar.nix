# waybar — labwc 対応のステータスバー
#
# HM の waybar モジュールが systemd user service も定義する (graphical-session.target
# 経由で labwc から自動起動)。
#
# niri 時代の niri/workspaces / niri/window は使えない:
#   - ワークスペース → ext/workspaces (ext-workspace-manager-v1。labwc 実装済み)。
#     waybar 0.16 で wlr/workspaces は ext/workspaces に改名された
#     (旧名だと "Unknown module" になる。factory.cpp 参照)
#   - 窓情報        → wlr/taskbar (zwlr-foreign-toplevel-management-v1)。左ではなく
#     センターに置き、active-only + {title} でフォーカス中ウィンドウ名を表示。
#     タスククリックで activate / 最小化切替が可能。
{ ... }:
{
  programs.waybar = {
    enable = true;
    settings = {
      main = {
        layer = "top";
        position = "top";
        height = 34; # 30 だと "less than the minimum height: 34 required by the modules" 警告
        modules-left = [ "ext/workspaces" ];
        modules-center = [ "wlr/taskbar" ];
        modules-right = [ "tray" "pulseaudio" "cpu" "memory" "clock" ];

        "ext/workspaces" = {
          # labwc のワークスペース OSD (labwc 側で描画) と二重表示にならないよう
          # 表示はコンパクトに。クリックで切替可能。
          format = "{name}";
          sort-by-name = true;
          on-click = "activate";
        };
        "wlr/taskbar" = {
          # センター: フォーカス中のウィンドウ名のみ表示 (active-only)。
          # アイコン付き。
          format = "{icon} {title}";
          icon-size = 18;
          active-only = true;
          truncate = true; # 長いタイトルは末尾を省略 (…)
          tooltip = true;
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
          # waybar 0.16 の clock は fmt/date 記法。素の strftime 文字列は
          # 変換されずそのまま表示されるため {:%...} で括る。
          # 曜日のロケール化には spec 冒頭に L フラグが必要 ("{:L%a ...}")。
          # 日付 (年-月-日 曜日) + 時:分:秒。
          format = "{:L%Y-%m-%d (%a) %H:%M:%S}";
          # 曜日等を日本語表示にする (既定だと LANG=en_US.UTF-8 基準で英語になる)
          locale = "ja_JP.UTF-8";
          interval = 1; # 秒表示のため更新間隔を 1 秒に (既定 60 秒)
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
