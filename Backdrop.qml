import Quickshell
import Quickshell.Wayland
import QtQuick

// The desktop's wallpaper, behind everything
PanelWindow {
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    // Goes under the bar instead of stopping below it
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "unfold-wallpaper"
    color: Theme.ink

    Wallpaper {
        anchors.fill: parent
        source: Wallpapers.url(Wallpapers.picture)
    }
}
