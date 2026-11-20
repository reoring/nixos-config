# Convenience wrappers around this flake's apps. The canonical commands are
# `nix run .#build-switch` / `.#build` / `.#rollback`; these targets shorten them
# and pick the right app for the current system (macOS / nix-darwin or NixOS).

.PHONY: switch build rollback

switch: ## Build and activate the current system (needs sudo on macOS)
	@echo "==> nix run .#build-switch"
	@nix run .#build-switch

build: ## Build the current system without activating it
	@echo "==> nix run .#build"
	@nix run .#build

rollback: ## Switch to an earlier generation
	@echo "==> nix run .#rollback"
	@nix run .#rollback
