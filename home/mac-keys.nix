# macOS-style shortcuts. Cmd (Super) + letter becomes Ctrl + letter in apps, with
# terminal-specific exceptions so Cmd+C copies instead of sending SIGINT.
# xremap sees the focused app through wlr-foreign-toplevel (Mango supports it).
# Window management keeps Super: see home/mango/config.conf.
{ pkgs, lib, ... }:
let
  xremap = pkgs.xremap.override { withVariant = "wlroots"; };

  # Cmd+<key> -> Ctrl+<key> for every key in the list.
  cmdToCtrl = keys: lib.genAttrs (map (k: "Super-${k}") keys) (n: "C-" + lib.removePrefix "Super-" n);

  globalRemap =
    cmdToCtrl [ "a" "b" "c" "d" "e" "f" "g" "k" "l" "n" "o" "p" "r" "s" "t" "u" "v" "w" "x" "y" "z" "slash" "equal" "minus" "0" ]
    // {
      "Super-Shift-z" = "C-Shift-z";
      "Super-Shift-t" = "C-Shift-t";
      "Super-Shift-n" = "C-Shift-n";
      "Super-Shift-p" = "C-Shift-p";
      # Text navigation
      "Super-backspace" = [ "Shift-home" "backspace" ];
      "Alt-left" = "C-left";
      "Alt-right" = "C-right";
      "Alt-Shift-left" = "C-Shift-left";
      "Alt-Shift-right" = "C-Shift-right";
      "Alt-backspace" = "C-backspace";
      "Alt-delete" = "C-delete";
      # Browser-style history and tabs
      "Super-leftbrace" = "Alt-left";
      "Super-rightbrace" = "Alt-right";
      "Super-Shift-leftbrace" = "C-pageup";
      "Super-Shift-rightbrace" = "C-pagedown";
    };

  # Ghostty: Ctrl+Shift is its "app" modifier; plain Ctrl goes to the shell.
  terminalRemap = {
    "Super-c" = "C-Shift-c";
    "Super-v" = "C-Shift-v";
    "Super-a" = "C-Shift-a";
    "Super-t" = "C-Shift-t";
    "Super-w" = "C-Shift-w";
    "Super-n" = "C-Shift-n";
    "Super-f" = "C-Shift-f";
    "Super-k" = "C-l";
    "Super-d" = "C-Shift-o";
    "Super-Shift-d" = "C-Shift-e";
    "Super-backspace" = "C-u";
  };

  config = {
    keymap = [
      {
        name = "Terminal";
        application.only = [ "/ghostty/" ];
        exact_match = true;
        remap = terminalRemap;
      }
      {
        name = "macOS";
        exact_match = true;
        remap = globalRemap;
      }
    ];
  };
in
{
  xdg.configFile."xremap/config.yml".source = (pkgs.formats.yaml { }).generate "xremap.yml" config;

  systemd.user.services.xremap = {
    Unit = {
      Description = "macOS-style key remapping (xremap)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${lib.getExe xremap} --watch=device %h/.config/xremap/config.yml";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
