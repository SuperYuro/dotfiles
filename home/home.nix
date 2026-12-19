# ユーザー環境 (dotfiles) 設定 — Home Manager
{ pkgs, ... }:

{
  # flake 運用では nixpkgs とのバージョンチェック不要
  home.enableNixpkgsReleaseCheck = false;

  home.username = "yuro";
  home.homeDirectory = "/home/yuro";
  home.stateVersion = "26.11"; # 変更しないこと

  programs.git = {
    enable = true;
    settings = {
      user.name = "SuperYuro";
      user.email = "yuro@example.com"; # TODO: 実際のアドレスに変更
    };
  };

  # 素の dotfiles を置きたい場合は home/files/ に置いて symlink する:
  # xdg.configFile."starship.toml".source = ./files/starship.toml;
  # home.file.".bash_aliases".source = ./files/bash_aliases;

  home.packages = with pkgs; [
  ];

  programs.home-manager.enable = true;
}
