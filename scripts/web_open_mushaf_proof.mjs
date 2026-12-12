// Build app/build/web and app/build/web-open-proof with --no-web-resources-cdn.
// Both builds use SYNC_URL=http://127.0.0.1:18743. Localhost only.
import assert from 'node:assert/strict';
import { spawn, execFileSync } from 'node:child_process';
import { once } from 'node:events';
import fs from 'node:fs';
import net from 'node:net';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const shots = path.join(root, 'docs/runs/shots');
const run = fs.mkdtempSync(path.join(shots, 'web-open-browser-'));
const profile = path.join(run, 'chrome-profile');
const web = path.join(run, 'web');
const origin = 'http://127.0.0.1:18743';
const summary = { origin, run, phases: [], identifiers: [], cleanup: [] };
const pbBin = process.env.PB_BIN || path.join(shots, 'invite-tools/pocketbase');
const password = 'proof-password-123';
let adminToken, accountA, accountB;
async function api(method, endpoint, body, token = adminToken) {
  const response = await fetch(origin + endpoint, { method,
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: token } : {}) },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  assert(response.ok, `${method} ${endpoint}: ${response.status}`);
  return response.status === 204 ? null : response.json();
}
async function records(collection) {
  return (await api('GET', `/api/collections/${collection}/records?perPage=500`)).items;
}
async function assertMerged() {
  const words = await records('word_actions');
  assert(words.some(r => r.user === accountA && r.word === 'qul-v4-hafs:1:1:1' && r.black && r.counted), 'real guest reveal uploaded');
  assert(words.some(r => r.user === accountA && r.word === 'qul-v4-hafs:1:2:1' && r.black), 'existing server reveal retained');
  const marks = await records('mark_actions');
  assert(marks.some(r => r.user === accountA && r.word === 'qul-v4-hafs:1:1:1' && r.style === 'doubleLine' && r.color === 'red'), 'real guest mark uploaded');
  assert(marks.some(r => r.user === accountA && r.word === 'qul-v4-hafs:1:2:1' && r.style === 'circle'), 'existing server mark retained');
  const bookmarks = await records('bookmark_actions');
  assert(bookmarks.some(r => r.user === accountA && r.page === 1 && r.saved));
  assert(bookmarks.some(r => r.user === accountA && r.page === 51 && r.saved));
  return { words: words.length, marks: marks.length, bookmarks: bookmarks.length };
}
const pause = ms => new Promise(resolve => setTimeout(resolve, ms));
const logFile = name => fs.openSync(path.join(run, name), 'a');
let pocketbase, chrome;

