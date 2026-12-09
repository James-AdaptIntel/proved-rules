# Is the lender liable too? For one purchase paid for wholly or partly with credit: does
# section 75 of the Consumer Credit Act 1974 make the creditor jointly and severally liable
# with the supplier, does section 75A let the claim be pursued against the creditor, both,
# or neither?
#
# Written from sections 8, 10, 11, 12, 75, 75A, 187 and 189 of the Act as legislation.gov.uk
# gave them on 9 December 2026, and from the commencement and transitional provisions
# (Schedule 3, paragraph 15, to the Act; the Consumer Credit (Increase of Monetary Limits)
# Order 1983; regulations 99 to 101A of the Consumer Credit (EU Directive) Regulations
# 2010). README.md quotes the wording beside each part, says which reading is taken and
# lists what is left out. This is not advice about anyone's claim.
#
# Whether the supplier broke the contract or misrepresented, whether the agreement is a
# regulated one, what arrangements the creditor had with the supplier and whether the
# credit financed a transaction with that supplier are facts given to the rule. The rule
# works out what follows from them. A card scheme's chargeback is not decided here.

import Base

# Dates and sums of money
# -----------------------

# A date, with the year written in full: 20 May 1985 is Date{1985n, 5n, 20n}.
type Date is Data:
  Date{year: Nat, month: Nat, day: Nat}

# Is a strictly before b?
def before(a: Date, b: Date) -> Bool:
  match a:
    case Date{+year_a, +month_a, day_a}:
      match b:
        case Date{+year_b, +month_b, day_b}:
          Bool.or(Nat.is_lt(year_a, year_b), Bool.and(Nat.is_eq(year_a, year_b), Bool.or(Nat.is_lt(month_a, month_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_lt(day_a, day_b)))))

def on_or_after(a: Date, b: Date) -> Bool:
  Bool.not(before(a, b))

# A sum of money as whole thousands of pounds, the pounds left over (under a thousand) and
# the pence left over (under a hundred). The wrapper splits the sum it is given in pence,
# so that the proof checker never has to write out a number as large as £30,000 in pence.
# The comparison below is right only for sums split that way.
type Sum is Data:
  Sum{thousands: Nat, pounds: Nat, pence: Nat}

# Is a strictly more than b?
def more(a: Sum, b: Sum) -> Bool:
  match a:
    case Sum{+thousands_a, +pounds_a, pence_a}:
      match b:
        case Sum{+thousands_b, +pounds_b, pence_b}:
          Bool.or(Nat.is_lt(thousands_b, thousands_a), Bool.and(Nat.is_eq(thousands_a, thousands_b), Bool.or(Nat.is_lt(pounds_b, pounds_a), Bool.and(Nat.is_eq(pounds_a, pounds_b), Nat.is_lt(pence_b, pence_a)))))

# Which agreements are answered, and from when each provision applies
# -----------------------------------------------------------------

# The rule answers agreements made on or after 20 May 1985, the day the later of today's
# two price limits in section 75(3)(b) came into force. Section 75 itself applies to
# agreements made on or after 1 July 1977 (Schedule 3, paragraph 15). Those made between
# are left out, because a purchase on one before 20 May 1985 had a lower upper limit and
# the rule does not ask when the purchase was made.
def answerable(made: Date) -> Bool:
  on_or_after(made, Date{1985n, 5n, 20n})

# Regulations 101 and 101A of the 2010 Regulations: they could apply to an agreement made
# before 1 February 2011 where one of the conditions was met, for 101 on or after 30 April
# 2010 and for 101A on or after 26 August 2010. `early` says one was.
def applied_early(+made: Date, early: Bool) -> Bool:
  Bool.and(early, Bool.and(on_or_after(made, Date{2010n, 4n, 30n}), before(made, Date{2011n, 2n, 1n})))

# Section 75(3)(c) was put in by the 2010 Regulations, which "apply only to a regulated
# consumer credit agreement entered into on or after 1st February 2011" (regulation
# 100(1)), subject to regulations 101 and 101A.
def charge_card_words_apply(+made: Date, early: Bool) -> Bool:
  Bool.or(on_or_after(made, Date{2011n, 2n, 1n}), applied_early(made, early))

# Section 75A was put in by regulation 25 of the same Regulations, which regulation
# 100(3)(a) and (4)(a) also apply, from 1 February 2011, to agreements entered into "on or
# after 11th June 2010 and before 1st February 2011".
# Regulations 100(3) and (4) apply it "from 1st February 2011" to an agreement made from
# 11 June 2010 to 31 January 2011, which makes no difference to a claim pursued now.
def section_75a_applies_to(+made: Date, early: Bool) -> Bool:
  Bool.or(on_or_after(made, Date{2010n, 6n, 11n}), applied_early(made, early))

