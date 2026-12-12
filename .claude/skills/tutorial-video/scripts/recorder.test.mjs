import assert from 'node:assert/strict';
import test from 'node:test';
import { SITE, validateRun, gestureMilliseconds, markerStyle, concatFrames } from './record_tutorial.mjs';

const region = { x: 215, y: 386, width: 40, height: 28 };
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

test('frame concat preserves sample timestamps, including the final frame', () => {
  assert.equal(concatFrames([{ file: 'one.png', time: 40 }, { file: 'two.png', time: 169 }], 300),
    "file 'one.png'\nduration 0.129\nfile 'two.png'\nduration 0.131\nfile 'two.png'\n");
});
