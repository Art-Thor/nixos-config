# Apps restored from the old Arch/Omarchy install (~/restore/home/migration).
# Not available for aarch64-linux: Slack, Notion, Zoom, Claude Desktop -> web apps
# below. Steam has no native ARM client (Asahi needs muvm + FEX), so it is left out.
{ pkgs, lib, inputs, ... }:
let
  system = pkgs.stdenv.hostPlatform.system;

  # Chromium in app mode: own window, own icon in the dock and switcher.
  webApp = name: url: icon: {
    inherit name icon;
    exec = "chromium --app=${url}";
    terminal = false;
    categories = [ "Network" ];
  };
in
{
  home.packages = with pkgs; [
    # Browsers
    google-chrome
    inputs.zen-browser.packages.${system}.default

    # Chat and work
    vesktop
    ferdium # Slack workspaces side by side in one sidebar (no ARM Slack desktop app)
    moonlight-qt

    # Office, notes, documents
    thunderbird
    python3
    xournalpp
    qalculate-gtk
    simple-scan

    # Media and creative
    kdePackages.kdenlive
    musescore
    pinta
    qpwgraph
    satty
    wf-recorder
    hyprpicker
    (retroarch.withCores (
      cores: with cores; [
        mgba
        snes9x
        nestopia
        genesis-plus-gx
        beetle-psx-hw
        mupen64plus
        ppsspp
        melonds
        gambatte
        picodrive
      ]
    ))

    # System
    gnome-disk-utility
    nwg-displays
    jadx
    voxtype

    # CLI
    dua
    gping
    trippy
    xh
    prettyping
    gum
    mise
    uv
    nodejs
    android-tools
    eksctl
    clang
    rustup
    ruby
    lua5_1
    luarocks
    tree-sitter
    tesseract
    imagemagick
    ffmpeg
    matugen
    qrencode
    zbar
    whois
    socat
    netcat-openbsd
    inxi
    libqalculate
    sox
    freerdp
    wtype
    xmlstarlet
    ddcutil
    v4l-utils
    pamixer
    cliamp
    herdr

    # AI CLIs (Claude Code is in home/default.nix)
    codex
    opencode
    antigravity-cli # replaced Gemini CLI
    github-copilot-cli
  ];

  # Web apps (replace Omarchy's omarchy-launch-webapp launchers).
  xdg.desktopEntries = {
    discord = {
      name = "Discord";
      exec = "vesktop";
      icon = "discord";
      terminal = false;
      categories = [ "Network" ];
    };
    slack = webApp "Slack" "https://app.slack.com/client" "slack";
    notion = webApp "Notion" "https://www.notion.so" "notion";
    zoom = webApp "Zoom" "https://app.zoom.us/wc" "zoom";
    claude = webApp "Claude" "https://claude.ai" "claude";
    youtube = webApp "YouTube" "https://youtube.com" "youtube";
    x = webApp "X" "https://x.com" "twitter";
    google-maps = webApp "Google Maps" "https://maps.google.com" "google-maps";
    google-photos = webApp "Google Photos" "https://photos.google.com" "google-photos";
    google-contacts = webApp "Google Contacts" "https://contacts.google.com" "contacts";
    google-messages = webApp "Google Messages" "https://messages.google.com/web/conversations" "google-messages";
    basecamp = webApp "Basecamp" "https://launchpad.37signals.com" "basecamp";
    hey = webApp "HEY" "https://app.hey.com" "hey";
  };
}
