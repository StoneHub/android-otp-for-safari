(() => {
  const isFixture = location.href === browser.runtime.getURL("fixture.html") && document.documentElement.hasAttribute("data-otp-fixture");
  const selector = isFixture ? ".text-msg" : ".snippet-text, [data-e2e-conversation-snippet], mws-conversation-list-item .text-content";
  const previous = new WeakMap();
  const seen = new Set();
  const stats = {state: "baselining", previewElements: 0, changes: 0, candidates: 0, backgroundChanges: 0};
  let ready = false, timer;
  let enabled = true;
  browser.storage.local.get({automaticCopyEnabled: true}).then(settings => {
    enabled = settings.automaticCopyEnabled;
  });
  browser.storage.onChanged.addListener((changes, area) => {
    if (area === "local" && changes.automaticCopyEnabled) enabled = changes.automaticCopyEnabled.newValue !== false;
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
      // This only avoids invoking the model for text with no possible code; Apple FM selects the code.
      if (!/(?<![A-Za-z0-9])[A-Za-z0-9]{4,10}(?![A-Za-z0-9])/.test(text) || !/\d/.test(text)) continue;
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
  observer.observe(document.body, {childList: true, characterData: true, subtree: true});
  setTimeout(() => { scan(true); ready = true; stats.state = "armed"; report(); }, isFixture ? 100 : 3000);
  document.addEventListener("visibilitychange", report);
})();
