import Quickshell.Services.Sophia
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Konche's own, in place of Panel.qml: the battery icon, from Sophia. It has no
// panel yet, so a click does nothing and starts nothing.
BarWidget {
  id: root
  moduleName: "omarchy.power"

  readonly property real charge: SophiaBattery.charge
  // Without a word on external power, go by the flow.
  readonly property bool onBattery: SophiaBattery.externalPower === 0
    || (SophiaBattery.externalPower === -1 && SophiaBattery.flow === SophiaBattery.Discharging)

  readonly property bool known: SophiaBattery.available && charge >= 0

  visible: known
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    interactive: false
    // "off": Sophia says when the battery is holding, so do not guess it.
    text: Model.batteryIcon({ isPresent: root.known, percentage: root.charge, state: SophiaBattery.flow },
      root.onBattery, {
        Charging: SophiaBattery.Charging,
        Discharging: SophiaBattery.Discharging,
        FullyCharged: SophiaBattery.Full,
        PendingCharge: SophiaBattery.Holding
      }, true, "off")
    labelText: root.setting("showPercentage", false) === true && !vertical
      ? I18n.formatNumber(Math.round(root.charge * 100)) + "%" : ""
  }
}
