import QtQuick
import Quickshell
import Quickshell.Io
import qs.Ui
import qs.Commons
import qs.Commons as Commons

// Omarchy's notification service already keeps history.json and quiet.json
// (Do Not Disturb) under ~/.local/state/omarchy/notifications; user bar
// widgets can't reach the service itself, so this reads those files and
// changes Do Not Disturb through the service's IPC.
BarWidget {
  id: root
  moduleName: "ultron.notifycenter"

  readonly property string stateDir: Quickshell.env("HOME") + "/.local/state/omarchy/notifications"
  readonly property int maxRows: 50
  property var entries: []
  property bool dnd: false
  property bool popupOpen: false
  property real now: Date.now() / 1000

  function close() { popupOpen = false }

  // Text from other apps: bounded and shown as plain text only.
  function clip(value, max) {
    var s = String(value === undefined || value === null ? "" : value)
    return s.length > max ? s.slice(0, max) + "…" : s
  }

  function parseHistory(text) {
    var rows = []
    try {
      var read = JSON.parse(String(text || "[]"))
      if (!Array.isArray(read)) return []
      for (var i = 0; i < read.length && rows.length < maxRows; i++) {
        var r = read[i]
        if (!r || typeof r !== "object") continue
        rows.push({
          app: clip(r.app, 40),
          summary: clip(r.summary, 120),
          body: clip(String(r.body || "").replace(/\s+/g, " "), 240),
          ts: Number(r.ts) || 0
        })
      }
    } catch (e) {}
    return rows
  }

  function ago(ts) {
    var d = Math.max(0, Math.floor(now - ts))
    if (d < 60) return "now"
    if (d < 3600) return Math.floor(d / 60) + " min"
    if (d < 86400) return Math.floor(d / 3600) + " h"
    return Math.floor(d / 86400) + " d"
  }

  function ipc(method, arg) {
    var argv = ["omarchy-shell", "notifications", method]
    if (arg !== undefined) argv.push(arg)
    Quickshell.execDetached(argv)
  }

  FileView {
    path: root.stateDir + "/history.json"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.entries = root.parseHistory(text())
  }

  FileView {
    path: root.stateDir + "/quiet.json"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try { root.dnd = JSON.parse(text()).dnd === true } catch (e) { root.dnd = false }
    }
  }

  Timer {
    interval: 30000
    repeat: true
    running: root.popupOpen
    onTriggered: root.now = Date.now() / 1000
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.dnd ? "󰂛" : "󰂚"
    tooltipText: root.dnd ? "Notifications (Do Not Disturb on)" : "Notifications"
    onPressed: function(b) {
      if (b === Qt.RightButton) root.ipc("toggleDnd")
      else { root.now = Date.now() / 1000; root.popupOpen = !root.popupOpen }
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(340))
    contentHeight: popup.fittedContentHeight(column.implicitHeight, Style.space(520))

    Column {
      id: column
      width: parent.width
      spacing: Style.space(10)

      Item {
        width: parent.width
        height: Math.max(title.implicitHeight, dndSwitch.implicitHeight)

        Text {
          id: title
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: "Notifications"
          color: root.bar.foreground
          font.family: root.bar.fontFamily
          font.pixelSize: Style.font.subtitle
          font.bold: true
        }

        Row {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(8)

          Text {
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: "Do Not Disturb"
            color: Qt.darker(root.bar.foreground, 1.3)
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.bodySmall
          }

          ToggleSwitch {
            id: dndSwitch
            anchors.verticalCenter: parent.verticalCenter
            checked: root.dnd
            foreground: root.bar.foreground
            onToggled: root.ipc("setDnd", root.dnd ? "off" : "on")
          }
        }
      }

      PanelSeparator { foreground: root.bar.foreground }

      Text {
        visible: root.entries.length === 0
        textFormat: Text.PlainText
        text: "No notifications"
        color: Qt.darker(root.bar.foreground, 1.5)
        font.family: root.bar.fontFamily
        font.pixelSize: Style.font.body
      }

      Flickable {
        id: list
        visible: root.entries.length > 0
        width: parent.width
        height: Math.min(rows.implicitHeight, Style.space(400))
        contentHeight: rows.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
          id: rows
          width: list.width
          spacing: Style.space(8)

          Repeater {
            model: root.entries

            Column {
              required property var modelData
              width: rows.width
              spacing: Style.space(2)

              Item {
                width: parent.width
                height: appText.implicitHeight

                Text {
                  id: appText
                  anchors.left: parent.left
                  width: parent.width - timeText.implicitWidth - Style.space(8)
                  textFormat: Text.PlainText
                  text: modelData.app
                  elide: Text.ElideRight
                  color: Qt.darker(root.bar.foreground, 1.5)
                  font.family: root.bar.fontFamily
                  font.pixelSize: Style.font.caption
                }

                Text {
                  id: timeText
                  anchors.right: parent.right
                  textFormat: Text.PlainText
                  text: root.ago(modelData.ts)
                  color: Qt.darker(root.bar.foreground, 1.5)
                  font.family: root.bar.fontFamily
                  font.pixelSize: Style.font.caption
                }
              }

              Text {
                width: parent.width
                textFormat: Text.PlainText
                text: modelData.summary
                elide: Text.ElideRight
                color: root.bar.foreground
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.body
                font.bold: true
              }

              Text {
                width: parent.width
                visible: text !== ""
                textFormat: Text.PlainText
                text: modelData.body
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                color: Qt.darker(root.bar.foreground, 1.2)
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.bodySmall
              }
            }
          }
        }
      }

      PanelSeparator { foreground: root.bar.foreground }

      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Style.space(8)

        Button {
          text: "Show recent on screen"
          foreground: root.bar.foreground
          onClicked: { root.ipc("showHistory"); root.popupOpen = false }
        }

        Button {
          text: "Clear all"
          foreground: root.bar.foreground
          onClicked: {
            root.ipc("dismissAll")
            root.ipc("clearHistory")
            root.entries = []
          }
        }
      }
    }
  }
}
