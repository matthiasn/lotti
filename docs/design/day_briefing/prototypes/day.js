// The day the four prototypes brief: penguin demo data, never a real person's.
//
// `facts` holds only what DayBriefingFacts may hold in the app (titles,
// statuses, minutes, checklist items, goals), plus `was`, the status a task
// started the day with. `sampleLine` stands in for the model: no model is
// called anywhere in these prototypes.
(function (root) {
  const colors = {
    'Penguin Operations': '#4AB6E8',
    'Habitat Engineering': '#7BD3A0',
    'Logistics & Supply': '#F2A15F',
    'Human Maintenance': '#E879F9',
  };

  const task = (id, short, title, category, priority, rest) => ({
    id, short, title, category, priority,
    due: false, focus: false, status: 'Open', was: 'Open', minutes: 0, items: [], ...rest,
  });
  const item = (id, title, checked = false) => ({ id, title, checked });

  const mornings = () => ({
    now: '7:40 AM',
    tasks: [
      task('legal', 'Legal', 'Ask Legal whether a penguin is a passenger', 'Logistics & Supply', 'Urgent', {
        due: true, focus: true,
        items: [item('l1', 'Find the passenger definition'), item('l2', 'Send Legal the manifest'), item('l3', 'Get the answer in writing')],
      }),
      task('launch', 'the launch review', 'Run the launch review', 'Penguin Operations', 'High', {
        due: true, status: 'In progress', was: 'In progress',
        items: [item('r1', 'Walk through the countdown'), item('r2', 'Record the go decision')],
      }),
      task('pods', 'the cargo pod check', 'Confirm the interplanetary sardine cargo pods', 'Penguin Operations', 'High', {
        due: true, items: [item('p1', 'Count the pods'), item('p2', 'Sign the customs form')],
      }),
    ],
    offTask: null,
    goals: [
      { id: 'stretch', title: 'Stretch three times a week', step: 'Stretch on the ice shelf', done: 1, target: 3, unit: 'in the last 7 days', met: false },
      { id: 'log', title: 'Keep the ship’s log every day', step: 'Write today’s entry', done: 4, target: 7, unit: 'in the last 7 days', met: false },
    ],
    plan: [
      { at: '8:30 AM', task: 'launch', minutes: 90 },
      { at: '4:15 PM', task: 'legal', minutes: 45 },
      { at: '5:00 PM', task: 'pods', minutes: 30 },
    ],
  });

  const afternoons = () => {
    const day = mornings();
    const [legal, launch] = day.tasks;
    day.now = '3:55 PM';
    Object.assign(legal, { status: 'In progress', minutes: 40 });
    legal.items[0].checked = true;
    Object.assign(launch, { status: 'Done', minutes: 95 });
    launch.items.forEach((i) => { i.checked = true; });
    day.tasks.push(
      task('feeder', 'the fish feeder', 'Recalibrate the zero-gravity fish feeder', 'Habitat Engineering', 'Medium', {
        status: 'In progress', was: 'Groomed', minutes: 35,
        items: [item('f1', 'Write the calibration notes', true), item('f2', 'Test with a live herring')],
      }),
      task('roll', 'roll call', 'Emperor penguin roll call', 'Logistics & Supply', 'Low', { status: 'Done', minutes: 23 }),
    );
    day.offTask = { category: 'Human Maintenance', minutes: 45 };
    Object.assign(day.goals[1], { done: 5, met: true });
    day.plan = day.plan.slice(1);
    return day;
  };

  /// The day as it stands: the fixture with the reviewer's own ticks on it.
  /// Every number on screen is counted here, so no two places can disagree.
  function facts({ time, empty = false, ticks = {} }) {
    const day = time === 'morning' ? mornings() : afternoons();
    if (empty) Object.assign(day, { tasks: [], offTask: null, goals: [], plan: [] });
    for (const t of day.tasks) {
      for (const i of t.items) if (i.id in ticks) i.checked = ticks[i.id];
      if (t.id in ticks) t.status = ticks[t.id] ? 'Done' : t.was;
    }
    for (const g of day.goals) {
      if (g.id in ticks && ticks[g.id] !== g.met) {
        g.met = ticks[g.id];
        g.done += g.met ? 1 : -1;
      }
    }
    const isDone = (t) => t.status === 'Done';
    const due = day.tasks.filter((t) => t.due);
    const worked = day.tasks.filter((t) => t.minutes > 0).sort((a, b) => b.minutes - a.minutes);
    const total = worked.reduce((sum, t) => sum + t.minutes, 0) + (day.offTask?.minutes ?? 0);
    return {
      ...day,
      due, worked, total,
      dueOpen: due.filter((t) => !isDone(t)),
      dueDone: due.filter(isDone),
      goalsMet: day.goals.filter((g) => g.met).length,
      // A finished task leaves the plan.
      ahead: day.plan
        .map((p) => ({ ...p, task: day.tasks.find((t) => t.id === p.task) }))
        .filter((p) => p.task && !isDone(p.task)),
      empty: day.tasks.length + day.goals.length + day.plan.length + total === 0,
    };
  }

  const plural = (n, one, many = `${one}s`) => `${n} ${n === 1 ? one : many}`;
  const hm = (m) => (m < 60 ? `${m}m` : m % 60 ? `${Math.floor(m / 60)}h ${m % 60}m` : `${m / 60}h`);

  /// What is different between two readings of the day, in counted words.
  function changes(before, after) {
    const ids = (f, pick) => new Set(pick(f));
    const doneTasks = (f) => f.tasks.filter((t) => t.status === 'Done').map((t) => t.id);
    const checked = (f) => f.tasks.flatMap((t) => t.items.filter((i) => i.checked).map((i) => i.id));
    const met = (f) => f.goals.filter((g) => g.met).map((g) => g.id);
    const added = (a, b, pick) => [...ids(b, pick)].filter((id) => !ids(a, pick).has(id)).length;
    const out = [];
    const say = (n, text) => { if (n) out.push(text(n)); };
    say(added(before, after, doneTasks), (n) => `${plural(n, 'task')} done`);
    say(added(after, before, doneTasks), (n) => `${plural(n, 'task')} reopened`);
    say(added(before, after, checked), (n) => `${plural(n, 'item')} checked off`);
    say(added(after, before, checked), (n) => `${plural(n, 'item')} unchecked`);
    say(added(before, after, met), (n) => `${plural(n, 'goal')} met`);
    say(added(after, before, met), (n) => `${plural(n, 'goal')} no longer met`);
    say(after.total - before.total, (n) => `${hm(Math.abs(n))} ${n > 0 ? 'recorded' : 'less recorded'}`);
    return out;
  }

  const word = (n) => ['No', 'One', 'Two', 'Three', 'Four', 'Five'][n] ?? `${n}`;
  const list = (names) => (names.length < 2 ? names.join('') : `${names.slice(0, -1).join(', ')} and ${names.at(-1)}`);
  const cap = (s) => s.charAt(0).toUpperCase() + s.slice(1);

  /// Counted, no model: what stands on the card before a briefing is written
  /// and whenever the written one no longer matches the day.
  function countedLine(f) {
    if (f.empty) return 'Nothing is due, planned or recorded on this day.';
    const { due, dueDone, dueOpen } = f;
    const tasks = !due.length ? 'Nothing is due today'
      : !dueOpen.length ? 'Everything due today is done'
        : !dueDone.length ? `${word(due.length)} ${due.length === 1 ? 'task is' : 'tasks are'} due`
          : `${word(dueDone.length)} of ${word(due.length).toLowerCase()} due tasks ${dueDone.length === 1 ? 'is' : 'are'} done`;
    return `${tasks}, ${f.total ? `with ${hm(f.total)} recorded` : 'and nothing is recorded yet'}.`;
  }

  /// Sample text in the place of the model's one or two sentences. Like the
  /// real prompt should, it orders facts and says nothing about how well the
  /// time was used.
  function sampleLine(f) {
    const { dueDone, dueOpen, ahead } = f;
    if (!dueOpen.length) {
      const other = f.tasks.find((t) => !t.due && t.status !== 'Done');
      return `Everything due today is done.${other ? ` ${cap(other.short)} is still ${other.status.toLowerCase()}.` : ''}`;
    }
    const first = ahead[0];
    if (!f.total) {
      const focus = dueOpen.find((t) => t.focus);
      const start = `${cap(first.task.short)} ${first.task.focus ? 'is your focus and comes' : 'comes'} first, at ${first.at}`;
      return `${start}${focus && focus !== first.task ? `. ${focus.short} is your focus, planned for ${ahead.find((p) => p.task === focus)?.at ?? 'later'}` : ''}.`;
    }
    const moving = dueOpen.filter((t) => t.minutes);
    const untouched = dueOpen.filter((t) => !t.minutes);
    const parts = [];
    if (dueDone.length) parts.push(`${cap(list(dueDone.map((t) => t.short)))} ${dueDone.length > 1 ? 'are' : 'is'} done`);
    if (moving.length) parts.push(`${list(moving.map((t) => t.short))} ${moving.length > 1 ? 'are' : 'is'} under way`);
    const lead = parts.length ? `${cap(parts.join(' and '))}. ` : '';
    const names = list(untouched.map((t) => t.short));
    return lead + (untouched.length
      ? `${cap(names)} ${untouched.length > 1 ? 'are' : 'is'} due today with no time on ${untouched.length > 1 ? 'them' : 'it'} yet.`
      : `Next is ${first?.task.short ?? moving[0].short}${first ? ` at ${first.at}` : ''}.`);
  }

  const Day = { colors, facts, changes, countedLine, sampleLine, hm, plural };
  if (typeof module === 'undefined') root.Day = Day;
  else module.exports = Day;
})(globalThis);
