# ---- SearXNG (メタ検索エンジン) ----
# pi (コーディングエージェント) の web_search ツール (pi-skills 拡張
# searxng-search) が叩くローカルインスタンス。
#   - 待ち受けは 127.0.0.1:8080 のみ (LAN 公開しないので firewall の変更なし。
#     services.searx.openFirewall は false のまま)
#   - pi 拡張は /search?format=json で叩くため search.formats に json を許可
#   - キャッシュはモジュール組み込みのローカル Redis インスタンス
#     (services.redis.servers.searx / unix ソケット、順序付け・ソケットの
#     ReadWritePaths は searx モジュール側が処理)
#   - secret_key は Nix store に置かず /persistent から読む
#     (users.users.yuro.hashedPasswordFile と同じ/bootstrap パターン)
{ ... }:
{
  # シークレットの初回生成 (switch 前に 1 度だけ実行。無いと searx が起動しない):
  #   sudo sh -c 'umask 027; printf "SEARX_SECRET_KEY=%s\n" \
  #     "$(tr -dc A-Za-z0-9 </dev/urandom | head -c 43)" > /persistent/etc/searx-env'
  #   sudo chown root:searx /persistent/etc/searx-env
  # 以降は下記の tmpfiles 規則で每 activation / boot に許可・所有者を強制する。
  systemd.tmpfiles.rules = [
    "z /persistent/etc/searx-env 0640 root searx -"
  ];

  services.searx = {
    enable = true;

    # キャッシュ用のローカル Redis (redis.servers.searx、TCP なし・unix ソケットのみ)。
    # settings.valkey.url にも自動的に unix:///run/redis-searx/redis.sock が入る。
    redisCreateLocally = true;

    # settings.yml は envsubst 経由で生成されるため、$VAR で環境変数を展開できる。
    # これにより鍵そのものは Nix store にコピーされない (systemd EnvironmentFile)。
    environmentFile = "/persistent/etc/searx-env";

    settings = {
      use_default_settings = true;

      server = {
        # 組み込み HTTP サーバー (configureUwsgi=false)。現行 searxng は
        # bind_address をホストのみ (ポートは server.port が別管理。upstream の
        # settings_defaults.py で bind_address の既定が "127.0.0.1")。
        # 「127.0.0.1:8080」形式で渡すと getaddrinfo が失敗して起動しない。
        bind_address = "127.0.0.1";
        port = 8080;
        base_url = "http://127.0.0.1:8080/";
        secret_key = "$SEARX_SECRET_KEY";
      };

      search = {
        # pi 拡張が format=json を要求するため json API を有効化 (デフォルトは html のみ)
        formats = [
          "html"
          "json"
        ];
        # 言語コードは LOCALE_NAMES / babel のキーに合わせる ("ja-JP" 不可、
        # 不正値だと preferences の検証で 500 になる)
        default_lang = "ja";
      };

      ui.default_locale = "ja";

      # 検索結果キャッシュ (valkey.url が指すローカル Redis を使用)
      use_cache = true;
    };
  };

  # 待ち受けが 127.0.0.1 なので LAN へのはりだしは不要 (openFirewall 既定 false)。
  # LAN 公開に切り替える場合: bind_address を "0.0.0.0" に変更し、
  # services.searx.openFirewall = true を追加 (settings.server.port と整合)。
}
