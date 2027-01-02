import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Sophia
import "plugins/dock"
import "plugins/dock/DockModel.js" as DockModel

// Separate entry point for the paired dock process. The bar never loads it.
ShellRoot {
  SophiaDockState {
    id: dock
    mode: DockModel.normalizeVisibility(Quickshell.env("KONCHE_DOCK_MODE"), false)
    entries: SophiaDock.available ? SophiaDock.applications : []
    screens: Quickshell.screens
  }

  // The packaged defaults are read once. Edits belong to this process and
  // both its outputs. No private home, desktop files or shell commands.
  FileView {
    path: Quickshell.env("OMARCHY_PATH") + "/config/omarchy/shell.json"
    blockLoading: true
    onLoaded: dock.defaults = JSON.parse(text()).dock.pinned || []
    onLoadFailed: dock.defaults = []
  }

  Variants {
    model: dock.panels
    delegate: Component {
      SophiaDockPanel {
        required property var modelData
        screen: modelData
        stateOwner: dock
      }
    }
  }
}
