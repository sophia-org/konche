import QtQuick
import Quickshell.Services.Sophia
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Konche's own, in place of Panel.qml: the speaker icon and its panel, from
// Sophia. It shows the default output and input. It cannot change them yet, so
// nothing in the panel takes a click.
Panel {
  id: root
  moduleName: "omarchy.audio"
  ipcTarget: "omarchy.audio"

  readonly property real level: SophiaVolume.outputLevel
  readonly property bool muted: SophiaVolume.outputMuted === 1
  // An output without a volume control has no level to show.
  readonly property bool known: SophiaVolume.available && (muted || level >= 0)

  // Without its facts, as on a locked screen, do not come back open.
  onKnownChanged: close()

  // Panel.qml's icons and steps.
  readonly property string icon: muted || level <= 0 ? ""
    : level >= 0.67 ? ""
    : level >= 0.34 ? "" : ""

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
        spacing: Style.space(14)

        PanelHero {
          title: I18n.t("audio.title")
          meta: root.level >= 0 || root.muted ? Model.outputVolumeName(root.level, root.muted, I18n.t) : ""
          foreground: root.barForeground
          fontFamily: root.bar.fontFamily
          iconComponent: Text {
            textFormat: Text.PlainText
            text: root.icon
            color: root.barForeground
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.display
            opacity: root.muted ? 0.5 : 1
          }
        }

        PanelSeparator { foreground: root.barForeground }

        Device {
          title: I18n.t("audio.output")
          name: SophiaVolume.outputName
          level: SophiaVolume.outputLevel
          muted: SophiaVolume.outputMuted === 1
        }

        PanelSeparator { foreground: root.barForeground }

        // Shown without a device too, because the open panel keeps its height.
        Device {
          title: I18n.t("audio.input")
          name: SophiaVolume.inputName
          level: SophiaVolume.inputLevel
          muted: SophiaVolume.inputMuted === 1
        }
      }
    }
  }

  // A device's name and level. Its bar has no knob, because it only shows.
  component Device: Column {
    id: device
    required property string title
    required property string name
    required property real level
    required property bool muted

    width: parent.width
    spacing: Style.space(8)

    Item {
      width: parent.width
      implicitHeight: Math.max(header.implicitHeight, percent.implicitHeight)

      PanelSectionHeader {
        id: header
        text: device.title
        foreground: root.barForeground
        fontFamily: root.bar.fontFamily
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
      }

      Text {
        id: percent
        textFormat: Text.PlainText
        text: device.muted ? I18n.t("audio.level.muted")
          : device.level >= 0 ? I18n.formatNumber(Math.round(device.level * 100)) + "%" : "–"
        color: Qt.darker(root.barForeground, 1.4)
        font.family: root.bar.fontFamily
        font.pixelSize: Style.font.caption
        font.bold: true
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
      }
    }

    Text {
      width: parent.width
      textFormat: Text.PlainText
      text: device.name || I18n.t("audio.unknownDevice")
      color: root.barForeground
      font.family: root.bar.fontFamily
      font.pixelSize: Style.font.body
      elide: Text.ElideRight
    }

    Rectangle {
      width: parent.width
      height: Style.space(4)
      radius: height / 2
      color: Util.alpha(root.barForeground, 0.18)
      // An unknown level is not an empty one.
      opacity: device.level < 0 ? 0 : device.muted ? 0.5 : 1

      Rectangle {
        anchors.left: parent.left
        width: parent.width * Math.max(0, Math.min(1, device.level))
        height: parent.height
        radius: parent.radius
        color: root.barForeground
      }
    }
  }
}
