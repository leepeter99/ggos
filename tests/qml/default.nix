# QML regression tests for the Quickshell tools, run by `nix flake check`.
#
# The qs-* scripts write their interface from a heredoc, so the tests run
# against the template a script actually generates: extract-qml.py pulls it out
# of the .nix file and fills in the values the script would compute.
{
  pkgs,
  lib ? pkgs.lib,
  scripts ? ../../modules/home/scripts,
  thumbnail ? ../../wallpapers/nix-wallpaper-stripes-logo.png,
}: let
  inherit (pkgs.qt6) qt5compat qtbase qtdeclarative qtsvg qtwayland;

  qmlImportPath = lib.makeSearchPath "lib/qt-6/qml" [
    qtbase
    qtdeclarative
    qt5compat
    qtsvg
  ];

  pluginPath = lib.makeSearchPath "lib/qt-6/plugins" [
    qtbase
    qtwayland
  ];
in
  pkgs.runCommand "ggos-qs-qml-tests" {
    nativeBuildInputs = [
      pkgs.python3
      pkgs.gnused
      pkgs.coreutils
    ];
    QT_QPA_PLATFORM = "offscreen";
    QML_XHR_ALLOW_FILE_READ = "1";
    QML_IMPORT_PATH = qmlImportPath;
    QML2_IMPORT_PATH = qmlImportPath;
    QT_PLUGIN_PATH = pluginPath;
  } ''
    set -euo pipefail
    export HOME=$TMPDIR

    mkdir -p qml tests fixtures
    python3 ${./fixtures.py} fixtures
    cp ${thumbnail} fixtures/thumb.png

    python3 ${./extract-qml.py} ${scripts}/qs-keybinds.nix qml/keybinds.qml \
      --define 'WINDOW_TITLE_PLACEHOLDER=Niri Keybinds' \
      --define PERF_BOOL_PLACEHOLDER=false \
      --define AUTO_QUIT_BOOL_PLACEHOLDER=false \
      --define MODE_PLACEHOLDER=niri \
      --define COMPOSITOR_PLACEHOLDER=niri \
      --define MODE_AVAILABLE_PLACEHOLDER=true \
      --define "JSON_FILE_PLACEHOLDER=$PWD/fixtures/keybinds.json"

    for picker in qs-wallpapers:wallpapers qs-vid-wallpapers:vid; do
      python3 ${./extract-qml.py} ${scripts}/"''${picker%%:*}".nix "qml/''${picker#*:}.qml" \
        --define SIZE=180 \
        --define PERF_BOOL=false \
        --define AUTO_QUIT_BOOL=false \
        --define NOIM_BOOL=false \
        --define NODIR_BOOL=false \
        --define MPV_ACTIVE_BOOL=false \
        --define "DIR=$PWD/fixtures" \
        --inline-json fixtures/walls.json
    done

    for viewer in qs-cheatsheets qs-docs; do
      python3 ${./extract-qml.py} ${scripts}/"$viewer".nix "qml/$(echo "$viewer" | sed 's/^qs-//').qml" \
        --define PERF_BOOL=false \
        --define AUTO_QUIT_BOOL=false \
        --define CATEGORY=emacs \
        --define LANGUAGE=en \
        --define "files_json=$PWD/fixtures/files.json" \
        --define "categories_json=$PWD/fixtures/categories.json" \
        --define "tmpdir=$PWD/fixtures" \
        --define "DOCS_DIR=$PWD/fixtures" \
        --define "config.home.homeDirectory=$TMPDIR"
    done

    python3 ${./extract-qml.py} ${scripts}/qs-wlogout.nix qml/wlogout.qml \
      --define "ICONS_DIR=${scripts}/qs-wlogout-icons" \
      --define SPANISH=0 \
      --define niri_session=true

    # Store copies are named <hash>-<file>, so name each test file explicitly.
    cp ${./tst_keybinds.qml} tests/tst_keybinds.qml
    cp ${./tst_grid.qml} tests/tst_grid.qml
    cp ${./tst_viewers.qml} tests/tst_viewers.qml
    cp ${./tst_wlogout.qml} tests/tst_wlogout.qml

    ${lib.getExe' qtdeclarative "qmltestrunner"} -input tests

    touch $out
  ''
