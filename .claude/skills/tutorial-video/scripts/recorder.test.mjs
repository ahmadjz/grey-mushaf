import assert from 'node:assert/strict';
import test from 'node:test';
import { SITE, validateRun, gestureMilliseconds, markerStyle, concatFrames,
  assertSignedOut } from './record_tutorial.mjs';

const region = { x: 215, y: 386, width: 40, height: 28 };
const drag = { type: 'drag', x: 429, y: 931, toX: 0, toY: 931 };
const run = {
  file: 'reveal-proof.mp4', title: 'إظهار كلمة', description: 'اضغط مطولًا لإظهارها.',
  setup: [{ type: 'tap', x: 26, y: 905 }],
  scenes: [
    { caption: 'الكلمة الرمادية', seconds: 3, check: { save: 'before', region } },
    { caption: 'اضغط مطولًا لإظهار الكلمة', seconds: 5, actions: [
      { type: 'long-press', x: 230, y: 400 },
    ], check: { differsFrom: 'before', region } },
  ],
};

test('only the live released app can be recorded', () => {
  assert.equal(SITE, 'https://mushaf.ahmadjz.tech/');
  assert.doesNotThrow(() => validateRun(run));
  for (const [field, value] of Object.entries({
    commit: 'unreleased', url: 'http://localhost:8000/', release: { commit: 'unreleased' },
  })) {
    assert.throws(() => validateRun({ ...run, [field]: value }), /unknown run field/);
  }
});

test('cards contain Arabic letters and the title has no surrounding whitespace', () => {
  for (const caption of ['Long press to reveal', '، 12']) {
    const scenes = run.scenes.map((scene, index) => index ? scene : { ...scene, caption });
    assert.throws(() => validateRun({ ...run, scenes }), /caption must contain Arabic/);
  }
  for (const title of [` ${run.title}`, `${run.title}\n`]) {
    assert.throws(() => validateRun({ ...run, title }), /title has leading or trailing whitespace/);
  }
});

test('capture requires the guest account status in app settings', async () => {
  const seen = [];
  const control = label => ({
    isVisible: async () => true,
    click: async () => seen.push(label),
    waitFor: async () => {
      seen.push(label);
      throw new Error('guest status is missing');
    },
  });
  const page = {
    locator: () => ({ evaluate: async () => {} }),
    mouse: { click: async () => {} },
    getByLabel: control,
    getByRole: (role, { name }) => {
      assert.equal(role, 'button');
      return control(name);
    },
  };
  await assert.rejects(assertSignedOut(page), /guest status is missing/);
  assert.deepEqual(seen, ['القائمة', 'الإعدادات', /لم تسجل الدخول · المزامنة متوقفة/u]);
});

test('gesture and screen checks use bounded CSS coordinates and known baselines', () => {
  const scene = run.scenes[1];
  assert.throws(() => validateRun({ ...run, scenes: [run.scenes[0]] }), /screen change/);
  assert.throws(() => validateRun({ ...run, setup: [{ type: 'tap', x: 430, y: 905 }] }), /coordinates/);
  assert.throws(() => validateRun({ ...run, scenes: [{
    ...scene, check: { ...scene.check, save: undefined, differsFrom: 'unknown' },
  }] }), /baseline/);
  assert.throws(() => validateRun({ ...run, scenes: [{ ...scene, seconds: 1 }] }), /too short/);
  assert.equal(gestureMilliseconds('tap'), 650);
  assert.equal(gestureMilliseconds('long-press'), 1550);
  assert.notDeepEqual(markerStyle('tap'), markerStyle('long-press'));
});

test('drag is accepted in setup and scene actions', () => {
  assert.doesNotThrow(() => validateRun({
    ...run,
    setup: [drag],
    scenes: [run.scenes[0], { ...run.scenes[1], actions: [drag] }],
  }));
});

test('drag requires two different points within the CSS viewport', () => {
  for (const changes of [
    { x: 430 }, { y: -1 }, { toX: undefined }, { toY: undefined },
    { toX: -1 }, { toX: 430 }, { toY: -1 }, { toY: 932 },
    { toX: 0.5 }, { toY: '931' },
  ]) {
    assert.throws(() => validateRun({ ...run, setup: [{ ...drag, ...changes }] }), /coordinates/);
  }
  assert.throws(() => validateRun({
    ...run, setup: [{ ...drag, toX: drag.x, toY: drag.y }],
  }), /zero-length/);
});

test('drag duration includes movement, hold, and marker pauses in the scene minimum', () => {
  assert.equal(gestureMilliseconds('drag'), 3450);
  const scene = { ...run.scenes[1], actions: [drag], seconds: 4.65 };
  assert.doesNotThrow(() => validateRun({ ...run, scenes: [run.scenes[0], scene] }));
  scene.seconds = 4.649;
  assert.throws(() => validateRun({ ...run, scenes: [run.scenes[0], scene] }), /too short/);
});

test('drag has a distinct marker', () => {
  assert.notDeepEqual(markerStyle('drag'), markerStyle('tap'));
  assert.notDeepEqual(markerStyle('drag'), markerStyle('long-press'));
});

test('frame concat preserves sample timestamps, including the final frame', () => {
  assert.equal(concatFrames([{ file: 'one.png', time: 40 }, { file: 'two.png', time: 169 }], 300),
    "file 'one.png'\nduration 0.129\nfile 'two.png'\nduration 0.131\nfile 'two.png'\n");
});
