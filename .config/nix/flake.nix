{
  description = "NixOS config";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixpkgs-master.url = "github:nixos/nixpkgs/master";
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    eden-flake.url = "github:ardishko/eden-flake";
    happ-nix = {
      url = "github:d4hl/happ-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = {
    self,
    nixpkgs,
    ...
  } @ inputs: {
    nixosConfigurations = {
      pc = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
          hostname = "pc";
        };
        modules = [
          ./hardware/pc/hardware-configuration.nix
          ./configuration.nix
          ./modules/network.nix
          ./modules/nvidia.nix
          ./modules/sshd.nix
          ./modules/syncthing.nix
          ./modules/llama.nix
          ./modules/eden.nix
          ./modules/ai.nix
          ./modules/tmux.nix
        ];
      };
      t480 = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
          hostname = "t480";
        };
        modules = [
          ./hardware/t480/hardware-configuration.nix
          inputs.happ-nix.nixosModules.default
          ./modules/happ.nix
          ./configuration.nix
          ./modules/network.nix
          ./modules/syncthing.nix
          ./modules/steam.nix
          ./modules/way-displays.nix
          ./modules/sshd.nix
          ./modules/ai.nix
          ./modules/tmux.nix
        ];
      };
    };
  };
}
