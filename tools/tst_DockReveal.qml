import QtQuick
import QtTest
import "../omarchy/shell/plugins/dock"

TestCase {
  name: "DockReveal"

  SophiaDockReveal {
    id: a
    known: true
    fullscreen: false
    reveal: false
    menuOpen: false
  }

  SophiaDockReveal {
    id: b
    known: true
    fullscreen: false
    reveal: false
    menuOpen: false
  }

  function test_independentLeave() {
    compare(a.interval, 150)
    verify(!a.latched && !b.latched)
    a.reveal = true
    verify(a.latched && !b.latched)
    a.reveal = false
    verify(a.running && a.latched)
    a.menuOpen = true
    verify(!a.running && a.latched)
    a.menuOpen = false
    verify(a.running && a.latched)
    b.reveal = true
    tryCompare(a, "latched", false, 1000)
    verify(b.latched)
    b.reveal = false
    b.reveal = true
    verify(!b.running && b.latched)
    b.fullscreen = true
    verify(!b.latched && !b.running)
    b.reveal = false
    b.fullscreen = false
    verify(!b.latched)
    b.reveal = true
    b.known = false
    verify(!b.latched && !b.running)
  }
}
