// The four prototypes and the bench around them. State in one object, the
// frame redrawn from it; `day.js` does all the counting.
{
  const { colors, facts, changes, countedLine, sampleLine, hm, plural } = Day;
  const $ = (id) => document.getElementById(id);
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

  const prototypes = {
    'one-card': {
      name: 'One card',
      about: '<b>The briefing is the first card of the Agenda.</b> It replaces the summary strip, the coach card, “Time per task” and the written card at the foot. In the morning, tap “Brief me”. Later the same card is still there, says what changed, and rewrites itself on “Update”.',
    },
    report: {
      name: 'Report beside the day',
      about: '<b>The briefing is a page of its own.</b> On a wide window it opens beside the Agenda, where the planner sits; on a phone it covers the day and Back returns. Opening it is the request: it rewrites itself if the day moved on.',
    },
    walk: {
      name: 'Walk through the day',
      about: '<b>She takes you through the day, one thing at a time,</b> and you tick things off as you go. This grows today’s “Go through today” from goals to the whole day. Reopen it from her card whenever you like; it only shows what there is to say.',
    },
    now: {
      name: 'She stands at now',
      about: '<b>The Agenda itself is the briefing.</b> She stands on the line between what has happened and what is ahead, and moves down the page as the day goes on. There is nothing separate to open: the Agenda opens on her, and “Show details” unfolds the rows.',
    },
  };

  const initial = () => ({ report: null, writing: false, error: false, open: false, folded: true, beat: 0, walked: null, ticks: {} });
  const S = {
    proto: prototypes[location.hash.slice(1)] ? location.hash.slice(1) : 'one-card',
    time: 'morning', data: 'full', next: 'works', width: 'full',
    look: document.documentElement.dataset.theme || (matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark'),
    ...initial(),
  };
  let run = 0; // Which writing is under way: switching the bench drops it.

  const read = () => facts({ time: S.time, empty: S.data === 'empty', ticks: S.ticks });
  const since = (f) => (S.report ? changes(S.report.facts, f) : []);
  const current = (f) => S.report && !since(f).length;

  // ---- Pieces every prototype uses ----------------------------------------

  const icon = (d) => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${d}</svg>`;
  const icons = {
    refresh: icon('<path d="M20 11a8 8 0 0 0-14.5-4L3 9.500M3 4v5.500h5.500M4 13a8 8 0 0 0 14.500 4L21 14.500M21 20v-5.500h-5.500"/>'),
    back: icon('<path d="M19 12H5M11 6l-6 6 6 6"/>'),
    close: icon('<path d="M18 6 6 18M6 6l12 12"/>'),
    down: icon('<path d="m6 9 6 6 6-6"/>'),
  };
  const btn = (act, label, { kind = '', id = '', off = false, expanded, svg = '' } = {}) =>
    `<button class="btn ${kind}" data-act="${act}" data-k="${act}${id}" data-id="${id}"${off ? ' disabled' : ''}${expanded === undefined ? '' : ` aria-expanded="${expanded}"`}>${svg}${label}</button>`;
  const her = (pose) => `<img class="her" src="companion/${S.writing ? 'think' : pose}.png" alt="${S.writing ? 'Your companion, thinking' : 'Your companion'}">`;
  const dot = (category) => `<span class="dot" style="--c:${colors[category]}" title="${esc(category)}"></span>`;
  const skeleton = (...widths) => widths.map((w) => `<span class="sk" style="width:${w}%"></span>`).join('');

  /// What leads: the written sentence while it is true of the day, else the
  /// counted one. An outdated sentence is never the headline.
  const headline = (f) => (S.data === 'loading' ? skeleton(90, 60) : esc(current(f) ? S.report.line : countedLine(f)));

  /// When it was written and what has changed since.
  function when(f) {
    if (S.data === 'loading') return '<p class="when">Reading the day…</p>';
    if (S.writing) return `<p class="when">Writing from what the day holds at ${f.now}…</p>`;
    const failed = S.error
      ? `<p class="fail">The briefing could not be updated: the provider did not answer. ${S.report ? `The one from ${S.report.at} is kept. ` : ''}The counts on this page are current.</p>` : '';
    if (S.next === 'nomodel') return '<p class="when">No model is set up for the planner, so nothing can be written. Everything counted still works.</p>';
    if (!S.report) return `${failed}${f.empty ? '' : `<p class="when">Counted at ${f.now}. No briefing written yet.</p>`}`;
    const diff = since(f);
    return failed + (diff.length
      ? `<p class="when"><b>Since ${S.report.at}:</b> ${diff.join(', ')}.${S.open || S.error ? `<br>You were told: <q>${esc(S.report.line)}</q>` : ''}</p>`
      : `<p class="when">Written at ${S.report.at} (sample text). Nothing has changed since.</p>`);
  }

  /// The one control that writes. Nothing to brief, nothing offered.
  function updateButton(f, { first = 'Brief me', kind } = {}) {
    if (f.empty) return '';
    const label = S.writing ? 'Writing…' : S.error ? 'Try again' : S.report ? 'Update' : first;
    return btn('update', label, {
      kind: kind ?? (current(f) ? 'line' : 'fill'), svg: icons.refresh,
      off: S.writing || S.data === 'loading' || S.next === 'nomodel',
    });
  }

  const emptyActions = () => `<p class="when">Pick something for the day, or leave it free. She has nothing to add, so no model is asked.</p>
    <div class="acts">${btn('elsewhere', 'Plan the day', { kind: 'fill', id: 'the planner' })}${btn('elsewhere', 'Browse tasks', { kind: 'line', id: 'the task list' })}</div>`;

  const status = (t) => `<span class="st${t.status === 'Done' ? ' done' : ''}">${t.was === t.status ? t.status : `${t.was} → ${t.status}`}</span>`;
  const check = (id, title, on) => `<label class="check"><input type="checkbox" data-tick="${id}" data-k="tick${id}"${on ? ' checked' : ''}><span>${esc(title)}</span></label>`;
  const openItems = (t) => t.items.filter((i) => !i.checked);
  const checkedItems = (t) => t.items.filter((i) => i.checked);

  const timeBlock = (f, { bars = false } = {}) => (f.total ? `<section class="block"><h4>Where the time went <span class="num">${hm(f.total)}</span></h4>
    ${bars ? '' : `<div class="bar" aria-hidden="true">${[...f.worked, ...(f.offTask ? [f.offTask] : [])].map((t) => `<i style="--c:${colors[t.category]};--n:${t.minutes}"></i>`).join('')}</div>`}
    <ul>${f.worked.map((t) => `<li><div class="row">${dot(t.category)}<div><b>${esc(t.title)}</b><small>${status(t)}${bars || !checkedItems(t).length ? '' : ` · ${checkedItems(t).length} checked off`}</small></div><span class="t num">${hm(t.minutes)}</span></div>
      ${bars ? `<span class="hbar" style="--c:${colors[t.category]};--n:${(t.minutes / f.total) * 100}" aria-hidden="true"></span>` : ''}</li>`).join('')}
      ${f.offTask ? `<li><div class="row">${dot(f.offTask.category)}<div>${esc(f.offTask.category)}<small>Not on a task</small></div><span class="t num">${hm(f.offTask.minutes)}</span></div></li>` : ''}</ul></section>`
    : '<section class="block"><h4>Where the time went</h4><p class="quiet">Nothing recorded yet.</p></section>');

  /// Open checklist items of what is due and of what was worked on.
  const leftBlock = (f) => {
    const left = f.tasks.filter((t) => t.status !== 'Done' && (t.due || t.minutes));
    return `<section class="block"><h4>Still open <span>${plural(left.reduce((n, t) => n + openItems(t).length, 0), 'checklist item')}</span></h4>
      ${left.length ? `<ul>${left.map((t) => `<li><div class="row">${dot(t.category)}<div><b>${esc(t.title)}</b><small>${t.focus ? '<span class="focus">Focus</span> · ' : ''}${t.due ? 'Due today' : 'Not due today'} · ${t.status}</small></div></div>${t.items.filter((i) => !i.checked || i.id in S.ticks).map((i) => check(i.id, i.title, i.checked)).join('')}</li>`).join('')}</ul>` : '<p class="quiet">Nothing due is left open.</p>'}</section>`;
  };

  // ---- The Agenda as it is today: goals, due with its done fold, plan ------

  const goalRow = (g) => `<li><b>${esc(g.title)}</b><div><span class="dots${g.target > 4 ? ' many' : ''}" aria-hidden="true">${Array.from({ length: g.target }, (_, i) => `<i class="${i < g.done ? 'on' : ''}"></i>`).join('')}</span><small class="t">${g.done} of ${g.target} ${g.unit}</small></div>${check(g.id, `Today: ${g.step}`, g.met)}</li>`;
  const goalsSection = (f) => (f.goals.length ? `<section class="sec" id="goals"><header><h3>Your goals today</h3><span>${f.goalsMet} of ${f.goals.length} met</span></header><ul class="rows">${f.goals.map(goalRow).join('')}</ul></section>` : '');

  const dueRow = (t) => `<li id="row-${t.id}"><div class="row">${dot(t.category)}<div><b>${esc(t.title)}</b><small>${t.focus ? '<span class="focus">Focus</span> · ' : ''}${t.priority} · ${t.status}</small></div>${t.status === 'Done' ? `<span class="t done">Done</span>` : `<span class="t">${openItems(t).length} open</span>`}</div></li>`;
  const fold = (n) => `<li><button class="fold" data-act="fold" data-k="fold" aria-expanded="${!S.folded}">${plural(n, 'item')} done ${icon('<path d="m6 9 6 6 6-6"/>').replace('<svg', '<svg width="20"')}</button></li>`;
  const dueSection = (f) => (f.due.length ? `<section class="sec" id="due"><header><h3>Due</h3><span>${f.dueDone.length} of ${f.due.length} done</span></header><ul class="rows">${f.dueOpen.map(dueRow).join('')}${f.dueDone.length ? fold(f.dueDone.length) + (S.folded ? '' : f.dueDone.map(dueRow).join('')) : ''}</ul></section>` : '');

  const planSection = (f) => `<section class="sec"><header><h3>Plan</h3><span class="num">${f.ahead.length ? `${f.ahead.length} left · ${hm(f.ahead.reduce((n, p) => n + p.minutes, 0))}` : ''}</span></header>
    <ul class="rows">${f.ahead.length ? f.ahead.map((p) => `<li><div class="row"><span class="t num">${p.at}</span><div><b>${esc(p.task.title)}</b></div><span class="t num">${hm(p.minutes)}</span></div></li>`).join('') : '<li class="quiet">No plan yet</li>'}</ul></section>`;

  const loadingRows = '<section class="sec"><ul class="rows"><li>' + skeleton(70, 40) + '</li><li>' + skeleton(60, 45) + '</li></ul></section>';
  const agenda = (f, ...parts) => (S.data === 'loading' ? loadingRows : parts.map((part) => part(f)).join(''));

  function shell(main, { pane = '', over = '' } = {}) {
    const today = 8;
    return `<div class="shell${pane ? ' reporting' : ''}"${over ? ' inert' : ''}>
      <nav class="side" inert aria-label="Lotti"><p class="logo">lotti<i>✦</i></p><ul><li>Tasks</li><li class="on">DailyOS</li><li>Goals</li><li>Logbook</li></ul></nav>
      <div class="page"><div class="col">
        <div class="mast"><h2><small>Today · Monday</small>June 8</h2><ul class="views" aria-hidden="true"><li class="on">Agenda</li><li>Day</li><li>Activity</li><li>Map</li></ul></div>
        <ol class="week" aria-hidden="true">${[...'MTWTFSS'].map((d, i) => `<li class="${i ? '' : 'on'}">${d}<b>${today + i}</b></li>`).join('')}</ol></div>
        <div class="day"><div class="col">${main}</div></div><button class="dock" inert>Plan</button></div>
      ${pane || '<aside class="pane" inert><div class="panehead"><h3>Planner</h3></div><div class="paper"><p class="quiet" style="padding-top:20px">Your planning chat stays here.</p></div></aside>'}
    </div>${over}`;
  }

  // ---- 1. One card ---------------------------------------------------------

  function oneCard(f) {
    const busy = S.data === 'loading';
    return shell(`<section class="card" aria-label="Your day">${her(S.open ? 'present' : 'ready')}
      <div class="say"><h3 id="line" data-k="line" tabindex="-1">${headline(f)}</h3>${when(f)}
        ${f.empty ? emptyActions() : `<div class="acts">${updateButton(f)}${btn('toggle', S.open ? 'Hide details' : 'Show details', { kind: 'text', expanded: S.open, off: busy })}</div>`}</div>
      ${S.open && !f.empty && !busy ? `<div class="more" id="details">${timeBlock(f)}${leftBlock(f)}</div>` : ''}</section>
      ${agenda(f, dueSection, goalsSection, planSection)}`);
  }

  // ---- 2. Report beside the day --------------------------------------------

  function report(f) {
    // While the report is open beside it, the card gives only the count: the
    // sentence stands in one place.
    const card = `<section class="card" aria-label="Your day">${her(S.open ? 'present' : 'ready')}
      <div class="say"><h3>${S.open ? esc(countedLine(f)) : headline(f)}</h3>${S.open ? '<p class="when">The briefing is open beside your day.</p>' : when(f)}
      ${f.empty ? emptyActions() : `<div class="acts">${S.open ? btn('close', 'Close the briefing', { kind: 'line', id: 'card' }) : btn('open', 'Open the briefing', { kind: 'fill', off: S.data === 'loading' })}</div>`}</div></section>`;
    const paper = `<section class="pane over" role="region" aria-label="Day briefing">
      <div class="panehead">${btn('close', 'Back', { kind: 'text', svg: icons.back })}${updateButton(f, { kind: 'text' })}</div>
      <div class="paper"><div class="top">${her('present')}<div><p class="when">Monday, June 8<br>as of ${f.now}</p></div></div>
        <h3 class="lead" id="line" data-k="line" tabindex="-1">${headline(f)}</h3>${when(f)}
        ${timeBlock(f, { bars: true })}
        ${f.tasks.some((t) => checkedItems(t).length) ? `<section class="block"><h4>Checked off</h4><ul>${f.tasks.filter((t) => checkedItems(t).length).map((t) => `<li>${checkedItems(t).map((i) => esc(i.title)).join(', ')}<small class="note">${esc(t.title)}</small></li>`).join('')}</ul></section>` : ''}
        ${leftBlock(f)}
        ${goalsSection(f)}
        ${f.ahead.length ? `<section class="block"><h4>Next on the plan</h4><ul>${f.ahead.map((p) => `<li class="row"><span class="t num">${p.at}</span><div>${esc(p.task.title)}</div><span class="t num">${hm(p.minutes)}</span></li>`).join('')}</ul></section>` : ''}
        <details><summary>What the model is told</summary><p>Task, goal and checklist titles, statuses, priorities, planned and recorded minutes, category names. No recordings, transcripts, notes or meeting content. Everything on this page except its first sentence is counted on your device.</p></details>
      </div></section>`;
    return shell(card + agenda(f, dueSection, goalsSection, planSection), { pane: S.open && !f.empty ? paper : '' });
  }

  // ---- 3. Walk through the day ----------------------------------------------

  function beats(f) {
    const open = f.tasks.filter((t) => t.due || t.minutes);
    return [
      { title: headline(f), body: when(f) + `<div class="acts">${updateButton(f, { kind: 'line' })}</div>` },
      f.total && { title: `${hm(f.total)} so far${f.worked[0] ? `. The longest was ${esc(f.worked[0].short)}` : ''}.`, body: timeBlock(f, { bars: true }) },
      // Every task the walk began with keeps its step, done or not.
      ...open.filter((t) => t.due && (t.status !== 'Done' || t.id in S.ticks)).map((t) => ({
        title: `${esc(t.title)}.`,
        body: `<p class="when">${t.focus ? '<span class="focus">Your focus</span> · ' : ''}Due today · ${t.status} · ${t.minutes ? `${hm(t.minutes)} today` : 'no time today'}</p>
          <ul class="rows"><li>${t.items.map((i) => check(i.id, i.title, i.checked)).join('')}</li></ul>
          <div class="acts">${t.status === 'Done' ? btn('done', 'Undo done', { kind: 'line', id: t.id }) : btn('done', 'Mark the task done', { kind: 'line', id: t.id })}</div>`,
      })),
      f.goals.length && { title: `${f.goalsMet} of ${f.goals.length} goals met today.`, body: `<ul class="rows">${f.goals.map(goalRow).join('')}</ul>` },
      { title: f.ahead.length ? `Next: ${esc(f.ahead[0].task.title)}, at ${f.ahead[0].at}.` : 'Nothing more is planned.', body: planSection(f), last: true },
    ].filter(Boolean);
  }

  function walk(f) {
    const card = `<section class="card" aria-label="Your day">${her('ready')}<div class="say"><h3>${headline(f)}</h3>
      ${when(f)}${S.walked ? `<p class="when">Gone through at ${S.walked}.</p>` : ''}
      ${f.empty ? emptyActions() : `<div class="acts">${btn('open', S.walked ? 'Go through it again' : 'Go through the day', { kind: S.walked === f.now ? 'line' : 'fill', off: S.data === 'loading' })}</div>`}</div></section>`;
    let over = '';
    if (S.open && !f.empty) {
      const all = beats(f);
      S.beat = Math.min(S.beat, all.length - 1);
      const b = all[S.beat];
      over = `<section class="walk" role="dialog" aria-modal="true" aria-label="Your day, step by step">
        <div class="walkhead"><span class="pips" aria-hidden="true">${all.map((_, i) => `<i class="${i <= S.beat ? 'on' : ''}"></i>`).join('')}</span><span class="t num">${S.beat + 1} of ${all.length}</span>${btn('close', 'Close', { kind: 'text', svg: icons.close })}</div>
        <div class="beat">${her(S.beat ? 'present' : 'ready')}<div class="body"><h2 id="line" data-k="line" tabindex="-1">${b.title}</h2>${b.body}</div></div>
        <div class="walkfoot">${btn('prev', 'Previous', { kind: 'line', off: S.beat === 0 })}${b.last ? btn('finish', 'Back to your day', { kind: 'fill' }) : btn('next', 'Next', { kind: 'fill' })}</div></section>`;
    }
    return shell(card + agenda(f, dueSection, goalsSection, planSection), { over });
  }

  // ---- 4. She stands at now --------------------------------------------------

  function now(f) {
    const loading = S.data === 'loading';
    const behind = [...f.worked, ...f.dueDone.filter((t) => !t.minutes)];
    const detail = (t) => (S.open && checkedItems(t).length ? `<small>Checked off: ${checkedItems(t).map((i) => esc(i.title)).join(', ')}</small>` : '');
    const past = !behind.length && !f.offTask ? '' : `<section class="sec"><header><h3>So far</h3><span class="num">${hm(f.total)} recorded</span></header><ul class="rows">
      ${behind.map((t) => `<li><div class="row">${dot(t.category)}<div><b>${esc(t.title)}</b><small>${t.due ? 'Due today · ' : ''}${status(t)}</small>${detail(t)}</div><span class="t num">${t.minutes ? hm(t.minutes) : ''}</span></div></li>`).join('')}
      ${f.offTask ? `<li><div class="row">${dot(f.offTask.category)}<div>${esc(f.offTask.category)}<small>Not on a task</small></div><span class="t num">${hm(f.offTask.minutes)}</span></div></li>` : ''}</ul></section>`;
    const times = new Map(f.ahead.map((p) => [p.task.id, p]));
    const waits = [...f.dueOpen].sort((a, b) => f.ahead.indexOf(times.get(a.id)) - f.ahead.indexOf(times.get(b.id)));
    const others = f.worked.filter((t) => !t.due && t.status !== 'Done');
    const aheadRow = (t) => `<li><div class="row"><span class="t num">${times.get(t.id)?.at ?? 'Any time'}</span><div><b>${esc(t.title)}</b><small>${t.focus ? '<span class="focus">Focus</span> · ' : ''}${t.due ? 'Due today' : 'Started today'} · ${t.status} · ${openItems(t).length} open</small></div><span class="t num">${times.has(t.id) ? hm(times.get(t.id).minutes) : ''}</span></div>
      ${S.open ? t.items.filter((i) => !i.checked || i.id in S.ticks).map((i) => check(i.id, i.title, i.checked)).join('') : ''}</li>`;
    const ahead = `<section class="sec"><header><h3>From here</h3><span>${f.dueDone.length} of ${f.due.length} due done</span></header><ul class="rows">${[...waits, ...others].map(aheadRow).join('') || '<li class="quiet">Nothing due is left open.</li>'}</ul></section>`;
    return shell(`${loading ? loadingRows : past}
      <section class="now" id="now" aria-label="Now">${her(S.open ? 'present' : 'ready')}<div class="say"><h3 id="line" data-k="line" tabindex="-1">${headline(f)}</h3>${when(f)}
        ${f.empty ? emptyActions() : `<div class="acts">${updateButton(f)}${btn('toggle', S.open ? 'Hide details' : 'Show details', { kind: 'text', expanded: S.open, off: loading })}</div>`}</div><time class="num">${f.now}</time></section>
      ${f.empty ? '' : loading ? loadingRows : ahead + goalsSection(f)}`);
  }

  const views = { 'one-card': oneCard, report, walk, now };

  // ---- Drawing and doing ------------------------------------------------------

  function draw({ focus, top } = {}) {
    const app = $('app');
    const key = focus ? null : document.activeElement?.dataset?.k;
    const line = () => (S.proto === 'now' && $('now') ? $('now').offsetTop : 0);
    const before = line();
    const scrolls = ['.day', '.pane.over', '.beat'].map((q) => [q, app.querySelector(q)?.scrollTop ?? 0]);
    app.dataset.width = S.width;
    document.documentElement.dataset.look = S.look;
    app.innerHTML = views[S.proto](read());
    for (const [q, y] of scrolls) if (!top && y) { const el = app.querySelector(q); if (el) el.scrollTo({ top: y + (before && q === '.day' ? line() - before : 0), behavior: 'instant' }); }
    if (key) app.querySelector(`[data-k="${key}"]`)?.focus({ preventScroll: true });
    if (focus) app.querySelector(focus)?.focus({ preventScroll: true });
    $('about').innerHTML = prototypes[S.proto].about;
    $('tabs').innerHTML = Object.entries(prototypes).map(([id, p]) => `<button data-proto="${id}"${id === S.proto ? ' aria-current="page"' : ''}>${p.name}</button>`).join('');
    // The Agenda opens on now, not on the morning.
    if (top) {
      app.querySelector('.day').scrollTo({ top: 0, behavior: 'instant' });
      // It keeps the last thing that happened in sight above her.
      if (line()) app.querySelector('.day').scrollTo({ top: Math.max(0, line() - 88), behavior: 'instant' });
    }
  }

  const announce = (text) => { $('live').textContent = text; };

  /// Writes from the day as it stands at the tap. What is shown stays until
  /// the new sentence replaces it, and stays when writing fails.
  function update() {
    const f = read();
    if (S.writing || f.empty || S.data === 'loading' || S.next === 'nomodel') return;
    S.writing = true;
    S.error = false;
    announce('Writing the briefing');
    const mine = ++run;
    setTimeout(() => {
      if (mine !== run) return;
      S.writing = false;
      if (S.next === 'fails') {
        S.error = true;
        S.next = 'works'; // Once, so that Try again shows the way out.
        controls();
        announce('The briefing could not be updated');
      } else {
        S.report = { at: f.now, line: sampleLine(f), facts: f };
        announce(`Briefing updated at ${f.now}. ${S.report.line}`);
      }
      draw();
    }, 1400);
  }

  /// Opening asks for the briefing: it is written if there is none, or if the
  /// day has moved on from it.
  function open() {
    S.open = true;
    S.beat = 0;
    if (!current(read())) update();
  }

  const acts = {
    update: () => { update(); draw(); },
    toggle: () => { S.open ? S.open = false : open(); draw(); },
    open: () => { open(); draw({ focus: '#line' }); },
    close: () => { S.open = false; draw({ focus: '[data-act=open]' }); },
    finish: () => { S.walked = read().now; acts.close(); },
    next: () => { S.beat++; draw({ focus: '#line' }); },
    prev: () => { S.beat--; draw({ focus: '#line' }); },
    done: (id) => { S.ticks[id] = !(read().tasks.find((t) => t.id === id).status === 'Done'); draw(); },
    fold: () => { S.folded = !S.folded; draw(); },
    elsewhere: (id) => announce(`In the app this opens ${id}.`),
  };

  $('app').addEventListener('click', (e) => {
    const el = e.target.closest('[data-act]');
    if (el) acts[el.dataset.act](el.dataset.id);
  });
  $('app').addEventListener('change', (e) => {
    if (!e.target.dataset.tick) return;
    S.ticks[e.target.dataset.tick] = e.target.checked;
    draw();
  });
  $('app').addEventListener('keydown', (e) => {
    if (!S.open || S.proto === 'one-card' || S.proto === 'now') return;
    if (e.key === 'Escape') acts.close();
    if (S.proto !== 'walk') return;
    const button = { ArrowRight: 'next', ArrowLeft: 'prev' }[e.key];
    if (button && e.target.type !== 'checkbox') $('app').querySelector(`[data-act=${button}]:not(:disabled)`)?.click();
    if (e.key === 'Tab') { // The walk covers the day: Tab stays in it.
      const stops = [...$('app').querySelectorAll('.walk button:not(:disabled), .walk input')];
      const edge = e.shiftKey ? stops[0] : stops.at(-1);
      if (document.activeElement === edge) { e.preventDefault(); (e.shiftKey ? stops.at(-1) : stops[0]).focus(); }
    }
  });

  // ---- The bench ----------------------------------------------------------------

  const bench = {
    time: ['Time', { morning: '7:40 AM', later: '3:55 PM' }],
    data: ['Day', { full: 'Busy', empty: 'Empty', loading: 'Loading' }],
    next: ['Next update', { works: 'Works', fails: 'Fails once', nomodel: 'No model' }],
    width: ['Window', { full: 'Full width', phone: 'Phone' }],
    look: ['Look', { dark: 'Dark', light: 'Light' }],
  };
  function controls() {
    $('controls').innerHTML = Object.entries(bench).map(([key, [label, options]]) =>
      `<fieldset><legend>${label}</legend>${Object.entries(options).map(([value, text]) =>
        `<label><input type="radio" id="${key}-${value}" name="${key}" value="${value}"${S[key] === value ? ' checked' : ''}><span>${text}</span></label>`).join('')}</fieldset>`).join('');
  }
  $('controls').addEventListener('change', (e) => {
    const { name, value } = e.target;
    S[name] = value;
    if (name === 'time' || name === 'data') {
      run++; // A briefing being written belongs to the day just left.
      // A later hour keeps the morning's briefing, as the app would.
      const kept = name === 'time' && value === 'later' ? S.report : null;
      Object.assign(S, initial(), { report: kept, walked: kept ? S.walked : null });
    }
    draw({ top: name !== 'next' && name !== 'look' });
  });
  function go(id) {
    run++;
    Object.assign(S, { proto: id, writing: false, error: false, open: false, beat: 0 });
    draw({ top: true });
  }
  $('tabs').addEventListener('click', (e) => {
    const id = e.target.dataset.proto;
    if (id) { location.hash = id; $('tabs').querySelector(`[data-proto="${id}"]`)?.focus(); }
  });
  addEventListener('hashchange', () => {
    const id = location.hash.slice(1);
    if (prototypes[id] && id !== S.proto) go(id);
  });

  controls();
  draw({ top: true });
}
