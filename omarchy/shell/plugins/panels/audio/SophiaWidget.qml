import Quickshell.Services.Sophia
import qs.Ui

// Konche's own, in place of Panel.qml: the speaker icon, from Sophia. It has no
// panel yet, so a click does nothing and starts nothing.
BarWidget {
  id: root
  moduleName: "omarchy.audio"

  readonly property real level: SophiaVolume.outputLevel
  readonly property bool muted: SophiaVolume.outputMuted === 1

  // An output without a volume control has no level to show.
  visible: SophiaVolume.available && (muted || level >= 0)
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    interactive: false
    // Panel.qml's icons and steps.
    text: root.muted || root.level <= 0 ? ""
      : root.level >= 0.67 ? ""
      : root.level >= 0.34 ? "" : ""
  }
}
