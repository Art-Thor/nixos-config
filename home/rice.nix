# Look and feel around Noctalia. Colors come from the wallpaper: Noctalia
# renders them into Mango, Ghostty, GTK and btop through its templates.
{ pkgs, ... }:
{
  # Read-only base config; GUI changes land in ~/.local/state/noctalia.
  xdg.configFile."noctalia/config.toml".source = ./noctalia/config.toml;

  home.packages = [ pkgs.inter ];

  gtk.font = {
    name = "Inter";
    size = 10;
  };

  # Ghostty picks up ~/.config/ghostty/themes/noctalia, written by Noctalia.
  programs.ghostty.settings = {
    theme = "noctalia";
    background-opacity = 0.85;
    background-blur = true;
    window-padding-x = 14;
    window-padding-y = 12;
    window-padding-balance = true;
    cursor-style = "bar";
    cursor-style-blink = true;
    adjust-cell-height = "10%";
    window-decoration = false;
    gtk-titlebar = false;
    unfocused-split-opacity = 0.85;
  };

  # Prompt built only from the terminal palette, so it follows the wallpaper.
  programs.starship.settings = {
    add_newline = true;
    format = "$directory$git_branch$git_status$nodejs$python$rust$golang$kubernetes$cmd_duration$line_break$character";
    directory = {
      style = "bold blue";
      format = "[ $path]($style) ";
      truncation_length = 3;
      truncation_symbol = "…/";
    };
    git_branch = {
      symbol = " ";
      style = "bold purple";
      format = "[$symbol$branch]($style) ";
    };
    git_status.style = "bold red";
    kubernetes = {
      disabled = false;
      symbol = "󱃾 ";
      style = "cyan";
      format = "[$symbol$context]($style) ";
    };
    cmd_duration = {
      min_time = 2000;
      style = "yellow";
      format = "[ $duration]($style) ";
    };
    character = {
      success_symbol = "[❯](bold green)";
      error_symbol = "[❯](bold red)";
    };
  };

  programs.fish.interactiveShellInit = ''
    # Small system summary in new terminals, only at the top level.
    if status is-interactive; and not set -q TMUX; and test "$SHLVL" -le 2
      fastfetch --logo-type small 2>/dev/null
    end
  '';
}
