import QtQuick
import Quickshell
import Quickshell.Services.Sophia
import "SophiaDockPolicy.js" as Policy

PopupWindow {
  id: menu
  required property var dockWindow
  property string selected: ""
  property int page: 0
  readonly property var owner: dockWindow.stateOwner
  readonly property var app: selected ? owner.entries.find(entry => entry.identity === selected) : null
  readonly property var choices: owner.entries.filter(entry => entry.available)
  readonly property int perPage: 4
  readonly property int pages: Math.max(1, Math.ceil(choices.length / perPage))
  readonly property int first: Math.min(page, pages - 1) * perPage
  readonly property real scale: dockWindow.scale
  readonly property var sizeCap: dockWindow.screen
    ? Policy.menuSize(Math.floor(dockWindow.screen.width * scale),
                      Math.max(0, Math.floor((dockWindow.screen.height - dockWindow.depth) * scale)))
    : { width: 0, height: 0 }
  implicitWidth: Math.min(320, Math.floor(sizeCap.width / scale))
  implicitHeight: Math.min(selected ? 96 : 216, Math.floor(sizeCap.height / scale))
  color: "#20232b"
  visible: false
  anchor.edges: Edges.Top
  anchor.gravity: Edges.Top

  Connections {
    target: SophiaDock
    function onLaunched(identity, accepted) {
      if (accepted && menu.visible && menu.selected === identity) menu.visible = false
    }
  }

  component Caption: Text {
    anchors.fill: parent
    anchors.margins: 6
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText
    elide: Text.ElideRight
    color: "white"
  }

  component PinRow: MouseArea {
    required property string identity
    required property string label
    readonly property bool kept: menu.owner.pins.indexOf(identity) >= 0
    width: menu.width
    height: Math.floor(menu.height / (menu.selected ? 2 : menu.perPage + 1))
    onClicked: {
      const pins = Policy.setPinned(menu.owner.pins, identity, !kept)
      menu.visible = false
      menu.owner.pins = pins
    }
    Caption { text: (parent.kept ? "Unpin " : "Pin ") + parent.label }
  }

  Loader {
    active: menu.visible && !!menu.selected
    sourceComponent: Column {
      SophiaDockItem {
        width: menu.width
        height: Math.floor(menu.height / 2)
        identity: menu.selected
        Caption {
          color: parent.available ? "white" : "#abb1bf"
          text: parent.available && menu.app ? "Open " + menu.app.label : "Unavailable"
        }
      }
      PinRow {
        identity: menu.selected
        label: menu.app ? menu.app.label : menu.selected
      }
    }
  }

  Column {
    visible: !menu.selected
    Repeater {
      model: menu.choices.slice(menu.first, menu.first + menu.perPage)
      delegate: PinRow {
        required property var modelData
        identity: modelData.identity
        label: modelData.label
      }
    }
    MouseArea {
      width: menu.width
      height: Math.floor(menu.height / (menu.perPage + 1))
      onClicked: {
        if (menu.pages > 1) menu.page = (menu.first / menu.perPage + 1) % menu.pages
        else menu.visible = false
      }
      Caption { text: menu.pages > 1 ? "Next page" : menu.choices.length ? "Close" : "No applications" }
    }
  }
}
