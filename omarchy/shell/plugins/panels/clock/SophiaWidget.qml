import QtQuick
import Quickshell.Services.Sophia

BarWidget {
  id: root

  SophiaOpening {
    name: "calendar"
    onRequested: root.togglePanel()
  }
}
