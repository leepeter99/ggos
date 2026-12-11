{
  description = "GGOS";

  inputs = {
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    stylix = {
      url = "github:danth/stylix/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # nix-flatpak declares no nixpkgs input, so nothing to follow.
    nix-flatpak.url = "github:gmodena/nix-flatpak?ref=latest";

    # noctalia comes from nixpkgs; uncomment to track upstream instead
    # (modules/home/noctalia.nix picks the input automatically when present).
    # noctalia = {
    #   url = "github:noctalia-dev/noctalia";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Tracks upstream Claude Code. Comment this input and switch
    # hosts/*/host-packages.nix back to pkgs.claude-code for the nixpkgs build.
    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Tracks upstream Codex releases via sadjow's flake (like Claude Code).
    # Comment this input and switch
    # hosts/*/host-packages.nix back to pkgs.codex for the nixpkgs build.
    codex = {
      url = "github:sadjow/codex-cli-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Google Antigravity (IDE)
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake/beta";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    synfetch = {
      url = "github:SXSLVT/synfetch";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    alejandra = {
      url = "github:kamadorueda/alejandra";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    nixvim,
    nix-flatpak,
    alejandra,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    host = "leepeter99";
    profile = "nvidia-laptop";
    username = "leepeter99";

    # Deduplicate nixosConfigurations while preserving the top-level 'profile'
    mkNixosConfig = gpuProfile:
      nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
          inherit username;
          inherit host;
          inherit profile; # keep using the let-bound profile for modules/scripts
        };
        modules = [
          ./modules/core/overlays.nix
          ./profiles/${gpuProfile}
          nix-flatpak.nixosModules.nix-flatpak
        ];
      };
  in {
    nixosConfigurations = {
      amd = mkNixosConfig "amd";
      nvidia = mkNixosConfig "nvidia";
      nvidia-laptop = mkNixosConfig "nvidia-laptop";
      amd-nvidia-hybrid = mkNixosConfig "amd-nvidia-hybrid";
      intel = mkNixosConfig "intel";
      vm = mkNixosConfig "vm";
    };

    checks.${system} = let
      pkgs = nixpkgs.legacyPackages.${system};
      hm = inputs.self.nixosConfigurations.${profile}.config.home-manager.users.${username};
    in {
      qs-qml = import ./tests/qml {inherit pkgs;};
      hyprland-config = pkgs.runCommand "ggos-hyprland-config" {} ''
        export XDG_RUNTIME_DIR="$TMPDIR/runtime"
        mkdir -m 700 "$XDG_RUNTIME_DIR"
        ${hm.wayland.windowManager.hyprland.package}/bin/Hyprland --verify-config \
          --config ${hm.xdg.configFile."hypr/hyprland.lua".source}
        touch "$out"
      '';
    };

    devShells.${system} = {
      default = import ./dev-shell.nix {pkgs = nixpkgs.legacyPackages.${system};};
      minimal = nixpkgs.legacyPackages.${system}.mkShell {
        buildInputs = with nixpkgs.legacyPackages.${system}; [git nixfmt-rfc-style];
      };
    };

    formatter.x86_64-linux = inputs.alejandra.packages.x86_64-linux.default;
  };
}
