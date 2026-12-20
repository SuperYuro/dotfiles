# セッション常駐サービス — ロック / 自動電源管理 / クリップボード履歴 /
# 壁紙 / polkit / tray アプレット / ユーティリティスクリプト
#
# niri は niri-session (greetd 経由) で起動すると systemd user service として
# 動き、graphical-session.target の統合が効く (niri wiki "Example systemd Setup")。
# ここでのサービスはすべてその target に紐付く。
{ pkgs, ... }:
{
  # ---- swaylock ----
  # PAM 認証にはシステム側の security.pam.services.swaylock が必要
  # (hosts/nixos/configuration.nix で設定済み)。
  # キーボード入力の見た目は catppuccin-latte、背景は dark のマーカー盤。
  programs.swaylock = {
    enable = true;
    settings = {
      color = "313244";
      "bs-hl-color" = "f5c2e7";
      "caps-lock-bs-hl-color" = "dc8a78";
      "caps-lock-key-hl-color" = "bcc0cc";
      "key-hl-color" = "8839EF";
      "ring-color" = "9ca0b0";
      "ring-ver-color" = "8839EF";
      "ring-wrong-color" = "d20f39";
      "inside-color" = "31324400";
      "inside-ver-color" = "8839EF";
      "inside-wrong-color" = "d20f39";
      "line-color" = "6c6f85";
      "text-color" = "cdd0de";
      "separator-color" = "6c6f85";
      "show-failed-attempts" = true;
      "indicator-idle-visible" = true;
    };
  };

  # ---- swayidle: 5 分放置でロック、10 分でモニター電源 OFF ----
  # niri 対応の ext-idle-notify / ext-session-lock を使用。
  # 復帰はマウス移動 / Mod+Shift+P の折り返しで niri 側が処理する。
  systemd.user.services.swayidle = {
    Unit = {
      Description = "Idle manager (swayidle) — lock & DPMS for niri";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = ''
        ${pkgs.swayidle}/bin/swayidle -w \
          timeout 300 '${pkgs.swaylock}/bin/swaylock -f' \
          timeout 600 'niri msg action power-off-monitors' \
          resume 'niri msg action power-on-monitors' \
          before-sleep '${pkgs.swaylock}/bin/swaylock -f'
      '';
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- cliphist: クリップボード履歴 (wl-clipboard 連携) ----
  # 履歴ピッカーは niri の Ctrl+Alt+V (scripts/clipboard-picker)。
  systemd.user.services.cliphist = {
    Unit = {
      Description = "Clipboard history daemon (cliphist)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.cliphist}/bin/cliphist daemon";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- 壁紙 (swaybg, 単色) ----
  # 画像に切り替える場合: ExecStart = swaybg -i /path/to/img.png -m fill
  systemd.user.services.swaybg = {
    Unit = {
      Description = "Wallpaper (swaybg)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.swaybg}/bin/swaybg -c '#eff1f5'";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- polkit 認証エージェント (ネットワーク接続変更等のパスワードダイアログ) ----
  systemd.user.services.polkit-gnome = {
    Unit = {
      Description = "polkit authentication agent (polkit-gnome)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- tray アプレット ----
  systemd.user.services.nm-applet = {
    Unit = {
      Description = "NetworkManager tray applet";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.networkmanagerapplet}/bin/nm-applet --indicator";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.blueman-applet = {
    Unit = {
      Description = "Bluetooth tray applet (blueman)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.blueman}/bin/blueman-applet";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- ユーティリティスクリプト (~/.local/bin に公開) ----
  home.file.".local/bin/screenshot" = {
    source = ../scripts/screenshot;
    executable = true;
  };
  home.file.".local/bin/clipboard-picker" = {
    source = ../scripts/clipboard-picker;
    executable = true;
  };
}
