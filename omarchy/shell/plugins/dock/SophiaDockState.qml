import QtQuick
import "SophiaDockPolicy.js" as Policy

// The defaults and catalog can arrive in either order. After the first
// populated catalog only explicit pin changes may edit the shared list.
QtObject {
  property string mode: "first-app"
  property var defaults: null
  property var entries: []
  property var screens: []
  property var menuOwner: null
  property var pins: []
  property bool initialized: false
  readonly property var panels: mode === "off" || defaults === null ? [] : screens
  readonly property var shownPins: Policy.visiblePins(pins, entries)

  function initialize() {
    if (initialized || defaults === null || !entries.length) return
    initialized = true
    let next = Policy.initialPins(defaults)
    if (!Policy.visiblePins(next, entries).length) {
      const fallback = ["registered:terminal", "registered:browser"]
      for (const entry of Policy.visiblePins(fallback, entries))
        next = Policy.setPinned(next, entry.identity, true)
    }
    pins = next
  }

  onDefaultsChanged: initialize()
  onEntriesChanged: initialize()
  Component.onCompleted: initialize()
}
