// Once per dock connection. Keep the saved pin order even if a catalog
// entry disappears and later returns. Only the granted catalog can resolve it.
function visiblePins(model, config, defaults, available) {
  return model.pinnedIds(config, defaults, available).filter(available)
}

// DockWindow's free-standing dock rules. Each view supplies its own reveal
// latch (including the leave delay). The single menu owner and the view use
// the same binding object, replaced when an output returns.
function presentation(visibility, binding, occupied, fullscreenMode, revealed, menuOwner) {
  if (!binding || typeof occupied !== "boolean" || visibility === "off" ||
      (fullscreenMode !== 0 && fullscreenMode !== 1)) return "absent"

  var autohide = visibility === "hidden" || fullscreenMode === 1 ||
                 (visibility === "first-app" && occupied)
  return autohide && !revealed && menuOwner !== binding ? "edge" : "shown"
}

if (typeof module !== "undefined") module.exports = { visiblePins, presentation }
