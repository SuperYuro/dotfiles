{
  description = "yuro's NixOS configuration and dotfiles";

  inputs = {
    # 実行中のシステム (26.11.2936.d33083e70a19) と同じ nixpkgs に固定。
    # 更新は `nix flake update` で。
    nixpkgs.url = "github:NixOS/nixpkgs/d33083e70a19ddc785e800fe616d5458c4651efb";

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
  };

  outputs =
    { nixpkgs, home-manager, pi, nixvim, ... }:
    {
      nixosConfigurations.hinotori = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./hosts/nixos/configuration.nix
          home-manager.nixosModules.home-manager
          {
            nixpkgs.overlays = [ pi.overlays.default ];
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.yuro = {
              imports = [
                ./home/home.nix
                nixvim.homeModules.nixvim
              ];
            };
          }
        ];
      };
    };
}
