// The motor finance book of studies/motor_finance_book, for timing the rule
// motor_finance_redress (../speed.mjs): each agreement's facts with its id, under the rules
// as made, as that study's first scenario gives them to the rule. The book is made there
// (book.mjs); nothing is drawn here. Like that scenario, it holds the voluntary terminations
// and repossessions the book plants, which the rule refuses on purpose.
import { ASSUMPTIONS, makeBook } from '../../motor_finance_book/book.mjs';

export { ASSUMPTIONS };

export const makeCases = (seed, size) => makeBook(seed, size).map(entry => ({ id: entry.id, ...entry.facts }));
