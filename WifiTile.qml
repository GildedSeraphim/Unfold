import Quickshell
import Quickshell.Networking
import QtQuick

Section {
    id: root

    readonly property var shownNetworks: Wifi.wifiOn ? Wifi.networks.slice(0, 7) : []
    readonly property int rows: Math.max(1, shownNetworks.length)

    // The network waiting for a password
    property var asking: null
    readonly property bool typing: asking !== null

    key: "wifi"
    width: Theme.tile
    steps: rows + 1
    spanWidth: 296
    spanHeight: Theme.tile + rows * 48

    onClicked: Wifi.toggle()
    onOpenChanged: {
        asking = null;
        if (Wifi.wifi)
            Wifi.wifi.scannerEnabled = open;
    }

    face: SwitchFace {
        section: root
        icon: "wifi"
        color: Theme.green
        on: Wifi.wifiOn
    }

    Stem {
        section: root
        height: root.rows * 48
        color: Theme.green
        on: Wifi.wifiOn
    }

    Entry {
        section: root
        hinge: "left"
        step: 1
        held: root.shownNetworks.length > 0
        x: 48
        y: 48
        width: 248
        pressable: !Wifi.wifiOn
        icon: "wifi"
        label: Wifi.wifiOn ? "Looking around" : "Wi-Fi is off"
        busy: Wifi.wifiOn
        onPressed: Wifi.toggle()
    }

    Repeater {
        model: ScriptModel { values: root.shownNetworks }

        Entry {
            id: entry
            required property var modelData
            required property int index
            property string trouble

            readonly property bool asked: root.asking !== null && root.asking === modelData

            section: root
            hinge: index === 0 ? "left" : "top"
            step: 1 + index
            x: 48
            y: 48 + index * 48
            width: 248
            bars: Wifi.bars(modelData)
            label: modelData?.name ?? ""
            on: modelData?.connected ?? false
            busy: modelData?.stateChanging ?? false
            note: trouble
            noteIcon: modelData && !modelData.known && !Wifi.open(modelData) ? "lock" : ""
            showField: asked

            Behavior on y {
                NumberAnimation { duration: 220 * Theme.pace; easing.type: Easing.OutCubic }
            }

            onAskedChanged: {
                password.text = "";
                if (asked)
                    password.forceActiveFocus();
            }
            onPressed: {
                trouble = "";
                if (modelData.connected)
                    modelData.disconnect();
                else if (modelData.known || Wifi.open(modelData))
                    modelData.connect();
                else if (Wifi.takesPassword(modelData))
                    root.asking = modelData;
                else
                    complain("Needs setup");
            }

            function complain(what: string): void {
                trouble = what;
                forgive.restart();
            }

            Timer {
                id: forgive
                interval: 4000
                onTriggered: entry.trouble = ""
            }
            Connections {
                target: entry.modelData
                function onConnectionFailed(reason: int): void {
                    entry.complain(reason === ConnectionFailReason.NoSecrets ? "Wrong password" : "Couldn't join");
                }
            }

            field: [
                Label {
                    height: parent.height
                    visible: password.text === ""
                    verticalAlignment: Text.AlignVCenter
                    text: "Password"
                    opacity: 0.6
                    font.pixelSize: 16
                },
                TextInput {
                    id: password
                    anchors.fill: parent
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                    color: Theme.paper
                    selectionColor: Theme.green
                    font.family: Theme.font
                    font.pixelSize: 16
                    clip: true
                    // Don't close on someone halfway through a password
                    onTextChanged: root.gate.pinned = entry.asked && text !== ""
                    onAccepted: {
                        if (text === "")
                            return;
                        entry.modelData.connectWithPsk(text);
                        root.asking = null;
                    }
                    Keys.onEscapePressed: root.asking = null
                }
            ]
        }
    }
}
