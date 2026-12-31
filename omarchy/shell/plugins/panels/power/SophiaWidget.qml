import QtQuick
import Quickshell.Services.Sophia
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Konche's own, in place of Panel.qml: the battery icon and its panel, from
// Sophia. Sophia gives no size, health, rate, history, power profiles or charge
// limit, so the panel leaves those out.
Panel {
  id: root
  moduleName: "omarchy.power"
  ipcTarget: "omarchy.power"

  readonly property real charge: SophiaBattery.charge
  readonly property int flow: SophiaBattery.flow

  readonly property bool known: SophiaBattery.available && charge >= 0

  // Without its facts, as on a locked screen, do not come back open.
  onKnownChanged: close()

  // Panel.qml changes its phrase on a timer. Here each opening has the next.
  property int phrase: 0
  onOpenedChanged: if (!opened) phrase = (phrase + 1) % 9

  readonly property string status: flow === SophiaBattery.Charging ? I18n.t("power.chargingPhrase" + (phrase + 1))
    : flow === SophiaBattery.Discharging ? I18n.t("power.dischargingPhrase" + (phrase + 1))
    : flow === SophiaBattery.Full ? I18n.t("power.fullyCharged")
    : flow === SophiaBattery.Holding ? I18n.t("power.holding")
    : SophiaBattery.externalPower === 0 ? I18n.t("power.onBattery") : ""

  // The bolt is only for a battery that Sophia says is charging: Model.js would
  // give it to any that is not on battery. "off": nor guess that it is holding.
  readonly property string icon: Model.batteryIcon({ isPresent: known, percentage: charge, state: flow },
    flow !== SophiaBattery.Charging, {
      Charging: SophiaBattery.Charging,
      Discharging: SophiaBattery.Discharging,
      FullyCharged: SophiaBattery.Full,
      PendingCharge: SophiaBattery.Holding
    }, true, "off")
  readonly property string percent: I18n.formatNumber(Math.round(charge * 100)) + "%"
  readonly property bool showPercentage: setting("showPercentage", false) === true && !button.vertical
  // The mark under the icon takes in the percentage, as in Panel.qml.
  readonly property real openPanelIndicatorWidth: showPercentage ? button.paintedContentWidth : 0

  function duration(seconds) {
    var minutes = Math.round(seconds / 60)
    var h = I18n.formatNumber(Math.floor(minutes / 60))
    var m = I18n.formatNumber(minutes % 60)
    if (minutes < 60) return I18n.t("power.durationMinutes").arg(m)
    if (minutes % 60 === 0) return I18n.t("power.durationHours").arg(h)
    return I18n.t("power.durationHoursMinutes").arg(h).arg(m)
  }

  visible: known
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.icon
    labelText: root.showPercentage ? root.percent : ""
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
          title: I18n.t("power.battery")
          meta: root.status
          foreground: root.barForeground
          fontFamily: root.bar.fontFamily
          iconComponent: Text {
            textFormat: Text.PlainText
            text: root.icon
            color: root.barForeground
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.display
          }
          trailingControl: Text {
            textFormat: Text.PlainText
            text: root.percent
            color: root.barForeground
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.displayLarge
            font.bold: true
          }
        }

        Rectangle {
          width: parent.width
          height: Style.space(8)
          radius: height / 2
          color: Util.alpha(root.barForeground, 0.12)

          Rectangle {
            anchors.left: parent.left
            width: Math.max(height, parent.width * Math.min(1, root.charge))
            height: parent.height
            radius: parent.radius
            color: root.barForeground
          }
        }

        // An unknown time is left out. Its place stays, because the height is
        // fixed while the panel is open.
        Item {
          width: parent.width
          implicitHeight: label.implicitHeight
          opacity: SophiaBattery.timeLeft >= 0
            && (root.flow === SophiaBattery.Charging || root.flow === SophiaBattery.Discharging) ? 1 : 0

          Text {
            id: label
            anchors.left: parent.left
            textFormat: Text.PlainText
            text: root.flow === SophiaBattery.Charging ? I18n.t("power.timeToFull") : I18n.t("power.timeLeft")
            color: root.barForeground
            opacity: 0.6
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.bodySmall
          }

          Text {
            anchors.right: parent.right
            textFormat: Text.PlainText
            text: root.duration(SophiaBattery.timeLeft)
            color: root.barForeground
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.bodySmall
          }
        }
      }
    }
  }
}
