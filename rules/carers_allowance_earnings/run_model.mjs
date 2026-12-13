// Runs a case through the module emitted from MODEL.bend.
//
//   node run_model.mjs examples.json   a readable list of the worked examples
//   node run_model.mjs < cases.json    JSON in, JSON out, for the pytest
//
// A page imports `assess`; Node's own modules are loaded only for the command line.
//
// Time is in benefit weeks, numbered from 0 (the week before the first week assessed).
// Money is whole pence of net earnings. A case is
//   {limit_pence, weekly_rate_pence, weeks,
//    pays: [{pence, due, next?, source?, kind?, period, days?, spread_limit_pence?, least_weeks?}],
//    facts?: {not_every_week?, cycle_weeks?},
//    averaging?: [{rule: "cycle"|"other", from_week, weeks, apply_from_week, apply_weeks}],
//    absent_weeks?, disregarded_weeks?, limit_changes?: [{from_week, limit_pence}]}
// weeks: how many weeks to assess (weeks 1 to `weeks`, from earnings in weeks 0 to weeks-1).
// due: the week the payment is due. next: the week the next regular payment is due.
// source: a number for the employer (default 0). kind: "regular" (default), "one_off" (a
// bonus or other different kind) or "arrears" (back pay beside the regular pay).
// period: "days" (with days), "month", "three_months", "year", or "none" for a payment not
// made in respect of a period, which takes spread_limit_pence (default: the limit in the
// week it is due) and least_weeks (0, the default, or 1) and no `next`.
// The answer is
//   {treated_as_employed: [...], weeks_lost, allowance_lost_pence, averaging_used,
//    earnings_pence: [...], assessed_pence: [...]}
// treated_as_employed[i] is about week i+1. earnings_pence and assessed_pence are weekly
// earnings in weeks 0 to weeks-1, before and after averaging, with any fraction of a penny
// dropped.
import model from './carers_allowance_earnings.mjs';

const refuse = text => {
  throw new RangeError(text);
};

// The largest number the built module takes: 2^48 - 1.
const LARGEST = 281474976710655;
// The most weeks, and the most entries in any list. The built module walks its lists one
// call deep for each entry; at 4,000 weeks with an average Node runs out of call stack.
const MOST = 1000;

const whole = (value, name, least = 0) => {
  if (!Number.isSafeInteger(value) || value < least) refuse(`${name} must be a whole number of at least ${least}`);
  if (value > LARGEST) refuse(`${name} must be no more than ${LARGEST}`);
  return value;
};

const only = (object, names, what) => {
  if (typeof object !== 'object' || object === null || Array.isArray(object)) refuse(`${what} must be an object`);
  for (const [key, value] of Object.entries(object)) {
    if (!names.includes(key)) refuse(`${key} is not one of the facts of ${what}`);
    // A fact that may be left out is left out, not given as null: null is not its default.
    if (value === null || value === undefined) refuse(`${key} must be left out or given, not ${value}`);
  }
};

// Array.from reads a gap in a list as a missing entry, which is then refused.
const each = (value, name) => {
  if (!Array.isArray(value)) refuse(`${name} must be a list`);
  if (value.length > MOST) refuse(`${name} may hold at most ${MOST} entries`);
  return Array.from(value);
};

const INPUT = ['limit_pence', 'weekly_rate_pence', 'weeks', 'pays', 'facts', 'averaging', 'absent_weeks',
  'disregarded_weeks', 'limit_changes'];
const PAYMENT = ['pence', 'due', 'next', 'source', 'kind', 'period', 'days', 'spread_limit_pence', 'least_weeks'];
// The facts of a payment that only some periods use. rule.json says to leave the others out.
const USED_ONLY_BY = { next: ['days', 'month', 'three_months', 'year'], days: ['days'],
  spread_limit_pence: ['none'], least_weeks: ['none'] };

const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });

const array = xs => {
  const out = [];
  for (let node = xs; node.$ === 'Con'; node = node.tail) out.push(node.head);
  return out;
};

const PERIODS = { month: 'Month', three_months: 'ThreeMonths', year: 'Year' };
const KINDS = { regular: 'Regular', one_off: 'OneOff', arrears: 'Arrears' };

const period = (p, limit) => {
  if (p.period === 'days') return { $: 'Days', days: whole(p.days, 'days', 1) };
  if (p.period === 'none') {
    const least = whole(p.least_weeks ?? 0, 'least_weeks');
    if (least > 1) throw new RangeError('least_weeks is 0 or 1');
    return { $: 'NoPeriod', limit: whole(p.spread_limit_pence ?? limit, 'spread_limit_pence'), least };
  }
  return { $: PERIODS[p.period] };
};

