# Article 18 — executable semantics for electoral-district schemes

## Source boundary

The current text was cross-checked against:

- ConsultantPlus, Federal Law No. 67-FZ, edition dated 26 July 2026, Article 18: https://www.consultant.ru/document/cons_doc_LAW_37119/b2a305949bad91e18f67ca1e30ed5cb9d91f628a/
- GARANT, Article 18: https://base.garant.ru/184566/a573badcfa856325a7f6c5597efaaedf/

These are permitted reference copies. The repository's underlying 67-FZ export remains a user-supplied HTTP copy without TLS authentication. The semantic module records the independent cross-check but does not authenticate the supplied bytes, does not create an official source archive, and does not advance `data/coverage.json`. The act remains at `locator_recorded`.

The structural inventory is unchanged: paragraphs 1–8 are represented, including paragraphs 3.1, 7.1, 7.2, subparagraphs 4(a)–(c), and repealed paragraph 6.

## Executable rules

`RFElectionLaw/Article18Semantics.lean` introduces a stable semantic address for each structural provision and clause-specific evaluators for district formation, approval, territorial equality, publication, scheme replacement and mandate limits.

### Exact representation arithmetic

For single-member districts, with average representation norm `r` and actual elector count `v`, the permitted deviation is checked exactly as:

`100 * |v - r| <= r * p`

where `p` is 10, 30, 20 or 40 according to the proven statutory route.

For a multi-member district with `m` mandates, the expected elector count is `r * m`, but the statute measures the permitted absolute difference against **one average representation norm**, not against the multiplied district total:

`100 * |v - r * m| <= r * p`

The implementation uses natural-number integer arithmetic and cross-multiplication. It does not round a percentage or use floating-point values.

The following exceptions are separate input facts; they are not inferred merely from a district being remote, indigenous, or municipal:

- the subject-law list of remote/difficult areas was effective before publication of the election-appointment decision;
- the compact indigenous-population territory is designated by subject law **and** the subject law authorizes a deviation above the ordinary limit (with the hard ceiling of 40%);
- the 20% single-member exception's municipal-boundary and election-scope conditions are met;
- the single district covering the whole autonomous okrug falls within the statutory exception;
- a federal law requires at least one electoral district in every subject.

If a failed ordinary threshold could be saved by an exception whose legal basis is unknown, the result stays `unresolved`. It is not silently treated as either an applicable exception or a disproved exception.

### Scheme lifecycle and temporal rules

Paragraph 2 checks the ten-year default term, determination of the scheme by the organizing election commission, Article 16(10) registration-data basis, required scheme fields, and the 80-day / 20-day milestones. Approval by the competent legislative or municipal representative body is a separate required fact. Fields for partial territorial units and multi-member district mandates become mandatory only when those features are present. A different scheme term is accepted only when the fact that another federal law establishes it has been checked and the alternative term is supplied.

Paragraph 3's commission fallback is conditional on the representative body missing its paragraph 2 deadline. The one-month interval is supplied as a calendar-month legal fact; it is not approximated by 30 days. Paragraph 3.1 separately models first-convocation elections and the five-day commission fallback.

Paragraph 7 checks publication by the statutorily authorized body of both the scheme and its graphic image within five days. Paragraph 7.1 models the 30-day replacement-scheme period and the commission's following ten-day fallback. If the representative body approves the replacement under paragraph 7.1, the model checks that it acted on the organizing commission's proposal. Paragraph 7.2 checks the 1 July assessment date, strict thresholds above 20% / 40%, changes at least nine calendar months before voting, and the commission's 30-day fallback. The representative body's paragraph 7.2 changes must also be on the organizing commission's proposal. It requires the non-compliant districts to be changed, while also allowing boundaries of other districts to change where those secondary changes are a consequence of the required changes and remain compliant with paragraph 4. A new scheme is required when more than half of all districts require boundary changes. The nine-month deadline is a calendar-month fact, not 270 days. When the remoteness/indigenous status is unknown, the trigger is still decidable where the deviation is either no more than 20% (no trigger in either category) or strictly above 40% (trigger in either category); the intermediate range remains unresolved. The more-than-half test uses exact integer comparison over district counts and rejects impossible zero/over-count inputs as unknown.

Paragraph 8 enforces the five-mandate ceiling and keeps the two municipal exceptions separate.

## Model limits

The model does not itself decide whether a regional statute validly designates a remote or indigenous territory, whether the federal-law district-per-subject exception applies, whether municipal fragmentation meets the 20% exception, or whether the underlying electoral scheme's geography is factually correct. Those are explicit inputs requiring legal and evidentiary support.

Likewise, calendar-month milestones are not calculated from an assumed month length. The caller must supply a verified date comparison. The model assesses statutory predicates; it does not draw boundaries, count registered electors from GAS Vybory, or certify an actual district scheme.

The Lean proofs verify the executable decision rules and regression boundaries. They do not prove that the external inputs are legally or factually true.

## Validation

- Lean compilation of the new module is part of the default `RFElectionLaw` root library.
- Python regression tests verify semantic coverage, theorem presence, conservative source claims, and the absence of `sorry` / added axioms.
- `data/coverage.json` is intentionally unchanged.
