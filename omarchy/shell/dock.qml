import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Sophia
import "plugins/dock"
import "plugins/dock/DockModel.js" as DockModel
import "plugins/dock/SophiaDockPolicy.js" as Policy

// Separate entry point for the paired dock process. The bar never loads it.
ShellRoot {
  id: dock
  property var pins: []
  property string mode: "first-app"
  property var menuOwner: null
  readonly property var entries: SophiaDock.available ? SophiaDock.applications : []
  readonly property var shownPins: Policy.visiblePins(pins, entries)

  // The packaged defaults are read once. Edits belong to this process and
  // both its outputs. No private home, desktop files or shell commands.
  FileView {
    path: Quickshell.env("OMARCHY_PATH") + "/config/omarchy/shell.json"
    blockLoading: true
    onLoaded: {
      const settings = JSON.parse(text()).dock
      dock.mode = DockModel.normalizeVisibility(settings.visibility, settings.autohide)
      dock.pins = Policy.initialPins(settings.pinned || [])
    }
  }

  Variants {
    model: Quickshell.screens
    delegate: Component {
      SophiaDockPanel {
        required property var modelData
        screen: modelData
        stateOwner: dock
      }
    }
  }
}
