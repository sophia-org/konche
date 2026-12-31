import QtQuick
import Quickshell.Services.Sophia
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Konche's own, in place of Panel.qml: the speaker icon and its panel, from
// Sophia. A click asks the host for a level or a mute, and the panel shows only
// what the host then reports. Without the right to change them it is read only.
// Sophia tells which target was clicked and not where, so a slider is a row of
// targets. It takes at most 64 from the bar and its panel together, too few to
// list the devices as well.
Panel {
  id: root
  moduleName: "omarchy.audio"
  ipcTarget: "omarchy.audio"

  readonly property real level: SophiaVolume.outputLevel
  readonly property bool muted: SophiaVolume.outputMuted === 1
  readonly property string target: SophiaVolume.target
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

            Targets {
              can: SophiaVolume.outputCanMute && SophiaVolume.outputMuted >= 0
              onChosen: SophiaVolume.setOutputMuted(!root.muted)
            }
          }
        }

        PanelSeparator { foreground: root.barForeground }

        Device {
          title: I18n.t("audio.output")
          name: SophiaVolume.outputName
          level: SophiaVolume.outputLevel
          muted: root.muted
          canSetLevel: SophiaVolume.outputCanSetLevel
          steps: 20
          onLevelChosen: function(level) { SophiaVolume.setOutputLevel(level) }
        }

        PanelSeparator { foreground: root.barForeground }

        // Shown without a device too, because the open panel keeps its height.
        Device {
          title: I18n.t("audio.input")
          name: SophiaVolume.inputName
          level: SophiaVolume.inputLevel
          muted: SophiaVolume.inputMuted === 1
          canSetLevel: SophiaVolume.inputCanSetLevel
          steps: 10
          onLevelChosen: function(level) { SophiaVolume.setInputLevel(level) }

          glyph: SophiaVolume.inputName === "" ? "" : muted ? "󰍭" : "󰍬"
          canMute: SophiaVolume.inputCanMute && SophiaVolume.inputMuted >= 0
          onMuteChosen: SophiaVolume.setInputMuted(!muted)
        }
      }
    }
  }

  // Click targets side by side over the parent. They stay while levels change,
  // and are made anew with the devices, so that a click on an old picture is lost.
  component Targets: Repeater {
    id: targets
    required property bool can
    property int cells: 1
    signal chosen(int index)

    model: can ? Array(cells).fill(root.target) : []

    MouseArea {
      required property int index
      x: parent ? Math.round(index * parent.width / targets.cells) : 0
      width: parent ? Math.round((index + 1) * parent.width / targets.cells) - x : 0
      height: parent ? parent.height : 0
      onClicked: targets.chosen(index)
    }
  }

  // A device's name and level. Its bar has a knob only if a click can move it.
  component Device: Column {
    id: device
    required property string title
    required property string name
    required property real level
    required property bool muted
    required property bool canSetLevel
    // From silent to full. Each end has a target too.
    required property int steps
    property string glyph: ""
    property bool canMute: false
    signal levelChosen(real level)
    signal muteChosen()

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

    Row {
      width: parent.width
      spacing: Style.space(8)

      Text {
        id: glyph
        visible: device.glyph !== ""
        width: Style.space(22)
        textFormat: Text.PlainText
        text: device.glyph
        color: root.barForeground
        opacity: device.muted ? 0.5 : 1
        font.family: root.bar.fontFamily
        font.pixelSize: Style.font.title

        Targets {
          can: device.canMute
          onChosen: device.muteChosen()
        }
      }

      Text {
        width: parent.width - (glyph.visible ? glyph.width + parent.spacing : 0)
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: device.name || I18n.t("audio.unknownDevice")
        color: root.barForeground
        font.family: root.bar.fontFamily
        font.pixelSize: Style.font.body
        elide: Text.ElideRight
      }
    }

    // PanelSlider.qml's look, without its animations.
    Item {
      id: slider
      readonly property real shown: Math.max(0, Math.min(1, device.level))
      readonly property real knobSize: Math.max(14, Math.round(Style.spacing.controlHeight * 0.38))

      width: parent.width
      height: Style.space(22)
      // An unknown level is not an empty one.
      opacity: device.level < 0 ? 0 : device.muted ? 0.5 : 1

      Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        // At a step's level the knob is in the middle of its target.
        anchors.margins: device.canSetLevel ? parent.width / (device.steps + 1) / 2 : 0
        height: Style.space(4)
        radius: height / 2
        color: Util.alpha(root.barForeground, 0.18)

        Rectangle {
          anchors.left: parent.left
          width: parent.width * slider.shown
          height: parent.height
          radius: parent.radius
          color: root.barForeground
        }
      }

      Rectangle {
        visible: device.canSetLevel
        anchors.verticalCenter: parent.verticalCenter
        x: track.x + track.width * (I18n.rightToLeft ? 1 - slider.shown : slider.shown) - width / 2
        width: slider.knobSize
        height: width
        radius: width / 2
        color: root.barForeground
      }

      Targets {
        can: device.canSetLevel && device.level >= 0
        cells: device.steps + 1
        onChosen: function(index) {
          device.levelChosen((I18n.rightToLeft ? device.steps - index : index) / device.steps)
        }
      }
    }
  }
}
