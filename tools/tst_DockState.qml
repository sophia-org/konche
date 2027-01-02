import QtQuick
import QtTest
import "../omarchy/shell/plugins/dock"
import "../omarchy/shell/plugins/dock/SophiaDockPolicy.js" as Policy

TestCase {
  name: "DockState"
  readonly property var terminal: ({identity: "registered:terminal", available: true})
  readonly property var browser: ({identity: "registered:browser", available: true})
  component Pair: SophiaDockState {
    screens: ["a", "b"]
  }
  Pair { id: modes }
  Pair { id: guest }
  Pair { id: upstream }
  Pair { id: pair }

  function test_modes() {
    compare(modes.mode, "first-app")
    modes.defaults = []
    for (const mode of ["first-app", "hidden", "always", "off"]) {
      modes.mode = mode
      compare(modes.panels.length, mode === "off" ? 0 : 2)
    }
  }

  function test_firstLogin() {
    guest.defaults = ["absent"]
    compare(guest.initialized, false)
    guest.entries = [terminal, {identity: browser.identity, available: false}]
    compare(guest.pins, ["desktop:absent.desktop", terminal.identity])
    compare(guest.shownPins.length, 1)
    guest.pins = Policy.setPinned(guest.pins, terminal.identity, false)
    guest.entries = []
    guest.entries = [terminal, browser]
    compare(guest.shownPins.length, 0)
    compare(guest.pins, ["desktop:absent.desktop"])
  }

  function test_catalogFirst() {
    upstream.entries = [terminal, browser, {identity: "desktop:folio.desktop", available: true}]
    upstream.defaults = ["folio", "absent.desktop"]
    compare(upstream.pins, ["desktop:folio.desktop", "desktop:absent.desktop"])
    upstream.entries = [browser, terminal]
    compare(upstream.shownPins.length, 0)
  }

  function test_pair() {
    pair.entries = [browser, terminal]
    pair.defaults = []
    compare(pair.pins, [terminal.identity, browser.identity])
    pair.entries = [browser]
    compare(pair.shownPins.length, 1)
    pair.entries = [browser, terminal]
    compare(pair.shownPins[0].identity, terminal.identity)
  }
}
