# dotfiles-old からの移行メモ

旧 `~/dotfiles-old` (Makefile + symlink 方式) から設定を移植しました。
※ DE (GNOME/GDM) はのちに niri + greetd/regreet へ置き換え済み
(下記「GNOME → niri 移行」参照)。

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
- [ ] fcitx5 起動・Mozc 入力ができる (当時: GNOME Wayland。現: niri → 下記チェックリスト)
- [ ] alacritty / foot → PlemolJP Console NF で表示される
- [ ] `mise install` → node / go / rust が入る (`mise ls`)
- [ ] nvim 起動時に vim.pack がプラグインを取得する
- [ ] emacs 起動時に use-package が MELPA から取得する (初回のみ時間かかる)

---

# GNOME → niri 移行 (2026-12-20)

軽量 Wayland 環境として **niri** (スクロールタイル型コンポジタ) を採用。
GDM + GNOME は削除し、ログイン画面は **greetd + regreet** (cage 経由)。

## 構成

| 役割 | 実装 | 設定 |
|---|---|---|
| WM | niri 26.04 (systemPackages) | `home/files/niri/config.kdl` |
| ログイン | greetd + regreet (+ cage) | `hosts/nixos/configuration.nix` |
| バー | waybar (niri IPC) | `home/programs/waybar.nix` + `home/files/waybar/style.css` |
| 通知 | mako | `home/programs/mako.nix` |
| ランチャー | fuzzel | `home/programs/fuzzel.nix` |
| ロック / 自動 DPMS | swaylock + swayidle | `home/programs/session.nix` (PAM はシステム側) |
| 壁紙 | swaybg (単色 #eff1f5) | `home/programs/session.nix` |
| クリップボード履歴 | cliphist + wl-clipboard | `home/programs/session.nix` + `home/scripts/clipboard-picker` |
| スクショ | niri 内蔵 UI + grim/slurp | `home/scripts/screenshot` |
| polkit / tray | polkit-gnome, nm-applet, blueman | `home/programs/session.nix` |
| 日本語入力 | fcitx5 + Mozc (input-method-v2) | `home/programs/fcitx5.nix` (設定のみ。起動は NixOS autostart) |
| portal | xdg-desktop-portal-gtk | `hosts/nixos/configuration.nix` |

サービスはすべて systemd user service で `graphical-session.target` 経由
(niri-session が niri 自体をサービスとして起動するため統合が効く)。

## 主要 keybind (Mod = Super)

| Key | 動作 |
|---|---|
| `Mod+Return` / `Mod+T` | foot (端末) ※ Enter ではなく Return が正しいキー名 |
| `Mod+D` | fuzzel (アプリランチャー) |
| `Mod+H/J/K/L`・矢印 | フォーカス移動 / `Mod+Ctrl+…` でウィンドウ移動 |
| `Mod+1..9` / `Mod+Ctrl+1..9` | ワークスペース移動 / 送る |
| `Mod+O` | オーバービュー |
| `Mod+R` / `Mod+-` / `Mod+=` | 列幅プリセット / 微調整 |
| `Mod+Q` / `Mod+F` / `Mod+Shift+F` | 閉じる / 最大化 / フルスクリーン |
| `Mod+V` / `Mod+W` | floating 切替 / タブ表示 |
| `Print` / `Ctrl+Print` / `Alt+Print` | スクショ (範囲 / 画面 / ウィンドウ) |
| `Shift+Print` | 範囲キャプチャ (grim+slurp、保存+クリップボード) |
| `Ctrl+Alt+V` | クリップボード履歴 |
| `Super+Alt+L` | swaylock |
| `Mod+Shift+E` | 終了 (確認ダイアログ付き) |
| `Mod+Shift+/` | ホットキー一覧 |

## 適用

```bash
cd ~/dotfiles
sudo nixos-rebuild switch --flake .#hinotori   # または boot + reboot
sudo systemctl restart greetd                   # switch の場合、regreet 反映には再起動が確実
```

regreet で「Niri」セッションを選んでログイン。

## niri 移行後チェックリスト

- [ ] regreet が PlemolJP で表示され、Niri セッションでログインできる
- [ ] 日本語入力 (foot / Firefox で Mozc 変換)
- [ ] waybar: ワークスペース表示・tray (nm-applet / blueman)
- [ ] `Mod+D` fuzzel / `Mod+Return` foot
- [ ] `systemctl --user is-active niri.service graphical-session.target` が両方 active
      (regreet の「Niri」セッション = niri-session 経由で起動した場合のみ)
- [ ] `Print` スクショ (内蔵 UI)、`Shift+Print` (grim+slurp)
- [ ] `Ctrl+Alt+V` クリップボード履歴
- [ ] 放置 → swaylock → 復帰、`Super+Alt+L`
- [ ] 音量キー (wpctl)
- [ ] XWayland アプリが動く (programs.xwayland.enable)
- [ ] (必要時) Firefox 画面共有 → portal-gnome 追加が必要 below

## はまりポイント (実測)

- **regreet にセッションが出ない / niri-session 経由で起動しない**:
  `environment.pathsToLink = [ "/share/wayland-sessions" ];` が必要
  (デフォルトでは /run/current-system/sw/share/wayland-sessions が作られず、
  niri.desktop が見つからない。この状態だと greetd が niri を直接起動してしまい、
  graphical-session.target 未起動で fcitx5 / mako / cliphist 等の
  user サービスが一切起動しなかった)
- **keybind のキー名は XKB 名前**: `Enter` は無効で `Return` を使う
  ( tty1 に parse error が出るが niri 自体は起動継続する)。
  設定変更後は `niri validate` で検証できる
- **mako 1.11**: 旧 `background` オプションは `background-color` に改名。
  誤ると "[config:N] Failed to parse option" で起動失敗する。
  オフライン検証可: `mako -c cfg` が "failed to create display" まで行けば
  設定自体は OK
- **cliphist (nixpkgs 0.7)**: `daemon` サブコマンドはない
  (store|list|decode|…)。常駐は `wl-paste --watch cliphist store` が正
- **waybar (HM)**: 既定の target は tray.target のみで niri では起動しない。
  `programs.waybar.systemd.targets = [ "graphical-session.target" ];` が必要。
  起動していないと tray (StatusNotifier) ホスト不在で nm-applet が即終了する
  → nm-applet は waybar.service の後 (After/Wants) に起動させておく
- **fcitx5 は手動サービス不要**: NixOS の i18n.inputMethod が置く
  xdg autostart (app-org.fcitx.Fcitx5@autostart.service) が
  niri.service の Wants=xdg-desktop-autostart.target で自動起動する。
  二重に定義すると後のインスタンスは exit 0 する
- **パッケージ同梱の autostart (
*.desktop) に注意**: home.packages に入れたパッケージが
  同梱する autostart エントリ (nm-applet, blueman など) はユーザー
  プロファイル経由で niri の xdg-desktop-autostart に拾われる。
  nm-applet の素モードは Wayland の tray に出ない上 GtkApplication の
  ユニーク名を占有し、自前の --indicator サービスを exit 0 化させる。
  `xdg.configFile."autostart/<name>.desktop"` で Hidden=true を
  override して止める (session.nix 参照)。確認は
  `systemctl --user status <pid>` で app-*.service が見える

## 画面共有 (Meet / Zoom) を有効にするには

niri には xdg-desktop-portal の ScreenCapture 実装がないため、共有には
`xdg.portal.extraPortals` へ `pkgs.xdg-desktop-portal-gnome` を追加する
(niri wiki "Screencasting" 推奨。GNOME デスクトップ自体の復活ではない)。

## GNOME + GDM へのロールバック

1. `git revert` 対象 (新しい順):
   - `home: fcitx5 を systemd user service で起動するように…` (任意)
   - `home: niri 用のデスクトップ Equivalent を追加` (任意)
   - `home: niri 設定を追加…` (任意)
   - `nixos: GNOME/GDM を廃し niri + greetd/regreet に移行` (必須)
2. システム側だけ戻す最小手順:
   - `configuration.nix` の regreet ブロックを削除し、
     `services.displayManager.gdm.enable = true;`
     `services.desktopManager.gnome.enable = true;`
     を復活 (xwayland / portal / pam は残して可)
3. `sudo nixos-rebuild switch --flake .#hinotori && reboot`
