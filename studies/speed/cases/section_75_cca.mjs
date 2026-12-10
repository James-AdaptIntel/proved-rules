// Made-up section 75 claims, for timing the rule section_75_cca over many claims
// (../speed.mjs): the complaints a card issuer or lender would put through it, most of them
// on a credit card. Seeded, so the same seed and size give the same claims. The figures it
// gives are of no interest: only how long the rule takes.
//
// The facts are those rules/section_75_cca/rule.json takes. A fact the rule needs only in
// some cases (repayment_by_periods, lender_knew_what_the_credit_was_for, secured_on_land and
// section 75A's facts) is given in those cases, as its page asks.
import { checkSeedAndSize, drawing } from '../draw.mjs';

export const ASSUMPTIONS = {
  product: {
    label: 'Credit used: a credit card 72%, a point of sale loan 12%, a personal loan 7%, buy now pay later 4%, a charge card 3%, hire purchase 2%.',
    shares: [['credit_card', 0.72], ['point_of_sale_loan', 0.12], ['personal_loan', 0.07], ['buy_now_pay_later', 0.04], ['charge_card', 0.03], ['hire_purchase', 0.02]],
  },
  made_on: {
    label: 'Agreement made, uniform by day: a credit card or charge card from 1 January 1995, a point of sale or personal loan from 1 January 2005, hire purchase from 1 January 2008, buy now pay later from 1 January 2021; all to 30 November 2026.',
    card_from: '1995-01-01', loan_from: '2005-01-01', hire_purchase_from: '2008-01-01', bnpl_from: '2021-01-01', to: '2026-11-30',
  },
  credit_card: {
    label: 'Credit card: regulated for 98% (the rest a business card); used to pay the supplier for 97%, and for the rest cash drawn on the card and spent there, the lender not knowing what for. Arrangements with the supplier made before for 95%, expected for 5% (a cash withdrawal has none). A balance may be carried.',
    regulated_share: 0.98, cash_share: 0.03, expected_share: 0.05,
  },
  charge_card: {
    label: 'Charge card: cleared each month in one payment; regulated for half (one with significant charges).',
    regulated_share: 0.5,
  },
  point_of_sale_loan: {
    label: 'Point of sale loan: regulated, paying the supplier under arrangements made before, not secured; it finances only this supply, arranged by the supplier for 95% and naming the goods or service for 90%. The order is worth 1 to 1.5 times the items complained of; the credit is the order less a deposit of 0% to 20%. For home improvements (20%), no other security. Not for a business.',
    supplier_helped_share: 0.95, names_goods_share: 0.90, order_from: 1, order_to: 1.5, deposit_most: 0.20, renovation_share: 0.20,
  },
  buy_now_pay_later: {
    label: 'Buy now pay later: regulated only if made on or after 15 July 2026; paying the supplier under arrangements made before, not secured; it finances only this supply, arranged by the supplier, naming the goods for half. The credit is the whole order, 1 to 1.3 times the items complained of. Not for a business.',
    regulated_from: '2026-07-15', names_goods_share: 0.5, order_from: 1, order_to: 1.3,
  },
  personal_loan: {
    label: 'Personal loan: regulated, paid to the borrower to spend as they choose, no arrangements with the supplier, the lender not knowing what for.',
  },
  hire_purchase: {
    label: 'Hire purchase: regulated; the lender is the seller.',
  },
  items: {
    label: 'Items complained of: 1 for 80%, 2 to 4 for the rest, uniform; on a log scale, to the penny: on a card £15 to £8,000 (3% of card claims are a car or similar, £8,000 to £45,000); a point of sale loan £300 to £25,000; a personal loan £1,000 to £35,000; buy now pay later £10 to £800; hire purchase £5,000 to £40,000 (one item).',
    one_share: 0.8, more_from: 2, more_to: 4,
    card_from_pence: 1_500, card_to_pence: 800_000, card_large_share: 0.03, card_large_from_pence: 800_000, card_large_to_pence: 4_500_000,
    point_of_sale_from_pence: 30_000, point_of_sale_to_pence: 2_500_000,
    personal_loan_from_pence: 100_000, personal_loan_to_pence: 3_500_000,
    bnpl_from_pence: 1_000, bnpl_to_pence: 80_000,
    hire_purchase_from_pence: 500_000, hire_purchase_to_pence: 4_000_000,
  },
  transaction: {
    label: 'The claim: some of the price paid with this credit for 98%; a breach of contract for 85%; a misrepresentation for 25%; over the credit limit (running accounts only) 2%.',
    paid_with_credit_share: 0.98, breach_share: 0.85, misrepresentation_share: 0.25, over_limit_share: 0.02,
  },
  supplier: {
    label: 'Pursuing the supplier, for credit that finances only this supply: nothing yet for 40%; contacted with no response 20%; insolvent 10%; cannot be traced 5%; reasonable steps taken without satisfaction 20%; a settlement accepted 5%.',
    shares: [[{}, 0.40], [{ contacted_but_no_response: true }, 0.20], [{ insolvent: true }, 0.10], [{ cannot_be_traced: true }, 0.05], [{ reasonable_steps_taken: true }, 0.20], [{ reasonable_steps_taken: true, settlement_accepted: true }, 0.05]],
  },
};

function itemsOf(draw, from, to, single = false) {
  const I = ASSUMPTIONS.items;
  const count = single || draw.chance(I.one_share) ? 1 : draw.between(I.more_from, I.more_to);
  return Array.from({ length: count }, () => ({ cash_price_pence: draw.logBetween(from, to) }));
}

const total = items => items.reduce((sum, item) => sum + item.cash_price_pence, 0);

