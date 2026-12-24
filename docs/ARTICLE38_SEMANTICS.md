# Article 38 — executable legal semantics

**Federal Law No. 67-FZ, Article 38**, consolidated text checked against the edition dated 26 July 2026.

Primary legal text:
- ConsultantPlus: https://www.consultant.ru/document/cons_doc_LAW_37119/32f345a13c6ae8d5afd61eb2746dcd75354a2663/
- GARANT: https://base.garant.ru/184566/31c8140a2e1dc585c5111b6d2281821d/

Constitutional Court interpretation:
- Resolution No. 30-P of 30 April 2026: https://www.consultant.ru/document/cons_doc_LAW_533399/
- GARANT mirror: https://base.garant.ru/414154591/

## Coverage

The semantic inventory matches all **135** structural provision IDs. It explicitly marks **15** repealed provisions as historical-only and verifies that they contain no active rules.

## Executable rules

The module models the Article 33 document and support prerequisites for registration; filing cutoffs; the commission's notice and candidate cure procedure; the three Senate-candidate nominations, uniqueness priority, irrevocable consent and supporting documents; conditional foreign-account and foreign-agent evidence; excess-signature caps; random verification of at least 20% of the legally required signature quantity; use of GAS "Vybory"; signature exclusion, status classification, duplicate handling, expert findings and the 14 statutory invalidity grounds; row-only versus whole-sheet consequences; final verification protocol and evidence access; party and declarative municipal routes; ten-day registration decision period; district exclusivity and its party-list exception; referendum material forwarding, competence disputes and reasoned decisions; the exclusive refusal/removal grounds for a candidate, list or referendum; two-year referendum-question restriction; renomination; withdrawals; additional nomination and postponement; one-candidate voting; cost reimbursement; forced-circumstance thresholds; and post-registration conviction disclosure.

## Constitutional Court No. 30-P

The model implements the specific holding concerning paragraph 1.1 and subparagraph "в.2" of paragraph 24: where the only missing information in the consent-to-run statement is that the candidate is a deputy serving on a non-permanent basis, a timely replacement statement submitted no later than one day before the registration meeting cures that omission. The omission alone then cannot ground refusal. The model does not generalize this exception to unrelated missing candidate information.

## Federal Law No. 261-FZ and transition

Paragraph 18.1 was added on 26 July 2026 and applies only to elections appointed after that date. The five-day post-certification submission limit, the requirement to file at least 15 days before voting, the ten-day decision period and the eight-day pre-voting cutoff are represented separately. Applicability is an explicit input.

## Precision and evidentiary limits

Signature percentages use integer cross multiplication. The 10% excess-signature ceiling and the separate four-signature cap for required quantities below 40 are tested at boundary values. The one-day delivery rule is represented as a legal event fact rather than assumed to mean exactly 24 elapsed hours. Three-month postponement and calendar periods remain explicit inputs because calendar arithmetic and the procedural rules for counting terms are outside this module.

Inputs describing an established invalidity or refusal ground must already include the evidentiary predicates required by law, such as an official record or expert conclusion. Allegations are not automatically treated as established facts. Unknown inputs remain unresolved. The original source archive is a user-supplied HTTP copy without TLS authentication; external documents, voter-register data and signatures are not authenticated by Lean. The module does not update `data/coverage.json`.

## Verification

`tests/test_article38_semantics.py` checks the 135-address inventory, all 15 repealed entries, the principal legal thresholds and deadlines, Resolution No. 30-P, the 261-FZ transition, the distinct refusal-ground sets, conditional branches, unknown facts and absence of `sorry` or axioms.
