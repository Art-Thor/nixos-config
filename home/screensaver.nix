# Terminal screensaver: after 5 minutes idle, Noctalia (home/noctalia/config.toml,
# [idle.behavior.screensaver]) runs `screensaver-start`, which opens a borderless
# fullscreen Ghostty on every monitor playing one random animation. Any input
# runs `screensaver-stop`.
{ pkgs, ... }:
let
  # Ghostty app ids are dev.screensaver.<monitor name without punctuation>.
  classPrefix = "dev.screensaver";

  start = pkgs.writeShellApplication {
    name = "screensaver-start";
    runtimeInputs = with pkgs; [
      jq
      procps
      cmatrix
      pipes-rs
      asciiquarium
      cbonsai
    ];
    text = ''
      # Already running (idle fired twice): leave it alone.
      if pgrep -f "class=${classPrefix}" >/dev/null; then
        exit 0
      fi

      animations=(
        "cmatrix -ab -u 4 -C magenta"
        "pipes-rs"
        "asciiquarium"
        "cbonsai -l -i -L 40 -w 2"
      )
      animation=''${animations[RANDOM % ''${#animations[@]}]}

      # Mango opens new windows on the focused monitor (window rules don't
      # catch Ghostty's app id in time), so focus each monitor in turn and
      # wait for its window to appear before moving on.
      original=$(mmsg get all-monitors | jq -r '.monitors[] | select(.active) | .name')
      monitors=$(mmsg get all-monitors | jq -r '.monitors[].name')
      for monitor in $monitors; do
        id=$(printf '%s' "$monitor" | tr -cd '[:alnum:]' | tr '[:upper:]' '[:lower:]')
        mmsg dispatch "focusmon,$monitor" >/dev/null
        ghostty \
          --class="${classPrefix}.$id" \
          --gtk-single-instance=false \
          --fullscreen=true \
          --window-decoration=false \
          --background-opacity=1 \
          --confirm-close-surface=false \
          --cursor-style-blink=false \
          -e sh -c "$animation" >/dev/null 2>&1 &
        # Wait until the window is mapped and fullscreen, then make sure it
        # sits on this monitor (it can land on whichever one is focused).
        for _ in $(seq 50); do
          client=$(mmsg get all-clients | jq -c --arg a "${classPrefix}.$id" \
            'first(.. | objects | select(.appid? == $a and .is_fullscreen == true)) // empty')
          if [ -n "$client" ]; then
            if [ "$(jq -r .monitor <<<"$client")" != "$monitor" ]; then
              mmsg dispatch "tagmon,$monitor" "client,$(jq -r .id <<<"$client")" >/dev/null
            fi
            break
          fi
          sleep 0.1
        done
      done
      if [ -n "$original" ]; then
        mmsg dispatch "focusmon,$original" >/dev/null
      fi
    '';
  };

  stop = pkgs.writeShellApplication {
    name = "screensaver-stop";
    runtimeInputs = [ pkgs.procps ];
    text = ''
      pkill -f "class=${classPrefix}" || true
    '';
  };
in
{
  home.packages = [
    start
    stop
  ];
}
