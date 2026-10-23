const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const {randomUUID} = require("node:crypto");
function harness(debug = false) {
  const stored = {}, calls = [];
  let listener;
  const browser = {
    storage: {local: {
      async get(keys) {
        if (Array.isArray(keys)) return Object.fromEntries(keys.filter(k => k in stored).map(k => [k, stored[k]]));
        return {...keys, ...stored};
      },
      async set(values) { Object.assign(stored, values); }
    }},
    runtime: {
      getURL: path => "safari-web-extension://test/" + path,
      onMessage: {addListener(fn) { listener = fn; }},
      async sendNativeMessage(_, request) {
        calls.push(request);
        if (request.action === "setEnabled") return {ok: true, automaticCopyEnabled: request.enabled};
        return {ok: true, state: "copied", codeLength: 6, source: request.source};
      }
    }
  };
  vm.runInNewContext(fs.readFileSync("Extension/Resources/background.js", "utf8"),
    {browser, URL, crypto: {randomUUID}, Date, SAFARI_OTP_DEBUG: debug});
  return {stored, calls, send: (request, url) => listener(request, {url})};
}
(async () => {
  const google = "https://messages.google.com/web/conversations";
  const popup = "safari-web-extension://test/popup.html";
  const fixture = "safari-web-extension://test/fixture.html";
  const h = harness();
  const request = {action: "extractAndCopy", text: "Fictional login code: 004218", backgroundTab: true};
  for (const url of ["https://example.com/web/", "https://messages.google.com.evil/web/", undefined, fixture]) {
    assert.equal((await h.send(request, url)).state, "wrong-source");
  }
  assert.equal(h.calls.length, 0, "release builds reject fixtures and untrusted senders");
  assert.equal((await h.send({action: "setEnabled", enabled: false}, google)).state, "wrong-source");
  await h.send({action: "setEnabled", enabled: false}, popup);
  const callCount = h.calls.length;
  assert.equal((await h.send(request, google)).state, "paused");
  assert.equal(h.calls.length, callCount, "paused requests do not send text to native/model");
  assert.equal((await h.send({action: "setEnabled", enabled: "false"}, popup)).state, "invalid-request");
  await h.send({action: "setEnabled", enabled: true}, popup);
  const result = await h.send(request, google);
  assert.equal(result.state, "copied");
  assert.equal(h.calls.at(-1).text, request.text);
  assert.equal(h.calls.at(-1).source, "google-messages");
  assert.equal(h.calls.at(-1).backgroundTab, true);
  assert.ok(!JSON.stringify(h.stored).includes("004218"), "persist only receipt metadata");
  assert.equal((await h.send({...request, text: "x".repeat(4097)}, google)).state, "invalid-request");
  await h.send({action: "listenerStatus", status: {state: "armed", changes: 2, text: "private", candidates: -1, recoveries: 3, staleRebaselines: "private"}}, google);
  assert.equal(h.stored.listener.changes, 2);
  assert.equal(h.stored.listener.candidates, 0);
  assert.equal(h.stored.listener.recoveries, 3);
  assert.equal(h.stored.listener.staleRebaselines, 0, "recovery metadata accepts only nonnegative integer counters");
  assert.equal(h.stored.listener.text, undefined, "drop non-metadata fields");
  const d = harness(true);
  assert.equal((await d.send(request, fixture)).source, "synthetic-fixture");
  console.log("PASS background source restrictions, pause, payload bounds, metadata-only storage, debug fixture boundary");
})().catch(error => { console.error(error); process.exitCode = 1; });
