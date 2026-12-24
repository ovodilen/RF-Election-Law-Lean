# Article 52 — executable legal semantics

**Federal Law No. 67-FZ, Article 52.** Structural register: 8 addresses.

## Implemented rules
The initial model separates free print space from paid placement. Paid placement requires authorization and payment from the corresponding election/referendum fund. It separately checks equal conditions, a rate within the applicable statutory ceiling, publication of price/terms, a competent commission decision, allocation procedure, required area/share and timing.

## Limits
This is not yet a clause-complete evaluator for every Article 52 subparagraph. Exact quantitative shares, actor/media classes and exceptional cases must be mapped from each clause and the relevant commission decision. No universal area or price is hard-coded. The archived source is a user-supplied HTTP copy without TLS authentication. Contracts, invoices and publications are external inputs; unknown facts remain unresolved. No change to `data/coverage.json`.

`tests/test_article52_semantics.py` checks exact inventory equality and implemented free/paid/equal-access behavior.
