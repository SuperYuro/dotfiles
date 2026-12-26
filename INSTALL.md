# インストール手順 (hinotori)

このリポジトリは **hinotori** (x86_64-linux) の NixOS 26.11 + Home Manager + NixVim の
宣言的設定です。新規インストール / 再インストールは **ライブ USB から disko → nixos-install**
の流れで行います。

詳細な経緯・はまりポイント・ロールバック手順は [MIGRATION.md](MIGRATION.md) 参照。

## ⚠️ 事前確認

- `disko --mode destroy,format,mount` は **ディスクを全消去**します
  (`/home`、Docker、PostgreSQL、Ollama のデータ含む)。
  事前に `/home` のバックアップ、PostgreSQL のダンプ、必要な Ollama モデルの一覧を準備してください。
- 実行は **ライブ USB** から行います。稼働中のシステムディスク自身を消そうとすると失敗します。
- `hosts/nixos/disko.nix` のディスク指定
  `/dev/disk/by-id/nvme-WD_BLACK_SN8100_2000GB_26011L800052`
  と `lsblk -d -o NAME,MODEL,SIZE,ID` の結果が一致することを確認してください。
- **現行 ext4 システムのままこの構成で `nixos-rebuild switch` しないでください**。
  btrfs サブボリューム前提の fstab が生成され、次回起動時にマウント失敗で
  emergency mode になります。有効化は下記の再インストールからです。
- 現状 `hosts/nixos/impermanence.nix` の `wipe-root.enable` は `false`
  (persistence バインドのみ有効)。`configuration.nix` に `initialPassword = "change-me"` が
  bootstrap 用として残っています (ハッシュファイル作成後に削除すること)。

## 手順 (ライブ USB)

```bash
# 0. NixOS インストーラ USB でブート (UEFI)、ネットワークに接続

# 1. リポジトリ取得
git clone https://github.com/SuperYuro/dotfiles ~/dotfiles && cd ~/dotfiles

# 2. 対象ディスク確認 (by-id が disko.nix の指定と一致すること)
lsblk -d -o NAME,MODEL,SIZE,ID

# 3. パーティション作成 + フォーマット + /mnt へマウント  ← ここで全消去
sudo nix --experimental-features "nix-command flakes" \
  run github:nix-community/disko/latest -- \
  --flake .#hinotori --mode destroy,format,mount

# 4. マウント確認 (ESP + /, /home, /nix, /var/log,
#    /var/lib/docker, /var/lib/postgresql, /var/lib/ollama, /persistent の 9 点)
mount | grep /mnt

# 5. (推奨) yuro のパスワードハッシュを事前配置
#    これをしておくと initialPassword が不要になる
HASH=$(openssl passwd -6)
printf '%s\n' "$HASH" | sudo tee /mnt/persistent/etc/yuro-pass-hash > /dev/null
sudo chmod 600 /mnt/persistent/etc/yuro-pass-hash

# 6. NixOS インストール (root / yuro のパスワードを聞かれる)
sudo nixos-install --flake .#hinotori

# 7. 再起動 (USB を抜く)
sudo reboot
```

## 初回ログイン後

### パスワードの bootstrap (手順 5 をスキップした場合)

`users.users.yuro.hashedPasswordFile` は `/persistent/etc/yuro-pass-hash` を
毎 activation で読む実装です。ファイル欠如時はパスワードが `!` ロックされ
ログイン不可になるため、必ず作成してください (**平文もハッシュも git にコミットしないこと**)。

1. `yuro` で `initialPassword` (`change-me`) でログイン
2. `mkpasswd -m sha-512` (または `openssl passwd -6`) でハッシュ生成 (`$6$...` 形式)
3. `/persistent/etc/yuro-pass-hash` に `0600 root:root` で配置
4. `hosts/nixos/configuration.nix` から `initialPassword` 行を削除して rebuild

```bash
HASH=$(openssl passwd -6)
printf '%s\n' "$HASH" | sudo tee /persistent/etc/yuro-pass-hash > /dev/null
sudo chmod 600 /persistent/etc/yuro-pass-hash

cd ~/dotfiles
# configuration.nix の initialPassword 行を削除後:
sudo nixos-rebuild switch --flake .#hinotori
```

### 確認チェックリスト

- [ ] `findmnt /persistent` → btrfs `subvol=@persistent`
- [ ] `findmnt -t none | grep persistent` → declarative な bind マウント
- [ ] `systemctl --failed` がゼロ
- [ ] ly で labwc セッションにログイン、
      `systemctl --user is-active graphical-session.target` が active
- [ ] fcitx5 + Mozc 入力 (foot / Firefox)
- [ ] waybar: `wlr/workspaces` + `wlr/taskbar` + tray
- [ ] `echo $SHELL` → zsh、プロンプトが自作プロンプト
- [ ] `mise install` → node / go / rust が入る (`mise ls`)
- [ ] PostgreSQL / Ollama / Docker が正常起動

詳細は [MIGRATION.md](MIGRATION.md) の各移行セクションのチェックリスト参照。

## 日常の更新

```bash
cd ~/dotfiles
sudo nixos-rebuild dry-build --flake .#hinotori   # 事前確認
sudo nixos-rebuild switch --flake .#hinotori
```

グラフィカル/セッション変更後は再ログイン (fcitx5 は logout/login)。
disko は通常の switch では再フォーマットされません (未フォーマット/未マウント時のみ action)。

## 関連ドキュメント

- [MIGRATION.md](MIGRATION.md): 移行の経緯、impermanence の段階導入
  (wipe-root 有効化)、ロールバック手順、NixVim の switch 前検証など
