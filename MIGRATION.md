# dotfiles-old からの移行メモ

旧 `~/dotfiles-old` (Makefile + symlink 方式) から設定を移植しました。
※ DE (GNOME/GDM) → niri (スクロールタイル型) → labwc (スタッキング / オーバーラップ型)
　と置き換え済み。現行 WM は **labwc** (下記「niri → labwc 移行」参照)。
※ ログイン画面は greetd/regreet → **ly** (TUI DM) へ変更済み
　(下記「regreet → ly 移行」参照)。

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
| nvim (vim.pack 構成) | 当初 `home/files/nvim` (生ファイル symlink) → **その後 NixVim へ移行** (下記「vim.pack → NixVim 移行」参照) |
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
- [ ] fcitx5 起動・Mozc 入力ができる (当時: GNOME Wayland。現: labwc → 下記チェックリスト)
- [ ] alacritty / foot → PlemolJP Console NF で表示される
- [ ] `mise install` → node / go / rust が入る (`mise ls`)
- [ ] nvim 起動時に vim.pack がプラグインを取得する
- [ ] emacs 起動時に use-package が MELPA から取得する (初回のみ時間かかる)

---

# GNOME → niri 移行 (2026-12-20)  ※歴史。現行は labwc (次セクション)

> 本セクションは niri 時代の記録。その後 labwc (オーバーラップ / スタッキング型)
> へ移行した (下記「niri → labwc 移行」)。niri 時代の keybind 表等は参考保存。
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

---

# niri → labwc 移行 (2026-12-21)

タイル型 (niri) ではなく **オーパーラップ / スタッキング型** を使いたいという要望で
**labwc** (Openbox 仕様準拠の wlroots コンポジタ) へ移行。niri は撤去した。
regreet のセッション一覧には labwc のみが残る。

## 採用した labwc の特徴 (実機検証済み)

- NixOS 側に **`programs.labwc`** モジュールあり。これが systemPackages (labwc /
  labwc.desktop)、swaylock PAM、polkit / dconf / xwayland、xdg-desktop-portal-wlr、
  `runXdgAutostartIfNone` をまとめて有効化する。
- labwc は **起動時に自力で `graphical-session.target` を有効化**し dbus の
  activation env も更新する (niri-session 相当の wrapper 不要)。niri 時代と
  同じ `graphical-session.target` 前提の user サービスがそのまま動く。
- **ext-session-lock** (= swaylock) / **input-method-v2** (= fcitx5) /
  **wlr-output-power-management-v1** (= DPMS / wlopm) / **zwlr-foreign-toplevel**
  (= waybar taskbar) / **ext-workspace-manager** (= waybar workspaces) を実装。
- labwc 0.20.2 には overview がない (niri の Mod+O 相当は client-list-combined-menu
  で代替)。Home Manager に programs.labwc モジュールは無いので niri と同じ
  `files/` + `xdg.configFile` symlink 方式。

## 構成 (差分中心)

| 役割 | niri 時代 | labwc |
|---|---|---|
| WM | niri 26.04 (systemPackages) | **`programs.labwc.enable`** (`hosts/nixos/configuration.nix`) |
| WM 設定 | `home/files/niri/config.kdl` | `home/files/labwc/{rc.xml,menu.xml,environment}` + themes (`home/programs/labwc.nix`) |
| テーマ | (niri 内蔵) | Openbox 互換 themerc (Catppuccin-Latte) を `xdg.dataFile` |
| バー | waybar `niri/workspaces`+`niri/window` | waybar **`wlr/workspaces`**+**`wlr/taskbar`** |
| DPMS | `niri msg action power-off-monitors` | **wlopm** + `home/scripts/monitor-power` |
| スクショ | niri 内蔵 UI | grim/slurp (`home/scripts/screenshot` に full/window モード追加) |
| portal | gtk (+gnome 検討) | **xdg-desktop-portal-wlr** (programs.labwc が有効化)。labwc 同梱 portals.conf |

## 主要 keybind (labwc。W = Super) — Windows Keys 準拠

ウィンドウ操作 / スクショ / デスクトップは Windows のキー配置に揃えた。
旧 niri 系のキー (W-hjkl / W-f / W-c / W-o / PageUp/Dn / C-Print 等) は撤去済み。
注: labwc は単体修飾子 (W-S 等) のキーバインドを不支持 (keysym が必須) のため、
Windows の Win+S (検索) は `W-s` (Super+s) として割当てている。

