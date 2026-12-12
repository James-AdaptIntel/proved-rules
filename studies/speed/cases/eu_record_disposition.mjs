// Made-up EU and EIB institutional records, for timing the rule eu_record_disposition over
// many records (../speed.mjs). Seeded, so the same seed and size give the same cases. The
// figures it gives are of no interest: only how long the rule takes.
//
// The facts are those rules/eu_record_disposition/rule.json takes, with default readings.
import { checkSeedAndSize, drawing } from '../draw.mjs';

export const ASSUMPTIONS = {
  personal_data: {
    label: 'Contains personal data of living natural persons: 70% of records.',
    share: 0.7,
  },
  retention: {
    label: 'Operational closure trigger closed for 75% of records. Scheduled retention_years: 5 (20%), 7 (30%), 10 (35%), 15 (15%). Elapsed years since closure: 0 if open, otherwise 0 to 35 whole years uniform.',
    trigger_closed_share: 0.75,
    retention_years: [[5, 0.2], [7, 0.3], [10, 0.35], [15, 0.15]],
    elapsed_years_most: 35,
  },
  holds: {
    label: 'Active holds: ECA audit 4%, OLAF investigation 2%, legal claim 3%, Art. 20 restriction 2% of records with personal data (always false when contains_personal_data is false).',
    eca_audit: 0.04,
    olaf_investigation: 0.02,
    legal_claim: 0.03,
    art20_restriction_given_personal_data: 0.02,
  },
  archives: {
    label: 'Archival appraisal: unappraised 15%, not_selected 55%, selected 30%. Years since archival origin: max(elapsed_years, uniform 0 to 40). 30-year opening clearance: review_pending 35%, blocked_exception 15%, partial_redaction_required 15%, cleared 35%.',
    appraisal: [['unappraised', 0.15], ['not_selected', 0.55], ['selected', 0.30]],
    archival_origin_most: 40,
    clearance: [['review_pending', 0.35], ['blocked_exception', 0.15], ['partial_redaction_required', 0.15], ['cleared', 0.35]],
  },
};

export function makeCases(seed, size) {
  checkSeedAndSize(seed, size);
  const draw = drawing(seed);
  const records = [];
  for (let i = 0; i < size; i++) {
    const contains_personal_data = draw.chance(0.7);
    const trigger_closed = draw.chance(0.75);
    const retention_years = draw.weighted([[5, 0.2], [7, 0.3], [10, 0.35], [15, 0.15]]);
    const elapsed_years = trigger_closed ? draw.between(0, 35) : 0;
    const hold_eca_audit = draw.chance(0.04);
    const hold_olaf_investigation = draw.chance(0.02);
    const hold_legal_claim = draw.chance(0.03);
    const hold_art20_restriction = contains_personal_data && draw.chance(0.02);
    const appraisal = draw.weighted([['unappraised', 0.15], ['not_selected', 0.55], ['selected', 0.30]]);
    const years_since_archival_origin = Math.max(elapsed_years, draw.between(0, 40));
    const clearance = draw.weighted([['review_pending', 0.35], ['blocked_exception', 0.15], ['partial_redaction_required', 0.15], ['cleared', 0.35]]);
    records.push({
      id: 'EU' + String(i + 1).padStart(6, '0'),
      contains_personal_data,
      trigger_closed,
      retention_years,
      elapsed_years,
      hold_eca_audit,
      hold_olaf_investigation,
      hold_legal_claim,
      hold_art20_restriction,
      appraisal,
      years_since_archival_origin,
      clearance,
    });
  }
  return records;
}
