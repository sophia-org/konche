import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Sophia
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Konche's own, in place of Panel.qml: the connection icon and its panel, from
// Sophia. Sophia gives the kind of connection and two speeds, and no names,
// signal strength or addresses, so the panel leaves those out. A connection does
// not prove that the internet can be reached, and nothing here says so.
Panel {
  id: root
  moduleName: "omarchy.network"
  ipcTarget: "omarchy.network"

  readonly property int connection: SophiaNetwork.connection
  readonly property bool known: SophiaNetwork.available && connection !== SophiaNetwork.UnknownConnection
  readonly property bool connected: known && connection !== SophiaNetwork.Disconnected

  // Without its facts, as on a locked screen, do not come back open.
  onKnownChanged: close()

  // Panel.qml changes its phrase on a timer. Here each opening has the next.
  property int phrase: 0
  onOpenedChanged: if (!opened) phrase = (phrase + 1) % 7

  // Sophia does not give the strength of Wi-Fi, so that icon has no bars.
  readonly property string icon: connection === SophiaNetwork.Wifi ? "󰖩"
    : connection === SophiaNetwork.Other ? "󰛳"
    : Model.connectionIcon(connection === SophiaNetwork.Wired ? "ethernet" : "disconnected", -1, "")

  visible: known
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.icon
    onPressed: function(b) { if (b === Qt.LeftButton) root.toggle() }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened && root.known
    contentWidth: fittedContentWidth(Style.space(380))
    contentHeight: fittedContentHeight(loadedContentHeight)

    content: Item {
      implicitHeight: column.implicitHeight

      Column {
        id: column
        width: parent.width
        spacing: Style.space(12)

        PanelHero {
          title: root.connection === SophiaNetwork.Wired ? I18n.t("network.ethernet")
            : root.connection === SophiaNetwork.Wifi ? "Wi-Fi"
            : root.connected ? I18n.t("network.connected") : I18n.t("network.disconnected")
          meta: root.connected ? I18n.t("network.phrase" + (root.phrase + 1)) : I18n.t("network.notConnected")
          foreground: root.barForeground
          fontFamily: root.bar.fontFamily
          iconComponent: Text {
            textFormat: Text.PlainText
            text: root.icon
            color: root.barForeground
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.display
          }
        }

        // An unknown speed is left out. Its place stays, because the height is
        // fixed while the panel is open.
        GridLayout {
          width: parent.width
          columns: 4
          columnSpacing: Style.space(20)

          Label { text: I18n.t("network.receiving"); opacity: SophiaNetwork.received >= 0 ? 0.6 : 0 }
          Speed { value: SophiaNetwork.received }
          Label { text: I18n.t("network.sending"); opacity: SophiaNetwork.sent >= 0 ? 0.6 : 0 }
          Speed { value: SophiaNetwork.sent }
        }
      }
    }
  }

  component Label: Text {
    textFormat: Text.PlainText
    color: root.barForeground
    font.family: root.bar.fontFamily
    font.pixelSize: Style.font.bodySmall
  }

  component Speed: Label {
    required property real value
    opacity: value >= 0 ? 1 : 0
    text: Model.formatRate(value, I18n.formatNumber)
    Layout.fillWidth: true
    horizontalAlignment: Text.AlignRight
  }
}
