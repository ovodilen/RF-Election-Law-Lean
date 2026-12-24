# Article 41 — executable legal semantics

**Federal Law No. 67-FZ, Article 41**, consolidated text checked against the edition dated 26 July 2026.

Primary text: ConsultantPlus  
https://www.consultant.ru/document/cons_doc_LAW_37119/da8d4b2e1ac2bbe39257d4a8eb17706b85e2b62f/

## Coverage

The semantic inventory matches all seven structural paragraph IDs, including paragraph 4.1.

## Modeled rules

- Paragraph 1: the candidate's written application/report triggers release from work, service, military training or education on any requested day/time within the period from registration through official publication of results.
- Paragraph 2: protects the registered candidate from employer/administration-initiated dismissal, expulsion, transfer without consent, business trip, military service, military training and alternative civilian service during the election.
- Paragraph 3: election-participation time is counted in general work seniority in the specialty held before registration.
- Paragraph 4: consent requirements differ for criminal-case initiation, charging, a detention motion and a court-imposed administrative penalty. Upon consent, the registering election commission must be notified.
- Paragraph 4.1: a registered candidate may not be entered into the foreign-agent register. The rule is subject to the 15 May 2024 transition note for relations arising from elections/referenda appointed after that date.
- Paragraph 5: models the termination of candidate-status rights/duties after official publication or earlier departure; commission decisions in the statutory list/direct-nomination non-filing cases; loss of status for candidates not taking part in repeat voting; and the survival of the duties in Article 59(9).
- Paragraph 6: in the Article 71(3) case, the replacement candidate reacquires the rights and duties linked to candidate status.

## Deliberate limits

The protected period, official decisions, application/report, consent and notification facts are explicit inputs. Commission status-loss decisions are modeled separately from the factual triggers that authorize those decisions. The module does not interpret or authenticate Article 71/59 external facts, employment orders, court actions or the foreign-agent register. Unknown inputs remain `.unresolved`. The archived statutory source remains a user-supplied HTTP copy without TLS authentication. No change is made to `data/coverage.json`.

## Verification

`tests/test_article41_semantics.py` checks the exact seven-address inventory, release and employment restrictions, the transfer-consent condition, procedural authority differences, the 15 May 2024 transition, status-loss decisions, surviving Article 59(9) duties, reacquisition under Article 71(3), unknown facts and absence of `sorry` or axioms.
