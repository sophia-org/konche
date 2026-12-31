import Quickshell.Services.Sophia
import qs.Ui
import "Model.js" as Model

// Konche's own, in place of Panel.qml: the connection icon, from Sophia. It has
// no panel yet, so a click does nothing and starts nothing.
BarWidget {
  id: root
  moduleName: "omarchy.network"

  visible: SophiaNetwork.available
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    interactive: false
    // Sophia does not give the strength of Wi-Fi, so that icon has no bars.
    text: SophiaNetwork.connection === SophiaNetwork.Wifi ? "󰖩"
      : SophiaNetwork.connection === SophiaNetwork.Other ? "󰛳"
      : Model.connectionIcon(SophiaNetwork.connection === SophiaNetwork.Wired ? "ethernet" : "disconnected", -1, "")
  }
}
