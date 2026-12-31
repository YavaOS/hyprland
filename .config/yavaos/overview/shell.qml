import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: panel
    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) || Quickshell.screens[0]
    visible: true
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    color: "#df101216"
    property var clients: []
    property color accent: "#a6b8ff"

    FileView {
        id: palette
        path: Quickshell.env("HOME") + "/.config/yavaos/current/theme/colors.toml"
        onLoaded: {
            const match = text().match(/^accent\s*=\s*"(#[a-f0-9]{6})"/im)
            if (match) panel.accent = match[1]
        }
    }

    Process {
        running: true
        command: ["hyprctl", "-j", "clients"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    panel.clients = JSON.parse(text).filter(c => c.mapped && /^0x[0-9a-f]+$/i.test(c.address))
                } catch (e) { console.warn(e) }
            }
        }
    }

    // Only associate unambiguous titles with Wayland capture handles.
    function captureFor(client) {
        const matches = ToplevelManager.toplevels.values.filter(t => t.title === client.title)
        return client.title && matches.length === 1 &&
            clients.filter(c => c.title === client.title).length === 1 ? matches[0] : null
    }

    function dispatch(expression) {
        Quickshell.execDetached(["hyprctl", "dispatch", expression])
        Qt.quit()
    }
    function focusSlot(slot) {
        dispatch('hl.dsp.focus({ workspace = "' + slot + '" })')
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) Qt.quit()
            if (event.key >= Qt.Key_0 && event.key <= Qt.Key_9)
                panel.focusSlot((event.key - Qt.Key_0) || 10)
        }
        MouseArea { anchors.fill: parent; onClicked: Qt.quit() }
        Text {
            anchors.bottom: grid.top
            anchors.bottomMargin: 16
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Workspaces     ·     1–9 / 0 to switch     ·     Drag a window to move     ·     Esc to close"
            color: "white"
            font.pixelSize: 15
        }
        Grid {
            id: grid
            anchors.centerIn: parent
            columns: panel.width > panel.height ? 5 : 2
            spacing: 12
            Repeater {
                model: 10
                Rectangle {
                    id: card
                    required property int index
                    readonly property int slot: index + 1
                    width: Math.floor(panel.width * 0.9 / grid.columns) - grid.spacing
                    height: Math.floor(panel.height * 0.78 / (10 / grid.columns)) - grid.spacing
                    radius: 16
                    color: target.containsDrag ? "#424b68" : "#ef22262e"
                    border.width: target.containsDrag || Hyprland.focusedWorkspace?.id === slot ? 2 : 0
                    border.color: panel.accent
                    Text {
                        x: 14; y: 10
                        text: card.slot + "    ·    " + windows.count
                        color: panel.accent
                        font.bold: true
                    }
                    MouseArea { anchors.fill: parent; onClicked: panel.focusSlot(card.slot) }
                    DropArea {
                        id: target
                        anchors.fill: parent
                        keys: ["window"]
                        onDropped: drop => {
                            const address = drop.source.client.address
                            panel.dispatch('hl.dsp.window.move({ window = "address:' + address +
                                '", workspace = "' + card.slot + '", follow = false })')
                        }
                    }
                    Grid {
                        id: tiles
                        x: 8; y: 36
                        columns: Math.max(1, Math.ceil(Math.sqrt(windows.count)))
                        Repeater {
                            id: windows
                            model: panel.clients.filter(c => c.workspace.id === card.slot)
                            Item {
                                id: tile
                                required property var modelData
                                width: (card.width - 16) / tiles.columns
                                height: (card.height - 44) / Math.max(1, Math.ceil(windows.count / tiles.columns))
                                Rectangle {
                                    id: preview
                                    property var client: tile.modelData
                                    width: tile.width - 4; height: tile.height - 4
                                    color: mouse.containsMouse ? "#46516a" : "#171a21"
                                    radius: 8
                                    clip: true
                                    Drag.active: mouse.drag.active
                                    Drag.keys: ["window"]
                                    Drag.hotSpot.x: mouse.startX
                                    Drag.hotSpot.y: mouse.startY
                                    states: State {
                                        when: mouse.drag.active
                                        ParentChange { target: preview; parent: panel.contentItem }
                                    }
                                    ScreencopyView {
                                        id: view
                                        captureSource: panel.captureFor(preview.client)
                                        live: true
                                        constraintSize: Qt.size(preview.width, Math.max(1, preview.height - 26))
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }
                                    Text {
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 5
                                        width: parent.width
                                        horizontalAlignment: Text.AlignHCenter
                                        textFormat: Text.PlainText
                                        text: preview.client.title || preview.client.class
                                        elide: Text.ElideRight
                                        color: "white"
                                    }
                                    MouseArea {
                                        id: mouse
                                        property real startX
                                        property real startY
                                        onPressed: event => { startX = event.x; startY = event.y }
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        drag.target: preview
                                        onReleased: if (drag.active) preview.Drag.drop()
                                        onClicked: panel.dispatch('hl.dsp.focus({ window = "address:' + preview.client.address + '" })')
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
