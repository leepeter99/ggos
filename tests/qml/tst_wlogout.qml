import QtQuick 2.15
import QtTest 1.2

TestCase {
    name: "PowerMenu"
    when: windowShown

    function test_sessionActions() {
        const component = Qt.createComponent(Qt.resolvedUrl("../qml/wlogout.qml"));
        compare(component.status, Component.Ready, component.errorString());
        const menu = component.createObject(null);
        verify(menu !== null);

        compare(menu.buttons.map(button => button.action),
                ["lock", "logout", "lock-and-suspend", "shutdown", "reboot"]);
        compare(menu.buttons[2].text, "Lock & Suspend");
        compare(menu.buttons[2].keybind, Qt.Key_U);

        menu.niriSession = false;
        compare(menu.buttons.map(button => button.action),
                ["lock", "logout", "suspend", "hibernate", "shutdown", "reboot"]);
        menu.destroy();
    }
}
