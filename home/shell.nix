# Terminal experience: fish, prompt, and the usual modern CLI replacements.
{ ... }:
{
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -g fish_greeting
    '';
    shellAbbrs = {
      g = "git";
      lg = "lazygit";
      k = "kubectl";
      rebuild = "sudo nixos-rebuild switch --flake ~/Projects/art-thor/nixos-config#mbp";
    };
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.eza = {
    enable = true;
    enableFishIntegration = true;
    icons = "auto";
    git = true;
  };

  programs.bat.enable = true;

  programs.tmux = {
    enable = true;
    mouse = true;
    terminal = "tmux-256color";
  };

  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      font-family = "JetBrainsMono Nerd Font";
      font-size = 11;
      window-padding-x = 10;
      window-padding-y = 10;
      background-opacity = 0.9;
      confirm-close-surface = false;
    };
  };
}