# The agreement
# -------------

# regulated: it is a regulated consumer credit agreement (sections 8 and 189).
# non_commercial: "not made by the creditor or owner in the course of a business carried on
# by him" (section 189). secured: it is secured on land. early: see above.
type Agreement is Data:
  Agreement{made: Date, regulated: Bool, non_commercial: Bool, secured: Bool, early: Bool}

# What the credit is for, section 11. CreditorSells: "to finance a transaction between the
# debtor and the creditor". PaysSupplier: "to finance a transaction between the debtor and
# a person" other than the creditor, whom the Act calls the supplier. FreeToUse:
# unrestricted-use, which includes credit "provided in such a way as to leave the debtor
# free to use it as he chooses" (section 11(3)). Refinances: "to refinance any existing
# indebtedness".
type Use is Data:
  CreditorSells{}
  PaysSupplier{}
  FreeToUse{}
  Refinances{}

# The arrangements between the creditor and the supplier under which the agreement was
# made (section 187): made before it, expected when it was made, or neither.
type Arrangements is Data:
  MadeBefore{}
  Expected{}
  NoArrangements{}

# use: what the credit is for. arrangements: as above. general_payments: the arrangements
# are ones section 187(3) disregards (payments to suppliers generally). current_account:
# ones section 187(3A) disregards (electronic transfer from a current account). knew: the
# creditor made the agreement knowing the credit was to be used to finance a transaction
# between the debtor and the supplier (section 12(c)).
type Chain is Data:
  Chain{use: Use, arrangements: Arrangements, general_payments: Bool, current_account: Bool, knew: Bool}

# Section 12: which of its paragraphs the agreement falls within, if any.
type Limb is Data:
  TwelveA{}
  TwelveB{}
  TwelveC{}
  OutsideTwelve{}

# Section 187(3) and (3A): arrangements that "shall be disregarded".
def regarded(disregard: Bool, arrangements: Arrangements) -> Arrangements:
  match disregard:
    case True{}:
      NoArrangements{}
    case False{}:
      arrangements

def if_knew(knew: Bool) -> Limb:
  match knew:
    case True{}:
      TwelveC{}
    case False{}:
      OutsideTwelve{}

# Section 12. (a) is the creditor's own sale. (b) is restricted-use credit for another
# supplier's, "under pre-existing arrangements, or in contemplation of future
# arrangements". (c) is unrestricted-use credit "under pre-existing arrangements" only,
# made "in the knowledge" of the transaction.
def limb(use: Use, arrangements: Arrangements, knew: Bool) -> Limb:
  match use:
    case CreditorSells{}:
      TwelveA{}
    case PaysSupplier{}:
      match arrangements:
        case MadeBefore{}:
          TwelveB{}
        case Expected{}:
          TwelveB{}
        case NoArrangements{}:
          OutsideTwelve{}
    case FreeToUse{}:
      match arrangements:
        case MadeBefore{}:
          if_knew(knew)
        case Expected{}:
          OutsideTwelve{}
        case NoArrangements{}:
          OutsideTwelve{}
    case Refinances{}:
      OutsideTwelve{}

def limb_of(chain: Chain) -> Limb:
  match chain:
    case Chain{use, arrangements, general_payments, current_account, knew}:
      limb(use, regarded(Bool.or(general_payments, current_account), arrangements), knew)

# Section 75(1) reaches an agreement "falling within section 12(b) or (c)".
def b_or_c(limb: Limb) -> Bool:
  match limb:
    case TwelveA{}:
      False{}
    case TwelveB{}:
      True{}
    case TwelveC{}:
      True{}
    case OutsideTwelve{}:
      False{}

# Section 75(3)(c)
# ----------------

# running: the agreement is for running-account credit. periodic: it provides for payments
# in relation to specified periods. months: the longest such period in months, a part of a
# month counted as a whole one. one_payment: it requires that the whole of the credit
# provided in each period be repaid in no more than one payment.
type Settlement is Data:
  Settlement{running: Bool, periodic: Bool, months: Nat, one_payment: Bool}

# "periods which, in the case of an agreement which is not secured on land, do not exceed
# three months"
def charge_card(secured: Bool, settlement: Settlement) -> Bool:
  match settlement:
    case Settlement{running, periodic, months, one_payment}:
      Bool.and(running, Bool.and(periodic, Bool.and(Bool.or(secured, Nat.is_le(months, 3n)), one_payment)))

