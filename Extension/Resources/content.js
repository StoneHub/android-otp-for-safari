(() => {
  const isFixture = location.href === browser.runtime.getURL("fixture.html") && document.documentElement.hasAttribute("data-otp-fixture");
  const selector = isFixture ? ".text-msg" : ".snippet-text, [data-e2e-conversation-snippet], mws-conversation-list-item .text-content";
  const previous = new WeakMap();
  const seen = new Set();
  const stats = {state: "baselining", previewElements: 0, changes: 0, candidates: 0, backgroundChanges: 0, recoveries: 0, staleRebaselines: 0};
  const staleGapMS = 90000;
  let lastScanAt = Date.now();
  let ready = false, timer;
  let enabled = false;
  browser.storage.local.get({automaticCopyEnabled: true}).then(settings => {
    scan(true);
    enabled = settings.automaticCopyEnabled !== false;
  }).catch(() => {});
  browser.storage.onChanged.addListener((changes, area) => {
    if (area === "local" && changes.automaticCopyEnabled) {
      // Never replay a preview that arrived while paused, even if its mutation
      // callback was suspended or has not run before the resume notification.
      scan(true);
      enabled = changes.automaticCopyEnabled.newValue !== false;
    }
  });
  function fingerprint(text) {
    let h = 2166136261;
    for (const c of text) h = Math.imul(h ^ c.charCodeAt(0), 16777619);
    return h >>> 0;
  }
  function report() {
    if (!isFixture) browser.runtime.sendMessage({action: "listenerStatus", status: {...stats}}).catch(() => {});
  }
  function scan(baseline = false) {
    const now = Date.now();
    if (now - lastScanAt >= staleGapMS) {
      baseline = true;
      stats.staleRebaselines++;
    }
    lastScanAt = now;
    const elements = document.querySelectorAll(selector);
    stats.previewElements = elements.length;
    for (const element of elements) {
      const text = element.textContent.trim().slice(0, 4096);
      if (!text) continue;
      const key = fingerprint(text), before = previous.get(element);
      previous.set(element, key);
      if (before === key || seen.has(key)) continue;
      seen.add(key);
      if (seen.size > 512) seen.delete(seen.values().next().value);
      if (baseline || !ready || !enabled || /^you\s*:/i.test(text)) continue;
      // Known preview changed, or a newly inserted unread row. Newly loaded old rows are suppressed.
      const unread = element.closest('.unread, [data-e2e-is-unread="true"], [aria-label*="Unread"]');
      if (!isFixture && before === undefined && !unread) continue;
      stats.changes++;
      if (document.hidden) stats.backgroundChanges++;
      // Keep the authentication cues in sync with OTPPolicy. Apple FM still selects
      // the code; bare numbers and generic “code” must not trigger extraction.
      const authentication = /\b(?:otp|2fa|two[ -]factor|one[ -]time(?:[ -](?:password|passcode|code))?|(?:verification|authentication|security|login|log[ -]?in|sign[ -]?in)\s+(?:code|pin|passcode)|(?:code|pin|passcode)\s+(?:for|to)\s+(?:your\s+)?(?:login|log[ -]?in|sign[ -]?in|verify|authenticate))\b/i;
      const tokens = text.match(/(?<![A-Za-z0-9])[A-Za-z0-9]{4,10}(?![A-Za-z0-9])/g) || [];
      const loginCode = /\b(?:login|log[ -]?in|sign[ -]?in|authenticate)\b/i.test(text) && /\b(?:code|pin|passcode)\b/i.test(text);
      if ((!authentication.test(text) && !loginCode) || !tokens.some(token => /[0-9]/.test(token))) continue;
      stats.candidates++;
      browser.runtime.sendMessage({action: "extractAndCopy", text, backgroundTab: document.hidden})
        .then(receipt => { if (isFixture) document.querySelector("#result").textContent = JSON.stringify(receipt, null, 2); })
        .catch(() => {});
    }
    report();
  }
  scan(true);
  const observer = new MutationObserver(() => {
    clearTimeout(timer);
    timer = setTimeout(() => scan(), 180);
  });
  observer.observe(document.documentElement, {childList: true, characterData: true, subtree: true});
  setTimeout(() => { scan(true); ready = true; stats.state = "armed"; report(); }, isFixture ? 100 : 3000);
  function recover(baseline = false) {
    clearTimeout(timer);
    stats.recoveries++;
    scan(baseline);
  }
  document.addEventListener("visibilitychange", () => recover());
  window.addEventListener("focus", () => recover());
  window.addEventListener("pageshow", event => recover(event.persisted === true));
  // This is reconciliation while Safari schedules this page, not a keepalive:
  // suspended JavaScript cannot detect or copy a message until Safari resumes it.
  setInterval(() => scan(), 15000);
})();
