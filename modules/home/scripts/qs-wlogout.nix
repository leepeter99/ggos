{
  pkgs,
  useNoctalia ? false,
}: let
  icons = pkgs.runCommand "qs-wlogout-icons" {} ''
    mkdir -p $out
    cp ${./qs-wlogout-icons}/* $out/
  '';
  niriAction =
    if useNoctalia
    then ''exec noctalia msg session "$action"''
    else ''
      case "$action" in
        lock) exec ${pkgs.hyprlock}/bin/hyprlock ;;
        logout) exec niri msg action quit ;;
        lock-and-suspend)
          # --daemonize returns only after the compositor has locked the session.
          ${pkgs.swaylock}/bin/swaylock --daemonize
          exec systemctl suspend
          ;;
      esac
    '';
in
  pkgs.writeShellScriptBin "qs-wlogout" ''
      #!/usr/bin/env bash
      set -euo pipefail

      [ -n "''${QS_DEBUG:-}" ] && set -x
      DEBUG="''${QS_DEBUG:-}"
      log() { if [ -n "$DEBUG" ]; then echo "[qs-wlogout] $*" >&2; fi }

      # Configurable defaults via env
      ICONS_DIR="''${QS_WLOGOUT_ICONS_DIR:-$HOME/.local/share/qs-wlogout/icons}"
      QML_DIR="''${QS_WLOGOUT_QML_DIR:-$HOME/.local/share/qs-wlogout}"
      SPANISH="''${QS_WLOGOUT_SPANISH:-0}"
      niri_session=false
      if [ -n "''${NIRI_SOCKET:-}" ]; then niri_session=true; fi

      usage() {
        cat <<EOF
    Usage: qs-wlogout [options]

    Options:
      -i DIR   Icons directory (default: $HOME/.local/share/qs-wlogout/icons)
      -q DIR   QML files directory (default: $HOME/.local/share/qs-wlogout)
      -es      Display text in Spanish (Español)
      -h       Show this help

    Environment variables:
      QS_DEBUG             Enable debug output
      QS_WLOGOUT_ICONS_DIR Override icons directory
      QS_WLOGOUT_QML_DIR   Override QML directory
      QS_WLOGOUT_SPANISH   Set to '1' to use Spanish text
    EOF
      }

      # Handle -es as a special case and filter it out
      args=()
      for arg in "$@"; do
        if [ "$arg" = "-es" ]; then
          SPANISH=1
        else
          args+=("$arg")
        fi
      done

      # Reset positional parameters
      set -- "''${args[@]}"

      while getopts ":i:q:h" opt; do
        case "$opt" in
          i) ICONS_DIR="$OPTARG" ;;
          q) QML_DIR="$OPTARG" ;;
          h) usage; exit 0 ;;
          :) echo "Missing argument for -$OPTARG" >&2; exit 2 ;;
          \?) echo "Unknown option -$OPTARG" >&2; usage; exit 2 ;;
        esac
      done

      # Ensure required directories exist
      mkdir -p "$(dirname "$ICONS_DIR")"
      mkdir -p "$ICONS_DIR"
      mkdir -p "$QML_DIR"

      # Copy icons if they don't exist
      if [ ! -f "$ICONS_DIR/lock.png" ]; then
        log "Copying default icons to $ICONS_DIR"
        cp -r ${icons}/* "$ICONS_DIR/" 2>/dev/null || {
          log "Failed to copy icons from nix store, creating fallback icons"
          # Fallback: create minimal icon set
          for icon in lock logout suspend hibernate shutdown reboot; do
            ${pkgs.imagemagick}/bin/convert -size 64x64 xc:white -fill black -gravity center -pointsize 16 -annotate +0+0 "$icon" "$ICONS_DIR/$icon.png" 2>/dev/null || true
          done
        }
      fi

      # Create temporary QML files
      tmpdir=$(${pkgs.coreutils}/bin/mktemp -d)
      qml="$tmpdir/main.qml"

      log "ICONS_DIR=$ICONS_DIR"
      log "QML_DIR=$QML_DIR"
      log "Main QML=$qml"

      # No need for separate LogoutButton.qml - using inline data in main.qml

      # Generate main.qml (standard Qt QML application)
      cat > "$qml" <<QML_MAIN
    import QtQuick 2.15
    import QtQuick.Window 2.15
    import QtQuick.Layouts 1.15
    import QtQuick.Controls 2.15

    ApplicationWindow {
        id: window
        visible: true
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Dialog
        color: "transparent"

        // Set application properties for Hyprland identification
        title: "qs-wlogout"

        Component.onCompleted: {
            // Focus the window for keyboard input
            window.requestActivate();
        }

        property color backgroundColor: "transparent"  // Make overlay transparent
        property color menuBackgroundColor: "#aa000000"  // Semi-transparent menu background
        property color buttonColor: "#1e1e1e"
        property color buttonHoverColor: "#3700b3"
        property string iconsPath: "$ICONS_DIR"

        // Size window to match menu content only
        width: 520  // Slightly larger than menu to allow for positioning
        height: 320

        // Button definitions with Spanish support
        property bool useSpanish: "$SPANISH" === "1"
        property bool niriSession: $niri_session

        property var buttons: [
            { action: "lock", keybind: Qt.Key_L, text: useSpanish ? "Bloquear" : "Lock", icon: "lock" },
            { action: "logout", keybind: Qt.Key_E, text: useSpanish ? "Cerrar sesión" : "Log out", icon: "logout" },
            {
                action: niriSession ? "lock-and-suspend" : "suspend",
                keybind: Qt.Key_U,
                text: niriSession
                    ? (useSpanish ? "Bloquear y suspender" : "Lock & Suspend")
                    : (useSpanish ? "Suspender" : "Suspend"),
                icon: "suspend"
            },
            { action: "hibernate", keybind: Qt.Key_H, text: useSpanish ? "Hibernar" : "Hibernate", icon: "hibernate" },
            { action: "shutdown", keybind: Qt.Key_S, text: useSpanish ? "Apagar" : "Shutdown", icon: "shutdown" },
            { action: "reboot", keybind: Qt.Key_R, text: useSpanish ? "Reiniciar" : "Reboot", icon: "reboot" }
        ].filter(button => !niriSession || button.action !== "hibernate")

        function selectAction(action) {
            console.log("ACTION:" + action);
            Qt.quit();
        }

        // Menu container fills entire window with semi-transparent background
        Rectangle {
            id: menuContainer
            anchors.fill: parent
            anchors.margins: 10  // Small margin for 3D effect
            color: menuBackgroundColor
            radius: 20
            border.width: 1
            border.color: "#33ffffff"
            focus: true

            Keys.onPressed: {
                if (event.key === Qt.Key_Escape) {
                    Qt.quit();
                } else {
                    for (var i = 0; i < window.buttons.length; i++) {
                        if (event.key === window.buttons[i].keybind) {
                            window.selectAction(window.buttons[i].action);
                            return;
                        }
                    }
                }
            }

            // Click outside buttons to close
            MouseArea {
                anchors.fill: parent
                onClicked: Qt.quit()

            GridLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    columns: 3
                    columnSpacing: 8
                    rowSpacing: 8

                    Repeater {
                        model: window.buttons

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumWidth: 100
                            Layout.minimumHeight: 100
                            color: mouseArea.containsMouse ? buttonHoverColor : buttonColor
                            radius: 12
                            border.color: mouseArea.containsMouse ? "#66ffffff" : "#33ffffff"
                            border.width: 1

                            MouseArea {
                                id: mouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: window.selectAction(modelData.action)
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: 12

                                Image {
                                    id: buttonIcon
                                    source: "file://" + window.iconsPath + "/" + modelData.icon + ".png"
                                    width: 48
                                    height: 48
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    fillMode: Image.PreserveAspectFit
                                }

                                Text {
                                    text: modelData.text
                                    width: parent.parent.width - 12
                                    wrapMode: Text.WordWrap
                                    horizontalAlignment: Text.AlignHCenter
                                    font.pointSize: 14
                                    font.bold: true
                                    color: "white"
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    QML_MAIN


      # Setup Qt6 environment with proper app identification
      export QT_QPA_PLATFORM="wayland;xcb"
      export QT_WAYLAND_DISABLE_WINDOWDECORATION="1"
      export QT_LOGGING_TO_CONSOLE="1"
      export QT_FORCE_STDERR_LOGGING="1"
      export QT_PLUGIN_PATH="${pkgs.qt6.qtbase}/lib/qt-6/plugins:${pkgs.qt6.qtwayland}/lib/qt-6/plugins"
      export QML_IMPORT_PATH="${pkgs.qt6.qtbase}/lib/qt-6/qml:${pkgs.qt6.qtdeclarative}/lib/qt-6/qml:${pkgs.qt6.qt5compat}/lib/qt-6/qml:${pkgs.qt6.qtsvg}/lib/qt-6/qml"
      export QML2_IMPORT_PATH="$QML_IMPORT_PATH"

      # Set Wayland application ID for proper window identification
      export QT_WAYLAND_APP_ID="qs-wlogout"
      export WAYLAND_APP_ID="qs-wlogout"

      # Find QML binary (using Qt6 QML runtime like other qs-* scripts)
      QML_BIN="${pkgs.qt6.qtdeclarative}/bin/qml"
      if ! [ -x "$QML_BIN" ]; then
        if [ -x "${pkgs.qt6.qtdeclarative}/bin/qml6" ]; then
          QML_BIN="${pkgs.qt6.qtdeclarative}/bin/qml6"
        elif command -v qml >/dev/null 2>&1; then
          QML_BIN=$(command -v qml)
        elif command -v qml6 >/dev/null 2>&1; then
          QML_BIN=$(command -v qml6)
        elif command -v qmlscene >/dev/null 2>&1; then
          QML_BIN=$(command -v qmlscene)
        else
          echo "Error: Qt QML runtime not found" >&2
          echo "Make sure Qt6 is installed and qtdeclarative is available" >&2
          exit 1
        fi
      fi

      log "QML_BIN=$QML_BIN"

      # Debug mode: show more info and don't hide output
      if [ -n "''${QS_DEBUG:-}" ]; then
        echo "[qs-wlogout] ICONS_DIR=$ICONS_DIR" >&2
        echo "[qs-wlogout] QML_DIR=$QML_DIR" >&2
        echo "[qs-wlogout] QML_BIN=$QML_BIN" >&2
        echo "[qs-wlogout] Main QML=$qml" >&2
        exec "$QML_BIN" "$qml"
      fi

      # Run QML application, force float/center for its window, then capture output.
      qml_out="$tmpdir/qml.out"
      "$QML_BIN" "$qml" >"$qml_out" 2>&1 &
      qml_pid=$!

      if [ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        (
          for _ in $(${pkgs.coreutils}/bin/seq 1 80); do
            clients_json="$tmpdir/clients.json"
            ${pkgs.hyprland}/bin/hyprctl -j clients >"$clients_json" 2>/dev/null || true
            addr=$(${pkgs.python3}/bin/python3 -c 'import json,sys; target_pid=int(sys.argv[1]); clients=json.load(open(sys.argv[2], "r", encoding="utf-8")); print(next((c.get("address", "") for c in clients if c.get("pid")==target_pid and c.get("title")=="qs-wlogout"), ""))' "$qml_pid" "$clients_json" 2>/dev/null || true)
            if [ -n "$addr" ]; then
              ${pkgs.hyprland}/bin/hyprctl dispatch "hl.dsp.window.float({ window = 'address:$addr', action = 'enable' })" >/dev/null 2>&1 || true
              ${pkgs.hyprland}/bin/hyprctl dispatch "hl.dsp.window.center({ window = 'address:$addr' })" >/dev/null 2>&1 || true
              break
            fi
            ${pkgs.coreutils}/bin/sleep 0.05
          done
        ) &
      fi

      wait "$qml_pid" || true
      out=$(${pkgs.coreutils}/bin/cat "$qml_out")
      action=$(printf "%s\n" "$out" | ${pkgs.gawk}/bin/awk -F'ACTION:' '/ACTION:/{print $2}' | ${pkgs.coreutils}/bin/tail -n1)
      case "$action" in
        "") exit 0 ;;
        lock|logout|lock-and-suspend|suspend|hibernate|reboot|shutdown) ;;
        *) exit 1 ;;
      esac

      if "$niri_session"; then
        ${niriAction}
      fi

      case "$action" in
        lock) exec loginctl lock-session ;;
        logout) exec hyprctl dispatch 'hl.dsp.exit()' ;;
        suspend|hibernate|reboot) exec systemctl "$action" ;;
        shutdown) exec systemctl poweroff ;;
        *) exit 1 ;;
      esac
  ''
