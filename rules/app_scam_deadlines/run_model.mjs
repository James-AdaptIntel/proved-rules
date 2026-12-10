// Runs the time limits of a claim through the module emitted from MODEL.bend.
//
//   node run_model.mjs examples.json   a readable list of the worked examples
//   node run_model.mjs < cases.json    JSON in, JSON out, for the pytest
//
// Dates are written YYYY-MM-DD. The facts are
//   {reported_on, bank_holidays: [date, ...],
//    information_requests: [{requested_on, answered_on}, ...],
//    paid_on,
//    contribution: {notified_on, paid_on}}
// bank_holidays is optional. Left out, the module's own list is used: GOV.UK's bank
// holidays for England and Wales, Scotland and Northern Ireland together, to 31 December
// 2029 (holidays_on_file in MODEL.bend), and a claim with a day it counts to that could
// fall after that day is refused. A list given is used in its place, even an empty one.
// Every answer says which list was used (bank_holidays_used). A request not yet answered
// leaves answered_on out. information_requests, paid_on, contribution and
// contribution.paid_on are optional.
// The answer is described in rule.json. Every date and every yes or no in it comes from
// the module. This file checks what it is given, writes years as the module counts them
// (from 2000), and lays the module's answers out, and does no working.
import model from './app_scam_deadlines.mjs';

const refuse = text => {
  throw new RangeError(text);
};

// The Faster Payments reimbursement rules began on this day.
const START = '2024-10-07';
const LAST = '2199-12-31';

// A real day of the calendar, written YYYY-MM-DD, from 2000 to 2199.
const date = (value, name) => {
  const parts = typeof value === 'string' ? /^(\d{4})-(\d{2})-(\d{2})$/.exec(value) : null;
  if (!parts) refuse(`${name} must be a date written YYYY-MM-DD`);
  const [year, month, day] = parts.slice(1).map(Number);
  const real = new Date(Date.UTC(2000, month - 1, day));
  real.setUTCFullYear(year);
  if (real.getUTCFullYear() !== year || real.getUTCMonth() !== month - 1 || real.getUTCDate() !== day) {
    refuse(`${name} is not a day of the calendar: ${value}`);
  }
  if (value < '2000-01-01' || value > LAST) refuse(`${name} must be from 2000-01-01 to ${LAST}`);
  return { $: 'Date', year: year - 2000, month, day };
};

const two = n => String(n).padStart(2, '0');
const written = d => `${Number(d.year) + 2000}-${two(Number(d.month))}-${two(Number(d.day))}`;

// A day of the answer. No bank holiday after the last day can be given, so a day that
// falls after it could not have been counted with its bank holidays, and is refused.
const inTheAnswer = (d, name) => {
  const day = written(d);
  if (day > LAST) refuse(`${name} would fall after ${LAST}, and bank holidays after that day cannot be given`);
  return day;
};

const only = (object, names, what) => {
  if (typeof object !== 'object' || object === null || Array.isArray(object)) refuse(`${what} must be an object`);
  for (const key of Object.keys(object)) {
    if (!names.includes(key)) refuse(`${key} is not one of the facts of ${what}`);
  }
};

// Array.from reads a gap in a list as a missing entry, which is then refused.
const each = (value, name, most) => {
  if (!Array.isArray(value)) refuse(`${name} must be a list`);
  if (value.length > most) refuse(`${name} must list no more than ${most}`);
  return Array.from(value);
};

const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });

// Where the list on file came from. These are strings, not figures: test_model.py checks
// them against sources.json, so one cannot be refreshed without the other.
const ON_FILE = {
  list: 'https://www.gov.uk/bank-holidays.json',
  read_on: '2026-12-09',
  sha256: 'd699abfad684b428392302cd9f3fd32f3550ff11ede9e6870954e5ea9046dd2c',
};

const FACTS = ['reported_on', 'bank_holidays', 'information_requests', 'paid_on', 'contribution'];

