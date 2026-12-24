# Article 50 — executable legal semantics

**Federal Law No. 67-FZ, Article 50.** Structural register: 23 addresses.

## Implemented rules

The module separates free statutory allocation from paid campaign access. Paid access requires legal authorization and payment from the corresponding election/referendum fund. General equal-access rules are checked independently: comparable conditions, rates within the applicable ceiling, and timely publication of price/access conditions. Free allocation requires the competent commission decision, lawful allocation procedure, quantity and schedule predicates.

## Limits

This is a common-rule layer, not a clause-complete formalization of all Article 50 subparagraphs. Quantitative allocations, applicable actor classes, media classes and timing rules must be resolved from the corresponding structural clause and election level; they are not replaced with universal constants. The archived source is a user-supplied HTTP copy without TLS authentication. External records and payments are inputs; unknown facts remain unresolved. No change to `data/coverage.json`.

`tests/test_article50_semantics.py` checks exact inventory equality, separate free/paid routes, equal-access conditions, and missing evidence.
