{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    # Zed only: track nixpkgs master so the editor gets new stable releases
    # without moving the whole system. Bump with `nix flake update nixpkgs-zed`.
    # home.nix takes `zed-editor` from here, so we run the official stable
    # release (1.30.2+ ships `title_bar.show`, zed#65671) instead of nightly.
    nixpkgs-zed.url = "github:NixOS/nixpkgs";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    devbox = {
      url = "github:jetify-com/devbox";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprland = {
      url = "github:hyprwm/Hyprland";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    delta = {
      url = "github:zed-industries/delta-nix";
      # use the system's graphics stack (see delta-nix README)
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Rex (stable channel isn't published yet, so use preview).
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
    };
    # Lean TUI infoview + the Lean-Prism language server it streams graphs from.
    # Both build for x86_64-linux only; they share wvhulle's binary cache
    # (added to nix.settings in configuration.nix).
    lean-tui = {
      url = "git+https://codeberg.org/wvhulle/lean-tui";
    };
    lean-prism = {
      url = "git+https://codeberg.org/wvhulle/lean-prism";
    };
    # qutebrowser extensions (ActivityWatch web watcher, Harper grammar checker).
    quitebrowser-ext = {
      url = "github:elf-pavlik/quitebrowser-ext";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    {
      nixConfig = {
        extra-substituters = [
          "https://cache.numtide.com"
          # prebuilt lean-tui / lean-prism (and their Lean toolchains)
          "https://wvhulle.cachix.org"
        ];
        extra-trusted-public-keys = [
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "wvhulle.cachix.org-1:heXx8DZMiRsKUx6l1TxNoF+Nmtmz66QEdsonQzc1ir0="
        ];
      };
      nixosConfigurations.elfbox = nixpkgs.lib.nixosSystem {
        specialArgs = inputs;
        modules = [
          ./configuration.nix
          home-manager.nixosModules.home-manager
          inputs.catppuccin.nixosModules.catppuccin
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.elf-pavlik = import ./home.nix;
            home-manager.extraSpecialArgs = {
              inherit inputs;
            };
          }
        ];
      };
    };
}
