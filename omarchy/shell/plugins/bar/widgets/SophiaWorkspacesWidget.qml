import QtQuick
import Quickshell
import Quickshell.Services.Sophia
import qs.Commons
import qs.Ui

// Konche's own, in place of Workspaces.qml: the workspaces of the bar's own
// screen, from Sophia. Sophia itself goes to the one that is clicked, so nothing
// here handles a press.
BarWidget {
  id: root
  moduleName: "omarchy.workspaces"

  // A Quickshell that serves only one bar does not name a workspace's screen, and
  // that bar shows them all.
  readonly property var workspaces: {
    var window = root.QsWindow.window
    var screen = window && window.screen ? window.screen.name : ""
    return SophiaWorkspaces.workspaces.filter(w => w.screen === undefined || w.screen === screen)
  }

  visible: workspaces.length > 0
  implicitWidth: row.implicitWidth + Style.spaceReal(1.5)
  implicitHeight: row.implicitHeight

  Row {
    id: row

    Repeater {
      model: root.workspaces

      WidgetButton {
        id: button
        required property var modelData

        bar: root.bar
        interactive: false
        // Workspaces.qml's look. Sophia does not tell the layout, so the one on
        // screen always has the square.
        text: modelData.active ? "󱓻" : modelData.name
        active: modelData.urgent
        opacity: modelData.occupied || modelData.active || modelData.urgent ? 1 : 0.5
        horizontalMargin: 6
        fixedWidth: text.length > 2 ? -1 : Style.space(20)
        fixedHeight: root.barSize

        SophiaWorkspaceArea {
          anchors.fill: parent
          workspace: button.modelData
        }
      }
    }
  }
}
