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

  # git diff ビューア — 配色は catppuccin.delta モジュールに委譲 (theme.nix 参照)。
  # モジュールが features = "catppuccin-frappe" + [delta "catppuccin-frappe"]
  # の git include を設定し、syntax-theme / 各種 style / minus-plus のブレンド色
  # (frappe base と red/green を 20%/35% でブレンド) まで公式値が入る。
  # 旧 latte 版で手書きしていた同内容の style 群は削除し、挙動系のみ残す
  # (frappe feature は dark = true なので旧 light = true も廃止)。
  programs.delta = {
    enable = true;
    enableGitIntegration = true;

    options = {
      navigate = true;
      side-by-side = true;
      line-numbers = true;
    };
  };
}
