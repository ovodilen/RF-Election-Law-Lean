# Article 51 — executable legal semantics

**Federal Law No. 67-FZ, Article 51.** Structural register: 12 addresses.

## Implemented rules

The module separates:
- eligibility of the broadcaster and registered campaign actor;
- quantity of free airtime;
- commission schedule, publication, time-of-day and equal-access conditions;
- joint broadcast events, notice, participation opportunities, recording and refusal consequences;
- paid airtime authorization, payment from the correct fund and published rate/terms.

The predicates are kept independent so a compliant timetable cannot cure an unlawful payment, and equal airtime duration alone does not establish full compliance.

## Limits

This is an initial common-rule layer, not a clause-complete formalization of all Article 51 special provisions. Exact quantitative shares, refusal effects, timetable priorities and category-specific exceptions must be added from each clause and relevant commission resolution; no unverified number is hard-coded. The archived source is a user-supplied HTTP copy without TLS authentication. External facts are inputs; unknowns remain unresolved. No change to `data/coverage.json`.

`tests/test_article51_semantics.py` checks exact inventory equality, broadcaster/candidate eligibility, schedule conditions, joint event conditions and payment-source constraints.
