# System-level pieces for the restored apps and the macOS key remapper.
{ pkgs, username, ... }:
{
  # Binaries restored to ~/.local/bin (AI CLIs, AppImages, ...) were built for
  # a regular distro; nix-ld lets them find a dynamic loader and libraries.
  programs.nix-ld.enable = true;
  # Libraries for prebuilt Electron apps (e.g. LearnHarness from electron-builder).
  programs.nix-ld.libraries = with pkgs; [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    glib
    gtk3
    libdrm
    libgbm
    libnotify
    libsecret
    libuuid
    libxkbcommon
    mesa
    nspr
    nss
    pango
    systemd
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxcb
    libxshmfence
    libxkbfile
    libxscrnsaver
    libxtst
    libGL
    vulkan-loader
  ];

  # xremap (home/mac-keys.nix) reads keyboards and writes a virtual one.
  hardware.uinput.enable = true;

  # Logitech receivers / MX Master (solaar GUI).
  hardware.logitech.wireless.enable = true;
  programs.solaar.enable = true;

  # External monitor brightness via DDC (ddcutil).
  hardware.i2c.enable = true;

  # Phone as webcam (droidcam) is left out: its v4l2loopback module needs the
  # Asahi kernel built from source (over an hour). Re-enable when worth it:
  # programs.droidcam.enable = true;

  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ username ];
  };

  programs.gpu-screen-recorder.enable = true;

  services.locate.enable = true;

  users.users.${username}.extraGroups = [
    "input"
    "uinput"
    "i2c"
  ];
}
