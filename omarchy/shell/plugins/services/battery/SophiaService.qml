import QtQuick
import Quickshell
import Quickshell.Services.Sophia
import qs.Commons
import "BatteryModel.js" as BatteryModel

// Konche's own, in place of Service.qml: the low battery warning, from Sophia.
// Power profiles, the charge limit and the usage history have no Sophia service.
Item {
  id: root

  property var shell: null

  PersistentProperties {
    id: persisted
    reloadableId: "omarchy-battery"
    property bool notifiedLowBattery: false
  }

  function check() {
    var battery = {
      isPresent: SophiaBattery.available && SophiaBattery.charge >= 0,
      percentage: SophiaBattery.charge,
      state: SophiaBattery.flow
    }
    var state = BatteryModel.shouldWarnLowBattery(battery, SophiaBattery.Discharging, 10, persisted.notifiedLowBattery)
    // Not Util.notify, which starts a command when nothing here shows
    // notifications. Then the next change tries again.
    if (state.notify && !IpcRegistry.call("notifications", "notify", [
      I18n.t("battery.lowTitle", "Time to recharge!"),
      I18n.t("battery.lowBody", "Battery is down to %1%").arg(I18n.formatNumber(state.level)),
      "critical"
    ]).ran) return
    persisted.notifiedLowBattery = state.notifiedLowBattery
  }

  Connections {
    target: SophiaBattery
    function onChanged() { root.check() }
  }

  Component.onCompleted: check()
}
