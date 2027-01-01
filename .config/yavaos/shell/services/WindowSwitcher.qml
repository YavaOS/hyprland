import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons as Commons

PanelWindow {
  id: root
  property var windows: []
  property int index: 0
  property bool pending: false
  property bool released: false

  visible: windows.length > 0
  screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) || Quickshell.screens[0]
  implicitWidth: Math.min(540, screen.width - 40)
  implicitHeight: list.height + 64
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
  WlrLayershell.namespace: "yavaos-switcher"

  GlobalShortcut {
    appid: "yavaos"
    name: "switcher.next"
    onPressed: root.step(1)
  }
  GlobalShortcut {
    appid: "yavaos"
    name: "switcher.previous"
    onPressed: root.step(-1)
  }
  GlobalShortcut {
    appid: "yavaos"
    name: "switcher.accept"
    onReleased: root.accept()
  }

  function step(delta) {
    if (windows.length) {
      index = (index + delta + windows.length) % windows.length
    } else if (pending) {
      index += delta
    } else {
      index = delta
      pending = true
      released = false
      snapshot.running = true
    }
  }

  function accept() {
    // A quick tap can release Alt before hyprctl returns.
    if (pending) {
      released = true
      return
    }
    const client = windows[index]
    windows = []
    if (client)
      Quickshell.execDetached(["hyprctl", "dispatch", 'hl.dsp.focus({ window = "address:' + client.address + '" })'])
  }

  Process {
    id: snapshot
    command: ["hyprctl", "-j", "clients"]
    stdout: StdioCollector {
      onStreamFinished: {
        root.pending = false
        try {
          const clients = JSON.parse(text).filter(c => c.mapped && !c.hidden && c.acceptsInput !== false
            && /^0x[0-9a-f]+$/i.test(c.address))
          const rank = c => c.focusHistoryID >= 0 ? c.focusHistoryID : Infinity
          clients.sort((a, b) => rank(a) - rank(b))
          const n = clients.length
          if (!n) return
          root.index = ((root.index % n) + n) % n
          root.windows = clients
          if (root.released) root.accept()
        } catch (e) { console.warn("Window switcher", e) }
      }
    }
  }

  Rectangle {
    anchors.fill: parent
    radius: 16
    color: Commons.Color.background
    border.color: Commons.Color.accent
    focus: true
    Keys.onPressed: event => {
      if (event.key === Qt.Key_Escape) root.windows = []
      else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.accept()
      else if (event.key === Qt.Key_Up) root.step(-1)
      else if (event.key === Qt.Key_Down) root.step(1)
    }
    Keys.onReleased: event => {
      if (event.key === Qt.Key_Alt) root.accept()
    }

    Text {
      x: 22
      y: 16
      text: "Open windows"
      font.pixelSize: 16
      font.bold: true
      color: Commons.Color.foreground
    }
    ListView {
      id: list
      x: 12
      y: 50
      width: parent.width - 24
      height: Math.min(count, 8, Math.floor((root.screen.height - 100) / 60)) * 60
      clip: true
      model: root.windows
      currentIndex: root.index
      highlightMoveDuration: 0
      delegate: Rectangle {
        required property var modelData
        required property int index
        readonly property var app: DesktopEntries.heuristicLookup(modelData.class)
        width: list.width
        height: 60
        radius: 10
        color: ListView.isCurrentItem ? Qt.alpha(Commons.Color.accent, 0.24) : mouse.containsMouse ? Qt.alpha(Commons.Color.foreground, 0.08) : "transparent"
        Image {
          x: 12
          anchors.verticalCenter: parent.verticalCenter
          sourceSize: Qt.size(32, 32)
          source: Quickshell.iconPath(parent.app?.icon || "application-x-executable")
        }
        Column {
          x: 56
          width: parent.width - 70
          anchors.verticalCenter: parent.verticalCenter
          spacing: 3
          Text {
            width: parent.width
            text: modelData.title || modelData.class
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.pixelSize: 15
            color: Commons.Color.foreground
          }
          Text {
            width: parent.width
            text: (parent.parent.app?.name || modelData.class) + "   ·   Workspace " + modelData.workspace.name
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.pixelSize: 12
            color: Commons.Color.accent
          }
        }
        MouseArea {
          id: mouse
          anchors.fill: parent
          hoverEnabled: true
          onClicked: {
            root.index = parent.index
            root.accept()
          }
        }
      }
    }
  }
}
