# mako — 通知デーモン (catppuccin-latte)
#
# 注意: この HM リビジョンではモジュール名が services.mako (programs ではない)。
# settings にグローバル設定とセクション (attrs) を混在できる。
{ pkgs, ... }:
{
  services.mako = {
    enable = true;
    # デフォルト (null) だと mako / makoctl が PATH に入らないので明示的に
    # インストールする。notify-send は mako には同梱されておらず libnotify
    # 由来 (home/packages.nix 参照)。
    package = pkgs.mako;
    settings = {
      font = "PlemolJP Console NF 11";
      # mako 1.11 では旧 `background` は廃止され `background-color` に改名
      # (名前を誤ると "[config:N] Failed to parse option" で起動に失敗する)。
      # #rrggbbaa 形式 (末尾 f2 = 95% 不透明) はそのまま使える。
      background-color = "#eff1f5f2";
      text-color = "#4c4f69";
      border-color = "#8839ef";
      border-size = 2;
      border-radius = 8;
      padding = "8,12";
      width = 360;
      default-timeout = 6000;
      max-icon-size = 48;

      "urgency=critical" = {
        border-color = "#d20f39";
        default-timeout = 0;
      };
      "urgency=low" = {
        border-color = "#9ca0b0";
      };
    };
  };

  # HM の services.mako は D-Bus 起動に任せる実装だが、niri セッションでは
  # graphical-session.target に紐付けた自前サービスで確実に起動する
  # (先に名前を取っているため D-Bus 起動と二重起動にはならない)。
  systemd.user.services.mako = {
    Unit = {
      Description = "Notification daemon (mako)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.mako}/bin/mako";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
