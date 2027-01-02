import assert from 'node:assert/strict';
import test from 'node:test';
import * as c from '../js-out/calcit.core.mjs';
import { draw_effect, comp_codearea, submit_shortcut_$q_ } from '../js-out/app.comp.container.mjs';
import { store, read_stored_store } from '../js-out/app.schema.mjs';
import { updater } from '../js-out/app.updater.mjs';
import { component_$q_, component_tree } from '../js-out/respo.util.detect.mjs';
import { event__GT_edn } from '../js-out/respo.util.format.mjs';
import { EffectParams } from '../js-out/respo.schema.mjs';

const t = c.init_tags(['args', 'method', 'action', 'target', 'at-place?', 'mount', 'update', 'unmount', 'cursor', 'code', 'data', 'content', 'event', 'input', 'keydown', 'children', 'some', 'value', 'states', 'ops']);
const map = c._$n__$M_;
const field = (v, k) => c.option_$o_unwrap(c.get(v, k));
const nth = (v, i) => c.option_$o_unwrap(c.get(v, i));
const en = c._$n_enum_$o_nth;
const runEffect = (action, el) => {
  const effect = draw_effect(c._$L_());
  const params = c._$n__PCT__$M_(EffectParams, t.action, action, t.target, el, t['at-place?'], false);
  return field(effect, t.method)(field(effect, t.args), params);
};
for (const action of [t.mount, t.update]) {
  test(`${String(action)} Canvas effect preserves dimensions, styles and drawing calls`, () => {
    const calls = [];
    const ctx = Object.fromEntries(['clearRect', 'moveTo', 'rect', 'stroke', 'fill'].map(name => [name, (...args) => { calls.push([name, ...args]); }]));
    ctx.fillStyle = ctx.strokeStyle = '#000000';
    const el = { offsetWidth: 640, offsetHeight: 480, width: 300, height: 150, getContext: (kind) => { assert.equal(kind, '2d'); return ctx; } };
    runEffect(action, el);
    assert.equal(el.width, 640);
    assert.equal(el.height, 480);
    assert.equal(ctx.fillStyle, 'hsl(200,80%,80%)');
    assert.equal(ctx.strokeStyle, 'red');
    assert.deepEqual(calls, [['clearRect', 0, 0, 640, 480], ['moveTo', 10, 10], ['rect', 40, 40, 80, 80], ['stroke'], ['fill']]);
  });
}
test('unmount does not dereference the Canvas host', () => {
  runEffect(t.unmount, null);
});
test('Canvas boundary rejects missing 2d context', () => {
  const el = { offsetWidth: 1, offsetHeight: 1, width: 300, height: 150, getContext: () => null };
  assert.throws(() => runEffect(t.mount, el), /CanvasContextHost/);
});
test('Meta+Enter prevents default while other keyboard events do not submit', () => {
  for (const [metaKey, key, expected] of [[true, 'Enter', true], [false, 'Enter', false], [true, 'x', false]]) {
    let prevented = 0;
    const event = event__GT_edn({ type: 'keydown', metaKey, key, preventDefault: () => { prevented++; } });
    assert.equal(submit_shortcut_$q_(event), expected);
    assert.equal(prevented, expected ? 1 : 0);
  }
});
function handler(node, kind) {
  if (component_$q_(node)) return handler(c.option_$o_unwrap(component_tree(node)), kind);
  const event = c.get(node, t.event);
  if (en(event, 0) === t.some) {
    const fn = c.get(c.option_$o_unwrap(event), kind);
    if (en(fn, 0) === t.some) return c.option_$o_unwrap(fn);
  }
  const children = c.get(node, t.children);
  if (en(children, 0) === t.some) {
    const pairs = c.option_$o_unwrap(children);
    for (let i = 0; i < c.count(pairs); i++) {
      const found = handler(nth(nth(pairs, i), 1), kind);
      if (found) return found;
    }
  }
}
test('code input dispatches one nested states Enum without corrupting Store', () => {
  const cursor = c._$L_(t.code);
  const tree = comp_codearea(map(t.cursor, cursor));
  let next;
  handler(tree, t.input)(event__GT_edn({ type: 'input', target: { value: 'rect 1 2' } }), (...args) => {
    assert.equal(args.length, 1);
    next = updater(store, args[0], 'input', 1);
  });
  assert.equal(field(field(field(field(next, t.states), t.code), t.data), t.content), 'rect 1 2');
  assert.ok(c._$e_(field(next, t.ops), field(store, t.ops)));
});
test('code state defaults when data is absent or nil, and rejects invalid data', () => {
  const cursor = c._$L_(t.code);
  assert.doesNotThrow(() => comp_codearea(map(t.cursor, cursor)));
  assert.doesNotThrow(() => comp_codearea(map(t.cursor, cursor, t.data, null)));
  assert.throws(() => comp_codearea(map(t.cursor, cursor, t.data, false)));
});
test('Meta+Enter dispatches one parsed ops Enum accepted by updater', () => {
  const tree = comp_codearea(map(t.cursor, c._$L_(t.code), t.data, map(t.content, 'rect 中文 (nested 1)')));
  let next, count = 0;
  handler(tree, t.keydown)(event__GT_edn({ type: 'keydown', metaKey: true, key: 'Enter', preventDefault() {} }), (...args) => {
    assert.equal(args.length, 1);
    assert.equal(en(args[0], 0), t.ops);
    count++;
    next = updater(store, args[0], 'submit', 1);
  });
  assert.equal(count, 1);
  assert.ok(c._$e_(field(next, t.ops), c._$L_(c._$L_('rect', '中文', c._$L_('nested', '1')))));
});
test('old empty and CirruQuote saves restore without changing state or dropping ops', () => {
  assert.ok(c._$e_(read_stored_store(c.format_cirru_edn(store)), store));
  // Captured from the original 0.27.0 writer, not fabricated JS host objects.
  const saved = [
    ["%{} 'Store\n  :ops $ []\n  :states $ {} $ :cursor ([])\n", c._$L_()],
    ["%{} 'Store\n  :ops $ quote $\n    rect 1 2\n  :states $ {} $ :cursor ([])\n", c._$L_(c._$L_('rect', '1', '2'))],
    ["%{} 'Store\n  :ops $ quote $\n    rect 中文 :a |b (nested 1)\n  :states $ {} $ :cursor ([])\n", c._$L_(c._$L_('rect', '中文', ':a', '|b', c._$L_('nested', '1')))],
  ];
  for (const [raw, expected] of saved) {
    const restored = read_stored_store(raw);
    assert.ok(c._$e_(field(restored, t.ops), expected));
    assert.ok(c._$e_(field(restored, t.states), field(store, t.states)));
    assert.ok(c._$e_(read_stored_store(c.format_cirru_edn(restored)), restored));
  }
  for (const raw of [
    "%{} 'Other\n  :ops $ []\n  :states $ {}\n",
    "%{} 'Store\n  :ops $ []\n  :states $ []\n",
    "%{} 'Store\n  :ops $ [] 1\n  :states $ {}\n",
    "%{} 'Store\n  :ops $ []\n  :states $ {}\n  :surprise 1\n",
  ]) {
    assert.throws(() => read_stored_store(raw), 'Invalid saved data must not be repaired with defaults or ignored fields');
  }
});
