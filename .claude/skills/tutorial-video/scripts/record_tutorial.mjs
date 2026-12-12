import { createHash } from 'node:crypto';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { setTimeout as sleep } from 'node:timers/promises';
import { pathToFileURL } from 'node:url';

export const SITE = 'https://mushaf.ahmadjz.tech/';
const viewport = { width: 430, height: 932 };
const pauseBeforeAction = 850;
const pauseAfterAction = 350;
const pauseBeforePointer = 200;
const pauseAfterPointer = 450;
const longPressHold = 900;
const dragMovement = 1600;
const dragHold = 1200;
const namePattern = /^[a-z0-9][a-z0-9-]{0,99}\.mp4$/u;

export function markerStyle(type) {
  if (type === 'drag') return { size: 30, border: '3px solid #2563eb', fill: '#2563eb55' };
  return type === 'tap'
    ? { size: 26, border: '3px solid #ef4444', fill: '#ef44444a' }
    : { size: 36, border: '4px double #f59e0b', fill: '#f59e0b60' };
}

export function gestureMilliseconds(type) {
  const markerPauses = pauseBeforePointer + pauseAfterPointer;
  if (type === 'drag') return markerPauses + dragMovement + dragHold;
  return markerPauses + (type === 'tap' ? 0 : longPressHold);
}

function validRegion(region) {
  return region && [region.x, region.y, region.width, region.height].every(Number.isInteger)
    && region.x >= 0 && region.y >= 0 && region.width > 0 && region.height > 0
    && region.x + region.width <= viewport.width && region.y + region.height <= viewport.height;
}

function validateGestures(actions) {
  if (!Array.isArray(actions)) throw new Error('gestures must be an array');
  for (const action of actions) {
    if (!['tap', 'long-press', 'drag'].includes(action.type)) throw new Error('invalid gesture type');
    if (!validRegion({ ...action, width: 1, height: 1 })) throw new Error('invalid CSS coordinates');
    if (action.type === 'drag') {
      const { x, y, toX, toY } = action;
      if (!validRegion({ x: toX, y: toY, width: 1, height: 1 })) throw new Error('invalid CSS coordinates');
      if (x === toX && y === toY) throw new Error('zero-length drag');
    }
  }
}

function validText(value, limit) {
  return typeof value === 'string' && value.trim() && value.length <= limit && !/[٠-٩۰-۹]/u.test(value);
}

export function validateRun(run) {
  for (const field of Object.keys(run)) {
    if (!['file', 'title', 'description', 'setup', 'scenes'].includes(field)) {
      throw new Error(`unknown run field: ${field}`);
    }
  }
  if (typeof run.file !== 'string' || run.file.trim() !== run.file || !namePattern.test(run.file)) {
    throw new Error('invalid tutorial filename');
  }
  if (!validText(run.title, 160) || !validText(run.description, 600)) throw new Error('invalid title or description');
  // Telethon's HTML parser trims Python whitespace from the rendered caption.
  if (/^[\s\u001c-\u001f\u0085]|[\s\u001c-\u001f\u0085]$/u.test(run.title)) {
    throw new Error('title has leading or trailing whitespace');
  }
  validateGestures(run.setup ?? []);
  if (!Array.isArray(run.scenes) || !run.scenes.length) throw new Error('at least one scene is required');
  const baselines = new Map();
  let verifiesGesture = false;
  for (const scene of run.scenes) {
    if (!validText(scene.caption, 240)) throw new Error('invalid caption');
    if (!/(?=\p{Script_Extensions=Arabic})\p{Letter}/u.test(scene.caption)) {
      throw new Error('caption must contain Arabic letters');
    }
    const actions = scene.actions ?? [];
    validateGestures(actions);
    const minimum = actions.reduce((sum, action) => sum + gestureMilliseconds(action.type),
      pauseBeforeAction + pauseAfterAction);
    if (!Number.isFinite(scene.seconds) || scene.seconds * 1000 < minimum) throw new Error('scene too short');
    const check = scene.check;
    if (!check) continue;
    if (!validRegion(check.region)) throw new Error('invalid check region');
    if (!check.save && !check.matches && !check.differsFrom) throw new Error('missing baseline check');
    const clip = [check.region.x, check.region.y, check.region.width, check.region.height].join(',');
    for (const key of [check.matches, check.differsFrom].filter(Boolean)) {
      if (baselines.get(key) !== clip) throw new Error('expected baseline in the same region');
    }
    if (actions.length && check.differsFrom) verifiesGesture = true;
    if (check.save) {
      if (baselines.has(check.save)) throw new Error('duplicate baseline');
      baselines.set(check.save, clip);
    }
  }
  if (!verifiesGesture) throw new Error('one gesture must verify a screen change');
}

