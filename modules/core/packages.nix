{
  inputs,
  config,
  lib,
  pkgs,
  host,
  ...
}: let
  vars = import ../../hosts/${host}/variables.nix;
  inherit (vars) barChoice;

  # Local build of synfetch: the upstream flake reads the deprecated
  # `stdenv.isLinux`, which prints an eval warning on every rebuild.
  # Go back to `inputs.synfetch.packages.<system>.default` once upstream is fixed.
  synfetch = pkgs.writeShellApplication {
    name = "synfetch";
    runtimeInputs = with pkgs; [coreutils ncurses pciutils procps];
    checkPhase = "";
    text = builtins.readFile "${inputs.synfetch}/synfetch";
  };
  # Noctalia-specific packages
  noctaliaPkgs =
    if barChoice == "noctalia"
    then
      with pkgs; [
        matugen # color palette generator needed for noctalia-shell
      ]
    else [];
in {
  programs = {
    neovim = {
      enable = true;
      defaultEditor = true;
    };
    firefox.enable = false; # Firefox is not installed by default
    hyprland = {
      enable = true; # set this so desktop file is created
      withUWSM = false;
    };
    # Niri is the default session (ly/sddm); Hyprland remains available at login.
    # This installs niri, registers the wayland session for LY/SDDM,
    # and wires niri-scoped portals (gnome+gtk) + gnome-keyring.
    niri.enable = true;
    dconf.enable = true;
    seahorse.enable = true;
    # freebuff-cli's npm launcher downloads a prebuilt binary and spawns it
    # itself, so there is nothing for Nix to patchelf at build time. nix-ld
    # installs its shim as the system loader, which is what lets that binary
    # start; it is only needed on hosts that enable the wrapper.
    nix-ld.enable = vars.freebuffCliEnable or false;
    fuse.userAllowOther = true;
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    mtr.enable = true;
    hyprlock.enable = true;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
  };

  # Login session list (ly/sddm). The hyprland module registers the whole
  # pkgs.hyprland package, which also ships hyprland-uwsm.desktop; uwsm is not
  # installed here and conflicts with the Home Manager systemd session, so
  # expose only plain Hyprland next to niri (the default session).
  services.displayManager.sessionPackages = lib.mkForce [
    config.programs.niri.package
    (pkgs.runCommand "hyprland-session" {passthru.providedSessions = ["hyprland"];} ''
      mkdir -p $out/share/wayland-sessions
      cp ${config.programs.hyprland.package}/share/wayland-sessions/hyprland.desktop \
        $out/share/wayland-sessions/
    '')
  ];

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs;
    [
      awww # Set Wayland wallpapers with animated transitions
      synfetch # Print a terminal summary of the OS, desktop, and hardware
    ]
    ++ noctaliaPkgs
    ++ [
      alejandra # nix formatter
      amfora # Fancy Terminal Browser For Gemini Protocol
      brave-origin # Brave Browser
      brightnessctl # For Screen Brightness Control
      cliamp # terminal music player
      cliphist # Clipboard manager using rofi menu
      cmatrix # Matrix Movie Effect In Terminal
      cowsay # Great Fun Terminal Program
      delta # Highlight Git diffs with word-level changes
      diskwatch # Inspect disk health and I/O activity in the terminal
      docker-compose # Allows Controlling Docker From A Single File
      duf # Utility For Viewing Disk Usage In Terminal
      dust # Show which files and directories occupy the most disk space
      dysk # Disk space util nice formattting
      eza # Beautiful ls Replacement
      ffmpeg # Terminal Video / Audio Editing
      file-roller # Archive Manager
      fd # find util needed for emacs but good util regardless vs. find
      # gearlever # Manage / run Appimages
      icu # dep for gearlever
      gimp # Great Photo Editor
      glab # GitLab CLI
      glab-tui # Terminal UI for GitLab
      gnumake # Needed for emacs
      gpu-screen-recorder # needed for noctalia-shell
      power-profiles-daemon # needed for noctalia-shell power cycle
      mesa-demos # needed for inxi diag util
      htop # Simple Terminal Based System Monitor
      eog # For Image Viewing
      inxi # CLI System Information Tool
      isd # system util
      killall # For Killing All Instances Of Programs
      libnotify # For Notifications
      lm_sensors # Used For Getting Hardware Temps
      lolcat # Add Colors To Your Terminal Command Output
      lshw # Detailed Hardware Information
      mdcat # CLI markdown parser
      mpv # Incredible Video Player
      ncdu # Disk Usage Analyzer With Ncurses Interface
      netscanner # find devices on network
      netwatch # Monitor network activity and diagnose connections in real time
      nixfmt # Nix Formatter
      nwg-displays # configure monitor configs via GUI
      nwg-drawer # Application launcher for wayland
      nwg-dock-hyprland # Dock for hyprland
      nwg-menu # App menu for waybar
      onefetch # provides zsaneyos build info on current system
      pandoc # format MD to HTML for cheatsheet parser
      pavucontrol # For Editing Audio Levels & Devices
      pciutils # Collection Of Tools For Inspecting PCI Devices
      picard # For Changing Music Metadata & Getting Cover Art
      pkg-config # Wrapper Script For Allowing Packages To Get Info On Others
      playerctl # Allows Changing Media Volume Through Scripts
      rhythmbox # audio player
      ripgrep # Improved Grep
      sqlite # needed for emaacs
      socat # Needed For Screenshots
      syswatch # Inspect system health and resource usage in the terminal
      unrar # Tool For Handling .rar Files
      unzip # Tool For Handling .zip Files
      usbutils # Good Tools For USB Devices
      upower # noctalia shell battery
      # uwsm # Universal Wayland Session Manager (optional must be enabled)
      v4l-utils # Used For Things Like OBS Virtual Camera
      waybar # waybar
      waypaper # Change wallpaper
      watchexec # Rerun a command when watched files change
      wget # Tool For Fetching Files With Links
      ytmdl # Tool For Downloading Audio From YouTube
      zenith # like htop but more
      ### top ###
      cointop # top for ctrypto
      bottom # top alternative
      gotop # Another top
      ttop # top with histogram
      ### Development ###
      bash-language-server # Bash Language Server
      beautysh # Shell Formatter
      devenv # For Creating Development Environment
      graphviz # Graph Visualization
      haskell-language-server # Haskell Language Server
      hlint # Haskell Linter
      httpie # HTTP Client
      hyperfine # Benchmark commands over repeated runs and compare timings
      incus # Incus UI agent connect to server
      postman # For API Development
      rustup # For Rust Toolchain
      tig # Terminal Git
      tree-sitter # For Syntax Highlighting
      ## Language Server ##
      dockerfile-language-server # For Dockerfile Language Server
      typescript-language-server # For TypeScript Language Server
      ## Node.js ##
      nodejs # JavaScript Runtime
      prettier # For Node.js Formatter
      yarn # For Node.js Package Management
      ## Python ##
      black # Python Formatter
      python3 # Python 3 programming language
    ];
}
