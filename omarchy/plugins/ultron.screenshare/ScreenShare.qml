import QtQuick
import Quickshell.Services.Pipewire
import qs.Ui
import qs.Commons as Commons

// Every screen share on Hyprland goes through xdg-desktop-portal-hyprland,
// which publishes one PipeWire Video/Source node per share (node.name
// "xdg-desktop-portal-hyprland", media.name "xdph-streaming-<id>") for
// exactly as long as it runs. Hyprland's own screencast event is not
// used: it reports a stop whenever frames pause, and nothing when they end.
BarWidget {
  id: root
  moduleName: "ultron.screenshare"

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  readonly property var nodes: Pipewire.nodes ? Pipewire.nodes.values : []
  readonly property int shares: {
    var count = 0
    for (var i = 0; i < nodes.length; i++)
      if (nodes[i] && String(nodes[i].name || "") === "xdg-desktop-portal-hyprland") count++
    return count
  }

  visible: shares > 0
  implicitWidth: visible ? button.implicitWidth : 0
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰍹"
    active: true
    useActiveColor: true
    activeColor: Commons.Color.urgent
    tooltipText: strings.tn("tooltip", root.shares).arg(root.shares)
  }
}
