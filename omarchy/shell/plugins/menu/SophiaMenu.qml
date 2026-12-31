import QtQuick
import Quickshell
import Quickshell.Services.Sophia
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "MenuModel.js" as MenuModel

// Omarchy's menu, opened at Apps, as Sophia's application launcher. Sophia has
// the keyboard and starts the application: this draws the search and the rows.
// Each edit is drawn at once, so everything here happens before its handler
// returns, and nothing is animated.
SophiaLauncherWindow {
  id: root

  // Taken at each opening: a newer list is for the next one.
  property var apps: []
  property var results: []
  // Always an available row if there is one, else -1.
  property int selectedIndex: -1
  // The card opens in the middle, and then grows and shrinks at its bottom.
  readonly property int cardTop: Math.round((height - cardChrome - listHeight(apps.length)) / 2)

  readonly property color foreground: Commons.Color.menu.text
  readonly property color selectedText: Commons.Color.menu.selectedText
  readonly property var selectedBorderSpec: Border.surfaceSpec("menu", "selected-border", Commons.Color.menu.selectedBorder, 0)
  readonly property int headerHeight: Math.max(Style.space(34), Style.font.title + Style.spacing.controlPaddingY * 2)
  readonly property int rowHeight: Math.max(Style.space(50), Style.font.body + Style.spacing.rowPaddingX * 2)
  // How much of the next row shows at the edge of the list.
  readonly property int rowReach: Math.round(rowHeight * 0.55) + Style.spacing.xs

  readonly property int cardChrome: card.contentTopInset + card.contentBottomInset + headerHeight + Style.spacing.md

  function listHeight(count) {
    var room = root.height - root.cardChrome
    if (count === 0) return Math.min(room, Math.max(root.rowHeight, nothing.height))
    return Math.min(room, count * (root.rowHeight + Style.spacing.xs) - Style.spacing.xs)
  }

  // What MenuModel.js searches the applications under.
  readonly property var menuItems: ({
    apps: { id: "apps", parent: "root", kind: "menu", label: "Apps", aliases: ["app", "applications"] }
  })

  function open() {
    // A loop, because Array.from takes seconds for some thousands of these.
    var given = SophiaLauncher.applications
    var apps = []
    for (var i = 0; i < given.length; i++) {
      var app = given[i]
      apps.push({
        id: "apps." + app.label, parent: "apps", kind: "app", label: app.label, order: 0,
        aliases: app.keywords.split(";"), slot: app.slot, available: app.available
      })
    }
    apps.sort(function(a, b) {
      var left = a.label.toLowerCase()
      var right = b.label.toLowerCase()
      return left < right ? -1 : left > right ? 1 : a.slot - b.slot
    })
    apps.forEach(function(app, index) { app.order = index })
    root.apps = apps
    root.search()
  }

  function search() {
    var query = SophiaLauncher.query.trim()
    root.results = !query ? root.apps : root.apps.filter(function(app) {
      return MenuModel.matchesQuery(root.menuItems, app, query, true, "apps")
    }).map(function(app) {
      return { app: app, score: MenuModel.searchScore(root.menuItems, app, query) }
    }).sort(function(a, b) { return a.score - b.score }).map(function(found) { return found.app })
    root.select(0, 1)
  }

  // The first available row from there on, past the ends too.
  function select(from, step) {
    var count = root.results.length
    var target = -1
    for (var i = 0; i < count && target < 0; i++) {
      var index = (((from + i * step) % count) + count) % count
      if (root.results[index].available) target = index
    }
    root.selectedIndex = target
    if (target >= 0) list.reveal(target)
  }

  visible: true
  color: "transparent"
  implicitWidth: Style.space(300)
  // Sophia keeps the size of the opening, so the window is for the tallest card:
  // ten rows and a part of the next, or what the screen has room for.
  implicitHeight: cardChrome + (rowHeight + Style.spacing.xs) * 10 - Style.spacing.xs + rowReach

  Connections {
    target: SophiaLauncher
    function onOpenedChanged() { if (SophiaLauncher.opened) root.open() }
    function onQueryChanged() { if (SophiaLauncher.opened) root.search() }
    function onPrevious() { root.select(root.selectedIndex - 1, -1) }
    function onNext() { root.select(root.selectedIndex + 1, 1) }
    function onPreviousPage() { root.select(root.selectedIndex - 6, -1) }
    function onNextPage() { root.select(root.selectedIndex + 6, 1) }
    function onFirst() { root.select(0, 1) }
    function onLast() { root.select(root.results.length - 1, -1) }
  }

  BorderSurface {
    id: card
    y: root.cardTop
    width: parent.width
    height: root.cardChrome + root.listHeight(root.results.length)
    radius: Style.cornerRadius
    color: Commons.Color.menu.background
    fillGradient: Commons.Color.menu.backgroundGradient
    borderSpec: Border.surfaceSpec("menu", "border", Commons.Color.menu.border, Math.max(1, Style.space(2)))
    texture: Border.texture("menu")
    padding: Style.spacing.panelPadding

    Item {
      id: header
      x: card.contentLeftInset
      y: card.contentTopInset
      width: card.width - card.contentLeftInset - card.contentRightInset
      height: root.headerHeight
      clip: true

      Text {
        id: queryText
        // Text too long for the line moves left, to keep the cursor in it.
        x: Math.min(0, header.width - cursor.width - beforeCursor.advanceWidth)
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: SophiaLauncher.query
        color: root.foreground
        font.family: Style.font.menuFamily
        font.pixelSize: Style.font.heading
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        x: cursor.width * 2
        visible: !SophiaLauncher.query
        textFormat: Text.PlainText
        text: root.menuItems.apps.label + "…"
        color: root.foreground
        opacity: 0.58
        font: queryText.font
      }

      TextMetrics {
        id: beforeCursor
        font: queryText.font
        text: SophiaLauncher.query.slice(0, SophiaLauncher.cursor)
      }

      Rectangle {
        id: cursor
        x: queryText.x + beforeCursor.advanceWidth
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(1, Style.space(2))
        height: queryText.height
        color: root.foreground
      }
    }

    ListView {
      id: list

      // Keeps a part of the row after it, or before it, in view.
      function reveal(index) {
        positionViewAtIndex(index, ListView.Contain)
        var top = index * (root.rowHeight + spacing)
        var end = Math.max(0, contentHeight - height)
        var lowest = Math.min(end, top + root.rowHeight + root.rowReach - height)
        var highest = Math.max(0, top - root.rowReach)
        contentY = originY + Math.min(Math.max(contentY - originY, lowest), highest)
      }

      anchors.top: header.bottom
      anchors.topMargin: Style.spacing.md
      anchors.left: header.left
      anchors.right: header.right
      anchors.bottom: parent.bottom
      anchors.bottomMargin: card.contentBottomInset
      clip: true
      interactive: false
      spacing: Style.spacing.xs
      model: root.results

      delegate: BorderSurface {
        id: row
        required property int index
        required property var modelData
        readonly property bool current: index === root.selectedIndex

        width: ListView.view.width
        height: root.rowHeight
        opacity: modelData.available ? 1 : 0.4
        radius: Style.cornerRadius
        color: current ? Commons.Color.menu.selectedBackground : "transparent"
        fillGradient: current ? Commons.Color.menu.selectedBackgroundGradient : null
        borderSpec: current ? root.selectedBorderSpec : Border.none()

        Text {
          anchors.left: parent.left
          anchors.leftMargin: Border.left(root.selectedBorderSpec) + Style.space(18)
          anchors.right: parent.right
          anchors.rightMargin: Border.right(root.selectedBorderSpec) + Style.space(18)
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: row.modelData.label
          color: row.current ? root.selectedText : root.foreground
          font.family: Style.font.menuFamily
          font.pixelSize: Style.font.heading
          font.weight: Font.Medium
          elide: Text.ElideRight
        }

        // An unavailable application is drawn, but is no row to Sophia.
        SophiaLauncherRow {
          anchors.fill: parent
          visible: row.modelData.available
          slot: row.modelData.slot
          selected: row.current
        }
      }
    }

    // The rows fade where the list goes on.
    Rectangle {
      anchors { top: list.top; left: list.left; right: list.right }
      height: Style.space(28)
      opacity: Util.clamp((list.contentY - list.originY) / height, 0, 1)
      gradient: Gradient {
        GradientStop { position: 0; color: Commons.Color.menu.background }
        GradientStop { position: 1; color: Util.alpha(Commons.Color.menu.background, 0) }
      }
    }

    Rectangle {
      anchors { bottom: list.bottom; left: list.left; right: list.right }
      height: Style.space(28)
      opacity: Util.clamp((list.originY + list.contentHeight - list.height - list.contentY) / height, 0, 1)
      gradient: Gradient {
        GradientStop { position: 0; color: Util.alpha(Commons.Color.menu.background, 0) }
        GradientStop { position: 1; color: Commons.Color.menu.background }
      }
    }

    Column {
      id: nothing
      anchors.centerIn: list
      width: list.width
      spacing: Style.space(8)
      visible: root.results.length === 0

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: "󰈉"
        color: root.selectedText
        opacity: 0.8
        font.family: Style.font.menuFamily
        font.pixelSize: Style.font.displayLarge
      }

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        textFormat: Text.PlainText
        text: SophiaLauncher.query ? Commons.I18n.t("common.noMatchesFor").arg(SophiaLauncher.query) : Commons.I18n.t("menu.nothingHere")
        color: root.foreground
        opacity: 0.7
        font.family: Style.font.menuFamily
        font.pixelSize: Style.font.title
        wrapMode: Text.Wrap
        maximumLineCount: 4
        elide: Text.ElideRight
      }
    }
  }
}
