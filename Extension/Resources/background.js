const nativeApp = "dev.monroe.SafariOTPPrototype";
const debugBuild = globalThis.SAFARI_OTP_DEBUG === true;
function messagesSource(url) {
  try { const parsed = new URL(url); return parsed.origin === "https://messages.google.com" && parsed.pathname.startsWith("/web/"); }
  catch (_) { return false; }
}
async function saveReceipt(receipt) {
  const prior = await browser.storage.local.get({eventCount: 0});
  await browser.storage.local.set({lastReceipt: receipt, eventCount: prior.eventCount + 1});
}
browser.runtime.onMessage.addListener(async (request, sender) => {
  if (!request || typeof request !== "object") return {ok: false, state: "invalid-request"};
  const popup = sender.url === browser.runtime.getURL("popup.html");
  const fixture = debugBuild && sender.url === browser.runtime.getURL("fixture.html");
  const messages = messagesSource(sender.url);
  if (request.action === "listenerStatus") {
    if (!messages) return {ok: false, state: "wrong-source"};
    const status = request.status || {};
    const listener = {state: status.state === "armed" ? "armed" : "baselining",
      updatedAt: new Date().toISOString()};
    for (const key of ["previewElements", "changes", "candidates", "backgroundChanges", "recoveries", "staleRebaselines"]) {
      listener[key] = Number.isSafeInteger(status[key]) && status[key] >= 0 ? status[key] : 0;
    }
    await browser.storage.local.set({listener});
    return {ok: true};
  }
  if (request.action === "status" || request.action === "setEnabled") {
    if (!popup) return {ok: false, state: "wrong-source"};
    if (request.action === "setEnabled" && typeof request.enabled !== "boolean") return {ok: false, state: "invalid-request"};
    const native = await browser.runtime.sendNativeMessage(nativeApp,
      request.action === "status" ? {action: "status"} : {action: "setEnabled", enabled: request.enabled});
    if (typeof native.automaticCopyEnabled === "boolean") {
      await browser.storage.local.set({automaticCopyEnabled: native.automaticCopyEnabled});
    }
    return {native, debugBuild, ...await browser.storage.local.get(["lastReceipt", "eventCount", "listener"])};
  }
  if (request.action !== "extractAndCopy") return {ok: false, state: "invalid-request"};
  if (!fixture && !messages) return {ok: false, state: "wrong-source"};
  const settings = await browser.storage.local.get({automaticCopyEnabled: true});
  if (!settings.automaticCopyEnabled) return {ok: false, state: "paused"};
  if (typeof request.text !== "string" || !request.text.trim() || request.text.length > 4096) {
    return {ok: false, state: "invalid-request"};
  }
  const payload = {action: "extractAndCopy", requestID: crypto.randomUUID(),
    text: request.text, source: fixture ? "synthetic-fixture" : "google-messages",
    deadline: Date.now() + 20000, backgroundTab: request.backgroundTab === true};
  try {
    const receipt = await browser.runtime.sendNativeMessage(nativeApp, payload);
    await saveReceipt(receipt);
    return receipt;
  } catch (_) {
    const receipt = {ok: false, state: "native-connection-error", receivedAt: new Date().toISOString()};
    await saveReceipt(receipt);
    return receipt;
  }
});
