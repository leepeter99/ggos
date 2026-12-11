_: {
  wayland.windowManager.hyprland.extraConfig = ''
    hl.config({ animations = { enabled = true } })
    hl.curve("wind", { type = "bezier", points = { {-1, 0.9}, {0.1, 1.05} } })
    hl.curve("winIn", { type = "bezier", points = { {-1, 1.1}, {0.1, 1.1} } })
    hl.curve("winOut", { type = "bezier", points = { {-1, -0.3}, {0, 1} } })
    hl.curve("liner", { type = "bezier", points = { {0, 1}, {1, 1} } })
    hl.animation({ leaf = "windows", enabled = false, speed = 6, bezier = "wind", style = "slide" })
    hl.animation({ leaf = "windowsIn", enabled = false, speed = 6, bezier = "winIn", style = "slide" })
    hl.animation({ leaf = "windowsOut", enabled = false, speed = 5, bezier = "winOut", style = "slide" })
    hl.animation({ leaf = "windowsMove", enabled = false, speed = 5, bezier = "wind", style = "slide" })
    hl.animation({ leaf = "border", enabled = false, speed = 1, bezier = "liner" })
    hl.animation({ leaf = "fade", enabled = false, speed = 10, bezier = "default" })
    hl.animation({ leaf = "workspaces", enabled = false, speed = 5, bezier = "wind" })
  '';
}
