import QtQuick
import Qt.labs.folderlistmodel
import Quickshell.Io

// Konche's own, in place of Omarchy's scan-plugins: finds plugin manifests
// without a child process or an interpreter. Bundled plugins are named in
// plugins/manifests.txt, which tools/list-plugins writes. The user's plugins
// are the directories found in theirs.
//
// The result is the text PluginRegistry.parseScanOutput() reads. Line counts
// keep a third-party manifest from passing for another one.
QtObject {
  id: scan

  signal finished(string output)

  property var userFolder: null
  property string firstPartyDir: ""
  property string userDir: ""

  // preload off and blockLoading on read in this thread, not in a new one.
  property FileView file: FileView {
    preload: false
    blockLoading: true
    printErrors: false
    // loaded only says that the path exists, not that it could be read.
    property bool failed: false
    onLoadFailed: failed = true
  }

  property Component folder: Component {
    FolderListModel {
      property url wanted
      folder: wanted
      showFiles: false
      // It is Null until the listing starts, so only Ready is an answer. That
      // also comes for a folder that does not exist: see finish().
      onStatusChanged: if (status === FolderListModel.Ready) Qt.callLater(scan.finish)
    }
  }

  function start(firstParty, user) {
    firstPartyDir = String(firstParty || "").replace(/\/+$/, "")
    userDir = String(user || "").replace(/\/+$/, "")
    if (userFolder) userFolder.destroy()
    userFolder = folder.createObject(scan, { wanted: "file://" + userDir.split("/").map(encodeURIComponent).join("/") })
  }

  function finish() {
    if (!userFolder) return
    var names = []
    // Given a folder that does not exist, the model lists the current one.
    if (userDir && String(userFolder.folder) === String(userFolder.wanted))
      for (var i = 0; i < userFolder.count; i++) names.push(userFolder.get(i, "fileName"))
    userFolder.destroy()
    userFolder = null

    var output = ""
    var bundled = firstPartyDir ? read(firstPartyDir + "/manifests.txt") : null
    if (bundled === null) console.warn("PluginScan: cannot read " + firstPartyDir + "/manifests.txt")
    else bundled.split("\n").forEach(function(path) {
      if (path) output += record("firstparty", firstPartyDir + "/" + path)
    })
    names.sort().forEach(function(name) {
      output += record("thirdparty", userDir + "/" + name + "/manifest.json")
    })
    finished(output)
  }

  function read(path) {
    file.path = ""
    file.failed = false
    file.path = path
    var text = file.text()
    return file.failed ? null : text
  }

  function record(kind, path) {
    var dir = path.slice(0, path.lastIndexOf("/"))
    var text = dir.indexOf("\n") === -1 ? read(path) : null
    if (text === null) return ""
    text = text.replace(/\n$/, "")
    var lines = text ? text.split("\n") : []
    return "===" + kind + "::" + lines.length + "::" + dir + "===\n"
      + lines.map(function(line) { return line + "\n" }).join("") + "=== EOM ===\n"
  }
}