const payment = (p, limit) => {
  if (p.period !== 'days' && p.period !== 'none' && !Object.hasOwn(PERIODS, p.period)) refuse(`unknown period: ${p.period}`);
  for (const [key, periods] of Object.entries(USED_ONLY_BY)) {
    if (p[key] !== undefined && !periods.includes(p.period)) refuse(`${key} is not used with period "${p.period}": leave it out`);
  }
  const kind = p.kind ?? 'regular';
  if (!Object.hasOwn(KINDS, kind)) throw new RangeError(`unknown kind: ${kind}`);
  const due = whole(p.due, 'due');
  return {
    $: 'Pay',
    pence: whole(p.pence, 'pence'),
    due,
    next: p.period === 'none' ? due : whole(p.next, 'next', due + 1),
    source: whole(p.source ?? 0, 'source'),
    kind: { $: KINDS[kind] },
    period: period(p, limit),
  };
};

// Regulation 6(3) is modelled only where one one-off payment falls due inside a regular
// payment's weeks (or none follows within its own weeks).
const refuseUnmodelledOverlap = pays => {
  const regular = pays.filter(p => p.kind.$ === 'Regular');
  const moved = [];
  for (const p of pays.filter(q => q.kind.$ === 'OneOff')) {
    const mine = regular.filter(r => r.source === p.source);
    const inside = mine.some(r => r.due <= p.due && p.due < r.due + model['Pay.weeks'](r));
    const runsInto = mine.some(r => p.due < r.due && r.due < p.due + model['Pay.weeks'](p));
    if (!inside && runsInto) {
      throw new RangeError('a one-off payment that starts before the regular pay it overlaps is not modelled');
    }
    const weeks = model['Pay.weeks'](p);
    if (!inside || weeks === 0) continue;
    const first = model['Pay.first_week'](p, list(pays));
    if (moved.some(m => m.source === p.source && first < m.end && m.first < first + weeks)) {
      throw new RangeError('two one-off payments moved past regular pay into the same weeks are not modelled');
    }
    moved.push({ source: p.source, first, end: first + weeks });
  }
};

// An average is taken over weeks that were supplied, never over part of what was asked.
const step = (s, weeks, absent) => {
  only(s, ['rule', 'from_week', 'weeks', 'apply_from_week', 'apply_weeks'], 'an averaging step');
  if (s.rule !== 'cycle' && s.rule !== 'other') throw new RangeError(`unknown rule: ${s.rule}`);
  const first = whole(s.from_week, 'from_week');
  const length = whole(s.weeks, 'averaging.weeks', 1);
  const applyFirst = whole(s.apply_from_week, 'apply_from_week');
  const applyLength = whole(s.apply_weeks, 'apply_weeks', 1);
  if (first + length > weeks) refuse('an averaging period must lie within weeks 0 to weeks - 1');
  if (applyFirst + applyLength > weeks) refuse('the weeks an average is applied to must lie within weeks 0 to weeks - 1');
  if (s.rule === 'cycle' && absent.slice(first, first + length).every(Boolean)) {
    throw new RangeError('every week of the cycle is marked absent: nothing to average');
  }
  return {
    $: 'Step',
    by_cycle: s.rule === 'cycle',
    first,
    weeks: length,
    apply_first: applyFirst,
    apply_weeks: applyLength,
  };
};

const marks = (weeks, given = [], name) => {
  const chosen = each(given, name);
  chosen.forEach(w => {
    if (whole(w, name) >= weeks) throw new RangeError(`${name} must be below ${weeks}`);
  });
  const set = new Set(chosen);
  return Array.from({ length: weeks }, (_, i) => set.has(i));
};

export function assess(input) {
  try {
    return judged(input);
  } catch (error) {
    // The module throws a string when exact fractions outgrow JavaScript's numbers.
    if (typeof error === 'string') throw new RangeError(`too large to work out exactly (${error})`);
    throw error;
  }
}

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = assess;

