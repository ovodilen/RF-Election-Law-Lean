# Article 47 — executable legal semantics

**Federal Law No. 67-FZ, Article 47**, consolidated text checked against the edition dated 26 July 2026.

Primary text: ConsultantPlus  
https://www.consultant.ru/document/cons_doc_LAW_37119/91b9a666aef3be7afb60b24345825f0a2a0d9cf7/

## Coverage

The semantic inventory matches all 23 structural addresses, including the eight metadata subparagraphs under paragraph 8.

## Modeled rules

- Paragraph 1: state, municipal and non-state broadcasters and periodicals are eligible information-support sources.
- Paragraphs 2–3: state and municipal status each arise from any one of three independent facts: qualifying public founder/co-founder, budget funding in the preceding year, or public ownership share on the appointment date.
- Paragraph 4: a non-state source is identified only when both state and municipal criteria are affirmatively ruled out. Unknown or overlapping classifications are not forced into a convenient category.
- Paragraph 5 and subparagraphs: the territorial threshold is exact — half or more of the constituent entities is all-Russian; less than half is regional. For broadcasters, coverage under a licence or contractual distribution can establish all-Russian status; a subdivision of an all-Russian broadcaster can be regional. For print editions, the registration territory is decisive.
- Paragraph 6: official-only periodicals established exclusively for public authorities' official materials may not publish agitation or editorial materials covering candidates, associations or referendum initiative groups.
- Paragraph 7: the organizing or legally authorized lower commission publishes the appropriate media list within 15 days.
- Paragraph 8: the list is submitted within 10 days and includes identification, format/territory, registration, address, founders, print periodicity and specialized-media status. Budget-funding and public-ownership details are conditional on those facts existing; print periodicity is required for print editions, not broadcasters.
- Paragraph 9: the federal executive body submits the federal-budget-funded media list and funding details within five days for federal elections.
- Paragraph 10: the regional executive body submits the regional-state media list for federal/subject elections and subject referenda within five days, including conditional funding details.
- Paragraph 11: the local authority submits the municipal-media list within five days for the election/referendum contexts enumerated in the law, with conditional local-budget details.

## Exact boundaries

The fraction rule is cross-multiplied using natural numbers: (2 × covered ≥ total) means half or more; (2 × covered < total) means less than half. The total number of subjects is an explicit input, not a hard-coded national count. The 5/10/15-day deadlines are boundary-tested.

## Limits

The module does not establish who actually founded, financed or owned a media organization, whether a registration/licence is valid, or whether the relevant list was filed. These facts are explicit inputs. Unknown and overlapping facts remain unresolved. The archived source is a user-supplied HTTP copy without TLS authentication. No change is made to `data/coverage.json`.

## Verification

`tests/test_article47_semantics.py` checks all 23 IDs, the disjunctive state/municipal definitions, the half-subject boundary, broadcast/print differences, conditional metadata, official-only publication restriction, and the separate five-day, ten-day and fifteen-day duties.