function claimFor(draw, product) {
  const A = ASSUMPTIONS;
  const M = A.made_on;
  const I = A.items;
  const notLinked = { finances_only_this_supply: false };
  switch (product) {
    case 'credit_card': {
      const C = A.credit_card;
      const cash = draw.chance(C.cash_share);
      const large = draw.chance(I.card_large_share);
      return {
        agreement: {
          made_on: draw.dayBetween(M.card_from, M.to),
          regulated: draw.chance(C.regulated_share),
          credit_use: cash ? 'free_to_spend' : 'pays_a_supplier',
          arrangements_with_the_supplier: cash ? 'none' : draw.chance(C.expected_share) ? 'expected' : 'made_before',
          ...(cash ? { lender_knew_what_the_credit_was_for: false } : {}),
          running_account: true,
          repayment_by_periods: { must_clear_each_period_in_one_payment: false },
        },
        items: large ? itemsOf(draw, I.card_large_from_pence, I.card_large_to_pence, true) : itemsOf(draw, I.card_from_pence, I.card_to_pence),
        linked_credit: notLinked,
        running: true,
      };
    }
    case 'charge_card':
      return {
        agreement: {
          made_on: draw.dayBetween(M.card_from, M.to),
          regulated: draw.chance(A.charge_card.regulated_share),
          credit_use: 'pays_a_supplier',
          arrangements_with_the_supplier: 'made_before',
          running_account: true,
          repayment_by_periods: { must_clear_each_period_in_one_payment: true, longest_period_months: 1 },
        },
        items: itemsOf(draw, I.card_from_pence, I.card_to_pence),
        linked_credit: notLinked,
        running: true,
      };
    case 'point_of_sale_loan': {
      const P = A.point_of_sale_loan;
      const items = itemsOf(draw, I.point_of_sale_from_pence, I.point_of_sale_to_pence);
      const order = Math.round(total(items) * (P.order_from + draw.random() * (P.order_to - P.order_from)));
      const credit = Math.round(order * (1 - draw.random() * P.deposit_most));
      const renovation = draw.chance(P.renovation_share);
      return {
        agreement: {
          made_on: draw.dayBetween(M.loan_from, M.to),
          regulated: true,
          credit_use: 'pays_a_supplier',
          arrangements_with_the_supplier: 'made_before',
          secured_on_land: false,
          running_account: false,
        },
        items,
        linked_credit: {
          finances_only_this_supply: true,
          supplier_helped_arrange_the_credit: draw.chance(P.supplier_helped_share),
          agreement_names_the_goods_or_service: draw.chance(P.names_goods_share),
          cash_value_pence: order,
          amount_of_credit_pence: credit,
          ...(renovation ? { for_renovating_residential_property: true, other_security_given: false } : {}),
          mainly_for_business: false,
          supplier: { ...draw.weighted(A.supplier.shares) },
        },
        running: false,
      };
    }
    case 'buy_now_pay_later': {
      const B = A.buy_now_pay_later;
      const made = draw.dayBetween(M.bnpl_from, M.to);
      const items = itemsOf(draw, I.bnpl_from_pence, I.bnpl_to_pence);
      const order = Math.round(total(items) * (B.order_from + draw.random() * (B.order_to - B.order_from)));
      return {
        agreement: {
          made_on: made,
          regulated: made >= B.regulated_from,
          credit_use: 'pays_a_supplier',
          arrangements_with_the_supplier: 'made_before',
          secured_on_land: false,
          running_account: false,
        },
        items,
        linked_credit: {
          finances_only_this_supply: true,
          supplier_helped_arrange_the_credit: true,
          agreement_names_the_goods_or_service: draw.chance(B.names_goods_share),
          cash_value_pence: order,
          amount_of_credit_pence: order,
          mainly_for_business: false,
          supplier: { ...draw.weighted(A.supplier.shares) },
        },
        running: false,
      };
    }
    case 'personal_loan':
      return {
        agreement: {
          made_on: draw.dayBetween(M.loan_from, M.to),
          regulated: true,
          credit_use: 'free_to_spend',
          arrangements_with_the_supplier: 'none',
          lender_knew_what_the_credit_was_for: false,
          running_account: false,
        },
        items: itemsOf(draw, I.personal_loan_from_pence, I.personal_loan_to_pence, true),
        linked_credit: notLinked,
        running: false,
      };
    default:
      return {
        agreement: {
          made_on: draw.dayBetween(M.hire_purchase_from, M.to),
          regulated: true,
          credit_use: 'buys_from_the_lender',
          arrangements_with_the_supplier: 'none',
          running_account: false,
        },
        items: itemsOf(draw, I.hire_purchase_from_pence, I.hire_purchase_to_pence, true),
        linked_credit: notLinked,
        running: false,
      };
  }
}

export function makeCases(seed, size) {
  checkSeedAndSize(seed, size);
  const A = ASSUMPTIONS;
  const T = A.transaction;
  const draw = drawing(seed);
  const claims = [];
  for (let i = 0; i < size; i++) {
    const product = draw.weighted(A.product.shares);
    const { agreement, items, linked_credit, running } = claimFor(draw, product);
    const transaction = {
      paid_with_this_credit: draw.chance(T.paid_with_credit_share),
      misrepresentation: draw.chance(T.misrepresentation_share),
      breach_of_contract: draw.chance(T.breach_share),
    };
    if (running && draw.chance(T.over_limit_share)) transaction.exceeded_credit_limit_or_broke_a_term = true;
    claims.push({ id: `P${String(i + 1).padStart(6, '0')}`, agreement, transaction, items, linked_credit });
  }
  return claims;
}