function judged(input) {
  only(input, INPUT, 'a case');
  const weeks = whole(input.weeks, 'weeks', 1);
  if (weeks > MOST) refuse(`weeks must be no more than ${MOST}`);
  const limit = whole(input.limit_pence, 'limit_pence');
  const rate = whole(input.weekly_rate_pence, 'weekly_rate_pence');
  // Every change is checked here, whether or not it falls within the weeks assessed.
  const changes = each(input.limit_changes ?? [], 'limit_changes')
    .map(c => {
      only(c, ['from_week', 'limit_pence'], 'a limit change');
      return { from: whole(c.from_week, 'limit_changes.from_week'), limit: whole(c.limit_pence, 'limit_changes.limit_pence') };
    })
    .sort((a, b) => a.from - b.from);
  const limitIn = week => changes.reduce((l, c) => (week >= c.from ? c.limit : l), limit);
  const limits = Array.from({ length: weeks }, (_, i) => limitIn(i + 1));
  // Listed in the order treated as paid. A one-off is spread by the limit when it is due.
  const pays = each(input.pays, 'pays')
    .map(p => {
      only(p, PAYMENT, 'a payment');
      return payment(p, limitIn(whole(p.due, 'due')));
    })
    .sort((a, b) => a.due - b.due);
  refuseUnmodelledOverlap(pays);
  if (input.facts !== undefined) only(input.facts, ['not_every_week', 'cycle_weeks'], 'facts');
  const notEveryWeek = input.facts?.not_every_week ?? false;
  if (typeof notEveryWeek !== 'boolean') throw new RangeError('not_every_week must be true or false');
  const facts = {
    $: 'Facts',
    not_every_week: notEveryWeek,
    cycle: whole(input.facts?.cycle_weeks ?? 0, 'cycle_weeks'),
  };
  const absent = marks(weeks, input.absent_weeks, 'absent_weeks');
  const steps = each(input.averaging ?? [], 'averaging').map(s => step(s, weeks, absent));
  const disregarded = marks(weeks, input.disregarded_weeks, 'disregarded_weeks');

  const before = model['earnings'](list(pays), weeks);
  const used = steps.length > 0 && model['permitted'](facts, list(steps), before);
  const after = model['averaged'](facts, list(steps), list(absent), before);
  const answers = model['judge'](list(limits), after, list(disregarded));
  const pence = amounts => array(amounts).map(a => Math.floor(a.num / a.den));
  return {
    treated_as_employed: array(answers),
    weeks_lost: model['count'](answers),
    allowance_lost_pence: model['allowance_lost'](rate, answers),
    averaging_used: used,
    earnings_pence: pence(before),
    assessed_pence: pence(after),
  };
}

const isPlain = v => typeof v === 'object' && v !== null && !Array.isArray(v);

// examples.json writes a payment repeated at a fixed interval once:
// {..., "repeat": {"times": n, "every": weeks}}.
export function expand(input) {
  if (!isPlain(input)) refuse('case must be an object');
  const { pays, ...rest } = input;
  if (!Array.isArray(pays)) refuse('pays must be a list');
  if (pays.length > MOST) refuse(`pays may hold at most ${MOST} entries`);
  const expanded = [];
  for (let i = 0; i < pays.length; i += 1) {
    const entry = pays[i];
    if (!isPlain(entry)) refuse(`pays[${i}] must be an object`);
    const { repeat, ...p } = entry;
    let times = 1;
    let every = 0;
    if (repeat !== undefined) {
      if (!isPlain(repeat)) refuse(`pays[${i}].repeat must be an object`);
      if (!Number.isSafeInteger(repeat.times) || repeat.times < 0 || repeat.times > MOST) {
        refuse(`pays[${i}].repeat.times must be a whole number from 0 to ${MOST}`);
      }
      if (!Number.isSafeInteger(repeat.every)) {
        refuse(`pays[${i}].repeat.every must be a whole number`);
      }
      times = repeat.times;
      every = repeat.every;
    }
    if (expanded.length + times > MOST) refuse(`pays may hold at most ${MOST} entries`);
    for (let k = 0; k < times; k += 1) {
      expanded.push({
        ...p,
        due: p.due + k * every,
        ...(p.next === undefined ? {} : { next: p.next + k * every }),
      });
    }
  }
  return { ...rest, pays: expanded };
}

// A worked example also carries its name, expected answer, working and source.
const keep = facts => Object.fromEntries(Object.entries(facts).filter(([key]) => INPUT.includes(key)));

if (globalThis.process?.argv?.[1]) {
  const { readFileSync, realpathSync } = await import('node:fs');
  const { fileURLToPath } = await import('node:url');
  // Both paths are resolved, so a link to this file runs it too, even where node keeps the
  // link's path; a first argument that is not a file (as when the module is imported from
  // `node -e`) means it is not being run.
  const real = path => {
    try {
      return realpathSync(path);
    } catch {
      return null;
    }
  };
  const self = real(fileURLToPath(import.meta.url));
  if (self !== null && self === real(process.argv[1])) {
    if (process.argv[2]) {
      const file = JSON.parse(readFileSync(process.argv[2], 'utf8'));
      for (const c of file.cases) {
        const got = assess(keep(expand({ ...file.defaults, ...c })));
        console.log(`${got.weeks_lost} lost\t£${(got.allowance_lost_pence / 100).toFixed(2)}\t${c.name}`);
      }
    } else {
      const cases = JSON.parse(readFileSync(0, 'utf8'));
      process.stdout.write(JSON.stringify(cases.map(facts => {
        try {
          return { answer: assess(facts) };
        } catch (error) {
          if (error instanceof RangeError) return { refused: error.message };
          throw error;
        }
      })));
    }
  }
}
