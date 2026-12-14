# Omarchy conveniences rebuilt on Mango + Noctalia:
#   launch-or-focus   focus an app's window if open, otherwise start it (Super+Shift+letter)
#   keybinds          searchable cheat sheet of every shortcut (Super+Shift+/)
#   system-menu       Omarchy-style system menu (Super+Alt+Space)
#   screenrecord      toggle a screen recording of the focused monitor
# All pickers use `noctalia dmenu`, so they look like the launcher.
# The keys themselves are bound in home/mango/config.conf.
{ pkgs, ... }:
let
  launchOrFocus = pkgs.writeShellApplication {
    name = "launch-or-focus";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      # Usage: launch-or-focus <app-id regex> <command...>
      if [ "$#" -lt 2 ]; then
        echo "usage: launch-or-focus <app-id regex> <command...>" >&2
        exit 2
      fi
      pattern=$1
      shift
      id=$(mmsg get all-clients | jq -r --arg p "$pattern" \
        'first(.. | objects | select(has("appid") and (.appid | test($p; "i"))) | .id) // empty')
      if [ -n "$id" ]; then
        mmsg dispatch focusid "client,$id" >/dev/null
      else
        setsid -f "$@" >/dev/null 2>&1
      fi
    '';
  };

  # Tab separates the key (title) from what it does (description).
  shortcuts = pkgs.writeText "shortcuts.tsv" ''
    Super + Space	App launcher (type / for emoji, calc, wallpapers, windows)
    Super + Alt + Space	System menu
    Super + Shift + /	This shortcut list
    Super + ,	Noctalia settings
    Super + Return	Terminal (Ghostty)
    Super + Shift + Return	Browser (Zen)
    Super + Shift + F	Files (Nautilus)
    Super + Shift + O	Obsidian
    Super + Shift + K	Slack (Ferdium)
    Super + Shift + A	Claude
    Super + Shift + H	System monitor (btop)
    Super + Ctrl + V	Clipboard history
    Super + Ctrl + E	Emoji picker
    Super + Ctrl + S	Control center
    Super + Ctrl + W	Wallpaper picker
    Super + Alt + W	Wallhaven: browse and download wallpapers
    Super + Ctrl + Shift + Space	Themes: switch saved theme (wallpaper + colours)
    Super + Ctrl + N	Toggle night light
    Super + Shift + S	Screenshot of a region
    Super + Alt + S	Screenshot of the whole screen
    Super + Alt + R	Start / stop screen recording
    Super + Alt + C	Colour picker
    Super + Ctrl + Q	Lock screen
    Super + Ctrl + Escape	Suspend
    Super + Tab	Window switcher (hold Super)
    Super + Q	Close window
    Super + M	Minimise window
    Super + Shift + M	Restore minimised window
    Super + Ctrl + F	Fullscreen
    Super + Ctrl + M	Maximise
    Super + Ctrl + T	Float / tile window
    Super + Ctrl + O	Overview of all workspaces
    Super + `	Scratchpad
    Super + Arrows	Focus window in that direction
    Super + Shift + Arrows	Move window in that direction
    Super + Ctrl + Alt + Arrows	Resize window
    Super + Ctrl + L	Switch layout (tile, scroller, grid…)
    Super + Ctrl + X	Cycle window width
    Super + 1 / 2	Workspace 1 / 2 (Mac screen)
    Super + 3 / 4 / 5	Workspace 3 / 4 / 5 (external monitor)
    Super + Shift + 1…5	Move window to that workspace and its screen
    Super + Ctrl + [ / ]	Focus monitor left / right
    Super + Ctrl + Shift + [ / ]	Move window to monitor left / right
    Super + Shift + R	Reload Mango config
    Super + C / V / X	Copy / paste / cut (works in Ghostty too)
    Super + Z / Shift + Z	Undo / redo
    Super + A / S / F	Select all / save / find
    Super + T / W / N	New tab / close tab / new window
    Super + L	Browser address bar
    Super + [ / ]	Back / forward
    Super + Shift + [ / ]	Previous / next tab
    Fn + ← / →	Start / end of line (Home / End)
    Option + ← / →	Previous / next word
    Super + Backspace	Delete to start of line
    Super + K	Clear terminal (in Ghostty)
    Super + D / Shift + D	Split terminal right / down (in Ghostty)
    Both Shifts	Switch keyboard layout (EN / RU)
  '';

  keybinds = pkgs.writeShellApplication {
    name = "keybinds";
    text = ''
      noctalia dmenu -p "Search shortcuts" <"${shortcuts}" >/dev/null || true
    '';
  };

  screenrecord = pkgs.writeShellApplication {
    name = "screenrecord";
    runtimeInputs = with pkgs; [
      wf-recorder
      jq
      procps
      libnotify
    ];
    text = ''
      # Toggle: a second call stops the running recording.
      if pgrep -x wf-recorder >/dev/null; then
        pkill -INT -x wf-recorder
        notify-send -i media-record "Screen recording saved" "In ~/Videos"
        exit 0
      fi
      monitor=$(mmsg get all-monitors | jq -r '.monitors[] | select(.active) | .name')
      mkdir -p "$HOME/Videos"
      file="$HOME/Videos/recording-$(date +%Y-%m-%d_%H-%M-%S).mp4"
      notify-send -i media-record "Recording $monitor" "Press Super+Alt+R again to stop"
      setsid -f wf-recorder -o "$monitor" -a -f "$file" >/dev/null 2>&1
    '';
  };

  systemMenu = pkgs.writeShellApplication {
    name = "system-menu";
    runtimeInputs = [ screenrecord keybinds ];
    text = ''
      pick() {
        # $1 = prompt; stdin = "Title<TAB>Description" lines; prints the title.
        noctalia dmenu -p "$1" | cut -f1
      }
      term() {
        setsid -f ghostty -e sh -c "$1" >/dev/null 2>&1
      }

      menu_style() {
        case $(printf '%s\n' \
          "Themes	Switch between saved rices" \
          "Wallpaper	Pick a wallpaper" \
          "Wallpaper Deck	Carousel picker (best on the laptop screen)" \
          "Wallhaven	Browse and download wallpapers" \
          "Random wallpaper	Shuffle the wallpaper" \
          "Light / dark	Toggle theme mode" \
          "Night light	Toggle warm screen colours" | pick "Style") in
          Themes) noctalia msg panel-toggle theblackdon/theme-switcher:carousel ;;
          Wallpaper) noctalia msg panel-toggle wallpaper ;;
          "Wallpaper Deck") noctalia msg panel-toggle ishan0121/wallpaper-deck:picker ;;
          Wallhaven) noctalia msg panel-toggle noctalia/wallhaven:browser ;;
          "Random wallpaper") noctalia msg wallpaper-random ;;
          "Light / dark") noctalia msg theme-mode-toggle ;;
          "Night light") noctalia msg nightlight-toggle ;;
        esac
      }

      menu_capture() {
        case $(printf '%s\n' \
          "Screenshot region	Select an area" \
          "Screenshot screen	The whole monitor" \
          "Screenshot window	One window" \
          "Annotate	Screenshot and draw on it" \
          "Record screen	Start / stop recording" \
          "Colour picker	Copy a colour from the screen" | pick "Capture") in
          "Screenshot region") noctalia msg screenshot-region ;;
          "Screenshot screen") noctalia msg screenshot-fullscreen ;;
          "Screenshot window") noctalia msg screenshot-window ;;
          Annotate) noctalia msg screenshot-annotate ;;
          "Record screen") screenrecord ;;
          "Colour picker") noctalia msg color-pick ;;
        esac
      }

      menu_toggle() {
        case $(printf '%s\n' \
          "Caffeine	Keep the screen awake" \
          "Do not disturb	Silence notifications" \
          "Night light	Warm screen colours" \
          "Bar	Show / hide the top bar" \
          "Dock	Show / hide the dock" \
          "Wi-Fi	Turn Wi-Fi on / off" \
          "Bluetooth	Turn Bluetooth on / off" | pick "Toggle") in
          Caffeine) noctalia msg caffeine-toggle ;;
          "Do not disturb") noctalia msg notification-dnd-toggle ;;
          "Night light") noctalia msg nightlight-toggle ;;
          Bar) noctalia msg bar-toggle ;;
          Dock) noctalia msg dock-toggle ;;
          Wi-Fi) noctalia msg wifi-toggle ;;
          Bluetooth) noctalia msg bluetooth-toggle ;;
        esac
      }

      menu_setup() {
        case $(printf '%s\n' \
          "Wi-Fi	Networks" \
          "Bluetooth	Devices" \
          "Audio	Outputs and inputs" \
          "Displays	Arrange monitors" \
          "Power profile	Cycle saver / balanced / performance" \
          "Shell settings	Noctalia settings" | pick "Setup") in
          Wi-Fi) noctalia msg panel-toggle control-center network ;;
          Bluetooth) noctalia msg panel-toggle control-center bluetooth ;;
          Audio) noctalia msg panel-toggle control-center audio ;;
          Displays) setsid -f nwg-displays >/dev/null 2>&1 ;;
          "Power profile") noctalia msg power-cycle ;;
          "Shell settings") noctalia msg settings-open ;;
        esac
      }

      menu_system() {
        case $(printf '%s\n' \
          "Update system	Rebuild NixOS from the config" \
          "Edit config	Open the NixOS config folder" \
          "Monitor	btop" \
          "Docker	lazydocker" \
          "Shortcuts	All keyboard shortcuts" | pick "System") in
          "Update system") term 'cd ~/Projects/art-thor/nixos-config && sudo nixos-rebuild switch --flake .#mbp; echo; read -r -p "Done. Press Enter to close" _' ;;
          "Edit config") term 'cd ~/Projects/art-thor/nixos-config && nvim .' ;;
          Monitor) term btop ;;
          Docker) term lazydocker ;;
          Shortcuts) keybinds ;;
        esac
      }

      menu_power() {
        case $(printf '%s\n' \
          "Lock	Lock the screen" \
          "Suspend	Sleep" \
          "Log out	End the session" \
          "Restart	Reboot" \
          "Shut down	Power off" | pick "Power") in
          Lock) noctalia msg session lock ;;
          Suspend) noctalia msg session lock-and-suspend ;;
          "Log out") noctalia msg session logout ;;
          Restart) noctalia msg session reboot ;;
          "Shut down") noctalia msg session shutdown ;;
        esac
      }

      case $(printf '%s\n' \
        "Apps	Launcher" \
        "Style	Themes, wallpaper, night light" \
        "Capture	Screenshots, recording, colour picker" \
        "Toggle	Caffeine, do not disturb, bar…" \
        "Setup	Wi-Fi, Bluetooth, audio, displays" \
        "System	Update, config, monitor" \
        "Shortcuts	Keyboard cheat sheet" \
        "Power	Lock, suspend, restart, shut down" | pick "Menu") in
        Apps) noctalia msg panel-toggle launcher ;;
        Style) menu_style ;;
        Capture) menu_capture ;;
        Toggle) menu_toggle ;;
        Setup) menu_setup ;;
        System) menu_system ;;
        Shortcuts) keybinds ;;
        Power) menu_power ;;
      esac
    '';
  };
in
{
  home.packages = [
    launchOrFocus
    keybinds
    screenrecord
    systemMenu
  ];
}
