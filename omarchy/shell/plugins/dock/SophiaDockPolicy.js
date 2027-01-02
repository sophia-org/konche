// One ordered pin list per dock connection. Keep the adapter's entry intact
// so its slot and generation always travel together. Never normalize a
// desktop suffix, key by label, or write the filtered list back as settings.
// Only the upstream defaults use bare desktop names. The catalog and all
// later pin operations use complete, typed identities, including the suffix.
function initialPins(ids) {
  var pins = []
  for (var id of ids) {
    if (typeof id !== "string" || !id) continue
    if (!/^(desktop|registered):/.test(id))
      id = "desktop:" + id + (id.endsWith(".desktop") ? "" : ".desktop")
    if (pins.indexOf(id) < 0) pins.push(id)
  }
  return pins
}

function setPinned(pins, id, keep) {
  if (keep === (pins.indexOf(id) >= 0)) return pins
  return keep ? pins.concat([id]) : pins.filter(pin => pin !== id)
}

function visiblePins(pins, entries) {
  var byId = new Map()
  for (var entry of entries) {
    if (typeof entry.identity !== "string" || !/^(desktop|registered):./.test(entry.identity)
        || byId.has(entry.identity)) return []
    byId.set(entry.identity, entry)
  }
  var visible = []
  for (var id of pins) {
    var current = byId.get(id)
    if (current && current.available === true) visible.push(current)
    byId.delete(id)
  }
  return visible
}

// Physical pixels. Preserve thickness and shorten the long axis before
// passing the available room to DockModel.slotSize. No offscreen strip.
var maxPixels = 1152 * 1024 / 4
function panelLength(room, thickness) {
  if (!Number.isSafeInteger(room) || !Number.isSafeInteger(thickness) ||
      room <= 0 || thickness <= 0) return 0
  return Math.min(room, Math.floor(maxPixels / thickness))
}

function menuSize(width, height) {
  return { width: Math.min(width, 640), height: Math.min(height, 448) }
}

// DockWindow's free-standing rules. The host owns edge entry and fullscreen
// suppression. Each view retains its reveal latch through the leave delay.
// A returned output has a fresh binding and cannot inherit an older menu.
var leaveDelayMs = 150
function presentation(visibility, binding, occupied, fullscreenMode, revealed, menuOwner) {
  if (!binding || typeof occupied !== "boolean" || visibility === "off" ||
      (fullscreenMode !== 0 && fullscreenMode !== 1)) return "absent"

  var autohide = visibility === "hidden" || fullscreenMode === 1 ||
                 (visibility === "first-app" && occupied)
  return autohide && !revealed && menuOwner !== binding ? "hidden" : "shown"
}

if (typeof module !== "undefined") module.exports = {
  initialPins, setPinned, visiblePins, presentation, panelLength, menuSize, leaveDelayMs
}
