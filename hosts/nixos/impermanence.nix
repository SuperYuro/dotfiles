# impermanence: 起動のたびに / を巻き戻し、宣言した状態だけを永続化する
#
# 設計 (disko レイアウトは hosts/nixos/disko.nix 参照):
#   - @ サブボリューム (/) は initrd 内の wipe-root サービスにより
#     old_roots/<timestamp> へ退避され、新しい空の @ が作成される。
#     NixOS は stage-2 で /etc 等を toplevel から再生成するため、
#     空のルートサブボリュームでもそのまま起動できる。
#   - /home・/nix・/var/log・/var/lib/{docker,postgresql,ollama} は
#     独立サブボリュームなのでリセット対象外 (そのまま永続)。
#   - リセット後に残すシステム状態は @persistent (/persistent) に置き、
#     environment.persistence."/persistent" でバインドマウント宣言する。
#   - Home Manager 側 (home.persistence) は /home を永続維持する方針のため不使用。
#
# 緊急停止 (リセットをスキップ):
#   systemd-boot メニュー (e でエントリ編集) でカーネルコマンドラインに
#   `impermanence=off` を付与して起動する。
#   完全破損時のリストア手順は MIGRATION.md「impermanence 有効化」参照。
{ config, pkgs, utils, ... }:

let
  # データディスク (@ / old_roots / @persistent を含む btrfs)。disko.nix と一致。
  dataDevice = "/dev/disk/by-id/nvme-WD_BLACK_SN8100_2000GB_26011L800052";
