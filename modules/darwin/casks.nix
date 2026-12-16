_:

[
  # Development Tools
  "homebrew/cask/docker-desktop"
  "visual-studio-code"
  "wezterm"
  "tabby"
  "1password-cli"

  # Communication Tools
  "discord"
  "notion"
  "slack"
  "telegram"
  "zoom"
  "loom"

  # Utility Tools
  "syncthing-app"
  "bartender"
  "cleanshot"
  "bettertouchtool"
  "one-switch"
  "app-tamer"
  "aldente"
  "betterdisplay"
  "coconutbattery"
  "superlist"

  "google-drive"

  # Entertainment Tools
  "vlc"

  # Productivity Tools
  "raycast"
  "obsidian"

  # Browsers
  "google-chrome"
  "firefox"
  "arc"

  # Keyboard
  "karabiner-elements"

  # WindowManager
  # AeroSpace is managed by Nix in modules/darwin/packages.nix; do not also
  # install its cask, the two bundles conflict on the bundle identifier.
  # OmniWM updates itself (auto_updates), so brew leaves the installed version.
  "omniwm"

  # Password Management
  "1password"

  # Encryption (Cryptomator mounts vaults through FUSE-T)
  "cryptomator"
  "fuse-t"

  # Network
  # Tailscale: use the Mac App Store version. The tailscale-app cask (pkg)
  # refuses to install next to it, and two installs conflict on routing/DNS.

  # Input Methods
  "aquaskk"
  "macskk"

  # Virtual Machine
  "vagrant"

  "font-meslo-lg-nerd-font"

  "spotify"

  # "yubico-authenticator"
  # "yubico-yubikey-manager"

  "raindropio"

  "linear"
  "figma"

  # LLM
  "lm-studio"
  "chatgpt"
  "claude"

  # Homebrew cask の GUI
  "caskhub"
]
