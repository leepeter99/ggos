{pkgs}:
pkgs.writeShellScriptBin "hyprland-change-layout" ''
  #!/usr/bin/env bash
  set -euo pipefail

  notif="''${XDG_CONFIG_HOME:-$HOME/.config}/swaync/images/catppuccin-macchiato.png"
  layouts=(dwindle master scrolling monocle)

  get_layout() {
    ${pkgs.hyprland}/bin/hyprctl -j getoption general:layout | ${pkgs.jq}/bin/jq -r '.str'
  }

  next_layout() {
    local current="$1"
    local i
    for i in "''${!layouts[@]}"; do
      if [[ "''${layouts[i]}" == "$current" ]]; then
        echo "''${layouts[((i + 1) % ''${#layouts[@]})]}"
        return
      fi
    done
    echo "''${layouts[0]}"
  }

  set_layout() {
    local target="$1"

    case "$target" in
      dwindle|master|scrolling|monocle) ;;
      *) echo "Unknown layout: $target" >&2; return 1 ;;
    esac

    ${pkgs.hyprland}/bin/hyprctl eval "
      local layout = '$target'
      hl.config({ general = { layout = layout } })
      for _, key in ipairs({'SUPER + J', 'SUPER + K', 'SUPER + O', 'SUPER + SHIFT + M'}) do
        hl.unbind(key)
      end
      if layout == 'master' or layout == 'monocle' then
        hl.bind('SUPER + J', hl.dsp.layout('cyclenext'))
        hl.bind('SUPER + K', hl.dsp.layout('cycleprev'))
      else
        hl.bind('SUPER + J', hl.dsp.window.cycle_next())
        hl.bind('SUPER + K', hl.dsp.window.cycle_next({ next = false }))
      end
      if layout == 'dwindle' then
        hl.bind('SUPER + O', hl.dsp.layout('togglesplit'))
      elseif layout == 'monocle' then
        hl.bind('SUPER + SHIFT + M', hl.dsp.layout('swapnext'))
      end"
    ${pkgs.libnotify}/bin/notify-send -e -u low -i "$notif" "''${target^} Layout"
  }

  current="$(get_layout)"
  arg="''${1:-toggle}"

  case "$arg" in
  init)
    set_layout "$current"
    ;;
  toggle|next)
    set_layout "$(next_layout "$current")"
    ;;
  set)
    set_layout "''${2:-}"
    ;;
  master|dwindle|scrolling|monocle)
    set_layout "$arg"
    ;;
  *)
    echo "Usage: $(basename "$0") [toggle|next|init|set <layout>|master|dwindle|scrolling|monocle]" >&2
    exit 1
    ;;
  esac
''