| Key | 動作 | Windows 対応 |
|---|---|---|
| `W-Return`/`W-t` / `W-s` | foot / foot / fuzzel (検索) | Win+S (検索) |
| `W-e` / `W-r` | thunar / 実行ダイアログ (scripts/run) | Win+E / Win+R |
| `W-Up` / `W-Down` | 最大化 / 復元・最小化 (If: 最大化・タイル中なら UnSnap、でなければ Iconify) | Win+↑ / Win+↓ |
| `W-Left`/`W-Right` / `W-z` | 左右半画面スナップ / スナップ復元 | Win+←→ / Win+Z |
| `W-S-f` / `W-d` | フルスクリーン / デスクトップ表示 | (F11 相当) / Win+D |
| `A-Tab`/`A-S-Tab` / `W-Tab` | ウィンドウ切替 (thumbnail OSD) / タスクビュー相当 | Alt+Tab / Win+Tab |
| `A-F4` / `A-Space` | 閉じる / 窓メニュー | Alt+F4 / Alt+Space |
| `W-C-矢印` / `W-C-1..9` / `W-1..9` | デスクトップ切替 / 該当デスクトップへ / デスクトップへ (維持) | Win+Ctrl+←→ / Win+Ctrl+数字 |
| `W-S-矢印` / `W-C-S-矢印` | モニター間 窓移動 / フォーカス移動のみ | Win+Shift+矢印 (窓移動) |
| `Print`/`W-S-s`/`A-Print` | スクショ (画面 / 範囲 / ウィンドウ) | Print / Win+Shift+S / Alt+Print |
| `W-v` | クリップボード履歴 | Win+V |
| `W-l` | swaylock | Win+L |
| `W-S-p` | 全モニター電源 OFF (入力で復帰) | (Win+P 相当) |
| `W-S-r` | labwc 設定再読み込み (Reconfigure) | (labwc 独自) |
| `W-Escape` | キーバインド一時無効化 (VM 等に渡す) | (labwc 独自) |
| `W-S-e` / `C-A-Delete` | labwc 終了 | (labwc 独自) |
| 音量キー (XF86…) | wpctl (ロック中でも可) | (維持) |

## 適用済み手順

```bash
cd ~/dotfiles
git add -A && git commit -m "niri を labwc (オーバーラップ型) へ移行"
sudo nixos-rebuild switch --flake .#hinotori
```

**有効化は済** (2026-12-21: dry-build → switch 成功、labwc 0.20.2 / niri 撤去 /
regreet 一覧に labwc / config symlink 確認済)。次のログインから labwc。

## niri → labwc で起きた変更の検証

- [x] `programs.labwc.enable` 有効、`environment.systemPackages` から niri 削除
- [x] `/run/current-system/sw/share/wayland-sessions/` に labwc.desktop のみ
- [x] `~/.config/labwc/{rc.xml,menu.xml,environment}` と themes symlink
- [x] `labwc --version` → 0.20.2 (+xwayland +nls +rsvg +libsfdo)
- [ ] (要ログイン) regreet で「labwc」セッションで起動できる
- [ ] (要ログイン) `systemctl --user is-active graphical-session.target`
      (labwc は自力で target を上げる。niri のように別ラッパー不要)
- [ ] (要ログイン) 日本語入力 (foot / Firefox で Mozc)
- [ ] (要ログイン) waybar: `wlr/workspaces` (9 面) + `wlr/taskbar` + tray
- [ ] (要ログイン) `W-d` fuzzel / `W-Return` foot / スナップ / ワークスペース移動
- [ ] (要ログイン) swayidle 放置 → swaylock → `W-S-p` 電源 OFF → 復帰
- [ ] (要ログイン) `Print`/`C-Print`/`A-Print` スクショ、`C-A-v` 履歴
- [ ] (要ログイン) Firefox 画面共有 (wlr portal で動くはず)

## はまりポイント / 注意 (labwc)

- **`programs.labwc` を使う**: 昔ながらに systemPackages だけ入れると swaylock PAM /
  portal / autostart / graphical-desktop 等を自力で揃えることになる。モジュール経由が楽。
- **wlopm は出力名が必須**: `wlopm --off` 単体では `ERROR: '--off' needs an output name`。
  引数なし `wlopm` は全出力一覧 ("NAME on|off") を出すので、`monitor-power` スクリプトで
  列挙して順に処理している (swayidle / W-S-p 経由)。
- **labwc の Execute は execvp**: `~` のみ展開し shell は通さない。
  `$HOME` / `$foo` は展開されない (buf_expand_tilde は `~` のみ置換) ため、
  スクリプトは `~/.local/bin/...` のチルデ形式で呼ぶ (旧 `$HOME/...` 表記は
  リテラルパスとして静かに失敗していた)。引数は g_shell_parse_argv で分割される
  が、パイプ / リダイレクト / 変数など shell 機能は `sh -c '...'` で包むこと。
  user 環境 PATH には `~/.local/bin` と `~/.nix-profile/bin` が入るため
  `foot` / `thunar` 等の素のコマンドも解決する。
- **waybar**: niri の `niri/*` モジュールは使えない。`wlr/workspaces` は存在
  (sort-by-name 使用)。taskbar の format を `{icon}` にするとツールチップのみに。
- **fcitx5 起動**: labwc が XDG autostart を読み、加えて NixOS の
  `runXdgAutostartIfNone` (programs.labwc 経由) も有効なので手動サービスは不要。

## 画面共有 (Meet / Zoom) — labwc

niri 時代と違い **xdg-desktop-portal-wlr** を使う (programs.labwc が有効化、
labwc 同梱の `labwc-portals.conf` が labwc 環境で優先)。従って extraPortals へ
`xdg-desktop-portal-gnome` を足す手順は不要。Firefox で共有が効かなければ
`systemctl --user status xdg-desktop-portal` と portal 設定を確認。

## ロールバック

1. `git revert` 対象 (新しい順):
   - `docs: MIGRATION.md に niri → labwc 移行を追記`
   - `home: 周辺を labwc 前提へ見直し (waybar wlr / swayidle wlopm / script)`
   - `home: labwc 設定追加、niri 撤去`
   - `nixos: niri を labwc (programs.labwc) に置換`
2. あるいは直接 `configuration.nix` に `environment.systemPackages = [ pkgs.niri ];`
   を戻し `programs.labwc.enable = false;`、HM は niri.nix を復活 (git 履歴に残存)。
3. `sudo nixos-rebuild switch --flake .#hinotori && reboot`

