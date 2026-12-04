.pragma library

// Pure helpers for the switcher, kept free of QML so test.js can run them in node.

var MAX_COLUMNS = 5

function columnsFor(count) {
  return Math.max(1, Math.min(MAX_COLUMNS, count))
}

// One state-file line: "<seq> <phase> <col steps> <row steps>". Null if malformed.
function parseState(text) {
  var f = String(text || "").trim().split(/\s+/)
  if (f.length < 4) return null
  var seq = parseInt(f[0], 10)
  var col = parseInt(f[2], 10)
  var row = parseInt(f[3], 10)
  if (isNaN(seq) || isNaN(col) || isNaN(row)) return null
  return { seq: seq, phase: f[1], col: col, row: row }
}

// Move the selection in a row-major grid of `count` cards, `cols` wide.
// Clamped at the edges; the last row may be short.
function move(index, count, cols, dCol, dRow) {
  if (count <= 0) return 0
  var lastRow = Math.floor((count - 1) / cols)
  var row = Math.max(0, Math.min(lastRow, Math.floor(index / cols) + dRow))
  var rowLength = Math.min(cols, count - row * cols)
  var col = Math.max(0, Math.min(rowLength - 1, index % cols + dCol))
  return row * cols + col
}

// windows: [{ workspaceId, workspaceName, appId, title, ... }]. Returns the cards:
// regular workspaces that hold at least one window, by id. `windows` keeps every
// window as given (for previews); `apps` has one entry per app.
function buildCards(windows) {
  var byId = {}
  var ids = []
  for (var i = 0; i < windows.length; i++) {
    var w = windows[i]
    if (!(w.workspaceId > 0)) continue
    var card = byId[w.workspaceId]
    if (!card) {
      card = byId[w.workspaceId] = { id: w.workspaceId, name: String(w.workspaceName || w.workspaceId), apps: [], windows: [], seen: {} }
      ids.push(w.workspaceId)
    }
    card.windows.push(w)
    var key = String(w.appId || w.title || "")
    if (card.seen[key]) continue
    card.seen[key] = true
    card.apps.push({ appId: String(w.appId || ""), title: String(w.title || "") })
  }
  ids.sort(function(a, b) { return a - b })
  return ids.map(function(id) {
    var c = byId[id]
    return { id: c.id, name: c.name, apps: c.apps, windows: c.windows }
  })
}

function indexOfWorkspace(cards, id) {
  for (var i = 0; i < cards.length; i++) if (cards[i].id === id) return i
  return 0
}
