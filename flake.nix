{
  description = "yuro's NixOS configuration and dotfiles";

  inputs = {
    # 実行中のシステム (26.11.2936.d33083e70a19) と同じ nixpkgs に固定。
    # 更新は `nix flake update` で。
    nixpkgs.url = "github:NixOS/nixpkgs/d33083e70a19ddc785e800fe616d5458c4651efb";

    # 一部のパッケージ (llama.cpp / Ollama) だけ最新を追いたい場合に使う。
    # 全体ではなく overlay で個別のパッケージのみ差し替える (flake outputs 参照)。
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/e101d9a9c6366e12006d2e540d8491b6396fe568";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Pi コーディングエージェント。`stable` ブランチに追従。
    # nixpkgs は overlay 経由でホスト側のものを使うため、Pi 側の入力は無視される。
    pi.url = "github:earendil-works/pi/stable";

    # Neovim 設定フレームワーク。公式方針に従い nixpkgs は追従させない
    # (nixvim 自身がテスト済みの nixpkgs をピン留めする)。
    nixvim.url = "github:nix-community/nixvim";

    # 宣言的ディスクパーティショニング。インストール時のみフォーマットを実行し、
    # 通常のリビルドでは「既にマウント済み」ならスキップされる (hosts/nixos/disko.nix 参照)。
    disko.url = "github:nix-community/disko/v1.13.0";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    # Catppuccin 配色 (frappe) を HM 対応アプリへ横断適用する flake。
    # nixpkgs はホスト側に追従させる (モジュールはグローバル pkgs を使うため
    # flake.lock も軽く保てる)。アプリ個別の色指定は home/programs/theme.nix 参照。
    catppuccin.url = "github:catppuccin/nix";
    catppuccin.inputs.nixpkgs.follows = "nixpkgs";

    # 再起動時に / をリセットし、宣言した状態のみ /persistent に永続化する
    # (hosts/nixos/impermanence.nix 参照)。
    # 開発用の nixpkgs / home-manager 入力は使わないので follows = "" で外し、
    # flake.lock を軽くする (公式 README 推奨)。
    impermanence.url = "github:nix-community/impermanence";
    impermanence.inputs.nixpkgs.follows = "";
    impermanence.inputs.home-manager.follows = "";
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      pi,
      nixvim,
      catppuccin,
      disko,
      impermanence,
      ...
    }:
    {
      nixosConfigurations.hinotori = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./hosts/nixos/configuration.nix
          disko.nixosModules.disko
          impermanence.nixosModules.impermanence
          home-manager.nixosModules.home-manager
          {
            nixpkgs.overlays = [
              pi.overlays.default
              # llama.cpp / Ollama のみ nixpkgs-unstable から取得する。
              # callPackage 済みの derivation をそのまま継承するため、
              # これらの依存 (ROCm ライブラリ等) も unstable 側に解決される。
              # useGlobalPkgs = true なので Home Manager (home/packages.nix の
              # llama-cpp-rocm) にも同じ pkgs が適用される。
              (
                final: prev:
                {
                  inherit (nixpkgs-unstable.legacyPackages.${final.system})
                    llama-cpp-rocm
                    ollama-rocm
                    ;
                }
              )
            ];
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.yuro = {
              imports = [
                ./home/home.nix
                nixvim.homeModules.nixvim
                # Catppuccin (frappe) 用の HM モジュール。設定は home/programs/theme.nix
                catppuccin.homeModules.catppuccin
              ];
            };
          }
        ];
      };
    };
}