# The claim
# ---------

# misrepresentation, breach: the debtor has a claim against the supplier in respect of one.
# financed: the claim is in relation to a transaction with that supplier "financed by the
# agreement", wholly or partly. over_limit: the debtor, in entering into the transaction,
# "exceeded the credit limit or otherwise contravened any term of the agreement" (section
# 75(4)).
type Claim is Data:
  Claim{misrepresentation: Bool, breach: Bool, financed: Bool, over_limit: Bool}

# Section 75, apart from the price of the item
# --------------------------------------------

# Every ground on which section 75(1) does not reach the claim, whatever the item.
type Grounds is Data:
  Grounds{not_regulated: Bool, outside_12_b_or_c: Bool, non_commercial: Bool, charge_card: Bool, no_claim: Bool, not_financed: Bool}

def grounds(agreement: Agreement, chain: Chain, settlement: Settlement, claim: Claim) -> Grounds:
  match agreement:
    case Agreement{+made, regulated, non_commercial, secured, early}:
      match claim:
        case Claim{misrepresentation, breach, financed, over_limit}:
          Grounds{Bool.not(regulated), Bool.not(b_or_c(limb_of(chain))), non_commercial, Bool.and(charge_card_words_apply(made, early), charge_card(secured, settlement)), Bool.not(Bool.or(misrepresentation, breach)), Bool.not(financed)}

def none(grounds: Grounds) -> Bool:
  match grounds:
    case Grounds{not_regulated, outside_12_b_or_c, non_commercial, charge_card, no_claim, not_financed}:
      Bool.not(Bool.or(not_regulated, Bool.or(outside_12_b_or_c, Bool.or(non_commercial, Bool.or(charge_card, Bool.or(no_claim, not_financed))))))

# Section 75(3)(b): the single item
# ---------------------------------

# "so far as the claim relates to any single item to which the supplier has attached a
# cash price not exceeding £100 or more than £30,000"
def too_cheap(price: Sum) -> Bool:
  Bool.not(more(price, Sum{0n, 100n, 0n}))

def too_dear(price: Sum) -> Bool:
  more(price, Sum{30n, 0n, 0n})

def price_within(+price: Sum) -> Bool:
  Bool.and(Bool.not(too_cheap(price)), Bool.not(too_dear(price)))

# Does section 75(1) reach the claim so far as it relates to this item?
def covered(grounds: Grounds, price: Sum) -> Bool:
  Bool.and(none(grounds), price_within(price))

# Item by item, in the order given.
def each_covered(+grounds: Grounds, prices: +List<Sum>) -> +List<Bool>:
  match prices:
    case Nil{}:
      Nil{}
    case price <> rest:
      covered(grounds, price) <> each_covered(grounds, rest)

# Is it reached for any item?
def any_covered(+grounds: Grounds, prices: +List<Sum>) -> Bool:
  match prices:
    case Nil{}:
      False{}
    case price <> rest:
      Bool.or(covered(grounds, price), any_covered(grounds, rest))

# Section 75A
# -----------

# Section 75A(2) to (4): what the debtor has met with in pursuing the supplier. untraced:
# "that the supplier cannot be traced". no_response: "that the debtor has contacted the
# supplier but the supplier has not responded". insolvent. steps: "that the debtor has
# taken reasonable steps to pursue his claim against the supplier"; satisfied: and has
# obtained satisfaction; settled: or has "accepted a replacement product or service or
# other compensation from the supplier in settlement of his claim", which section 75A(4)
# deems to be satisfaction.
type Pursuit is Data:
  Pursuit{untraced: Bool, no_response: Bool, insolvent: Bool, steps: Bool, satisfied: Bool, settled: Bool}

def condition_met(pursuit: Pursuit) -> Bool:
  match pursuit:
    case Pursuit{untraced, no_response, insolvent, steps, satisfied, settled}:
      Bool.or(untraced, Bool.or(no_response, Bool.or(insolvent, Bool.and(steps, Bool.not(Bool.or(satisfied, settled))))))

# What section 189 asks of a renovation agreement besides its date. for_renovation: the
# purpose of the agreement is the renovation of residential property. other_security: some
# security was given other than on land, such as a guarantee or a pledge.
type Works is Data:
  Works{for_renovation: Bool, other_security: Bool}