export function concatFrames(frames, end) {
  let list = '';
  for (const [index, frame] of frames.entries()) {
    const next = frames[index + 1]?.time ?? end;
    list += `file '${frame.file}'\nduration ${Math.max(1, next - frame.time) / 1000}\n`;
  }
  return `${list}file '${frames.at(-1).file}'\n`;
}

async function releaseAt(page) {
  return page.evaluate(async () => {
    const response = await fetch('/version.json', { cache: 'no-store', redirect: 'error' });
    if (!response.ok) throw new Error('cannot read live release version');
    const { app_name, version, build_number } = await response.json();
    if (typeof app_name !== 'string' || typeof version !== 'string' || typeof build_number !== 'string') {
      throw new Error('invalid live release version');
    }
    return { app_name, version, build_number };
  });
}

export async function assertSignedOut(page) {
  const timeout = 10_000;
  await page.locator('flt-semantics-placeholder').evaluate(element => element.click(), undefined, { timeout });
  const menu = page.getByRole('button', { name: 'القائمة', exact: true });
  const openedBar = !await menu.isVisible();
  // A tap in the blank page margin toggles the reader toolbar.
  if (openedBar) await page.mouse.click(24, 73);
  await menu.click({ timeout });
  await page.getByLabel('الإعدادات', { exact: true }).click({ timeout });
  const guest = page.getByRole('button', { name: /لم تسجل الدخول · المزامنة متوقفة/u });
  await guest.waitFor({ state: 'visible', timeout });
  // Dispatch the accessibility action when the reader's semantics layer overlaps the back button.
  await page.getByRole('button', { name: 'رجوع', exact: true }).dispatchEvent('click', {}, { timeout });
  await guest.waitFor({ state: 'hidden', timeout });
  await sleep(350);
  if (openedBar && await menu.isVisible()) await page.mouse.click(24, 73);
  return true;
}

async function record(run, directory) {
  validateRun(run);
  const { chromium } = await import('playwright');
  const proxy = process.env.HTTPS_PROXY ?? process.env.https_proxy;
  const browser = await chromium.launch({ channel: 'chromium', ...(proxy && { proxy: { server: proxy } }) });
  try {
    const context = await browser.newContext({ viewport, deviceScaleFactor: 2, locale: 'ar',
      serviceWorkers: 'block' });
    // The guest walkthrough may change local browser state only.
    await context.route('**/*', route =>
      ['GET', 'HEAD'].includes(route.request().method()) ? route.continue() : route.abort());
    const page = await context.newPage();
    const firstFrame = page.waitForEvent('console', {
      predicate: message => message.text().startsWith('READER_FIRST_FRAME '), timeout: 120_000,
    });
    // The first Flutter frame can still be WebShell's loading indicator.
    const readerData = page.waitForResponse(response =>
      response.url() === new URL('assets/assets/mutashabihat/mutashabihat.json', SITE).href,
    { timeout: 180_000 });
    void firstFrame.catch(() => {});
    void readerData.catch(() => {});
    const response = await page.goto(SITE, { waitUntil: 'domcontentloaded', timeout: 45_000 });
    if (!response?.ok() || page.url() !== SITE) throw new Error('live reader URL did not load');
    const release = await releaseAt(page);
    await firstFrame;
    const data = await readerData;
    if (!data.ok() || await data.finished()) throw new Error('live reader data did not load');
    const view = page.locator('flutter-view').first();
    await view.waitFor({ state: 'visible', timeout: 95_000 });
    await page.evaluate(() => document.fonts.ready.then(() => undefined));
    await sleep(3500);
    const signedOut = await assertSignedOut(page);
    for (const action of run.setup ?? []) {
      await perform(page, action);
      await sleep(400);
    }
    await overlays(page);
    const frames = [];
    const checks = [];
    const baselines = new Map();
    const t0 = performance.now();
    let running = true;
    const capture = (async () => {
      while (running) {
        const start = performance.now();
        const file = `frame-${String(frames.length).padStart(6, '0')}.png`;
        await page.screenshot({ path: join(directory, file) });
        frames.push({ file, time: Math.round(start - t0) });
        await sleep(Math.max(1, 125 - (performance.now() - start)));
      }
    })();
    // Observe background failures immediately and also surface them before encoding.
    void capture.catch(() => {});
    let end;
    try {
      for (const [index, scene] of run.scenes.entries()) {
        const start = performance.now();
        await page.locator('#mushaf-tutorial-card').evaluate((element, caption) => {
          element.textContent = caption;
        }, scene.caption);
        await sleep(pauseBeforeAction);
        for (const action of scene.actions ?? []) await perform(page, action, true);
        await sleep(pauseAfterAction);
        if (scene.check) {
          const { region, save, matches, differsFrom } = scene.check;
          const frame = await page.screenshot({ clip: region });
          const digest = createHash('sha256').update(frame).digest('hex');
          if ((matches && baselines.get(matches) !== digest)
              || (differsFrom && baselines.get(differsFrom) === digest)) {
            throw new Error(`screen check failed for scene ${index + 1}`);
          }
          if (save) baselines.set(save, digest);
          checks.push({ scene: index + 1, save, matches, differsFrom });
        }
        await sleep(Math.max(0, scene.seconds * 1000 - (performance.now() - start)));
      }
      end = Math.round(performance.now() - t0);
    } finally {
      running = false;
      await capture;
    }
    if (page.url() !== SITE || JSON.stringify(await releaseAt(page)) !== JSON.stringify(release)) {
      throw new Error('live website or release changed during capture');
    }
    await writeFile(join(directory, 'frames.txt'), concatFrames(frames, end));
    await writeFile(join(directory, 'capture.json'), JSON.stringify({
      source: SITE, release, recordedAt: new Date().toISOString(), signedOut,
      frames: frames.length, durationMs: end, checks,
    }, null, 2) + '\n');
  } finally {
    await browser.close();
  }
}

