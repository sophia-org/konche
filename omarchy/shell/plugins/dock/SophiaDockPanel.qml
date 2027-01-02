import QtQuick
import Quickshell
import Quickshell.Services.Sophia
import "DockModel.js" as DockModel
import "SophiaDockPolicy.js" as Policy

PanelWindow {
  id: panel
  required property var stateOwner
  readonly property real scale: screen ? Math.max(1, screen.devicePixelRatio) : 1
  readonly property int depth: 52
  readonly property int room: Math.floor(Policy.panelLength(screen ? Math.floor(screen.width * scale) : 0,
                                                        Math.ceil(depth * scale)) / scale)
  // Leave space for the pin picker and its rows within the 64 target limit.
  readonly property var pins: stateOwner.shownPins.slice(0, Math.min(48, Math.max(0, Math.floor(room / 24) - 1)))
  readonly property int slot: DockModel.slotSize(depth, room, pins.length + 1)
  readonly property bool ownsMenu: stateOwner.menuOwner === panel

  anchors.bottom: true
  exclusionMode: ExclusionMode.Ignore
  visible: SophiaDock.available && stateOwner.mode !== "off" && room >= 24
  implicitWidth: slot * (pins.length + 1)
  implicitHeight: depth
  color: "#20232b"

  SophiaDockReveal {
    id: grace
    known: facts.available && facts.known
    fullscreen: facts.fullscreen
    reveal: facts.reveal
    menuOpen: panel.ownsMenu
  }

  SophiaDockVisibility {
    id: facts
    tuck: available && known && Policy.presentation(panel.stateOwner.mode, panel,
          occupied, fullscreen ? 2 : maximized ? 1 : 0,
          grace.latched, panel.stateOwner.menuOwner) === "hidden"
  }

  function openMenu(item, identity) {
    if (stateOwner.menuOwner || menu.visible || menu.implicitHeight < 96 || menu.implicitWidth < 96) return
    menu.anchor.item = item
    menu.selected = identity
    menu.page = 0
    stateOwner.menuOwner = panel
    menu.visible = true
  }

  function releaseMenu() {
    if (stateOwner && stateOwner.menuOwner === panel) stateOwner.menuOwner = null
  }

  Component.onDestruction: releaseMenu()

  Row {
    Repeater {
      model: panel.pins
      delegate: SophiaDockItem {
        id: pin
        required property var modelData
        width: panel.slot
        height: panel.depth
        identity: modelData.identity
        onSecondary: panel.openMenu(pin, pin.identity)
        Text {
          anchors.centerIn: parent
          textFormat: Text.PlainText
          text: (parent.modelData.label || "?").slice(0, 1).toUpperCase()
          font.pixelSize: Math.min(24, panel.slot - 4)
          color: parent.available ? "#ffffff" : "#abb1bf"
        }
      }
    }
    MouseArea {
      id: addPin
      width: panel.slot
      height: panel.depth
      onClicked: panel.openMenu(addPin, "")
      Text {
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: "+"
        font.pixelSize: 22
        color: "white"
      }
    }
  }

  SophiaDockMenu {
    id: menu
    dockWindow: panel
    onVisibleChanged: if (!visible) panel.releaseMenu()
    onClosed: visible = false
    Connections {
      target: menu.anchor
      function onItemChanged() { if (!menu.anchor.item) menu.visible = false }
    }
  }
}
