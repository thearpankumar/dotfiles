// Self-check for Model.js: node test.js
const fs = require("fs"), assert = require("assert")
const M = {}
new Function("exports", fs.readFileSync(__dirname + "/Model.js", "utf8").replace(".pragma library", "") +
  "\nexports.move=move;exports.parseState=parseState;exports.buildCards=buildCards;exports.columnsFor=columnsFor;exports.indexOfWorkspace=indexOfWorkspace")(M)

// 8 cards, 5 wide: row 0 = 0..4, row 1 = 5..7
assert.strictEqual(M.move(0, 8, 5, 1, 0), 1)
assert.strictEqual(M.move(0, 8, 5, -3, 0), 0)        // clamp left
assert.strictEqual(M.move(4, 8, 5, 5, 0), 4)         // clamp right
assert.strictEqual(M.move(4, 8, 5, 0, 1), 7)         // short last row clamps col
assert.strictEqual(M.move(7, 8, 5, 0, -1), 2)
assert.strictEqual(M.move(2, 8, 5, 0, 9), 7)         // clamp down
assert.strictEqual(M.move(0, 0, 5, 1, 1), 0)
assert.strictEqual(M.columnsFor(3), 3)
assert.strictEqual(M.columnsFor(12), 5)

assert.deepStrictEqual(M.parseState("7 move -2 1\n"), { seq: 7, phase: "move", col: -2, row: 1 })
assert.strictEqual(M.parseState(""), null)
assert.strictEqual(M.parseState("x move 1 1"), null)

const cards = M.buildCards([
  { workspaceId: 3, workspaceName: "3", appId: "chromium", title: "a" },
  { workspaceId: 1, workspaceName: "1", appId: "foot", title: "x" },
  { workspaceId: 3, workspaceName: "3", appId: "chromium", title: "b" },
  { workspaceId: -98, workspaceName: "special:s", appId: "foot", title: "y" },
])
assert.deepStrictEqual(cards.map(c => c.id), [1, 3])
assert.strictEqual(cards[1].apps.length, 1)
assert.strictEqual(cards[1].windows.length, 2)
assert.strictEqual(M.indexOfWorkspace(cards, 3), 1)
assert.strictEqual(M.indexOfWorkspace(cards, 9), 0)
console.log("ok")
