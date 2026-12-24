# Article 37 — executable legal semantics

**Federal Law No. 67-FZ, Article 37**, consolidated text checked against the edition dated 26 July 2026.

Primary text used for this semantic pass:
- ConsultantPlus: https://www.consultant.ru/document/cons_doc_LAW_37119/434b59bc5f3bef0ae12f0ca5454a6623f83a14f1/
- GARANT cross-check: https://base.garant.ru/184566/9db18ed28bd6c0256461e303941d7e7a/
- Constitutional Court of the Russian Federation, Resolution No. 23-P of 17 May 2024: https://www.consultant.ru/document/cons_doc_LAW_476516/

## Modeled rules

The Lean module addresses all 32 paragraph and subparagraph IDs in `Article37.lean` and proves equality of the semantic and structural inventories.

- Paragraphs 1, 1.1, 1.2 and 2: separate signature-quota rules for unified lists, single-member districts, self-nominated regional heads, specified federal and regional legislative elections, other multi-member districts, and regional/local referenda.
- Paragraphs 3–4: federal-law territorial quotas for federal elections versus the prohibition on partial-territory quotas for regional and local elections/referenda.
- Paragraph 5: corresponding fund, legally permitted collection start and minimum collection periods of 30 days for a subject referendum and 20 days for a local referendum.
- Paragraph 6: active-right/territorial eligibility of signers; prohibited public actors, coercion, payment and collection locations; invalidity consequences.
- Paragraph 7: collector citizenship, legal capacity, minimum age 18, and exclusive payment from the relevant fund.
- Paragraphs 8 and 8.1: legal forms, filling/certification/verification procedures, and the organizing commission's specimen for variable particulars.
- Paragraph 9: conditional candidate disclosures on conviction, declared association and foreign-agent status or affiliation.
- Paragraph 10: special-account number only in the statutory cases.
- Paragraph 11: voter particulars, handwritten entries, the disability-assistance exception and non-duplication for the same candidate/list/initiative.
- Paragraphs 12–13: collector certification and the separate authorized certifier for a candidate, list or referendum initiative.
- Paragraph 14 remains repealed and has no current rules.
- Paragraph 15: count and prescribed, signed collection protocol.
- Paragraph 16: numbering, folder limit of 100 sheets, paper protocol, and conditional collector lists/notarial particulars; a directly self-nominated candidate's own signatures cannot trigger a collector-list duty.
- Paragraphs 16.1–16.9: conditional use of the federal portal, half-quota cap, continuation of general rules, information to electors and candidates, start condition, exclusion of electronic signatures, protocol count, and CEC/operator procedure.
- Paragraphs 17–20: municipal support for a candidate for the highest regional office, support-sheet contents and notarization, simultaneous submission/publication, excess-signature ceilings, verification period, advance notice, and earliest-signature rule for multiple candidate support.

## Quantities and rounding

Percentages are represented as basis points (50 = 0.5%, 200 = 2%, 300 = 3%, 500 = 5%). The quota checks use integer cross multiplication and preserve unknown elector counts or quota values as unresolved. They deliberately do not invent a rule for rounding a fractional percentage into an integer signature count; that conversion must be supplied from an applicable authoritative rule or established legal interpretation.

## Constitutional Court No. 23-P (17 May 2024)

For paragraph 6, the model distinguishes (a) collection at a prohibited payment/workplace/charitable-aid site, (b) collection in another part of the same building without targeted use of the prohibited place, and (c) targeted use of that place. Mere co-location in one building does not by itself invalidate signatures. The module models that legal distinction; it does not make the underlying factual finding. Courts and commissions must assess all relevant evidence in context, without treating any one source as having predetermined force.

## Deliberate limits

The model does not authenticate voter-register data, signatures, source documents, external legal acts, or the repository's user-supplied HTTP export. Facts are explicit inputs. Unknown facts remain unresolved. It does not update `data/coverage.json`.

## Verification

`tests/test_article37_semantics.py` checks the exact 32-address inventory, the repealed paragraph 14, quota boundaries and arithmetic, paragraph 6 conduct and the 23-P location distinction, conditional disclosure and portal rules, folder/age/time limits, municipal support thresholds, source references, and the absence of `sorry` and axioms.
