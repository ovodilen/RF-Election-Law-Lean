# Article 40 — executable legal semantics

**Federal Law No. 67-FZ, Article 40**, consolidated text checked against the edition dated 26 July 2026.

Primary text: ConsultantPlus  
https://www.consultant.ru/document/cons_doc_LAW_37119/afb5baa7a0097b9bec028564c403b579d3ad5a77/

## Coverage

The semantic inventory matches all 14 active structural addresses. Paragraph 3 is repealed and remains in the historical structural register without an active rule.

## Modeled rules

- Paragraph 1: candidates in the listed public-office, public-service, organizational-management and media categories may not use their official/service advantages in the campaign. Ordinary campaign activity without use of such an advantage is not prohibited by this clause.
- Paragraph 2: registered state/municipal servants and media-organization employees are released from official duties during participation and submit certified order copies within five days. The state-servant exception is modeled narrowly: it requires a municipal representative-body election, no more than 5,000 electors and a subject-law authorization. It is not generalized to media employees or other elections.
- Paragraph 4: a covered non-candidate official may not use official/service advantages for statutory nomination/election or referendum purposes.
- Paragraph 5: the eight enumerated forms of official advantage are modeled separately: use of subordinates in official time; premises without equal access; communications and equipment for unpaid agitation; free/preferential transport without the state-protection exception; signature gathering/agitation during official business trips; unequal access to state/municipal media; agitation at a public event; and unpaid work reports/congratulations/materials on behalf of a candidate.
- Paragraph 6: compliance with paragraph 5 must not prevent deputies and the President from exercising their public powers and duties to voters.
- Paragraph 7: media officials, journalists and creative workers who are candidates or listed representatives may not cover the election campaign through mass media.

## Limits

The module distinguishes the statutory categories and conditions, but facts such as whether a room was allocated on equal terms, whether a vehicle trip was protected by law, whether a service was paid from the proper fund, and whether a particular event constituted campaign activity remain explicit inputs. The module does not authenticate payroll records, orders, campaign spending or actual conduct. Unknown facts remain `.unresolved`. The archived source is a user-supplied HTTP copy without TLS authentication. No change is made to `data/coverage.json`.

## Verification

`tests/test_article40_semantics.py` checks exact inventory and repeal status, the five-day and 5,000-elector boundaries, each of the eight paragraph-5 cases, the party-premises and state-protection exceptions, equal-access branches, paragraph 6 protection, paragraph 7 role distinctions, unknown facts and absence of `sorry` or axioms.
