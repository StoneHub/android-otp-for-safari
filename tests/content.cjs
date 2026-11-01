const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');

async function harness() {
  let now = 1000000, next = 0, mutation, storageListener, observed;
  const tasks = new Map(), events = {}, windowEvents = {}, sent = [];
  const row = {textContent: 'Existing fictional preview 001111', closest: () => true};
  const root = {hasAttribute: () => false};
  const document = {documentElement: root, hidden: true, querySelectorAll: () => [row], addEventListener: (n, f) => events[n] = f};
  function schedule(fn, delay, repeat = false) { const id = ++next; tasks.set(id, {fn, at: now + delay, delay, repeat}); return id; }
  const browser = {
    storage: {local: {get: async () => ({automaticCopyEnabled: true})}, onChanged: {addListener: f => storageListener = f}},
    runtime: {getURL: p => 'safari-web-extension://fictional/' + p, sendMessage: async message => { sent.push(message); return {state: 'copied'}; }}
  };
  class Clock extends Date { static now() { return now; } }
  vm.runInNewContext(fs.readFileSync('Extension/Resources/content.js', 'utf8'), {
    browser, document, location: {href: 'https://messages.google.com/web/conversations'},
    window: {addEventListener: (n, f) => windowEvents[n] = f}, Date: Clock,
    MutationObserver: class { constructor(fn) { mutation = fn; } observe(target) { observed = target; } },
    setTimeout: (f, d) => schedule(f, d), clearTimeout: id => tasks.delete(id), setInterval: (f, d) => schedule(f, d, true)
  });
  await Promise.resolve();
  function advance(ms) {
    const end = now + ms;
    for (;;) {
      const entry = [...tasks].filter(([, t]) => t.at <= end).sort((a, b) => a[1].at - b[1].at)[0];
      if (!entry) break;
      const [id, task] = entry; now = Math.max(now, task.at);
      tasks.delete(id);
      if (task.repeat) tasks.set(id, {...task, at: now + task.delay});
      task.fn();
    }
    now = end;
  }
  advance(3000);
  assert.equal(observed, root, 'observe the stable root across body replacements');
  return {row, sent, advance, mutate: () => mutation(), jump: ms => { now += ms; },
    event: n => (events[n] || windowEvents[n])({persisted: n === 'pageshow'}),
    enabled: value => storageListener({automaticCopyEnabled: {newValue: value}}, 'local'),
    copies: () => sent.filter(m => m.action === 'extractAndCopy')};
}

(async () => {
  const live = await harness();
  assert.equal(live.copies().length, 0, 'startup does not replay old previews');
  live.row.textContent = 'Fictional new verification code 002222';
  live.mutate(); live.advance(180);
  assert.equal(live.copies().length, 1, 'ordinary new preview still reaches extraction');
  live.row.textContent = 'Fictional wake verification code 003333';
  live.event('visibilitychange');
  assert.equal(live.copies().length, 2, 'short-gap wake reconciles a pending mutation');
  live.mutate(); live.advance(180);
  assert.equal(live.copies().length, 2, 'wake does not duplicate pending mutation');

  const filtered = await harness();
  for (const text of ['12345', '2025550123', 'Billing ZIP code: 12345',
    'Verify your phone number: 2025550123', 'Order number 583204',
    'Your pickup code is 583204', 'Coupon code SAVE20', 'Your code is 583204',
    'You: Login verification code: 824196']) {
    filtered.row.textContent = text; filtered.mutate(); filtered.advance(180);
  }
  assert.equal(filtered.copies().length, 0, 'ordinary numbers and outgoing previews never reach the model');
  filtered.row.textContent = 'Example sign-in code: A4B9Z2'; filtered.mutate(); filtered.advance(180);
  assert.equal(filtered.copies().length, 1, 'explicit alphanumeric authentication code reaches the model');

  const stale = await harness();
  stale.jump(90001);
  stale.row.textContent = 'Fictional expired verification code 004444';
  stale.event('focus');
  assert.equal(stale.copies().length, 0, 'long-gap wake baselines rather than copies expired previews');
  assert.equal(stale.sent.at(-1).status.staleRebaselines, 1);
  stale.row.textContent = 'Fictional fresh verification code 005555'; stale.mutate(); stale.advance(180);
  assert.equal(stale.copies().length, 1, 'listening resumes for fresh changes');

  const paused = await harness();
  paused.enabled(false);
  paused.row.textContent = 'Fictional paused verification code 006666';
  paused.enabled(true); paused.mutate(); paused.advance(180);
  assert.equal(paused.copies().length, 0, 'resume baselines a paused preview before deferred mutations');
  paused.row.textContent = 'Fictional later verification code 007777'; paused.mutate(); paused.advance(180);
  assert.equal(paused.copies().length, 1);

  const cached = await harness();
  cached.row.textContent = 'Fictional restored old verification code 008888'; cached.event('pageshow');
  assert.equal(cached.copies().length, 0, 'bfcache restores baseline old previews');
  const reports = cached.sent.length; cached.advance(15000);
  assert.ok(cached.sent.length > reports, 'heartbeat refreshes metadata while scheduled');
  console.log('PASS content startup, short wake, suspension gap, pause/resume, bfcache, heartbeat and observer root');
})().catch(error => { console.error(error); process.exitCode = 1; });
