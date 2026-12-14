# Workspaces are pinned to screens (home/mango/config.conf): 1-2 on the Mac,
# 3-5 on the external monitor. Mango starts every monitor on workspace 1, so
# this service watches for an external monitor appearing and switches it to
# workspace 3 (only while its workspace 1 is empty, so no windows get hidden).
{ pkgs, ... }:
let
  pinner = pkgs.writeShellApplication {
    name = "workspace-pinner";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      known=""
      mmsg watch all-monitors | while IFS= read -r event; do
        names=$(jq -r '.monitors[].name' <<<"$event" 2>/dev/null | sort | tr '\n' ' ') || continue
        for name in $names; do
          case " $known " in *" $name "*) continue ;; esac
          case $name in DP-* | HDMI-*) ;; *) continue ;; esac
          fresh=$(jq -r --arg n "$name" '
            .monitors[] | select(.name == $n)
            | (.active_tags == [1]) and ((.tags[] | select(.index == 1) | .client_count) == 0)
          ' <<<"$event")
          if [ "$fresh" = "true" ]; then
            focused=$(jq -r '.monitors[] | select(.active) | .name' <<<"$event")
            mmsg dispatch "viewcrossmon,3,$name" >/dev/null
            if [ -n "$focused" ] && [ "$focused" != "$name" ]; then
              mmsg dispatch "focusmon,$focused" >/dev/null
            fi
          fi
        done
        known=$names
      done
    '';
  };
in
{
  home.packages = [ pinner ];

  systemd.user.services.workspace-pinner = {
    Unit = {
      Description = "Start external monitors on workspace 3";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pinner}/bin/workspace-pinner";
      Restart = "always";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
