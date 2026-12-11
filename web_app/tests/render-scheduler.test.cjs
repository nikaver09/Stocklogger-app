const { test } = require('node:test');
const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const ts = require('typescript');
const vm = require('node:vm');
const source = ts.transpileModule(readFileSync('src/render-scheduler.ts', 'utf8'), {
  compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020 },
}).outputText;
const context = { exports: {} };
vm.runInNewContext(source, context);
const { createRenderScheduler, rackPixelRatio } = context.exports;

function harness(render, fps = 30) {
  let id = 0;
  const pending = new Map();
  const scheduler = createRenderScheduler(render, fps, {
    request(callback) { pending.set(++id, callback); return id; },
    cancel(frame) { pending.delete(frame); },
  });
  return { scheduler, pending, step(time) {
    const callbacks = [...pending.values()]; pending.clear();
    callbacks.forEach((callback) => callback(time));
  } };
}

test('idle rack renders once then stops scheduling frames', () => {
  let count = 0;
  const h = harness(() => { count++; return false; });
  h.scheduler.request(); h.scheduler.request();
  assert.equal(h.pending.size, 1);
  h.step(0);
  assert.equal(count, 1); assert.equal(h.pending.size, 0);
  h.scheduler.request(); h.step(40);
  assert.equal(count, 2); assert.equal(h.pending.size, 0);
});

test('mobile movement is frame-limited and stops when animation settles', () => {
  let count = 0;
  const h = harness(() => ++count < 3);
  h.scheduler.request();
  h.step(0); h.step(16); assert.equal(count, 1);
  h.step(33.33); assert.equal(count, 2);
  h.step(50); assert.equal(count, 2);
  h.step(66.66); assert.equal(count, 3);
  assert.equal(h.pending.size, 0);
});

test('off-screen and backgrounded racks cancel frames and retain updates', () => {
  let count = 0;
  const h = harness(() => { count++; return true; });
  h.scheduler.request(); h.step(0);
  h.scheduler.setVisible(false);
  h.scheduler.request(); h.step(40);
  assert.equal(count, 1); assert.equal(h.pending.size, 0);
  h.scheduler.setVisible(true); h.step(41);
  assert.equal(count, 2);
  h.scheduler.dispose(); h.scheduler.request();
  assert.equal(h.pending.size, 0);
});

test('camera change raised during rendering never creates duplicate loops', () => {
  let count = 0;
  const h = harness(() => { if (++count < 3) h.scheduler.request(); return false; });
  h.scheduler.request(); h.step(0);
  assert.equal(h.pending.size, 1);
  h.step(40); assert.equal(h.pending.size, 1);
  h.step(80); assert.equal(h.pending.size, 0);
});

test('high-density phones have a bounded buffer without upscaling 1x devices', () => {
  assert.equal(rackPixelRatio(3, true), 1.25);
  assert.equal(rackPixelRatio(1, true), 1);
  assert.equal(rackPixelRatio(4, false), 2);
});
