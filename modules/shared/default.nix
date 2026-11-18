{ config, pkgs, ... }:
{

  nixpkgs = {
    config = {
      allowUnfree = true;
      allowBroken = true;
      allowInsecure = false;
      allowUnsupportedSystem = true;
    };

    overlays =
      # Auto-load local overlay files under /overlays. Input-derived overlays
      # (emacs-overlay, oh-my-pi) live in flake.nix and are not repeated here.
      let path = ../../overlays; in with builtins;
      map (n: import (path + ("/" + n)))
          (filter (n: match ".*\\.nix" n != null ||
                      pathExists (path + ("/" + n + "/default.nix")))
                  (attrNames (readDir path)));
  };

  # Nix daemon settings shared by macOS and NixOS. Host-specific pieces
  # (gc, nixPath, trusted-users, allowed-users) stay in hosts/*.
  # cache.nixos.org is already in the defaults, so only nix-community's
  # Cachix mirror (with its key) is added here.
  nix = {
    package = pkgs.nix;
    settings = {
      substituters = [
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
  };
}