async function until(check, label, timeout = 90000) {
  const end = Date.now() + timeout;
  while (Date.now() < end) {
    const result = await check();
    if (result) return result;
    await pause(250);
  }
  throw new Error(`Timed out: ${label}`);
}
async function stop(process) {
  if (!process || process.exitCode !== null || process.signalCode !== null) return;
  process.kill('SIGTERM');
  await Promise.race([once(process, 'exit'), pause(5000)]);
  if (process.exitCode === null && process.signalCode === null) {
    process.kill('SIGKILL');
    await once(process, 'exit');
  }
}
async function connection(url) {
  const ws = new WebSocket(url);
  await new Promise((resolve, reject) => {
    ws.addEventListener('open', resolve, { once: true });
    ws.addEventListener('error', reject, { once: true });
  });
  let id = 0;
  const pending = new Map(), listeners = [];
  ws.addEventListener('message', event => {
    const message = JSON.parse(event.data);
    if (message.id) {
      const task = pending.get(message.id);
      if (!task) return;
      pending.delete(message.id);
      if (message.error) task.reject(new Error(JSON.stringify(message.error)));
      else task.resolve(message.result);
    } else for (const listener of listeners) listener(message);
  });
  return {
    on: listener => listeners.push(listener),
    call(method, params = {}) {
      return new Promise((resolve, reject) => {
        const request = ++id;
        pending.set(request, { resolve, reject });
        ws.send(JSON.stringify({ id: request, method, params }));
      });
    },
    close: () => ws.close(),
  };
}
function stage(build) {
  execFileSync('rsync', ['-a', '--delete', '--delete-excluded', '--no-links',
    '--exclude', '/assets/assets', `${build}/`, `${web}/public/`]);
}
async function launch(phase) {
  const activePort = path.join(profile, 'DevToolsActivePort');
  fs.rmSync(activePort, { force: true });
  const fd = logFile(`chrome-${phase}.log`);
  chrome = spawn(process.env.CHROME_EXECUTABLE || '/usr/bin/google-chrome', [
    '--headless=new', '--no-sandbox', '--disable-dev-shm-usage',
    '--enable-unsafe-swiftshader', '--use-angle=swiftshader', '--window-size=1100,900',
    '--no-first-run', '--no-default-browser-check', '--disable-background-networking',
    '--disable-extensions', '--disable-component-update', '--remote-debugging-port=0',
    `--user-data-dir=${profile}`, 'about:blank',
  ], { stdio: ['ignore', fd, fd] });
  const pid = chrome.pid;
  await until(() => fs.existsSync(activePort), 'Chrome debug port', 15000);
  const port = fs.readFileSync(activePort, 'utf8').split('\n')[0];
  const pages = await (await fetch(`http://127.0.0.1:${port}/json/list`)).json();
  const cdp = await connection(pages.find(page => page.type === 'page').webSocketDebuggerUrl);
  const responses = [], requests = [], consoleMessages = [];
  cdp.on(message => {
    if (message.method === 'Network.responseReceived') responses.push(message.params.response);
    if (message.method === 'Network.requestWillBeSent') requests.push(message.params.request.url);
    if (message.method === 'Runtime.consoleAPICalled') consoleMessages.push(message.params.args.map(a => a.value ?? '').join(' '));
  });
  await cdp.call('Network.enable');
  await cdp.call('Runtime.enable');
  await cdp.call('Page.enable');
  await cdp.call('Page.navigate', { url: `${origin}/?phase=${phase}&accountA=${accountA}&accountB=${accountB}` });
  try {
    if (phase === 'production') {
      await until(() => responses.some(r => r.url.endsWith('/assets/assets/mushaf/1.json') && r.status === 200)
        && responses.some(r => r.url.endsWith('/assets/assets/mushaf/p1.ttf') && r.status === 200)
        && consoleMessages.some(m => m.includes('READER_FIRST_FRAME')), 'production reader');
      await pause(1500);
      if (process.env.PROOF_SCREENSHOT !== '0') {
        const screenshot = await cdp.call('Page.captureScreenshot', { format: 'png' });
        fs.writeFileSync(path.join(run, 'production.png'), Buffer.from(screenshot.data, 'base64'));
      }
      assert(!requests.some(url => url.includes('/api/mushaf/session')));
      assert(!requests.some(url => url.includes('/api/collections/')));
      const response = await fetch(`${origin}/assets/assets/mushaf/1.json`);
      assert.equal(response.status, 200);
      assert.match(response.headers.get('cache-control'), /private.*no-store/);
      return { phase, pid, ok: true, assertions: [
        'production main opens reader with no cookies',
        'page JSON and font served anonymously with no-store',
        'no session or collection requests before sign-in',
      ], screenshot: process.env.PROOF_SCREENSHOT === '0' ? undefined : path.join(run, 'production.png') };
    }
    const result = await until(async () => {
      const response = await cdp.call('Runtime.evaluate', { expression: 'globalThis.webOpenProof', returnByValue: true });
      return response.result?.value && JSON.parse(response.result.value);
    }, `${phase} assertions`);
    fs.writeFileSync(path.join(run, `${phase}.json`), JSON.stringify(result, null, 2));
    assert.equal(result.ok, true, `${phase}: ${result.error}`);
    assert(!requests.some(url => url.includes('/api/mushaf/session')), 'no legacy session calls');
    if (phase === 'guest') assert(!requests.some(url => url.includes('/api/collections/')), 'guest makes no collection requests');
    return { ...result, pid };
  } finally {
    fs.writeFileSync(path.join(run, `${phase}-console.log`), consoleMessages.join('\n'));
    fs.writeFileSync(path.join(run, `${phase}-network.json`), JSON.stringify(responses.map(r => ({ url: r.url, status: r.status })), null, 2));
    cdp.close();
    await stop(chrome);
    chrome = null;
  }
}
try {
  const probe = net.createServer();
  await new Promise((resolve, reject) => {
    probe.once('error', reject);
    probe.listen(18743, '127.0.0.1', resolve);
  });
  await new Promise(resolve => probe.close(resolve));
  fs.mkdirSync(path.join(web, 'public'), { recursive: true });
  fs.cpSync(path.join(root, 'app/build/web/assets/assets'), path.join(web, 'private'), { recursive: true });
  stage(path.join(root, 'app/build/web'));
  const fd = logFile('pocketbase.log');
  execFileSync(pbBin, ['migrate', 'up', `--dir=${run}/pb_data`, `--migrationsDir=${root}/server/pb_migrations`, `--hooksDir=${root}/server/pb_hooks`], { stdio: ['ignore', fd, fd] });
  execFileSync(pbBin, ['superuser', 'upsert', 'web-proof-admin@test.local', password, `--dir=${run}/pb_data`], { stdio: ['ignore', fd, fd] });
  pocketbase = spawn(pbBin, [
    'serve', '--http=127.0.0.1:18743', `--dir=${run}/pb_data`,
    `--migrationsDir=${root}/server/pb_migrations`, `--hooksDir=${root}/server/pb_hooks`,
  ], { env: { ...process.env, MUSHAF_WEB_DIR: web }, stdio: ['ignore', fd, fd] });
  await until(async () => {
    try { return (await fetch(`${origin}/api/health`)).ok; } catch { return false; }
  }, 'local PocketBase', 15000);
  const admin = await api('POST', '/api/collections/_superusers/auth-with-password', {
    identity: 'web-proof-admin@test.local', password,
  }, null);
  adminToken = admin.token;
  summary.identifiers.push({ collection: '_superusers', id: admin.record.id, token: 'admin auth token (memory only)' });
  await api('PATCH', '/api/settings', { rateLimits: { enabled: false } });
  for (const name of ['a', 'b']) {
    const user = await api('POST', '/api/collections/users/records', {
      email: `web-proof-${name}@test.local`, password, passwordConfirm: password, verified: true,
    });
    summary.identifiers.push({ collection: 'users', id: user.id });
    if (name === 'a') accountA = user.id;
    else accountB = user.id;
  }
  for (const [collection, fields] of [
    ['word_actions', { word: 'qul-v4-hafs:1:2:1', black: true, counted: true }],
    ['mark_actions', { word: 'qul-v4-hafs:1:2:1', kind: 'shape', style: 'circle', color: 'green' }],
    ['bookmark_actions', { page: 51, saved: true }],
  ]) {
    await api('POST', `/api/collections/${collection}/records`, {
      user: accountA, uuid: crypto.randomUUID(), device: crypto.randomUUID(), created_at: 1000, ...fields,
    });
  }
  summary.phases.push(await launch('production'));
  stage(path.join(root, 'app/build/web-open-proof'));
  for (const phase of ['guest', 'bind', 'signedout', 'cleanup']) {
    summary.phases.push(await launch(phase));
    if (phase === 'guest') {
      assert.equal((await records('word_actions')).length, 1, 'guest makes no writes');
      assert.equal((await records('mark_actions')).length, 1, 'guest makes no mark writes');
    }
    if (phase === 'bind' || phase === 'signedout') {
      summary.identifiers.push({ token: 'users auth token (browser local store)', account: accountA, phase });
    }
    if (phase === 'signedout') summary.identifiers.push({ token: 'refused account auth token (memory only)', account: accountB, phase });
    if (phase === 'bind') summary.serverMerge = await assertMerged();
    if (phase === 'signedout') assert.deepEqual(await assertMerged(), summary.serverMerge, 'repeated sync is idempotent');
    console.log(`PASS ${phase}: separate Chrome pid=${summary.phases.at(-1).pid}`);
  }
  assert.equal(new Set(summary.phases.map(p => p.pid)).size, 5);
  summary.ok = true;
} catch (error) {
  summary.ok = false;
  summary.error = String(error);
  console.error(summary.error);
  process.exitCode = 1;
} finally {
  await stop(chrome);
  if (pocketbase && adminToken) {
    for (const collection of ['word_actions', 'mark_actions', 'bookmark_actions', 'plan_actions', 'day_log_actions']) {
      try {
        for (const record of await records(collection)) {
          summary.identifiers.push({ collection, id: record.id, uuid: record.uuid });
        }
      } catch (error) { summary.cleanup.push(`identifier audit failed: ${error}`); }
    }
  }
  await stop(pocketbase);
  for (const name of ['chrome-profile', 'pb_data', 'web']) {
    fs.rmSync(path.join(run, name), { recursive: true, force: true });
    summary.cleanup.push(`${name} removed`);
  }
  fs.writeFileSync(path.join(shots, 'web-open-browser-summary.json'), JSON.stringify(summary, null, 2));
  console.log(`Evidence: ${path.join(shots, 'web-open-browser-summary.json')}`);
}
