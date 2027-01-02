import QtQuick
import "SophiaDockPolicy.js" as Policy

// One timer per binding. Only the host observes edge entry, including the
// panel and menu once shown. Never put an input window on the hidden edge.
Timer {
  id: leave
  required property bool known
  required property bool fullscreen
  required property bool reveal
  required property bool menuOpen
  readonly property bool allowed: known && !fullscreen
  readonly property bool held: allowed && (reveal || menuOpen)
  property bool latched: false
  interval: Policy.leaveDelayMs

  function update() {
    if (!allowed || held) {
      stop()
      latched = held
    } else if (latched && !running) {
      start()
    }
  }

  Component.onCompleted: update()
  onAllowedChanged: update()
  onHeldChanged: update()
  onTriggered: latched = held
}
