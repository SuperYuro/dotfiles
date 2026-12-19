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
  };

  outputs =
    { nixpkgs, home-manager, ... }:
    {
      nixosConfigurations.hinotori = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./hosts/nixos/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.yuro = import ./home/home.nix;
          }
        ];
      };
    };
}