# Section 75A(5): either the agreement does not serve "exclusively to finance an agreement
# for the supply of specific goods or the provision of a specific service", or it does and
# these facts are asked. supplier_services: "the creditor uses the services of the supplier
# in connection with the preparation or making of the credit agreement". specified: the
# goods or service "are explicitly specified in the credit agreement". value: the cash
# value of the goods or service. credit: the amount of the credit. renovation: as above.
# business: the debtor entered into it "wholly
# or predominantly for the purposes of a business".
type Linked is Data:
  NotExclusively{}
  Exclusively{supplier_services: Bool, specified: Bool, value: Sum, credit: Sum, renovation: Works, business: Bool, pursuit: Pursuit}

# Section 189, "residential renovation agreement": "entered into on or after 21st March
# 2016", "which is unsecured", and for the renovation of residential property. Unsecured is
# with no security at all, on land or otherwise.
def renovation_agreement(made: Date, secured: Bool, works: Works) -> Bool:
  match works:
    case Works{for_renovation, other_security}:
      Bool.and(for_renovation, Bool.and(Bool.not(Bool.or(secured, other_security)), on_or_after(made, Date{2016n, 3n, 21n})))

# Credit for a transaction with someone other than the creditor.
def for_a_supplier(use: Use) -> Bool:
  match use:
    case CreditorSells{}:
      False{}
    case PaysSupplier{}:
      True{}
    case FreeToUse{}:
      True{}
    case Refinances{}:
      False{}

def use_of(chain: Chain) -> Use:
  match chain:
    case Chain{use, arrangements, general_payments, current_account, knew}:
      use

# Every ground on which section 75A does not let the claim be pursued against the creditor.
type GroundsA is Data:
  GroundsA{not_regulated: Bool, made_too_early: Bool, not_a_linked_agreement: Bool, secured_on_land: Bool, value_30000_or_less: Bool, credit_over_60260: Bool, business: Bool, no_breach: Bool, not_financed: Bool, supplier_not_pursued: Bool}

# The grounds. Where the agreement does not serve exclusively to finance the supply, the
# questions that only a linked agreement raises are not asked.
def grounds_a(agreement: Agreement, chain: Chain, claim: Claim, linked: Linked) -> GroundsA:
  match agreement:
    case Agreement{+made, regulated, non_commercial, +secured, early}:
      match claim:
        case Claim{misrepresentation, breach, financed, over_limit}:
          match linked:
            case NotExclusively{}:
              GroundsA{Bool.not(regulated), Bool.not(section_75a_applies_to(made, early)), True{}, secured, False{}, False{}, False{}, Bool.not(breach), Bool.not(financed), False{}}
            case Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}:
              GroundsA{Bool.not(regulated), Bool.not(section_75a_applies_to(made, early)),
                Bool.not(Bool.and(for_a_supplier(use_of(chain)), Bool.or(supplier_services, specified))),
                secured,
                Bool.not(more(value, Sum{30n, 0n, 0n})),
                Bool.and(more(credit, Sum{60n, 260n, 0n}), Bool.not(renovation_agreement(made, secured, renovation))),
                business,
                Bool.not(breach),
                Bool.not(financed),
                Bool.not(condition_met(pursuit))}

def none_a(grounds: GroundsA) -> Bool:
  match grounds:
    case GroundsA{not_regulated, made_too_early, not_a_linked_agreement, secured_on_land, value_30000_or_less, credit_over_60260, business, no_breach, not_financed, supplier_not_pursued}:
      Bool.not(Bool.or(not_regulated, Bool.or(made_too_early, Bool.or(not_a_linked_agreement, Bool.or(secured_on_land, Bool.or(value_30000_or_less, Bool.or(credit_over_60260, Bool.or(business, Bool.or(no_breach, Bool.or(not_financed, supplier_not_pursued))))))))))

def available_a(agreement: Agreement, chain: Chain, claim: Claim, linked: Linked) -> Bool:
  none_a(grounds_a(agreement, chain, claim, linked))

# The route the Act gives
# -----------------------

type Route is Data:
  Both{}
  OnlySeventyFive{}
  OnlySeventyFiveA{}
  Neither{}

def route(seventy_five: Bool, seventy_five_a: Bool) -> Route:
  match seventy_five:
    case True{}:
      match seventy_five_a:
        case True{}:
          Both{}
        case False{}:
          OnlySeventyFive{}
    case False{}:
      match seventy_five_a:
        case True{}:
          OnlySeventyFiveA{}
        case False{}:
          Neither{}

# The route for a purchase: section 75 where it reaches any item, section 75A where it
# lets the claim be pursued.
def route_of(+agreement: Agreement, +chain: Chain, settlement: Settlement, +claim: Claim, prices: +List<Sum>, linked: Linked) -> Route:
  route(any_covered(grounds(agreement, chain, settlement, claim), prices), available_a(agreement, chain, claim, linked))
