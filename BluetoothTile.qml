import Quickshell
import Quickshell.Bluetooth
import QtQuick

Section {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false
    readonly property var devices: on ? [...Bluetooth.devices.values].filter(d => d.paired || d.connected).sort((a, b) => {
        return b.connected - a.connected || a.name.localeCompare(b.name);
    }).slice(0, 7) : []
    readonly property int rows: Math.max(1, devices.length)

    function toggle(): void {
        if (adapter)
            adapter.enabled = !adapter.enabled;
    }

    key: "bluetooth"
    width: Theme.tile
    steps: rows + 1
    spanWidth: 248
    spanHeight: Theme.tile + rows * 48

    onClicked: toggle()

    face: SwitchFace {
        section: root
        icon: "bluetooth"
        color: Theme.blue
        on: root.on
    }

    Stem {
        section: root
        height: root.rows * 48
        color: Theme.blue
        on: root.on
    }

    Entry {
        section: root
        hinge: "left"
        step: 1
        held: root.devices.length > 0
        x: 48
        y: 48
        width: 200
        pressable: !root.on
        icon: "bluetooth"
        label: root.on ? "Nothing paired" : "Bluetooth is off"
        onPressed: root.toggle()
    }

    Repeater {
        model: ScriptModel { values: root.devices }

        Entry {
            id: entry
            required property var modelData
            required property int index

            section: root
            hinge: index === 0 ? "left" : "top"
            step: 1 + index
            x: 48
            y: 48 + index * 48
            width: 200
            color: Theme.blue
            icon: {
                const kind = modelData?.icon ?? "";
                if (/head|audio-card|speaker/.test(kind))
                    return /speaker|audio-card/.test(kind) ? "speaker" : "headphones";
                if (/mouse|tablet/.test(kind))
                    return "mouse";
                if (/keyboard/.test(kind))
                    return "keyboard";
                if (/gaming|joystick/.test(kind))
                    return "gamepad";
                if (/phone/.test(kind))
                    return "phone";
                return "bluetooth";
            }
            label: modelData?.name ?? ""
            on: modelData?.connected ?? false
            busy: modelData?.state === BluetoothDeviceState.Connecting || modelData?.state === BluetoothDeviceState.Disconnecting
            note: on && modelData.batteryAvailable ? Math.round(modelData.battery * 100) : ""

            Behavior on y {
                NumberAnimation { duration: 220 * Theme.pace; easing.type: Easing.OutCubic }
            }

            onPressed: modelData.connected ? modelData.disconnect() : modelData.connect()
        }
    }
}