async function overlays(page) {
  await page.evaluate(() => {
    const card = document.createElement('div');
    card.id = 'mushaf-tutorial-card';
    card.dir = 'rtl';
    card.style.cssText = 'position:fixed;z-index:2147483647;pointer-events:none;left:12px;right:12px;top:76px;'
      + 'padding:13px 15px;border:2px solid #9cc9fa;border-radius:14px;color:#fff;'
      + 'background:#11223cf5;text-align:right;font:700 22px/1.5 system-ui,sans-serif;'
      + 'box-shadow:0 6px 20px #0002;min-height:32px;';
    document.body.append(card);
    const marker = document.createElement('div');
    marker.id = 'mushaf-tutorial-marker';
    marker.style.cssText = 'display:none;position:fixed;z-index:2147483647;pointer-events:none;'
      + 'border-radius:50%;transform:translate(-50%,-50%);box-sizing:border-box;';
    document.body.append(marker);
  });
}

async function perform(page, { type, x, y, toX, toY }, showMarker = false) {
  const marker = page.locator('#mushaf-tutorial-marker');
  if (showMarker) {
    await marker.evaluate((element, { x, y, style }) => {
      Object.assign(element.style, {
        display: 'block', left: `${x}px`, top: `${y}px`, width: `${style.size}px`,
        height: `${style.size}px`, border: style.border, background: style.fill,
      });
    }, { x, y, style: markerStyle(type) });
  }
  await sleep(pauseBeforePointer);
  if (type === 'tap') {
    await page.mouse.click(x, y);
  } else {
    await page.mouse.move(x, y);
    await page.mouse.down();
    if (type === 'drag') {
      const steps = 32;
      const start = performance.now();
      for (let step = 1; step <= steps; step++) {
        const progress = step / steps;
        await sleep(Math.max(0, start + dragMovement * progress - performance.now()));
        const pointer = { x: x + (toX - x) * progress, y: y + (toY - y) * progress };
        await page.mouse.move(pointer.x, pointer.y);
        if (showMarker) {
          await marker.evaluate((element, { x, y }) => {
            element.style.left = `${x}px`;
            element.style.top = `${y}px`;
          }, pointer);
        }
      }
      await sleep(dragHold);
    } else {
      await sleep(longPressHold);
    }
    await page.mouse.up();
  }
  await sleep(pauseAfterPointer);
  if (showMarker) await marker.evaluate(element => { element.style.display = 'none'; });
  await page.mouse.move(1, 1);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    const [, , config, output] = process.argv;
    const run = JSON.parse(await readFile(config, 'utf8'));
    validateRun(run);
    await mkdir(output);
    await record(run, output);
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  }
}
