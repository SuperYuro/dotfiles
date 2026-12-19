# Emacs — use-package (MELPA) による実行時管理のため、init.el は生ファイルの symlink。
{ pkgs, ... }:

{
  programs.emacs = {
    enable = true;
    package = pkgs.emacs;
  };

  xdg.configFile = {
    "emacs/init.el".source = ../files/emacs/init.el;
    "emacs/early-init.el".source = ../files/emacs/early-init.el;
  };
}
