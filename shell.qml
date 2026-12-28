import Quickshell
import QtQuick

ShellRoot {
    Component.onCompleted: Hues.wake()

    Lock {}

    // Left alone if there are no pictures, so another shell's wallpaper can show
    Variants {
        model: Wallpapers.picture === "" ? [] : Quickshell.screens

        Backdrop {
            required property var modelData
            screen: modelData
        }
    }

    Variants {
        model: Quickshell.screens

        Bar {
            required property var modelData
            screen: modelData
        }
    }

    Variants {
        model: Quickshell.screens

        StripWindow {
            required property var modelData
            screen: modelData
        }
    }
}
