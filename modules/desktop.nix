# Graphical session: MangoWM compositor, Noctalia shell, login, audio, fonts.
{
  inputs,
  pkgs,
  lib,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  imports = [
    inputs.mangowm.nixosModules.mango
    inputs.noctalia.nixosModules.default
  ];

  # Adds the compositor, xdg portals (wlr + gtk), polkit and XWayland.
  programs.mango.enable = true;

  # Bar, launcher, notifications, lock screen, control center, wallpaper.
  # Started from the Mango config (`exec_once=noctalia`).
  programs.noctalia = {
    enable = true;
    package = inputs.noctalia.packages.${system}.default;
  };

  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${lib.getExe pkgs.tuigreet} --time --remember --asterisks --cmd mango";
      user = "greeter";
    };
  };

  # Speaker DSP on Apple Silicon is set up by the apple-silicon module on top
  # of PipeWire; only the generic part is enabled here.
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # Home Manager writes GTK/GNOME settings through dconf.
  programs.dconf.enable = true;

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # Electron/Chromium apps run native Wayland.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  fonts = {
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.iosevka
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts = {
      monospace = [ "JetBrainsMono Nerd Font" ];
      sansSerif = [ "Noto Sans" ];
      serif = [ "Noto Serif" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
