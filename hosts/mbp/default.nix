{ pkgs, username, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "mbp";
  time.timeZone = "Europe/Kyiv";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  nixpkgs.config.allowUnfree = true;

  # U-Boot on Apple Silicon cannot write EFI variables.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 4;
  boot.loader.efi.canTouchEfiVariables = false;

  zramSwap.enable = true;
  # Swapping to compressed RAM is cheap, so prefer it over dropping file cache.
  boot.kernel.sysctl."vm.swappiness" = 180;

  networking.networkmanager.enable = true;
  # wpa_supplicant has no WPA3 support for the Broadcom chip in Macs.
  networking.networkmanager.wifi.backend = "iwd";
  networking.firewall.enable = true;
  services.tailscale.enable = true;

  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.fwupd.enable = true;
  services.printing.enable = true;

  # FIFINE AmpliGame D6 stream deck (OpenDeck needs raw HID access).
  services.udev.extraRules = ''
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3142", ATTRS{idProduct}=="0007", MODE="0660", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTRS{idVendor}=="3142", ATTRS{idProduct}=="0007", MODE="0660", TAG+="uaccess"
  '';

  virtualisation.docker.enable = true;

  programs.fish.enable = true;

  users.users.${username} = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "docker"
    ];
  };

  environment.systemPackages = with pkgs; [
    git
    neovim
    curl
    wget
    usbutils
    pciutils
  ];

  # Set once at install time; do not bump on upgrades.
  system.stateVersion = "26.11";
}
