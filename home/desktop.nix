# Per-user desktop pieces. The Mango config stays a plain file so it can be
# edited the usual way (SUPER+SHIFT+R reloads it) without learning Nix for it.
{ pkgs, ... }:
{
  xdg.configFile."mango/config.conf".source = ./mango/config.conf;

  home.packages = with pkgs; [
    grim
    slurp
    wl-clipboard
    wlr-randr
    brightnessctl
    playerctl
  ];

  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
  };

  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
}
