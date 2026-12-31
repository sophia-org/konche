import QtQuick
import Quickshell.Services.Sophia
import qs.Commons
import qs.Ui

// Konche's own, in place of Workspaces.qml: the workspaces, from Sophia. Sophia
// itself goes to the one that is clicked, so nothing here handles a press.
BarWidget {
  id: root
  moduleName: "omarchy.workspaces"

  visible: SophiaWorkspaces.workspaces.length > 0
  implicitWidth: row.implicitWidth + Style.spaceReal(1.5)
  implicitHeight: row.implicitHeight

  Row {
    id: row

    Repeater {
      model: SophiaWorkspaces.workspaces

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