in
{
  # 注: 26.11 では scripted initrd が削除され systemd initrd 固定になったため、
  # boot.initrd.systemd.enable の設定は不要 (設定すると assert で失敗する)。

  # /persistent を initrd でマウント (impermanence の早期バインドマウントに必須)。
  fileSystems."/persistent".neededForBoot = true;

  # ---- ルートリセット (initrd) ----
  boot.initrd.systemd.services.wipe-root = {
    # 段階導入フラグ: 第一段階 (persistence バインドのみ) を nixos-rebuild switch
    # で確認できた後、true に切り替えて再起動する (MIGRATION.md 手順 6/7)。
    enable = false;

    # initrd 内 PATH にツールを明示 (btrfs subvolume 操作・GNU stat/find/grep/date)。
    path = [
      pkgs.btrfs-progs
      pkgs.coreutils
      pkgs.findutils
      pkgs.gnugrep
      pkgs.kmod
      pkgs.util-linux
    ];

    unitConfig.DefaultDependencies = false;
    serviceConfig.Type = "oneshot";
    wantedBy = [ "initrd.target" ];
    before = [ "sysroot.mount" ];
    requires = [ "${utils.escapeSystemdPath dataDevice}.device" ];
    after = [
      "${utils.escapeSystemdPath dataDevice}.device"
      # (ハイバネーション list 許可があれば) 許容が終わってからデータに触れる
      "local-fs-pre.target"
    ];

    script = ''
      # 緊急停止: カーネルコマンドラインに impermanence=off なら一切何もしない
      if grep -qw 'impermanence=off' /proc/cmdline; then
        echo "impermanence: skipping root wipe (impermanence=off)"
        exit 0
      fi

      modprobe btrfs || true
      mkdir -p /btrfs_tmp
      # デバイス出現を最大 60 秒リトライ (udev のタイミング保険)
      i=0
      until mount -o subvol=/ ${dataDevice} /btrfs_tmp; do
        i=$((i + 1))
        if [ "$i" -ge 60 ]; then
          echo "impermanence: failed to mount ${dataDevice}"
          exit 1
        fi
        sleep 1
      done
      trap 'umount /btrfs_tmp' EXIT

      # 旧ルートを old_roots/<timestamp> へ退避 (クラッシュ等のフォレンジック用)
      if [[ -e /btrfs_tmp/@ ]]; then
        mkdir -p /btrfs_tmp/old_roots
        timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/@)" "+%Y-%m-%-d_%H:%M:%S")
        mv /btrfs_tmp/@ "/btrfs_tmp/old_roots/$timestamp"
      fi

      # 30 日経過した旧ルートは自動削除
      for i in $(find /btrfs_tmp/old_roots/ -maxdepth 1 -mtime +30); do
        btrfs subvolume delete --recursive "$i"
      done

      # 新しい空のルートを作成
      btrfs subvolume create /btrfs_tmp/@

      # マウントポイント骨格。systemd のマウント unit はマウント先ディレクトリを
      # 自動作成しないため、空 @ のうちに用意しておく (/var 直下は tmpfiles ではなくここで)。
      # 内訳:
      #   - 独立サブボリュームのマウント先 (disko: /home /nix /boot /persistent
      #     /var/log /var/lib/{docker,postgresql,ollama})
      #   - 必須の基礎ディレクトリ (/etc /proc /run /tmp /var/tmp)
      #   - impermanence のバインドマウント先 (environment.persistence のリストと一致させる)
      mkdir -p /btrfs_tmp/@/boot /btrfs_tmp/@/etc /btrfs_tmp/@/home \
        /btrfs_tmp/@/nix /btrfs_tmp/@/persistent /btrfs_tmp/@/proc \
        /btrfs_tmp/@/run /btrfs_tmp/@/tmp /btrfs_tmp/@/var/log /btrfs_tmp/@/var/tmp \
        /btrfs_tmp/@/var/lib/docker /btrfs_tmp/@/var/lib/postgresql /btrfs_tmp/@/var/lib/ollama \
        /btrfs_tmp/@/var/lib/libvirt /btrfs_tmp/@/var/lib/redis-searx \
        /btrfs_tmp/@/root \
        /btrfs_tmp/@/etc/NetworkManager/system-connections \
        /btrfs_tmp/@/var/lib/NetworkManager /btrfs_tmp/@/var/lib/nixos /btrfs_tmp/@/var/lib/bluetooth
      chmod 0755 /btrfs_tmp/@
      chmod 1777 /btrfs_tmp/@/tmp /btrfs_tmp/@/var/tmp
      chmod 0700 /btrfs_tmp/@/root
    '';
  };

  # ---- リセット後に残す状態 (これ以外は / に書いたもの全部消える) ----
  # /var/log・/var/lib/{docker,postgresql,ollama}・/home・/nix は
  # 独立サブボリュームなので宣言不要 (バインドマウントの二重定義になる)。
  environment.persistence."/persistent" = {
    hideMounts = true;

    directories = [
      # 接続プロファイル (Wi-Fi 等)。NM は 0700 を要求
      {
        directory = "/etc/NetworkManager/system-connections";
        user = "root";
        group = "root";
        mode = "0700";
      }
      "/var/lib/NetworkManager"
      # uid/gid のマイグレーション記録 (公式推奨)。失うとサービスユーザーの
      # 所有者追跡が壊れる
      "/var/lib/nixos"
      # libvirt (VM ディスクイメージ /var/lib/libvirt/images と
      # swtpm の vTPM 状態 /var/lib/libvirt/swtpm)。
      # 注意: bind マウントは宣言時点で /var/lib/libvirt の既存中身を覆い隠す
      # (impermanence はコピーしない)。VM を作る前にこの宣言を入れること。
      # 既に中身がある場合は先に /persistent/var/lib/libvirt へ退避する。
      "/var/lib/libvirt"
      # SearXNG 用 Redis インスタンスの RDB (dump.rdb)。ユーザーは静的な searx
      # (redis.servers.searx の StateDirectory=/var/lib/redis-searx)。
      # searx 本体のキャッシュ /var/cache/searx は失っても再構築されるため非永続。
      {
        directory = "/var/lib/redis-searx";
        user = "searx";
        group = "searx";
        mode = "0700";
      }
      # Bluetooth ペアリング情報 (実走行ユーザーは bluetooth)
      {
        directory = "/var/lib/bluetooth";
        user = "bluetooth";
        group = "bluetooth";
        mode = "0700";
      }
      # root の SSH (authorized_keys 等)
      {
        directory = "/root/.ssh";
        user = "root";
        group = "root";
        mode = "0700";
      }
    ];

    files = [
      "/etc/machine-id"
      "/var/lib/systemd/random-seed"
      # OpenSSH ホスト鍵 (26.11 の既定は rsa / ed25519 / mldsa44_ed25519 の 3 種)。
      # 永続化しないと毎起動で再生成 -> 客户端の known_hosts 警告の元。
      # method=auto: /persistent 側に実体が無い初回は symlink になり、sshd の Wants で
      # 起動する sshd-keygen.service が symlink 先 (/persistent 側) に実体を書き、
      # 以降の起動は bind マウントになる。.pub も必須 (sshd は両方を要求)。
      # ライブUSB再インストール時に旧システムの鍵を /persistent/etc/ssh/ へ
      # コピーしておけば指紋も引き継げる (MIGRATION.md 参照)。
      "/etc/ssh/ssh_host_rsa_key"
      "/etc/ssh/ssh_host_rsa_key.pub"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
      "/etc/ssh/ssh_host_mldsa44_ed25519_key"
      "/etc/ssh/ssh_host_mldsa44_ed25519_key.pub"
    ];
  };
}
