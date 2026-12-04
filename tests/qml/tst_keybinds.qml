import QtQuick 2.15
import QtTest 1.2

// The window under test is the template qs-keybinds.nix writes at runtime.
TestCase {
    id: testCase
    name: "KeybindsSearch"
    when: windowShown

    function collect(root, pred, acc) {
        if (!root) return acc;
        if (pred(root)) acc.push(root);
        const kids = root.children || [];
        for (let i = 0; i < kids.length; ++i) collect(kids[i], pred, acc);
        return acc;
    }

    function findList(win) {
        const view = collect(win.contentItem, function(o) {
            return typeof o.currentIndex === "number"
                && typeof o.positionViewAtIndex === "function";
        }, [])[0];
        verify(view !== undefined, "list view found");
        return view;
    }

    function findSearchField(win) {
        const field = collect(win.contentItem, function(o) {
            return typeof o.acceptableInput !== "undefined"
                && typeof o.textChanged !== "undefined";
        }, [])[0];
        verify(field !== undefined, "search field found");
        return field;
    }

    function openWindow() {
        const comp = Qt.createComponent(Qt.resolvedUrl("../qml/keybinds.qml"));
        if (comp.status !== Component.Ready) fail("keybinds.qml: " + comp.errorString());
        const win = comp.createObject(null);
        verify(win !== null, "window created");
        return win;
    }

    function openLoaded() {
        const win = openWindow();
        const view = findList(win);
        tryVerify(function() { return view.count > 0; }, 5000, "keybinds loaded");
        return { win: win, view: view };
    }

    function test_01_loadsAndStartsUnselected() {
        const t = openLoaded();
        compare(t.win.title, "Niri Keybinds");
        const niriButtons = collect(t.win.contentItem, function(o) {
            return o.text === "Niri" && typeof o.clicked === "function";
        }, []);
        compare(niriButtons.length, 1);
        compare(t.view.count, 60);
        compare(t.view.currentIndex, -1, "nothing is highlighted on open");
        verify(t.view.height > 0, "list height: " + t.view.height);
        t.win.destroy();
    }

    function test_02_firstPressSelectsFirstRow() {
        const t = openLoaded();
        t.win.requestActivate();
        tryVerify(function() { return t.win.active; });
        keyClick(Qt.Key_Down);
        compare(t.view.currentIndex, 0);
        keyClick(Qt.Key_Down);
        compare(t.view.currentIndex, 1);
        keyClick(Qt.Key_Up);
        compare(t.view.currentIndex, 0);
        keyClick(Qt.Key_PageDown);
        compare(t.view.currentIndex, t.win.pageStep());
        keyClick(Qt.Key_PageUp);
        compare(t.view.currentIndex, 0);
        t.win.destroy();
    }

    function test_03_selectionScrollsIntoView() {
        const t = openLoaded();
        for (let i = 0; i < 10; ++i) t.win.moveSelection(1);
        compare(t.view.currentIndex, 9);
        verify(t.view.contentY > 0, "list scrolled, contentY=" + t.view.contentY);
        t.win.destroy();
    }

    function test_04_pageStepCoversVisibleRows() {
        const t = openLoaded();
        const page = t.win.pageStep();
        compare(page, Math.max(1, Math.floor(t.view.height / t.win.rowHeight) - 1));
        verify(page > 1, "page step: " + page);
        t.win.moveSelection(1);
        compare(t.view.currentIndex, 0);
        t.win.moveSelection(page);
        compare(t.view.currentIndex, page);
        t.win.moveSelection(-page);
        compare(t.view.currentIndex, 0);
        t.win.destroy();
    }

    function test_05_selectionClampsAtBothEnds() {
        const t = openLoaded();
        t.win.moveSelection(-1000);
        compare(t.view.currentIndex, 0);
        compare(t.view.contentY, 0);
        t.win.moveSelection(1000);
        compare(t.view.currentIndex, 59);
        verify(t.view.contentY > 0, "scrolled to the last row");
        t.win.destroy();
    }

    function test_06_refilterDropsHighlight() {
        const t = openLoaded();
        t.win.moveSelection(5);
        compare(t.view.currentIndex, 0);
        t.win.moveSelection(3);
        compare(t.view.currentIndex, 3);
        t.win.populateModel(t.win.filterKeybinds("", "all"));
        compare(t.view.currentIndex, -1, "a stale entry is not left highlighted");
        compare(t.view.contentY, 0);
        t.win.destroy();
    }

    function test_07_searchFieldKeepsFocus() {
        const win = openWindow();
        const field = findSearchField(win);
        verify(field.focus, "the search field holds the focus");
        win.destroy();
    }

    function test_08_nothingSelectedCopiesNothing() {
        const t = openLoaded();
        compare(t.win.copySelectedKeybind(), false);
        compare(t.win.selectedKeybindLine(), "", "nothing highlighted, no line to copy");
        t.win.destroy();
    }

    // Enter copies and then quits, so the line it would print is checked on its
    // own: it is the KEYBIND: protocol the shell script parses back.
    function test_09_copiedLineMatchesHighlightedRow() {
        const t = openLoaded();
        t.win.moveSelection(1);
        const item = t.view.model.get(t.view.currentIndex);
        compare(t.win.selectedKeybindLine(),
                "KEYBIND:" + item.keybind + "|" + item.description);
        compare(t.win.formatKeybind("SUPER+K", "Open keybinds"),
                "KEYBIND:SUPER+K|Open keybinds");
        t.win.destroy();
    }
}
