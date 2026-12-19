# dotfiles-old からの移行メモ

旧 `~/dotfiles-old` (Makefile + symlink 方式) から設定を移植しました。
DE (GNOME/GDM) は変更していません。

## 初回 `nixos-rebuild switch` の前に

2026-12-20 時点での確認: このマシンでは旧 Makefile が一度も実行されておらず、
`~/.config` に残っているのは HM が既に管理している `git/` のみ
(switch で自動的に更新される)。冲突はないため、そのままで switch 可能。

別のマシンで旧 Makefile を実行済みの場合は、先に symlink / 実ファイルを
削除すること (残っていると Home Manager のファイル衝突で switch が失敗する)。

```bash
cd ~/.config
rm -rf bat btop emacs fcitx5 foot gh git lazygit lsd mise mozc \
       nvim starship.toml tmux yt-dlp zsh alacritty
rm -f ~/.zshenv
```

旧リポジトリは参照専用に残す (移行完了後に削除してよい):

```bash
mv ~/dotfiles-old ~/dotfiles-old.disabled
```

## 適用

```bash
cd ~/dotfiles
git add -A && git commit -m "port dotfiles-old into HM modules"
sudo nixos-rebuild switch --flake .#hinotori
```

再ログイン (または `exec zsh`) で新シェルが有効になる。
fcitx5 はセッション再起動 (ログアウト/ログイン) で反映される。

## 移植内容と変換先

| 旧 (dotfiles-old) | 新 |
|---|---|
| git config + delta | `home/programs/git.nix` (`core.bare = true` は意図的に除外) |
| zsh (.zshrc / prompt / functions) | `home/programs/zsh.nix` + `home/files/prompt.zsh`, `home/files/zsh/functions/` |
| fish (config / functions / 関数) | `home/programs/fish.nix` |
| tmux.conf | `home/programs/tmux.nix` |
| starship.toml | `home/programs/starship.nix` (fish のみで初期化) |
| bat / btop / gh / lazygit / lsd / yt-dlp | 各自の `home/programs/*.nix` |
| mise config.toml | `home/programs/mise.nix` — 言語ランタイム (node/go/rust) のみに。他ツールは Nix (→ `home/packages.nix`) |
| nvim (vim.pack 構成) | `home/files/nvim` (生ファイル symlink。プラグインは実行時インストール) |
| emacs init.el | `home/files/emacs` (use-package/MELPA は実行時のまま) |
| alacritty.toml | `home/programs/alacritty.nix` (macOS 用 shell パスは除去) |
| foot.ini | `home/programs/foot.nix` (Catppuccin テーマは `home/files/foot/themes/` に同梱) |
| fcitx5 / mozc | システム: `i18n.inputMethod` (configuration.nix)、ユーザー設定: `home/programs/fcitx5.nix` |
| fonts | `plemoljp-nf` (PlemolJP Console NF) を `home/packages.nix` に追加 |

## 旧構成からの主な変更点

- **ログインシェル**: bash → **zsh** (`users.users.yuro.shell`)
- **静的 zsh 補完** (`_gh` / `_uv` / `_mise`) は廃止し、Nix 提供の補完を使用
  (必要なときだけ `home/scripts/update-zsh-completions` で上書きできる)
- `zsh-autosuggestions` / `zsh-syntax-highlighting` は HM が導入
- fish の proto 補完は廃止 (ツール自体を旧 mise 一覧から削除済み)
- `scripts/install-ubuntu-2604.sh` は NixOS では不要のため不移植

## switch 後の確認チェックリスト

- [ ] `echo $SHELL` → zsh、プロンプトが自作プロンプト (`[host]$`) で出る
- [ ] `fish` → starship プロンプト + Catppuccin Latte 配色
- [ ] `tmux` → prefix `C-x`、Catppuccin 風ステータスバー
- [ ] `git diff` → delta による 2 桁行番号 + サイドバイサイド
- [ ] `btop` / `lsd --tree` / `bat somefile` → Latte 配色
- [ ] fcitx5 起動・Mozc 入力ができる (GNOME Wayland: 入力メソッドに fcitx5)
- [ ] alacritty / foot → PlemolJP Console NF で表示される
- [ ] `mise install` → node / go / rust が入る (`mise ls`)
- [ ] nvim 起動時に vim.pack がプラグインを取得する
- [ ] emacs 起動時に use-package が MELPA から取得する (初回のみ時間かかる)
