const enabled = document.querySelector("#enabled");
const debugBuild = globalThis.SAFARI_OTP_DEBUG === true;
document.querySelector("#fixture").hidden = !debugBuild;
document.querySelector("#fixture-note").hidden = !debugBuild;
const results = {
  copied: "Code copied to your clipboard.",
  "no-code": "No clear verification code found.",
  "model-error": "Apple Intelligence could not extract a code.",
  "native-connection-error": "Could not reach the native extension.",
  "stale-result": "An expired or superseded result was skipped.",
  "rejected-unverifiable-code": "The model's answer could not be verified.",
  "clipboard-failed": "Could not write to the clipboard.",
  paused: "Copying was paused."
};
function time(value) {
  const date = new Date(value);
  return Number.isNaN(date.getTime()) ? "" : date.toLocaleString();
}
async function refresh(action = {action: "status"}) {
  enabled.disabled = true;
  try {
    const status = await browser.runtime.sendMessage(action);
    if (!status?.native) throw new Error("unavailable");
    const native = status.native;
    enabled.checked = native.automaticCopyEnabled !== false;
    enabled.disabled = typeof native.automaticCopyEnabled !== "boolean";
    document.querySelector("#mode").textContent = enabled.checked
      ? "New eligible previews can replace your clipboard."
      : "Paused. New codes will not be copied.";
    document.querySelector("#model").textContent = native.availability === "available"
      ? "Available on this Mac"
      : "Unavailable. Check Apple Intelligence in System Settings.";
    document.querySelector("#notifications").textContent = native.notifications === "enabled"
      ? "Enabled · no codes shown"
      : "Not enabled. Open the setup app to enable copy notifications.";
    const listener = status.listener;
    const listenerStale = !listener || !Number.isFinite(Date.parse(listener.updatedAt)) || Date.now() - Date.parse(listener.updatedAt) >= 90000;
    document.querySelector("#listener").textContent = listener
      ? (listenerStale ? "Listener has not checked in. Visit Messages to resume; Safari may have suspended the page."
        : listener.state === "armed" ? "Listener recently active" : "Preparing listener") + " · last update " + time(listener.updatedAt)
      : "Open or reload your signed-in conversation list.";
    const receipt = status.lastReceipt;
    const resultText = receipt?.state === "model-error" && receipt.errorCase === "guardrailViolation"
      ? "Apple’s model declined this text. Nothing was copied."
      : (results[receipt?.state] || "The last request could not finish.");
    document.querySelector("#result").textContent = receipt
      ? (receipt.source === "synthetic-fixture" ? "Development test: " : "") + resultText + (receipt.receivedAt ? " " + time(receipt.receivedAt) : "")
      : "Waiting for a new verification message.";
    document.querySelector("#status").textContent = JSON.stringify(status, null, 2);
  } catch (_) {
    document.querySelector("#mode").textContent = "Extension unavailable. Refresh status or check Safari's extension settings.";
    document.querySelector("#model").textContent = "Unable to check";
    document.querySelector("#listener").textContent = "Unable to check";
    document.querySelector("#status").textContent = "Native connection unavailable.";
  }
}
document.querySelector("#refresh").addEventListener("click", () => refresh());
enabled.addEventListener("change", () => refresh({action: "setEnabled", enabled: enabled.checked}));
refresh();
