import QtQuick
import Quickshell
import qs.Ui
import qs.Commons
import qs.Commons as Commons

Panel {
  id: root
  moduleName: "yavaos.controls"
  ipcTarget: moduleName
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight
  readonly property var notices: bar?.shell?.firstPartyServiceFor("yavaos.notifications")
  readonly property var night: bar?.shell?.firstPartyServiceFor("yavaos.nightlight")
  function device(name) {
    return bar?.findPanelWidget("yavaos." + name) ?? null
  }
  readonly property var sound: device("audio")
  readonly property var display: device("monitor")
  readonly property var network: device("network")
  readonly property var bluetooth: device("bluetooth")
  property bool history: false
  // Keep the newest group first and preserve reverse time within each app.
  function grouped(rows) {
    const groups = []
    for (const row of rows) {
      const current = groups.find(group => group[0].app === row.app)
      if (current) current.push(row)
      else groups.push([row])
    }
    return groups
  }
  function details(widget) {
    close()
    Qt.callLater(function() { widget?.open() })
  }
  function launch(args) {
    close()
    Quickshell.execDetached(args)
  }
  onOpenedChanged: {
    if (!opened) return
    display?.refresh()
    night?.refresh()
    notices?.refreshCenter()
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.notices?.doNotDisturb ? "" : root.network?.icon || ""
    labelText: vertical ? "" : root.sound?.outputIcon() || ""
    slotSize: Style.bar.iconSlot * (vertical ? 1 : 2)
    tooltipText: "Control center · Right-click for notifications"
    onPressed: function(b) {
      const showHistory = b === Qt.RightButton
      if (root.opened && root.history !== showHistory) {
        root.history = showHistory
        root.notices?.refreshCenter()
      } else {
        root.history = showHistory
        root.toggle()
      }
    }
  }

  component Tile: Rectangle {
    id: tile
    required property string title
    property bool selected: false
    signal pressed()
    implicitHeight: Style.space(38)
    radius: Math.min(Style.cornerRadius, height / 2)
    color: Util.alpha(selected ? Commons.Color.accent : root.bar.foreground,
                      (selected ? 0.24 : 0.07) + (mouse.containsMouse || activeFocus ? 0.1 : 0))
    activeFocusOnTab: true
    Keys.onReturnPressed: pressed()
    Keys.onSpacePressed: pressed()
    Text {
      anchors.centerIn: parent
      width: parent.width - Style.space(10)
      horizontalAlignment: Text.AlignHCenter
      elide: Text.ElideRight
      text: tile.title
      textFormat: Text.PlainText
      font.family: root.bar.fontFamily
      font.pixelSize: Style.space(13)
      color: root.bar.foreground
    }
    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: tile.pressed()
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(370))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)
    content: Column {
      id: body
      width: parent ? parent.width : 0
      spacing: Style.space(10)
      readonly property real half: (width - spacing) / 2
      Keys.onEscapePressed: root.close()
      Row {
        spacing: body.spacing
        Tile { width: body.half; title: "Quick settings"; selected: !root.history; onPressed: root.history = false }
        Tile {
          width: body.half
          title: "Notifications"
          selected: root.history
          onPressed: { root.history = true; root.notices?.refreshCenter() }
        }
      }
      Row {
        spacing: body.spacing
        Tile {
          width: body.half
          title: selected ? "DND on" : "Do not disturb"
          selected: !!root.notices?.doNotDisturb
          enabled: !!root.notices
          onPressed: root.notices.setDoNotDisturb(!selected)
        }
        Tile {
          width: body.half
          title: root.history ? "Clear history" : "Night light"
          selected: !root.history && !!root.night?.enabled
          onPressed: root.history ? root.notices?.clearHistory() : root.night?.toggle()
        }
      }
      Column {
        visible: !root.history
        width: body.width
        spacing: body.spacing
        Grid {
          columns: 2
          spacing: body.spacing
          Tile {
            width: body.half
            title: selected ? "Wi-Fi on" : "Wi-Fi off"
            selected: !!root.network?.wifiOn
            enabled: !!root.network?.networkManagerAvailable
            opacity: enabled ? 1 : 0.5
            onPressed: root.network.toggleNetwork()
          }
          Tile {
            width: body.half
            title: selected ? "Bluetooth on" : "Bluetooth off"
            selected: !!root.bluetooth?.adapter?.enabled
            enabled: !!root.bluetooth?.adapter
            opacity: enabled ? 1 : 0.5
            onPressed: root.bluetooth.toggleBluetooth()
          }
          Tile {
            width: body.half
            title: root.network?.connectedWifiNetwork?.name || "Network ›"
            onPressed: root.details(root.network)
          }
          Tile {
            width: body.half
            title: "Devices ›"
            onPressed: root.details(root.bluetooth)
          }
          Tile { width: body.half; title: "Audio ›"; onPressed: root.details(root.sound) }
          Tile { width: body.half; title: "Displays ›"; onPressed: root.details(root.display) }
        }
        Row {
          width: body.width
          spacing: body.spacing
          Tile {
            width: Style.space(112)
            title: selected ? "Muted" : "Volume " + Math.round((root.sound?.outputVolume || 0) * 100) + "%"
            selected: !!root.sound?.outputMuted
            onPressed: root.sound?.toggleOutputMute()
          }
          PanelSlider {
            anchors.verticalCenter: parent.verticalCenter
            width: body.width - Style.space(112) - body.spacing
            bar: root.bar
            value: root.sound?.outputVolume || 0
            onMoved: v => root.sound?.setOutputVolume(v)
          }
        }
        Row {
          visible: !!root.display?.brightnessAvailable
          spacing: body.spacing
          Tile {
            width: Style.space(112)
            title: "Light " + (root.display?.brightnessPercent || 0) + "%"
            onPressed: root.details(root.display)
          }
          PanelSlider {
            anchors.verticalCenter: parent.verticalCenter
            width: body.width - Style.space(112) - body.spacing
            bar: root.bar
            minimum: 1
            maximum: 100
            step: 1
            integer: true
            value: root.display?.brightnessPercent || 1
            onMoved: v => root.display?.previewBrightness(v)
            onReleased: v => root.display?.setBrightness(v)
          }
        }
        Grid {
          columns: 2
          spacing: body.spacing
          Tile { width: body.half; title: "Wallpapers"; onPressed: root.launch(["yavaos-wallpapers"]) }
          Tile { width: body.half; title: "Wallpaper colors"; onPressed: root.launch(["yavaos-wallpapers", "--dynamic"]) }
          Tile { width: body.half; title: "Lock"; onPressed: root.launch(["yavaos-system-lock"]) }
          Tile { width: body.half; title: "Power ›"; onPressed: root.launch(["yavaos-menu", "summon", "system"]) }
        }
      }
      ListView {
        visible: root.history
        width: body.width
        height: Style.space(300)
        clip: true
        spacing: Style.space(6)
        model: root.grouped(root.notices?.centerRows || [])
        Text {
          anchors.centerIn: parent
          visible: parent.count === 0
          text: "No recent notifications"
          color: root.bar.foreground
        }
        delegate: Rectangle {
          id: card
          required property var modelData
          property bool expanded: false
          readonly property var latest: modelData[0]
          width: ListView.view.width
          MouseArea {
            anchors.fill: parent
            enabled: card.modelData.length > 1
            cursorShape: Qt.PointingHandCursor
            onClicked: card.expanded = !card.expanded
          }
          height: message.implicitHeight + Style.space(20)
          color: Util.alpha(root.bar.foreground, 0.07)
          radius: Style.cornerRadius
          Text {
            id: message
            anchors.centerIn: parent
            width: parent.width - Style.space(24)
            textFormat: Text.PlainText
            text: {
              const count = card.modelData.length
              const hint = count > 1 ? "  ·  " + count + (card.expanded ? "  ▴" : "  ▾") : ""
              const rows = card.expanded ? card.modelData : [card.latest]
              return (card.latest.app || "Notification") + hint + "\n" + rows.map(row =>
                Qt.formatDateTime(new Date(row.timestamp), "ddd HH:mm") + "  " + row.summary
                + (row.body ? "\n" + row.body : "")).join("\n\n")
            }
            wrapMode: Text.Wrap
            maximumLineCount: card.expanded ? 100 : 5
            elide: Text.ElideRight
            font.family: root.bar.fontFamily
            font.pixelSize: Style.space(13)
            color: root.bar.foreground
          }
        }
      }
    }
  }
}
