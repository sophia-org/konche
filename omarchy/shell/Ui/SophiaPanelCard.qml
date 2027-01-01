import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons

// Konche's own, in place of KeyboardPanel.qml, with the properties that panels
// use. Omarchy's covers the whole screen, to take the keyboard and see clicks
// outside. A Sophia bar has no such window. It has one popout, which a click
// outside closes and which gets no keys, so `focusTarget` does nothing.
//
// Each step of an animation is a whole picture for Sophia, so there is none.
PopupWindow {
  id: root

  required property Item anchorItem
  required property QtObject bar
  property var owner: null
  property int margin: Style.gapsOut
  property int gap: Style.gapsOut
  property int padding: Style.spacing.popupPadding
  property int contentWidth: Style.space(280)
  property int contentHeight: Style.space(200)
  property var borderSpec: Border.surfaceSpec("popups", "border", Commons.Color.popups.border, Math.max(1, Style.space(2)))
  property bool centerOnBar: false
  property bool open: false
  property Item focusTarget: null

  // Panels whose every control calls an Omarchy command that Konche does not
  // carry. They are shown dimmed, say so and take no clicks.
  readonly property bool unavailable: owner !== null
    && ["omarchy.agents", "omarchy.monitor"].indexOf(owner.moduleName) >= 0

  default property alias contentItem: contentHolder.children

  // Built when the panel first opens, and kept.
  property Component content: null
  property bool contentRequested: false
  readonly property Item loadedContent: contentLoader.item
  readonly property real loadedContentHeight: contentLoader.item ? contentLoader.item.implicitHeight : 0

  function ensureContent() {
    if (content) contentRequested = true
    return contentLoader.item
  }

  readonly property var coordinatorKey: owner || root
  readonly property var anchorWindow: anchorItem ? anchorItem.QsWindow.window : null

  // Sophia's limits for a popout: 1024 a side, or 2048 pixels where there are
  // more of them, and 2 MiB for its picture, with 4 bytes to a pixel.
  readonly property real pixelScale: anchorWindow ? anchorWindow.devicePixelRatio : 1
  readonly property int maxExtent: Math.min(1024, Math.floor(2048 / pixelScale))
  function tallest(width) {
    return Math.min(maxExtent, Math.floor(Math.floor(524288 / Math.ceil(Math.max(1, width) * pixelScale)) / pixelScale))
  }
  readonly property real availableCardWidth: Math.min(maxExtent,
    Math.max(120, (anchorWindow ? anchorWindow.width : maxExtent) - margin * 2))
  readonly property real availableCardHeight: Math.min(tallest(contentWidth), anchorWindow && anchorWindow.screen
    ? Math.max(120, anchorWindow.screen.height - anchorWindow.height - gap - margin) : maxExtent)
  readonly property real verticalContentInset: padding * 2 + Border.top(borderSpec) + Border.bottom(borderSpec)

  function fittedContentWidth(width, cap) {
    var limit = Number(cap) > 0 ? Math.min(availableCardWidth, Number(cap)) : availableCardWidth
    return Math.round(Math.min(Math.max(1, Number(width) || 1), limit))
  }

  function fittedContentHeight(implicitHeight, cap) {
    var limit = Number(cap) > 0 ? Math.min(availableCardHeight, Number(cap)) : availableCardHeight
    return Math.round(Math.min((Number(implicitHeight) || 0) + verticalContentInset, limit))
  }

  function cappedContentHeight(height) {
    return Math.round(Math.min(Math.max(padding * 2, Number(height) || 0), availableCardHeight))
  }

  function close() {
    if (owner && "close" in owner) owner.close()
    else root.open = false
  }

  // Sophia fixes a popout's size while it is open, and a change would close it
  // and open it again. So the card keeps the size it has once its new content
  // has been laid out, and content that grows later is shown in pages.
  property int fixedWidth: 0
  property int fixedHeight: 0
  onVisibleChanged: {
    if (visible) Qt.callLater(function() {
      if (!root.visible) return
      root.fixedWidth = root.contentWidth
      root.fixedHeight = root.contentHeight
    })
    else fixedWidth = fixedHeight = 0
  }

  visible: open
  color: "transparent"
  implicitWidth: Math.min(fixedWidth || contentWidth, maxExtent)
  implicitHeight: Math.min(fixedHeight || contentHeight, tallest(implicitWidth))

  // Content that is taller than the card. A Flickable would need a drag or the
  // wheel, which a popout need not get, so two buttons move it.
  readonly property bool paged: loadedContentHeight > contentHolder.height + 1
  readonly property real lastOffset: paged ? Math.max(0, loadedContentHeight - page.height) : 0
  property real offset: 0
  function turnPage(direction) {
    offset = Math.max(0, Math.min(lastOffset, offset + direction * Math.max(1, page.height - Style.space(24))))
  }

  // Sophia closed it: a click outside, a lock or the launcher.
  onClosed: close()

  onOpenChanged: {
    if (open && content) contentRequested = true
    offset = 0
    if (!bar) return
    if (open) bar.requestPopout(coordinatorKey)
    else if (bar.activePopout === coordinatorKey) bar.releasePopout(coordinatorKey)
  }

  anchor {
    window: root.anchorWindow
    edges: Edges.Top | Edges.Left
    gravity: Edges.Bottom | Edges.Right

    // Under its icon, or level with the end of the bar that the icon is in.
    onAnchoring: {
      var window = root.anchorWindow
      if (!window) return
      var align = !root.centerOnBar && root.bar && typeof root.bar.popoutAlignOf === "function"
        ? root.bar.popoutAlignOf(root.coordinatorKey) : ""
      var right = window.width - root.implicitWidth - root.margin
      var x = root.centerOnBar ? (window.width - root.implicitWidth) / 2
        : align === "start" ? root.margin
        : align === "end" ? right
        : window.contentItem.mapFromItem(root.anchorItem, root.anchorItem.width / 2, 0).x - root.implicitWidth / 2
      root.anchor.rect.x = Math.round(Math.max(root.margin, Math.min(x, right)))
      root.anchor.rect.y = window.height + root.gap
    }
  }

  BorderSurface {
    id: card
    anchors.fill: parent
    clip: true
    color: Commons.Color.popups.background
    fillGradient: Commons.Color.popups.backgroundGradient
    borderSpec: root.borderSpec
    texture: Border.texture("popups")
    padding: root.padding
    radius: Style.cornerRadius

    Item {
      id: contentHolder
      anchors.fill: parent
      anchors.topMargin: card.contentTopInset
      anchors.rightMargin: card.contentRightInset
      anchors.bottomMargin: card.contentBottomInset
      anchors.leftMargin: card.contentLeftInset
      enabled: !root.unavailable
      opacity: root.unavailable ? 0.35 : 1
      LayoutMirroring.enabled: Commons.I18n.rightToLeft
      LayoutMirroring.childrenInherit: true

      Item {
        id: page
        anchors.fill: parent
        anchors.bottomMargin: root.paged ? pager.height : 0
        clip: root.paged

        Loader {
          id: contentLoader
          width: parent.width
          height: root.paged ? root.loadedContentHeight : parent.height
          y: -Math.round(Math.min(root.offset, root.lastOffset))
          active: !!root.content && (root.open || root.contentRequested)
          sourceComponent: root.content
        }
      }

      Row {
        id: pager
        visible: root.paged
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Style.space(24)

        Repeater {
          model: [-1, 1]

          Button {
            required property int modelData
            text: modelData < 0 ? "▲" : "▼"
            foreground: Commons.Color.popups.text
            horizontalPadding: Style.space(24)
            verticalPadding: 0
            enabled: modelData < 0 ? root.offset > 0 : root.offset < root.lastOffset
            opacity: enabled ? 1 : 0.35
            onClicked: root.turnPage(modelData)
          }
        }
      }
    }

    Rectangle {
      visible: root.unavailable
      anchors.centerIn: parent
      width: note.implicitWidth + Style.space(24)
      height: note.implicitHeight + Style.space(12)
      color: Commons.Color.popups.background
      border.color: Commons.Color.popups.border
      border.width: 1

      Text {
        id: note
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: "Not available on Sophia yet"
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }
    }
  }
}
