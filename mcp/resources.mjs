// The resources the server offers for one rule: the readings it takes, what it leaves
// out, and its whole page. Pure text work on the rule's own markdown; no file reading
// here, so it can be tested apart from the disk.

export const SCHEME = 'uk-proved-rules://rules/';

// The text of the first level-2 section whose heading starts with one of `starts`
// (case set aside, after trimming), or null when there is none. The section runs from
// its heading line to the line before the next `## ` line, or to the end. A `## ` line
// inside a fenced code block is not a heading.
export function section(markdown, starts) {
  const wanted = starts.map(s => s.trim().toLowerCase());
  const lines = markdown.split('\n');
  let inFence = false;
  let begin = -1;
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (line.startsWith('```')) {
      inFence = !inFence;
      continue;
    }
    if (inFence || !line.startsWith('## ')) continue;
    if (begin === -1) {
      if (wanted.some(w => line.slice(3).trim().toLowerCase().startsWith(w))) begin = i;
    } else {
      return close(lines.slice(begin, i));
    }
  }
  return begin === -1 ? null : close(lines.slice(begin));
}

// The section with its heading line, trailing blank lines dropped, ending in one newline.
const close = lines => `${lines.slice(0, findLast(lines, l => l.trim() !== '') + 1).join('\n')}\n`;
const findLast = (lines, keep) => lines.reduce((at, l, i) => (keep(l) ? i : at), -1);

// The resources of one rule, as full resource objects with their text. A part whose
// section is missing from the page is left out, so a page without those headings offers
// only its whole page.
export function resourcesFor(name, title, markdown) {
  const parts = [
    {
      part: 'page',
      heading: null,
      resourceTitle: `${title}: the whole rule page`,
      description:
        'The whole page for this rule: the source quoted, what is proved, the readings taken, what is left out and the worked examples.',
    },
    {
      part: 'readings',
      heading: ['Readings taken', 'Which reading'],
      resourceTitle: `${title}: readings taken`,
      description:
        'The choices of reading this rule takes where its source leaves room, and what the other reading would give. Read it when a case turns on how the source is read.',
    },
    {
      part: 'left-out',
      heading: ['What is left out'],
      resourceTitle: `${title}: what is left out`,
      description:
        "What this rule does not cover. Read it before relying on an answer for an unusual case.",
    },
  ];
  return parts
    .map(({ part, heading, resourceTitle, description }) => ({
      uri: `${SCHEME}${name}/${part}`,
      name: `${name}/${part}`,
      title: resourceTitle,
      description,
      mimeType: 'text/markdown',
      text: heading === null ? markdown : section(markdown, heading),
    }))
    .filter(resource => resource.text !== null);
}
