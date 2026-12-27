import Quickshell

// Where a section can be clicked: its tile, plus any blocks that are out.
// Everywhere else, clicks go through to the windows below.
Region {
    id: root

    required property Section section

    x: section.x
    y: section.y
    width: section.visible ? section.width : 0
    height: section.visible ? section.height : 0

    Region {
        x: root.section.x + root.section.spanLeft
        y: root.section.y + root.section.height
        width: root.section.open ? root.section.spanWidth : root.section.popWidth
        height: Math.max(0, (root.section.open ? root.section.spanHeight : root.section.popHeight) - root.section.height)
    }
}
