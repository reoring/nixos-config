{
  description = "reoring's Nix configuration for macOS (nix-darwin) and NixOS";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    agenix.url = "github:ryantm/agenix";
    home-manager.url = "github:nix-community/home-manager";
    darwin = {
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    emacs-overlay = {
      # Pinned to the rev that provides emacs-unstable 31.1, the daemon running
      # on this host. Newer master builds emacs-31.1.90, whose source has to come
      # from savannah, and that git-over-HTTPS endpoint kept dying mid-pack
      # (502 / bad pack header). Bumping this needs a savannah fetch that
      # actually completes.
      url = "github:nix-community/emacs-overlay/aa7352f2aac735e9ece2ad25cf1bb8a553c0c668";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
    };
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    homebrew-nikitabobko-tap = {
      url = "github:nikitabobko/homebrew-tap";
      flake = false;
    };
    homebrew-incoai-tap = {
      url = "github:incoai/homebrew-tap";
      flake = false;
    };
    # `omp` coding agent. Tracked by release tag: upstream releases daily, the
    # default branch carries unreleased commits, and the binary's own
    # `omp update` refuses to run under Nix, so bumps here are the only path.
    oh-my-pi = {
      url = "github:can1357/oh-my-pi/v19.3.0";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    secrets = {
      url = "git+ssh://git@github.com/reoring/nix-secrets.git";
      flake = false;
    };
  };
  outputs = { self, darwin, nix-homebrew, homebrew-core, homebrew-cask, homebrew-nikitabobko-tap, homebrew-incoai-tap, home-manager, nixpkgs, emacs-overlay, oh-my-pi, disko, agenix, secrets } @inputs:
    let
      user = "reoring";
      linuxSystems = [ "x86_64-linux" "aarch64-linux" ];
      darwinSystems = [ "aarch64-darwin" "x86_64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs (linuxSystems ++ darwinSystems) f;
      
      # Input-derived overlays only. Local files under ./overlays are auto-loaded
      # by modules/shared/default.nix, so they must not also be listed here.
      overlays = [
        emacs-overlay.overlays.default
        # oh-my-pi (`omp` coding agent)
        oh-my-pi.overlays.default
      ];
      devShell = system: let pkgs = nixpkgs.legacyPackages.${system}; in {
        default = with pkgs; mkShell {
          nativeBuildInputs = with pkgs; [ bashInteractive git age age-plugin-yubikey ];
          shellHook = with pkgs; ''
            export EDITOR=vim
          '';
        };
      };
      mkApp = scriptName: system: {
        type = "app";
        program = "${(nixpkgs.legacyPackages.${system}.writeScriptBin scriptName ''
          #!/usr/bin/env bash
          PATH=${nixpkgs.legacyPackages.${system}.git}/bin:$PATH
          echo "Running ${scriptName} for ${system}"
          exec ${self}/apps/${system}/${scriptName}
        '')}/bin/${scriptName}";
        meta = { description = "Run ${scriptName} for ${system}"; };
      };
      mkLinuxApps = system: {
        "apply" = mkApp "apply" system;
        "build-switch" = mkApp "build-switch" system;
      };
      mkDarwinApps = system: {
        "apply" = mkApp "apply" system;
        "build" = mkApp "build" system;
        "build-switch" = mkApp "build-switch" system;
        "copy-keys" = mkApp "copy-keys" system;
        "create-keys" = mkApp "create-keys" system;
        "check-keys" = mkApp "check-keys" system;
        "rollback" = mkApp "rollback" system;
      };
    in
    {
      devShells = forAllSystems devShell;
      apps = nixpkgs.lib.genAttrs linuxSystems mkLinuxApps // nixpkgs.lib.genAttrs darwinSystems mkDarwinApps;

      darwinConfigurations = nixpkgs.lib.genAttrs darwinSystems (system:
        darwin.lib.darwinSystem {
          inherit system;
          specialArgs = inputs;
          modules = [
            home-manager.darwinModules.home-manager
            nix-homebrew.darwinModules.nix-homebrew
            {
              nix-homebrew = {
                inherit user;
                enable = true;
                taps = {
                  "homebrew/homebrew-core" = homebrew-core;
                  "homebrew/homebrew-cask" = homebrew-cask;
                  "nikitabobko/homebrew-tap" = homebrew-nikitabobko-tap;
                  "incoai/homebrew-tap" = homebrew-incoai-tap;
                };
                # tapはNixで宣言的に管理（rootでrsyncされた
                # tapを brew が触って Permission denied になるのを防ぐ）
                mutableTaps = false;
                autoMigrate = true;
              };
            }
            ./hosts/darwin
            # Apply overlays
            {
              nixpkgs.overlays = overlays;
            }
          ];
        }
      );

      nixosConfigurations = nixpkgs.lib.genAttrs linuxSystems (system: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = inputs;
        modules = [
          disko.nixosModules.disko
          home-manager.nixosModules.home-manager {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              users.${user} = import ./modules/nixos/home-manager.nix;
            };
          }
          ./hosts/nixos
          # Apply overlays
          {
            nixpkgs.overlays = overlays;
          }
        ];
     });
  };
}