---

# regreet → ly 移行 (2026-12-21)

グリーターを軽量 TUI へ変更。greetd + regreet (GTK/cage) をやめ、
単体 DM の **ly** (`services.displayManager.ly`) に置き換えた。

## 構成

| 項目 | 内容 |
|---|---|
| DM | ly 1.5.0 (`services.displayManager.ly.enable = true`)。greetd は無効化される |
| tty | tty1 固定 (モジュール既定) |
| セッション一覧 | `/etc/ly/config.ini` の `waylandsessions` = sessionData ディレクトリ。
  programs.labwc が登録する `services.displayManager.sessionPackages` の labwc.desktop が出る |
| セッション起動 | `setup_cmd` = `xsession-wrapper` (SDDM 等と同じ共通ラッパー。
  graphical-session.target / dbus 環境の面倒は regreet 時代と同じ仕組み) |
| PAM | サービス "ly" はモジュールが定義 |
| x11Support | `false` (X11 セッションは起動しない。XWayland は labwc 内で完結) |
| 設定 | `services.displayManager.ly.settings` (ini) で上書き可 (`/etc/ly/config.ini`) |

## 移行時に確認済みのこと

- `programs.labwc` の `sessionPackages` だけで ly のセッション一覧に
  labwc が出る (pathsToLink 依存では無い)。pathsToLink は rollback 用に残置
- ly の `path` (既定 `/run/current-system/sw/bin`) で labwc.desktop の
  `Exec=labwc` が解決できる
- xserver 無効構成でもビルド・起動 OK (`x_cmd`/`xauth_cmd` は空)
- switch 直後に display-manager.service (ly) が起動、失敗ユニットなし。
  `/nix/store/...-desktops/share/wayland-sessions/` = labwc.desktop のみ

## 所感 / 注意点
- ly は純粋な TUI。壁紙・マウス・テーマ性はゼロ (矢印/Tab でセッション選択)
- ログイン画面で日本語入力は不可 (どのグリーターでも同じ)
- `shadow` (パスワード非表示) 等は既定で有効。触るなら `ly.settings` 経由
  (`/etc/ly/config.ini` を直接編集しない — switch で飛ぶ)

## ロールバック (regreet へ戻す)

1. `git revert` 対象: `nixos: ログイン画面を greetd/regreet から ly (TUI) に変更`
2. あるいは `services.displayManager.ly` を消し、regreet ブロックを復活
   (git 履歴にあり):
   ```nix
   services.displayManager.regreet = {
     enable = true;
     font = { package = pkgs.plemoljp-nf; name = "PlemolJP Console NF"; size = 14; };
     settings.appearance.greeting_msg = "hinotori";
   };
   ```
3. `sudo nixos-rebuild switch --flake .#hinotori && reboot`

---

# vim.pack → NixVim 移行 (2026-12-22)

Neovim 設定を **NixVim** (nix-community/nixvim、Home Manager モジュール) へ移行した。
旧 `home/files/nvim` (生 Lua + vim.pack 実行時インストール) と `home/programs/neovim.nix` は削除済み。

## 採用方針

| 項目 | 内容 |
|---|---|
| フレームワーク | `inputs.nixvim = github:nix-community/nixvim`。**nixpkgs は追従させない** (公式推奨。nixvim 自身がテスト済み nixpkgs をピン留めし、独自インスタンスでビルドする) |
| 統合 | flake 内の `home-manager.users.yuro` の imports に `nixvim.homeModules.nixvim` を追加。HM の `useGlobalPkgs=true` と共存可 (nixvim 側は既定で自前 pkgs) |
| 設定ファイル | `home/programs/nixvim.nix` (HM スコープの入口) + `home/nixvim/*.nix` (nixvim スコープ。`programs.nixvim.imports` 経由で読み込み、prefix なしで書ける) |
| LSP / ツール | **Mason 廃止 → 全サーバー nixpkgs 提供版** (`lsp.servers.*`)。formatter も `conform-nvim.autoInstall` により nixpkgs パッケージが nvim ラッパーの PATH に自動投入される |
| 構成 | 完全宣言型。statusline/tabline は自作 Lua を廃止し **lualine** へ。incline は内蔵 render 採用 |
| 実機検証済み | `nvim 0.12.6` (nixvim ピン版)。ui2 有効・treesitter パーサ 319 個・全プラグイン setup・keymap / :T / catppuccin-latte / diagnostics 設定を確認 |

## 設定の入り方 (wrapRc について)

NixVim は standalone だと init をバイナリに埋め込むが、**HM モジュールでは `wrapRc = false` が既定**で、
`xdg.configFile."nvim/init.lua"` (生成 init.lua) + `nvim/queries/...` としてインストールされる。
`~/.config/nvim` は HM が管理するため、switch 時に旧 vim.pack 時代の symlink は自動的に置き換わる。

## 旧 Lua → NixVim 対応表

