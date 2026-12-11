{
  host,
  lib,
  ...
}: let
  inherit (import ../../../hosts/${host}/variables.nix) barChoice browser terminal;
  bind = category: keybind: description: dispatcher: {inherit category keybind description dispatcher;};
  run = category: key: description: command:
    bind category key description "hl.dsp.exec_cmd(${lib.generators.toLua {} command})";

  bindings =
    (
      if barChoice == "noctalia"
      then [
        (run "launcher" "SUPER + D" "Noctalia Launcher" "noctalia msg panel-toggle launcher")
        (run "launcher" "SUPER + SHIFT + Return" "Noctalia Launcher" "noctalia msg panel-toggle launcher")
        (run "app" "SUPER + N" "Noctalia Notifications" "noctalia msg panel-toggle control-center notifications")
        (run "app" "SUPER + V" "Noctalia Clipboard" "noctalia msg panel-toggle clipboard")
        (run "app" "SUPER + ALT + P" "Noctalia Settings" "noctalia msg settings-toggle")
        (run "app" "SUPER + SHIFT + comma" "Noctalia Settings" "noctalia msg settings-toggle")
        (run "app" "SUPER + CTRL + L" "Noctalia Lock Screen" "noctalia msg session lock")
        (run "wallpaper" "SUPER + SHIFT + W" "Noctalia Wallpaper" "noctalia msg panel-toggle wallpaper")
        (run "launcher" "SUPER + X" "Noctalia Power Menu" "noctalia msg panel-toggle session")
        (run "app" "SUPER + C" "Noctalia Control Center" "noctalia msg panel-toggle control-center")
        (run "screenshot" "SUPER + CTRL + R" "Noctalia Screenshot Region" "noctalia msg screenshot-region")
        (run "app" "SUPER + SHIFT + R" "Restart Noctalia shell" "restart.noctalia")
      ]
      else [
        (run "launcher" "SUPER + D" "Rofi Launcher" "rofi-launcher")
        (run "launcher" "SUPER + SHIFT + Return" "Rofi Launcher" "rofi-launcher")
        (run "app" "SUPER + V" "Clipboard History" "cliphist list | rofi -dmenu | cliphist decode | wl-copy")
        (run "wallpaper" "SUPER + SHIFT + W" "QS Wallpaper Setter" "qs-wallpapers-apply")
      ]
    )
    ++ [
      (run "app" "SUPER + CTRL + D" "Toggle Dock" "dock")
      (run "app" "SUPER + TAB" "QS Overview" "qs ipc -c overview call overview toggle")
      (run "terminal" "SUPER + Return" "Terminal" "${terminal}")
      (run "terminal" "SUPER + SHIFT + T" "Dropdown Terminal" "sh -lc 'DropTerminal'")
      (run "browser" "SUPER + B" "Brave Browser" "brave")
      (run "app" "SUPER + G" "GIMP" "gimp")
      (run "app" "SUPER + M" "Spotify" "spotify")
      (run "app" "SUPER + O" "OBS Studio" "obs")
      (run "app" "SUPER + T" "Thunar" "thunar")
      (run "browser" "SUPER + W" "Web Browser" "${browser}")
      (run "terminal" "SUPER + Y" "File Manager" "${terminal} -e yazi")
      (run "app" "SUPER + Z" "Zoom" "zoom-us")
      (run "editor" "SUPER + CTRL + I" "Cursor IDE" "cursor")
      (run "app" "SUPER + E" "Emoji Picker" "emopicker9000")
      (run "app" "SUPER + K" "Keybinds Search Tool" "qs-keybinds")
      (run "app" "SUPER + SHIFT + B" "Bluetooth Manager" "blueman-manager")
      (run "app" "SUPER + SHIFT + N" "Notification Reset" "swaync-client -rs")
      (run "app" "SUPER + SHIFT + K" "Keybinds Search Tool" "qs-keybinds")
      (run "app" "SUPER + ALT + C" "Color Picker" "hyprpicker -a")
      (run "media" "SUPER + ALT + M" "Audio Control" "pavucontrol")
      (run "app" "SUPER + ALT + W" "Web Search" "web-search")
      (run "app" "SUPER + CTRL + C" "Cheatsheets Viewer" "qs-cheatsheets")
      (run "screenshot" "SUPER + CTRL + S" "Screenshot Output" "hyprshot -m output -o $HOME/Pictures/ScreenShots")
      (run "screenshot" "SUPER + S" "Screenshot" "screenshootin")
      (run "screenshot" "SUPER + SHIFT + S" "Screenshot Window" "hyprshot -m window -o $HOME/Pictures/ScreenShots")
      (run "screenshot" "SUPER + ALT + S" "Screenshot Region" "hyprshot -m region -o $HOME/Pictures/ScreenShots")
      (bind "window" "SUPER + Q" "Kill Active Window" "hl.dsp.window.close()")
      (bind "window" "SUPER + P" "Pseudo Tile" "hl.dsp.window.pseudo()")
      (bind "hyprland" "SUPER + SHIFT + I" "Toggle Split" "hl.dsp.layout(\"togglesplit\")")
      (bind "window" "SUPER + F" "Maximize" "hl.dsp.window.fullscreen({ mode = \"fullscreen\" })")
      (bind "window" "SUPER + SHIFT + F" "Toggle Floating" "hl.dsp.window.float({ action = \"toggle\" })")
      (run "launcher" "SUPER + SHIFT + P" "Logout Menu" "wlogout")
      (run "app" "SUPER + ALT + F" "Float All Windows" "hyprland-float-all")
      (run "hyprland" "SUPER + ALT + L" "Toggle Layouts" "hyprland-change-layout toggle")
      (run "hyprland" "SUPER + ALT + 1" "Layout Dwindle" "hyprland-change-layout dwindle")
      (run "hyprland" "SUPER + ALT + 2" "Layout Master" "hyprland-change-layout master")
      (run "hyprland" "SUPER + ALT + 3" "Layout Scrolling" "hyprland-change-layout scrolling")
      (run "hyprland" "SUPER + ALT + 4" "Layout Monocle" "hyprland-change-layout monocle")
      (bind "hyprland" "SUPER + SHIFT + C" "Exit/Logout of Hyprland" "hl.dsp.exit()")
      (bind "window" "SUPER + SHIFT + left" "Move Left" "hl.dsp.window.move({ direction = \"left\" })")
      (bind "window" "SUPER + SHIFT + right" "Move Right" "hl.dsp.window.move({ direction = \"right\" })")
      (bind "window" "SUPER + SHIFT + up" "Move Up" "hl.dsp.window.move({ direction = \"up\" })")
      (bind "window" "SUPER + SHIFT + down" "Move Down" "hl.dsp.window.move({ direction = \"down\" })")
      (bind "window" "SUPER + SHIFT + h" "Move Left (VI)" "hl.dsp.window.move({ direction = \"left\" })")
      (bind "window" "SUPER + SHIFT + l" "Move Right (VI)" "hl.dsp.window.move({ direction = \"right\" })")
      (bind "window" "SUPER + SHIFT + k" "Move Up (VI)" "hl.dsp.window.move({ direction = \"up\" })")
      (bind "window" "SUPER + SHIFT + j" "Move Down (VI)" "hl.dsp.window.move({ direction = \"down\" })")
      (bind "window" "SUPER + ALT + left" "Swap Left" "hl.dsp.window.swap({ direction = \"left\" })")
      (bind "window" "SUPER + ALT + right" "Swap Right" "hl.dsp.window.swap({ direction = \"right\" })")
      (bind "window" "SUPER + ALT + up" "Swap Up" "hl.dsp.window.swap({ direction = \"up\" })")
      (bind "window" "SUPER + ALT + down" "Swap Down" "hl.dsp.window.swap({ direction = \"down\" })")
      (bind "window" "SUPER + ALT + code:43" "Swap Left (VI)" "hl.dsp.window.swap({ direction = \"left\" })")
      (bind "window" "SUPER + ALT + code:46" "Swap Right (VI)" "hl.dsp.window.swap({ direction = \"right\" })")
      (bind "window" "SUPER + ALT + code:45" "Swap Up (VI)" "hl.dsp.window.swap({ direction = \"up\" })")
      (bind "window" "SUPER + ALT + code:44" "Swap Down (VI)" "hl.dsp.window.swap({ direction = \"down\" })")
      (bind "window" "SUPER + left" "Focus Left" "hl.dsp.focus({ direction = \"left\" })")
      (bind "window" "SUPER + right" "Focus Right" "hl.dsp.focus({ direction = \"right\" })")
      (bind "window" "SUPER + up" "Focus Up" "hl.dsp.focus({ direction = \"up\" })")
      (bind "window" "SUPER + down" "Focus Down" "hl.dsp.focus({ direction = \"down\" })")
      (bind "window" "SUPER + h" "Focus Left (VI)" "hl.dsp.focus({ direction = \"left\" })")
      (bind "window" "SUPER + l" "Focus Right (VI)" "hl.dsp.focus({ direction = \"right\" })")
      (bind "window" "SUPER + k" "Focus Up (VI)" "hl.dsp.focus({ direction = \"up\" })")
      (bind "window" "SUPER + j" "Focus Down (VI)" "hl.dsp.focus({ direction = \"down\" })")
      (bind "workspace" "SUPER + SHIFT + SPACE" "Move to Special" "hl.dsp.window.move({ workspace = \"special\" })")
      (bind "hyprland" "SUPER + SPACE" "Toggle Special" "hl.dsp.workspace.toggle_special()")
      (bind "workspace" "SUPER + CTRL + right" "Next Workspace" "hl.dsp.focus({ workspace = \"e+1\" })")
      (bind "workspace" "SUPER + CTRL + left" "Previous Workspace" "hl.dsp.focus({ workspace = \"e-1\" })")
      (bind "workspace" "SUPER + mouse_down" "Next Workspace Mouse" "hl.dsp.focus({ workspace = \"e+1\" })")
      (bind "workspace" "SUPER + mouse_up" "Previous Workspace Mouse" "hl.dsp.focus({ workspace = \"e-1\" })")
      (bind "window" "ALT + Tab" "Cycle Next Window" "hl.dsp.window.cycle_next()")
      (bind "window" "ALT + Tab" "Bring Active To Top" "hl.dsp.window.bring_to_top()")
      (run "media" "XF86AudioRaiseVolume" "Volume Up" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+")
      (run "media" "XF86AudioLowerVolume" "Volume Down" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
      (run "media" "XF86AudioMute" "Mute Toggle" "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
      (run "media" "XF86AudioPlay" "Play Pause" "playerctl play-pause")
      (run "media" "XF86AudioPause" "Play Pause" "playerctl play-pause")
      (run "media" "XF86AudioNext" "Next Track" "playerctl next")
      (run "media" "XF86AudioPrev" "Previous Track" "playerctl previous")
      (run "media" "XF86MonBrightnessDown" "Brightness Down" "brightnessctl set 5%-")
      (run "media" "XF86MonBrightnessUp" "Brightness Up" "brightnessctl set +5%")
      (bind "mouse" "SUPER + mouse:272" "Drag Window" "hl.dsp.window.drag()")
      (bind "mouse" "SUPER + mouse:273" "Resize Window" "hl.dsp.window.resize()")
    ]
    ++ lib.concatMap (workspace: let
      id = toString workspace;
      key =
        if workspace == 10
        then "0"
        else id;
    in [
      (bind "workspace" "SUPER + ${key}" "Workspace ${id}" "hl.dsp.focus({ workspace = ${id} })")
      (bind "workspace" "SUPER + SHIFT + ${key}" "Move to Workspace ${id}" "hl.dsp.window.move({ workspace = ${id} })")
    ]) (lib.range 1 10);
in {
  wayland.windowManager.hyprland.settings.bind =
    map (b: {
      _args = [
        b.keybind
        (lib.generators.mkLuaInline b.dispatcher)
        ({
            inherit (b) description;
          }
          // lib.optionalAttrs (b.category == "mouse") {mouse = true;})
      ];
    })
    bindings;

  # The shortcuts viewer also works when opened from another compositor.
  xdg.configFile."hypr/keybinds.json".text = builtins.toJSON (map
    (b: {inherit (b) keybind description category;})
    bindings);
}
