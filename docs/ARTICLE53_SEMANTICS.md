# Article 53 — executable legal semantics

**Federal Law No. 67-FZ, Article 53.** Structural register: 9 addresses.

## Implemented rules
The initial model separates: statutory public-event category and eligible organizer; notice term and required information; authority and suitable venue; equal access and accessibility; refusal and statutory ground/reasoned notice; and the separate duty to adopt/publish an equal-access event schedule.

## Limits
This is not yet a clause-complete evaluator for every Article 53 paragraph. Exact notice deadlines, venue classes, statutory refusal grounds, schedule publication dates and special safety/access exceptions need separate clause-level predicates. A missing event is not itself a violation absent a triggered duty and a compliant notice. The archived source is a user-supplied HTTP copy without TLS authentication. External records remain inputs; unknown facts remain unresolved. No change to `data/coverage.json`.

`tests/test_article53_semantics.py` checks exact inventory equality and implemented notice, venue, refusal and schedule branches.