| 旧 | 新 (home/nixvim/) |
|---|---|
| plugin/options.lua | core.nix `opts` (`path`/`wildignore` は vim.opt の `"+="` 記法で追加。`formatoptions:append("r")` は `extraConfigLuaPre`) |
| plugin/keymaps.lua | core.nix `keymaps` |
| plugin/autocmds.lua | core.nix `autoCmd` + `plugins.lsp.keymaps` (diagnostic/lspBuf/extra)。documentHighlight は raw autocmd で移植 |
| plugin/clipboard.lua | core.nix `clipboard.register = "unnamedplus"` + `providers.wl-copy` |
| plugin/commands.lua (`:T`) | core.nix `userCommands.T` |
| plugin/modes.lua | core.nix `extraConfigLuaPost` (モード別 cursorline 色。**唯一そのまま残った自作 Lua**) |
| plugin/statusline.lua / tabline.lua | statusline.nix = **lualine** (branch/filename + extensions=["aerial"] で breadcrumbs + LSP クライアント raw 成分 / tabline は "tabs" + fmt)。旧 statusline の LSP progress 文字列表示は非対応 (デグレ) |
| after/plugin/colorscheme.lua | ui.nix `colorschemes.catppuccin.settings` (flavour=latte 等そのまま) |
| after/plugin/ui.lua | ui.nix (indent-blankline / rainbow-delimiters / todo-comments / which-key) |
| after/plugin/incline.lua | ui.nix `extraPlugins` (incline-nvim) + setup。**自作 render は廃止し内蔵 render** (diagnostics + git diff 件数) |
| after/plugin/completion.lua | completion.nix `plugins.blink-cmp.settings` |
| after/plugin/editor.lua | editing.nix (autopairs / ts-autotag / hop) |
| after/plugin/git.lua | git.nix (gitsigns / neogit / diffview / git-conflict) |
| after/plugin/lsp.lua | lsp.nix。Mason の `ensure_installed` → `lsp.servers.{clangd, rust_analyzer, lua_ls, gopls, dockerls, docker_compose_language_service, html, cssls, vtsls, svelte, astro, tailwindcss, biome, eslint, pyrefly, ruff, taplo, gleam}` を個別 enable。**roslyn.nvim (実行時 DL) → `lsp.servers.roslyn_ls` (nixpkgs roslyn-ls)**。gleam も nixpkgs 版 |
| after/plugin/conform.lua | lsp.nix `plugins.conform-nvim`。prettier/biome 排他選択 + rustywind 条件のみ raw 関数で移植 |
| after/plugin/treesitter.lua | treesitter.nix。**パーサは nixpkgs 提供 (既定で全 grammar = 319 個)**。実行時ビルド不要のため FileType で `vim.treesitter.start()` する自前 autocmd と gcc 依存を廃止 |
| after/plugin/telescope.lua | telescope.nix (既知拡張 file-browser/undo は `extensions.*`、emoji は `extraPlugins` + raw load_extension) |
| after/plugin/test.lua | test.nix `plugins.neotest.adapters.{golang, dotnet}` |
| after/ftplugin/{qf,help}.lua | core.nix `autoCmd` FileType qf/help |
| init.lua の ui2 有効化 | core.nix `extraConfigLuaPre` の pcall (nixvim がビルドする nvim 0.12.6 で動作確認済) |

## 注意点 / はまりポイント (実測)

- **`nixvim.homeModules.nixvim`** を import した input は flake の outputs 引数に名前を列挙しないと
  (`{ nixpkgs, ..., nixvim, ... }`)「undefined variable nixvim」になる
- **vim オプションは `opts`** (`options` は NixOS モジュール構文と衝突してエラー)
- `opts` は生の `vim.opt[k] = v` に変換される。list オプションの追加は `"+=..."` 記法で OK だが、
  **flag オプション (formatoptions 等) では `"+=x"` は使えず E539 になる** → `extraConfigLuaPre` で
  `vim.opt.formatoptions:append("r")`
- ユーザーコマンドは `userCommands` (command = mkRaw "...")
- **`lsp` は `plugins.lsp`** (トップレベル `lsp` は onAttach/inlayHints のエイリアスのみ)。
  `plugins.lsp.keymaps.diagnostic/lspBuf` は**文字列アクション専用** (raw 関数は `extra` へ)
- keymap の `desc` はトップレベルではなく **`options.desc`**
- colorscheme は `plugins.catppuccin` ではなく **`colorschemes.catppuccin`**
- **ライセンス unfree (非商用) プラグイン**: git-conflict.nvim と telescope-emoji.nvim。
  `programs.nixvim.nixpkgs.config.allowUnfreePackages` で明示許可 (home/programs/nixvim.nix)。
  不要なら各モジュールで enable = false にして許可リストからも削除すること
- **nvim-snippets は nvim-cmp 前提**で setup 時に `require'cmp'` 失敗 → blink.cmp 構成では入れない
  (blink.cmp の snippets ソースは組み込み。旧構成にもスニペット収集プラグインは無かった)
- `plugins.lsp.servers.rust_analyzer` は cargo/rustc を実行環境に要求する警告を出す。
  mise の rust が PATH に居れば OK (nvim ラッパーは元の PATH を維持する)
- 検証は `nix build` 後に生成的 init.lua を XDG_CONFIG_HOME で差し替えて headless で
  `require`/`maparg`/`vim.lsp.config.*` を確認するのが確実 (旧 ~/.config/nvim が
  残っているとそちらが読み込まれる点に注意。実環境では switch で消える)

## 検証方法 (switch 前)

```bash
# nixvim のラッパーを直接ビルド
nix build --no-link '.#nixosConfigurations.hinotori.config.home-manager.users.yuro.programs.nixvim.build.package'

# 生成的 init.lua (HM が ~/.config/nvim/init.lua として配置するものと同じ)
nix build --out-link /tmp/initlink --impure --expr \
  'let f = builtins.getFlake (toString ./.); in f.nixosConfigurations.hinotori.config.home-manager.users.yuro.programs.nixvim.build.initSource'
mkdir -p /tmp/nvc/nvim && ln -sf /tmp/initlink /tmp/nvc/nvim/init.lua
XDG_CONFIG_HOME=/tmp/nvc <built-nvim>/bin/nvim --headless "+q"   # エラーなしを確認
```

