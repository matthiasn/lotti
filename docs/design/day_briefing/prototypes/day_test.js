// node docs/design/day_briefing/prototypes/day_test.js
const assert = require('node:assert');
const { facts, changes, countedLine, sampleLine } = require('./day.js');

const morning = facts({ time: 'morning' });
const later = facts({ time: 'later' });
const empty = facts({ time: 'later', empty: true });

assert.equal(morning.total, 0);
assert.equal(later.total, 95 + 40 + 35 + 23 + 45);
assert.equal(later.dueDone.length + later.dueOpen.length, later.due.length);
assert.deepEqual(later.ahead.map((p) => p.task.id), ['legal', 'pods']);

// The afternoon's briefing is not the morning's, and says what changed.
assert.notEqual(sampleLine(morning), sampleLine(later));
assert.deepEqual(changes(morning, later), ['2 tasks done', '4 items checked off', '1 goal met', '3h 58m recorded']);
assert.deepEqual(changes(later, later), []);

// A tick changes the counts and is undone without a trace.
const ticked = facts({ time: 'later', ticks: { legal: true, stretch: true } });
assert.equal(ticked.dueOpen.length, 1);
assert.deepEqual(changes(later, ticked), ['1 task done', '1 goal met']);
assert.deepEqual(changes(ticked, later), ['1 task reopened', '1 goal no longer met']);
assert.deepEqual(changes(later, facts({ time: 'later', ticks: { stretch: false } })), []);

// Every mix of finished due tasks still reads as a sentence.
for (const time of ['morning', 'later']) {
  for (let mask = 0; mask < 8; mask++) {
    const ticks = Object.fromEntries(['legal', 'launch', 'pods'].map((id, i) => [id, Boolean(mask & (1 << i))]));
    for (const line of [sampleLine(facts({ time, ticks })), countedLine(facts({ time, ticks }))]) {
      assert.match(line, /^[A-Z].*\.$/);
      assert.doesNotMatch(line, /undefined|null|NaN|well spent|productive/);
    }
  }
}

// An empty day invents nothing.
assert.equal(empty.empty, true);
assert.match(countedLine(empty), /^Nothing is due, planned or recorded/);
console.log('day_test: ok');
