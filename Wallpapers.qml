pragma Singleton

import Quickshell
import Quickshell.Io
import Qt.labs.folderlistmodel
import QtQuick

// Which wallpaper is up. The desktop and the lock screen both ask here.
Singleton {
    id: root

    // Every picture in the folder, by name
    readonly property var files: Array.from({ length: folder.count }, (_, i) => folder.get(i, "filePath"))
    property string chosen: ""
    // If the one you chose has gone, the first one stands in
    readonly property string picture: files.includes(chosen) ? chosen : files[0] ?? ""
    readonly property int at: files.indexOf(picture)

    function use(path: string): void {
        if (!files.includes(path) || path === chosen)
            return;
        chosen = path;
        store.setText(path);
    }
    // Goes round at the ends
    function step(by: int): void {
        if (files.length > 0)
            use(files[(at + by + files.length) % files.length]);
    }

    // " Firewatch1.png" -> "Firewatch1"
    function title(path: string): string {
        return path.split("/").pop().replace(/\.[^.]+$/, "").replace(/[-_]+/g, " ").trim();
    }
    // Spaces and the like have to be spelled out before an Image will take them
    function url(path: string): string {
        return path === "" ? "" : "file://" + path.replace(/^file:\/\//, "").split("/").map(encodeURIComponent).join("/");
    }

    FolderListModel {
        id: folder
        folder: root.url(Theme.wallpapers)
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
        caseSensitive: false
        showDirs: false
        sortField: FolderListModel.Name
    }

    // Remembers your choice, and has it back before anything's drawn
    FileView {
        id: store
        path: Quickshell.statePath("wallpaper")
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: chosen = store.text().trim()

    // qs -p ~/Github/unfold ipc call wallpaper next
    IpcHandler {
        target: "wallpaper"
        function next(): void {
            root.step(1);
        }
        function previous(): void {
            root.step(-1);
        }
    }
}