## switch 後の掃除 (任意)

```bash
# vim.pack / Mason の残骸 (旧 HM 世代の ~/.config/nvim symlink は switch で消える)
rm -rf ~/.local/share/mason
rm -rf ~/.local/share/nvim/site/pack/*   # vim.pack が置いた pack 群 (存在する場合)
```

## ロールバック

1. `git revert` 対象:
   - `nvim: vim.pack 構成を NixVim へ移行`
2. または flake の `nixvim` input / imports を戻し、`home/files/nvim` と
   `home/programs/neovim.nix` を git 履歴から復活、packages.nix の gcc を復元
3. `sudo nixos-rebuild switch --flake .#hinotori`

---

# ext4 → disko (btrfs サブボリューム) 移行 (2026-12-22)

## 目的

インストール時のディスクパーティショニング / フォーマットを宣言的にする
(nix-community/**disko**、v1.13.0 を flake にピン留め)。
再インストールや同一構成のマシン展開を 2 コマンドで完結させる。

## レイアウト (hosts/nixos/disko.nix)

| パーティション / サブボリューム | マウント先 | 備考 |
| --- | --- | --- |
| ESP (1GiB, vfat) | `/boot` | systemd-boot (従来構成を維持) |
| `@` (btrfs) | `/` | compress=zstd |
| `@home` | `/home` | compress=zstd |
| `@nix` | `/nix` | compress=zstd, noatime。ロールバックで Nix store を巻き込まない |
| `@log` | `/var/log` | compress=zstd |
| `@docker` | `/var/lib/docker` | compress=zstd, noatime。イメージ/コンテナデータを分離 |
| `@postgres` | `/var/lib/postgresql` | compress=zstd, noatime。PostgreSQL データ (services.postgresql の dataDir と一致) |
| `@ollama` | `/var/lib/ollama` | compress=zstd, noatime。Ollama モデルデータ (services.ollama の home/modelsDir と一致) |

- ディスク指定は `/dev/disk/by-id/nvme-WD_BLACK_SN8100_2000GB_26011L800052`(by-id。`/dev/nvmeXnY` の名前入替に強い)
- fstab 上は disko が付与する GPT パーティションラベル(`by-partlabel/disk-main-*`)参照になる
- swap なし(現状踏襲)。ハイバーネート非対応のまま
- `systemd.services.docker.after = [ "var-lib-docker.mount" ]` を追加
  (nixos-rebuild switch 初回有効化時のマウント前起動防止。ordering-only なのでマウント未導入環境でも害なし)
- 同様に `postgresql` → `var-lib-postgresql.mount`、`ollama` → `var-lib-ollama.mount`
  の after を設定

## 追加サービス (2026-12-23)

| サービス | 設定 | 待ち受け | データ |
| --- | --- | --- | --- |
| PostgreSQL 18 | `services.postgresql.enable = true`(宣言的初期化なし。初回起動時に initdb、DB/ロールは `createuser`/`createdb` で追加) | localhost:5432 のみ | `@postgres` |
| Ollama 0.40 | `services.ollama = { enable = true; package = pkgs.ollama-rocm; }` | 127.0.0.1:11434 のみ | `@ollama` |

- GPU: AMD Radeon RX 9070 XT (gfx1201 / RDNA4)。**ROCm ビルド (`ollama-rocm`) を明示。
  現行 ROCm は gfx1201 が公式サポート範囲のため `rocmOverrideGfx` 不要**
- どちらも LAN 公開しない(firewall 変更なし)。クライアント側は `systemctl status ollama` /
  `ollama list`(システムサービス宛)、`psql` は `sudo -u postgres psql` から
- データ消去の注意: 再インストールは `/var/lib/postgresql`(DB)と `/var/lib/ollama`(モデル)
  も対象。DB ダンプと必要モデルの再取得を準備すること

## ⚠️ 警告

- `--mode destroy,format,mount` は **ディスクを全消去**する(/home、Docker データ含む)。
  事前に `/home/yuro` のバックアップこと。git に載らない ~/.local 配下も同様。
- 実行はライブ USB 上を推奨(稼働中のシステムディスク自身を消そうとすると失敗する)。
- 通常のリビルド(`nixos-rebuild switch`)で再フォーマットは走らない
  (disko は未フォーマット / 未マウントのときだけ action する)。設定は常時組み込みのまま。
- **現行 ext4 システムのまま本構成を `nixos-rebuild switch` しないこと**。
  btrfs サブボリューム前提の fstab が生成され、次回起動時にマウント失敗で
  emergency mode になる。有効化は下記の手順で再インストールした瞬間から。

## 再インストール手順 (ライブ USB から)

```bash
# 0. NixOS インストーラ USB でブート (UEFI)、ネットワーク接続
# 1. リポジトリ取得
git clone https://github.com/SuperYuro/dotfiles ~/dotfiles && cd ~/dotfiles

# 2. 対象ディスク確認 (by-id が hosts/nixos/disko.nix の指定と一致すること)
lsblk -d -o NAME,MODEL,SIZE,ID

# 3. パーティション作成 + フォーマット + /mnt へマウント  ← ここで全消去
sudo nix --experimental-features "nix-command flakes" \
  run github:nix-community/disko/latest -- --flake .#hinotori --mode destroy,format,mount

# 4. マウント確認 (ESP + /, /home, /nix, /var/log,
#    /var/lib/docker, /var/lib/postgresql, /var/lib/ollama の 8 点)
mount | grep /mnt

# 5. NixOS インストール (root / yuro のパスワードを聞かれる)
sudo nixos-install --flake .#hinotori

# 6. 再起動 (USB 抜く)
sudo reboot
```

## 検証済み項目 (2026-12-23、実機 eval)

- `nix eval .#nixosConfigurations.hinotori.config.fileSystems` →
  `/`, `/boot`, `/home`, `/nix`, `/var/lib/docker`, `/var/lib/postgresql`,
  `/var/lib/ollama`, `/var/log` の 8 点(disko 供給)
- `config.boot.supportedFilesystems` → btrfs / vfat
- `config.environment.etc.fstab.text` → subvol 付き 8 エントリ確認
- `services.postgresql.package.version` → 18.7、`services.ollama.package.version` → 0.40.17 (rocm、toplevel に rocsparse 等 ROCm 依存が入ることを dry-run で確認)
- `config.system.build.diskoScript` / `toplevel` のビルド(dry-run)成功

## ロールバック (disko 撤去)

1. `git revert` 対象: 「disko 導入」コミット
2. 旧 UUID マウントに戻す場合は `hardware-configuration.nix` の fileSystems を
   git 履歴から復元(UUID は現行実機のものに要読替: `blkid`)
3. `sudo nixos-rebuild switch --flake .#hinotori`

# impermanence 有効化 — / を毎ブートでリセット (2026-12-24)

## 目的

起動のたびにルートサブボリューム `@` を作り直し、宣言した状態だけを
`@persistent` (/persistent) に残す (nix-community/**impermanence**)。
「触ったもの・試したものが再起動で消える」ことで、システムを宣言的な
NixOS 設定 + 明示した永続データの状態に常に保つ。

## 設計 (hosts/nixos/impermanence.nix)

| 領域 | サブボリューム | 再起動後の挙動 |
| --- | --- | --- |
| `/` | `@` | **リセット**。initrd の `wipe-root` unit が旧 `@` を `old_roots/<timestamp>` へ退避し、新しい空 `@` を作成。/etc 等は stage-2 で toplevel から再生成 |
| `/home` | `@home` | 無傷 (独立サブボリューム)。HM の dotfiles もそのまま |
| `/nix` | `@nix` | 無傷 |
| `/var/log` | `@log` | 無傷 |
| `/var/lib/docker` | `@docker` | 無傷 |
| `/var/lib/postgresql` | `@postgres` | 無傷 |
| `/var/lib/ollama` | `@ollama` | 無傷 |
| `/persistent` | `@persistent` | **新規追加**。永続状態の置き場 (disko でマウント、neededForBoot) |

- 旧 `@` は同じ btrfs ツリー直下の `old_roots/<timestamp>` に 30 日間保持
  (クラッシュ/停電時のフォレンジック用)。経過分は次回ブート時に自動削除
- `/home` は永続維持する方針のため、Home Manager 側の `home.persistence` は不使用
- flake 入力 `impermanence`(nix-community/impermanence、master 追従。
  開発用 nixpkgs/HM 入力は `follows = ""` で分離)

### 永続化する状態 (environment.persistence."/persistent")

| パス | 内容 |
| --- | --- |
| `/etc/NetworkManager/system-connections` | 接続プロファイル |
| `/var/lib/NetworkManager` | NM 状態 (DHCP リース等) |
| `/var/lib/nixos` | uid/gid マigration記録 (必須。無いとサービスユーザーの所有者追跡が壊れる) |
| `/var/lib/bluetooth` | Bluetooth ペアリング情報 |
| `/root/.ssh` | root の authorized_keys 等 |
| `/etc/machine-id` | マシン ID |
| `/var/lib/systemd/random-seed` | systemd 乱数シード |
| `/etc/ssh/ssh_host_{rsa,ed25519,mldsa44_ed25519}_key{,.pub}` | OpenSSH ホスト鍵 (26.11 既定の 3 種)。method=auto: 初回は symlink → sshd-keygen.service が /persistent 側に実体を書き、以降は bind マウント |

追加したいものが出てきたら `directories` / `files` に追記 → switch →
(初回は) 再起動でバインドマウントされる。

## ⚠️ 前提: 現行機はまだ ext4

**2026-12-24 現在、稼働システムは ext4 のまま** (disko/btrfs 再インストールが
未実施)。impermanence は btrfs サブボリューム前提のため、**現行 ext4 システムで
の switch は不可** (disko 節の警告と同一理由)。本構成は下記の手順で
disko 再インストールと同時に有効化する。

## 有効化手順 (ライブ USB、disko 再インストールと同時)

```bash
# 0. 既存の準備 (disko 節参照): /home バックアップ、PostgreSQL ダンプ、必要モデル一覧
# 1-3. disko 節の手順どおり (clone → lsblk 確認 → disko destroy,format,mount)
#      @persistent も disko が自動作成する (hosts/nixos/disko.nix に追加済み)

# 4. (任意だが推奨) 既存バックアップからのシード
#    ※ 無くても初回起動時に自動生成されるが、SSH 鍵の指紋がリセットされる
sudo mkdir -p /mnt/persistent/etc/ssh /mnt/persistent/etc/NetworkManager
#   旧システムのバックアップから鍵と接続設定を引き継ぐ例:
#   sudo cp -a backup/etc/ssh/ssh_host_* /mnt/persistent/etc/ssh/
#   sudo cp -a backup/etc/NetworkManager/system-connections /mnt/persistent/etc/NetworkManager/

# 5. nixos-install (disko 節と同一)。以後は下で説明する初回検証へ
sudo nixos-install --flake .#hinotori
```

## 第一段階: 初回ブート検証 (wipe はまだ無効)

impermanence.nix の `wipe-root.enable` は現状 `false`(persistence バインドのみ有効)。
初回ブート後に確認:

- `findmnt /persistent` → btrfs subvol=@persistent
- `findmnt -t none | grep persistent` → declarative な bind マウントが並ぶ
  (NetworkManager / nixos / bluetooth / root.ssh)
- `cat /etc/machine-id` が 32hex、`ls /persistent/etc/ssh/` にホスト鍵実体あり
- NetworkManager / sshd / docker / postgresql / ollama / ly+labwc 正常
- `systemctl --failed` ゼロ

## 第二段階: wipe 有効化

1. `hosts/nixos/impermanence.nix` の `wipe-root.enable` を `true` に変更
2. `sudo nixos-rebuild switch --flake .#hinotori`
3. 再起動後の確認:
   - `/` がまっさら (`ls /tmp` は空、/etc は nix 再生成分のみ)
   - `sudo mkdir /mnt/x && sudo mount -o subvol=/ /dev/disk/by-partlabel/disk-main-root /mnt/x && ls /mnt/x/old_roots` → 退避済み
   - `/home`・Docker・PostgreSQL・Ollama 健在 / SSH 指紋不変 / `systemctl --failed` ゼロ

## 緊急停止 / リストア

- **リセットだけ止めたい**: ブートメニューで `e` → カーネル行末尾に
  `impermanence=off` → 旧 `@` のまま起動 (調査用)
- **旧ルートへ戻す**: 上記で起動するかライブ USB から
  ```bash
  sudo mount -o subvol=/ /dev/disk/by-partlabel/disk-main-root /mnt
  sudo btrfs subvolume delete /mnt/@          # 壊れた新 @ を削除
  sudo mv /mnt/old_roots/<timestamp> /mnt/@   # 退避済みを復元 (mv = リネーム)
  ```
- **wipe 自体のロールバック**: `git revert` (impermanence コミット) →
  ライブ USB から再インストール。/persistent・old_roots は放置で無害

## 検証済み項目 (2026-12-24、実機 eval / build)

- `config.fileSystems` → 9 点 (`/persistent` 増)。fstab の /persistent 行は
  `x-initrd.mount,compress=zstd,subvol=@persistent`(initrd でマウント)
- initrd 内 `wipe-root.service`: `Before=sysroot.mount` /
  `Requires=dev-disk-by\x2did-nvme-...device` / PATH に btrfs-progs・kmod 確認
- 26.11 では scripted initrd 削除の影響で `boot.initrd.systemd.enable` の設定は
  不要 (設定すると assert 失敗)。`boot.initrd.systemd.services` はそのまま使用可
- toplevel / initialRamdisk(wipe=on) のビルド成功

# パスワード永続化 (hashedPasswordFile) (2026-12-26)

## 方針

yuro ユーザーのパスワードを、**リポジトリに平文もハッシュも残さない方式**で永続する。
wipe-root 下では `/etc/shadow` が毎ブート wipe され設定から再生成されるため、
「passwd で変更したものを再起動またぎで残す」ことは wipe-root と構造的に両立しない。
よって方針は **インストール時宣言的にパスワードを確定し、後で passwd は使わない**。

## 仕組み (ソース確認済み: nixpkgs 26.11 / impermanence pin)

- `users.users.yuro.hashedPasswordFile` の型は `nullOr str` → **Nix store にコピーされず**、
  リポジトリにはパス文字列のみが残る (平文もハッシュも git に載らない)
- `update-users-groups.pl` は **毎 activation に実行中にこのファイルを読む** (`read_file`;
  ファイル欠如時は警告 + パスワード `!` ロック) → ファイルが実行時の権威 (source of truth)
- ファイルは `/persistent/etc/yuro-pass-hash` (`@persistent` 上) に置く → wipe-root をまたいで生存
- `/etc/shadow` 自体の永続化は不要: wipe-root 下では毎ブート wipe されるが、perl が毎ブート
  ファイルから再生成するため、パスワードは常に正しい値になる
- `/persistent` は `neededForBoot` (initrd マウント) → stage-2 の activation スクリプトより
  常に利用可能で、順序に依存しない

### なぜ impermanence で /etc/shadow を永続化しないか (採用しなかった理由)

- `mount-file.bash` は対象ファイルが実体として在る (非空) と exit 1
  ("A file already exists at ...!") → wipe-root 無効 (現状) では**毎ブート failed unit**
- wipe-root 下では `update-users-groups.pl` が毎 activation に全ファイルをアトミック書換
  (temp+rename) するため、bind マウント/symlink を新規実体ファイルへ置き換えてしまい、
  `/persistent/etc/shadow` は生成されない (**静かに無効**)。
  (nixpkgs の userborn モジュール自身のコメントが裏付け:
  "Re-mount after userborn's atomic rename replaces the inode")
- 結論: shadow 永続化は wipe-root 下で「passwd 変更の永続化」を果たせない。
  パスワードは宣言的であるべき、という impermanence の契約に归着する。

## 初回のみセットアップ (bootstrap)

⚠️ **ファイル欠如時はパスワードが `!` ロックされログイン不可。** wipe-root 下ではファイル作成で
自己回復するが、wipe-root 無効下では `mutableUsers = true` によりロックエントリが保持され
続行 → 救済が必要 (カーネル行 `init=/bin/sh` またはライブ USB)。ついては `initialPassword` で bootstrap:

1. 新 config を適用 → 初回ブート → yuro として `initialPassword` ("change-me") でログイン
2. ハッシュ生成: `mkpasswd -m sha-512` (または `openssl passwd -6`。どちらも `$6$...` 形式)
3. ファイル配置 (0600 root:root):
   ```bash
   sudo sh -c 'umask 077; printf "%s\n" "$HASH" > /persistent/etc/yuro-pass-hash'
   ```
   (またはインストール時にライブ USB から直接作成: disko マウント後の `@persistent` に
   書き込む。その場合 `initialPassword` は最初から不要)
4. 再起動して確認 → **configuration.nix から `initialPassword` 行を削除**して rebuild

## 注意点

- wipe-root 無効下では既存 `/etc/shadow` エントリが全パスワードオプションより優先される
  (mutableUsers=true の保持挙動) → ファイルの真の権威は wipe-root 有効化時。それまでは
  initialPassword エントリが有効 (動作には影響なし)
- ハッシュファイルを削除した場合: wipe-root 下ではファイル復帰までログイン不可、
  wipe-root 無効下では恒久ロックアウト → 救済が必要
- `users.mutableUsers` は既定 `true` のまま (変更なし)
- ハッシュファイルは impermanence の永続化エントリではない — `@persistent` サブボリューム上の
  素のファイル (perl が stage-2 で `/persistent/...` パスを直接読む。bind 宣言不要)

# パフォーマンス調整 (2027-01-02)

総合チューニング。動機は llama.cpp server 常時 ~83GiB RSS + Firefox 多タブで
MemFree が 1GiB 割れまで詰まっていたこと (スワップ無し構成)。変更はすべて
`hosts/nixos/configuration.nix` (「---- パフォーマンス調整 ----」節) と
`hosts/nixos/disko.nix`。

## 採用したもの

| 変更 | 内容 | 効果 |
| --- | --- | --- |
| zram | `services.zram-generator` (zstd, `zram-size = ram / 8` ≈ 16GiB, prio 100) | spike 吸収 / OOM kill 防止。`boot.kernelModules = [ "zram" ]` 必須 (.ko なので) |
| power-profiles-daemon | `services.power-profiles-daemon.enable` | amd-pstate EPP を `powerprofilesctl` で切替可能に (既定 balanced) |
| nmi_watchdog | `boot.kernel.sysctl."kernel.nmi_watchdog" = 0` | 不要な割り込み overhead 削減 |
| journald | `services.journald.settings.Journal.SystemMaxUse = "2G"` | @log 肥大防止 (既定は FS の 15% = 2TB だと数百 GB) |
| wait-online | `systemd.services.NetworkManager-wait-online.wantedBy = lib.mkForce [ ]` | 起動 -2.9s (critical-chain の docker→graphical を阻塞していた) |
| noatime | disko の @/@home/@log/@persistent に追加 (他サブボリュームと統一) | 小さな書込 IO 削減。switch で remount 済み |
| nix GC | `nix.gc.automatic` weekly / 30d | store 肥大防止。`auto-optimise-store` はビルド毎の重複ハッシュ走査で遅くなるため false のまま、`nix store optimise` は手動で |

## 26.11 でのはまりポイント (実測)

- `networking.networkmanager.wait-online` / `waitOnline` オプションは**廃止済み**。
  networkmanager.nix が `NetworkManager-wait-online` の wantedBy を無条件設定する
  ため、`systemd.services.NetworkManager-wait-online.wantedBy = lib.mkForce [ ]` で外す。
- `services.journald.extraConfig` も廃止 → `services.journald.settings.Journal.*` に移行。
- zram-generator のセクション名は**デバイス名そのまま (`[zram0]`)** が必須。
  `[zram]` にすると "Ignoring section" され、setup が `Device zram0 not found` で失敗する。
  キーも `compression-algorithm` (=`zstd`)。`zram-size` 未指定の既定は
  `min(ram/2, 4096)` MB で小さいので_expr式で明示 (`ram / 8`)。
- zram setup は generator 起動順の関係で switch 中に自動では走らないことがある
  (モジュール側 `restartIfChanged = false`)。手動反映は `modprobe zram` 後
  `systemctl start systemd-zram-setup@zram0.service`。恒久反映は再起動で。

## 据え置き / 未実施 (候補)

- `-fa` (Flash Attention): llama.cpp サーバーは pi ハーネスが起動しており
  flags は dotfiles 外。現状 `--cpu-moe` + `-ctk/-ctv q8_0`。VRAM は
  14.2/17.1GiB (83%) でほぼ満杯のため、追加オフロード余地は小さい。
- Ollama: `ollama ps` 空 = llama.cpp との二重ロード無し。未使用時はこのまま。
- `powerprofilesctl set performance`: 恒久指定は HW ランタイム状態なので宣言せず。
  必要時に手で設定 (再起動で balanced に戻る)。
- 実測ベースライン (2027-01-02): 起動 26.0s (userspace 5.3s) / journal 121M /
  dead paths 179。再起動後に `systemd-analyze` で比較すること。
