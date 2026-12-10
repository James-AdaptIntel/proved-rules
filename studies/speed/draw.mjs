// Draws for the made-up cases in cases/: a small seeded generator (mulberry32, the same on
// every machine, as the motor finance book and the push payment claims use), and the few
// ways the generators draw from it. Dates are days since 1970-01-01, in UTC.

export function mulberry32(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export function checkSeedAndSize(seed, size) {
  if (!Number.isInteger(seed) || seed < 0 || seed > 0xffffffff) throw new RangeError('seed must be a whole number from 0 to 4294967295');
  if (!Number.isInteger(size) || size < 1) throw new RangeError('size must be a whole number from 1');
}

// The ways of drawing, all from one stream.
export function drawing(seed) {
  const random = mulberry32(seed);
  const draw = {
    random,
    // true with the given chance
    chance: share => random() < share,
    // a whole number from low to high, both included
    between: (low, high) => low + Math.floor(random() * (high - low + 1)),
    // spread evenly on a log scale from low to high, rounded to a whole number
    logBetween: (low, high) => Math.round(Math.exp(Math.log(low) + random() * Math.log(high / low))),
    // one of [[value, share], ...]; the shares add up to 1, and the last takes what is left
    weighted: pairs => {
      let roll = random();
      for (const [value, share] of pairs) {
        if (roll < share) return value;
        roll -= share;
      }
      return pairs.at(-1)[0];
    },
    // a day from one day to another, both included, written YYYY-MM-DD
    dayBetween: (from, to) => dayText(draw.between(dayNumber(from), dayNumber(to))),
  };
  return draw;
}

const DAY = 86_400_000;
export const dayNumber = text => Date.parse(`${text}T00:00:00Z`) / DAY;
export const dayText = number => new Date(number * DAY).toISOString().slice(0, 10);
export const addDays = (text, days) => dayText(dayNumber(text) + days);
