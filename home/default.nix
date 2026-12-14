{ pkgs, username, ... }:
{
  imports = [
    ./shell.nix
    ./desktop.nix
    ./apps.nix
    ./mac-keys.nix
    ./rice.nix
    ./screensaver.nix
    ./omarchy.nix
    ./workspaces.nix
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";

  home.packages = with pkgs; [
    # CLI
    ripgrep
    fd
    jq
    btop
    fastfetch
    lazydocker
    tldr
    gh
    just
    gnupg
    zstd
    claude-code
    # Work
    kubectl
    kubernetes-helm
    awscli2
    # Desktop apps
    chromium
    obsidian
    libreoffice
    localsend
    mpv
    imv
    evince
    nautilus
  ];

  programs.git.enable = true;
  # gh logs git into GitHub (credential helper for all repos).
  programs.gh.enable = true;
  programs.lazygit.enable = true;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  # Set once at install time; do not bump on upgrades.
  home.stateVersion = "26.11";
}
