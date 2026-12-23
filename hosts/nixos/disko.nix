# disko: 宣言的ディスクパーティショニング設定
#
# レイアウト (GPT / btrfs サブボリューム、swap なし):
#   - ESP   1GiB  vfat   /boot          (systemd-boot)
#   - root  残り  btrfs  (サブボリューム構成)
#       @       -> /             ロールバックに強いよう /nix と /var/log を分離
#       @home   -> /home
#       @nix    -> /nix          (スナップショットで Nix store を巻き戻さない)
#       @log    -> /var/log      (ログ肥大化をスナップショット対象外に)
#       @docker   -> /var/lib/docker    (コンテナ/イメージデータを分離)
#       @postgres -> /var/lib/postgresql (PostgreSQL データ。services.postgresql の dataDir と一致)
#       @ollama   -> /var/lib/ollama     (Ollama モデルデータ。services.ollama の home/modelsDir と一致)
#
# インストール時のフォーマット手順は MIGRATION.md「ext4 → disko 移行」参照。
# 注意: nixos-rebuild switch では既存パーティションの再フォーマットは行われない
# (disko は未フォーマット/未マウントの場合のみ action する)。
#
# ⚠️ 再インストール完了前に現行 ext4 システムでこの構成を switch しないこと!
# btrfs サブボリューム (@home 等) を前提とした fstab が生成され、実体のない
# マウント unit が起動を待って emergency mode に落ちる。
# 反映はライブ USB からの再インストール (nixos-install) で行う。
{
  disko.devices = {
    disk = {
      main = {
        # WD_BLACK SN8100 2TB (hinotori 内蔵 NVMe)。
        # /dev/nvme0n1 のような名前と違い、ディスク増設でも入替らない by-id を使う。
        # 確認: lsblk -d -o NAME,MODEL,SIZE,ID
        device = "/dev/disk/by-id/nvme-WD_BLACK_SN8100_2000GB_26011L800052";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              type = "EF00";
              size = "1G";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [ "-f" ];
                subvolumes = {
                  "@" = {
                    mountpoint = "/";
                    mountOptions = [ "compress=zstd" ];
                  };
                  "@home" = {
                    mountpoint = "/home";
                    mountOptions = [ "compress=zstd" ];
                  };
                  "@nix" = {
                    mountpoint = "/nix";
                    mountOptions = [ "compress=zstd" "noatime" ];
                  };
                  "@log" = {
                    mountpoint = "/var/log";
                    mountOptions = [ "compress=zstd" ];
                  };
                  "@docker" = {
                    mountpoint = "/var/lib/docker";
                    mountOptions = [ "compress=zstd" "noatime" ];
                  };
                  "@postgres" = {
                    mountpoint = "/var/lib/postgresql";
                    mountOptions = [ "compress=zstd" "noatime" ];
                  };
                  "@ollama" = {
                    mountpoint = "/var/lib/ollama";
                    mountOptions = [ "compress=zstd" "noatime" ];
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
