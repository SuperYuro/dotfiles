# Git — 旧 dotfiles-old/config/config/git/config を Home Manager へ変換。
#
# 移植しなかったもの:
#   - core.bare = true … グローバル設定に入れると通常の全リポジトリが
#     動作不能になるため (旧構成からの意図的な引き継ぎも不要)。
#   - core.pager / interactive.diffFilter … programs.delta.enableGitIntegration
#     が自動的に設定する。
#   - filter.lfs … programs.git.lfs が同内容の設定を書き git-lfs を入れる。
{
  programs.git = {
    enable = true;

    lfs.enable = true;

    settings = {
      user.name = "SuperYuro";
      user.email = "a.gpgtdmgp@gmail.com";

      core = {
        autocrlf = "input";
        editor = "nvim";
      };

      init.defaultBranch = "main";
      pull.rebase = false;
      merge.conflictStyle = "zdiff3";
      color.ui = "auto";

      ghq.root = "~/.ghq";

      alias = {
        a = "add";
        al = "add --all";
        d = "diff";
        ds = "diff --staged";
        co = "checkout";
        cm = "commit";
        br = "branch";
        ba = "branch -a";
        sw = "switch";
        l = "log --oneline";
        lg = "log";
        r = "restore";
        rs = "restore --staged";
        cl = "clone";
        st = "status";
        fh = "fetch";
        pl = "pull";
        rb = "rebase";
        ps = "push";
        pu = "push -u origin HEAD";
        sh = "stash";
        sp = "stash pop";
      };

      # 注: GitHub の credential helper (gh auth git-credential) は
      # programs.gh (gitCredentialHelper, 既定有効) が設定するため不要。
    };

    ignores = [ ".direnv" ];
  };

  # git diff ビューア (Catppuccin Latte) — 旧 config の [delta] セクション
  programs.delta = {
    enable = true;
    enableGitIntegration = true;

    options = {
      navigate = true;
      side-by-side = true;
      line-numbers = true;
      light = true;

      # bat のテーマ名と一致させる
      syntax-theme = "Catppuccin Latte";

      blame-palette = "#eff1f5 #e6e9ef #dce0e8 #ccd0da #bcc0cc";
      commit-decoration-style = "#9ca0b0 bold box ul";
      file-decoration-style = "#9ca0b0";
      file-style = "#4c4f69";
      hunk-header-decoration-style = "#9ca0b0 box ul";
      hunk-header-file-style = "bold";
      hunk-header-line-number-style = ''bold "#6c6f85"'';
      hunk-header-style = "file line-number syntax";

      line-numbers-left-style = "#9ca0b0";
      line-numbers-minus-style = ''bold "#d20f39"'';
      line-numbers-plus-style = ''bold "#40a02b"'';
      line-numbers-right-style = "#9ca0b0";
      line-numbers-zero-style = "#9ca0b0";

      # 35% red 65% base
      minus-emph-style = ''bold syntax "#e5a2b3"'';
      # 20% red 80% base
      minus-style = ''syntax "#e9c4cf"'';
      # 35% green 65% base
      plus-emph-style = ''bold syntax "#b2d5ae"'';
      # 20% green 80% base
      plus-style = ''syntax "#cce1cd"'';

      map-styles = ''
        bold purple => syntax "#cbb1f2", bold blue => syntax "#a6c1f5", bold cyan => syntax "#9dd7ef", bold yellow => syntax "#eacfa9"
      '';
    };
  };
}
