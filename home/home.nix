# ユーザー環境 (dotfiles) 設定 — Home Manager
#
# プログラム別の設定は ./programs/*.nix 、パッケージは ./packages.nix 。
# nix で表現しにくい生ファイルは ./files/ に置き、xdg.configFile で symlink する。
{
  # flake 運用では nixpkgs とのバージョンチェック不要
  home.enableNixpkgsReleaseCheck = false;

  home.username = "yuro";
  home.homeDirectory = "/home/yuro";
  home.stateVersion = "26.11"; # 変更しないこと

  # HM が管理するファイルが既存ファイルと衝突した場合、activation を失敗させず
  # 既存ファイルを .bak に退避する (例: ~/.config/nvim/init.lua.bak)
  home.backupFileExtension = "bak";

  # zsh / fish 共通のエイリアス (各 programs/*.nix の shellAliases は
  # シェル固有の rl だけ)。bash にも適用されるが実害なし。
  # ls / ll / la / lt は programs.lsd のシェル統合が定義するためここに無い
  # (programs/lsd.nix 参照)。
  home.shellAliases = {
    cat = "bat";

    l = "ls -1a";

    c = "cd";
    th = "touch";
    md = "mkdir";

    g = "git";
    v = "nvim";
    vt = "nvim -c :terminal";

    tm = "open-tmux";
    copy = "xsel --input --clipboard";

    gl = "ghq-tmux";
    pyvenv = "goto-venv";
    lg = "lazygit";
  };

  imports = [
    ./packages.nix
    ./programs/alacritty.nix
    ./programs/bat.nix
    ./programs/btop.nix
    ./programs/direnv.nix
    ./programs/emacs.nix
    ./programs/fcitx5.nix
    ./programs/fish.nix
    ./programs/foot.nix
    ./programs/fuzzel.nix
    ./programs/fzf.nix
    ./programs/gh.nix
    ./programs/git.nix
    ./programs/lazygit.nix
    ./programs/lsd.nix
    ./programs/mako.nix
    ./programs/labwc.nix
    ./programs/mise.nix
    ./programs/nixvim.nix
    ./programs/session.nix
    ./programs/starship.nix
    ./programs/theme.nix
    ./programs/tmux.nix
    ./programs/waybar.nix
    ./programs/yt-dlp.nix
    ./programs/zsh.nix
  ];

  programs.home-manager.enable = true;
}