export function assess(input) {
  only(input, FACTS, 'a claim');
  const reported = date(input.reported_on, 'reported_on');
  if (input.reported_on < START) refuse(`reported_on is before ${START}, the day the reimbursement rules began`);
  const given = input.bank_holidays !== undefined;
  const holidays = given
    ? list(each(input.bank_holidays, 'bank_holidays', 400).map((d, i) => date(d, `bank_holidays[${i}]`)))
    : model['holidays_on_file']();
  const lastOnFile = written(model['last_day_on_file']());
  const beyondTheList = what => refuse(`${what} would fall after ${lastOnFile}, the last day the bank holidays on file cover: give bank_holidays`);

  const requests = input.information_requests === undefined ? [] : each(input.information_requests, 'information_requests', 100);
  const pauses = list(requests.map((r, i) => {
    const at = `information_requests[${i}]`;
    only(r, ['requested_on', 'answered_on'], 'a request for information');
    const requested = date(r.requested_on, `${at}.requested_on`);
    // Rule 4.5: the clock is stopped by a request made while the claim is being assessed.
    if (r.requested_on < input.reported_on) refuse(`${at}.requested_on is before reported_on`);
    if (r.answered_on === undefined) return { $: 'Pause', requested, waiting: true, answered: requested };
    const answered = date(r.answered_on, `${at}.answered_on`);
    if (r.answered_on < r.requested_on) refuse(`${at}.answered_on is before its requested_on`);
    return { $: 'Pause', requested, waiting: false, answered };
  }));

  // With the list on file, the module says no day is found for a day past the end of the list.
  const close = given ? model['close_days'](reported, holidays) : model['close_days_on_file'](reported);
  if (!model['found'](close)) {
    if (!given) beyondTheList('the 35th business day after reported_on');
    refuse('no 35th business day comes within 366 days of reported_on: check bank_holidays');
  }
  const pay = model['pay_days'](reported, holidays, pauses);
  const limit = model['limit_days'](reported, holidays, pauses);
  const fifth = model['found'](pay);

  const answer = {
    bank_holidays_used: given ? { source: 'given' } : { source: 'on_file', ...ON_FILE, covers_to: lastOnFile },
    thirty_fifth_business_day: inTheAnswer(model['ahead'](close, reported), 'the 35th business day'),
    fifth_counted_day: fifth ? written(model['ahead'](pay, reported)) : null,
    time_limit: written(model['ahead'](limit, reported)),
    time_limit_is_the_fifth_counted_day: fifth,
  };
  if (input.paid_on !== undefined) {
    const paid = date(input.paid_on, 'paid_on');
    if (input.paid_on < input.reported_on) refuse('paid_on is before reported_on');
    answer.paid_within_the_time_limit = model['in_time'](paid, limit, reported);
  }

  if (input.contribution !== undefined) {
    only(input.contribution, ['notified_on', 'paid_on'], 'contribution');
    const notified = date(input.contribution.notified_on, 'contribution.notified_on');
    if (input.contribution.notified_on < input.reported_on) refuse('contribution.notified_on is before reported_on');
    // Rule 5.1: the contribution "shall become payable" once the sending firm has paid the
    // victim, and rule 5.9(1) forbids a request for it before then. A notice dated before
    // the day the victim was paid starts no time limit, so there is no day to give.
    if (input.paid_on !== undefined && input.contribution.notified_on < input.paid_on) {
      refuse('contribution.notified_on is before paid_on: the contribution becomes payable only once the victim has been paid (rule 5.1), and it must not be asked for before then (rule 5.9(1))');
    }
    const due = given ? model['contribution_days'](notified, holidays) : model['contribution_days_on_file'](notified);
    if (!model['found'](due)) {
      if (!given) beyondTheList('the 5th business day after contribution.notified_on');
      refuse('no fifth business day comes within 366 days of contribution.notified_on: check bank_holidays');
    }
    answer.contribution = { due_by: inTheAnswer(model['ahead'](due, notified), 'the day the contribution is due') };
    if (input.contribution.paid_on !== undefined) {
      const paid = date(input.contribution.paid_on, 'contribution.paid_on');
      if (input.contribution.paid_on < input.contribution.notified_on) refuse('contribution.paid_on is before contribution.notified_on');
      answer.contribution.paid_in_time = model['in_time'](paid, due, notified);
    }
  }
  return answer;
}

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = assess;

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
      const keep = facts => Object.fromEntries(Object.entries(facts).filter(([key]) => FACTS.includes(key)));
      for (const example of file.cases) {
        const got = assess(keep({ ...file.defaults, ...example }));
        const due = got.contribution ? `\tcontribution by ${got.contribution.due_by}` : '';
        console.log(`pay by ${got.time_limit}\tclose by ${got.thirty_fifth_business_day}${due}\t${example.name}`);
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
