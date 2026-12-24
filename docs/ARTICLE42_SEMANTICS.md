# Article 42 — executable legal semantics

**Federal Law No. 67-FZ, Article 42**, consolidated text checked against the edition dated 26 July 2026.

Primary text: ConsultantPlus  
https://www.consultant.ru/document/cons_doc_LAW_37119/d80c797bffdb35d9d9a3d58e4b7c3c426d24c022/

## Coverage

The semantic inventory matches both structural paragraph IDs.

## Modeled rules

- Paragraph 1: a member or authorized representative of a referendum initiative group may not use official/service advantages to advance or support the initiative, or to obtain a particular answer to the referendum question.
- Paragraph 2: creation and registration of other referendum participant groups are conditional on the applicable law and registration by the referendum commission after the initiative group is registered.
- A public association's governing body or structural unit requires charter authority to participate in elections/referenda, registration at the referendum level or higher, and registration at least six months before the initiative application.
- Political-party governing bodies receive a separate statutory guarantee: the law must provide their ability to act as other participant groups at the referendum's level. An unclassified source type is left unresolved rather than treated as automatically prohibited.
- Once registered, other groups are subject to the rules governing the initiative group and its members/authorized representatives unless the Federal Law provides otherwise.

## Limits

The module does not invent the regional/municipal law that authorizes other groups. It treats the existence, level and timing of association registration and the content of charters as explicit inputs. Unknown facts remain `.unresolved`. The archived statutory source is a user-supplied HTTP copy without TLS authentication. No change is made to `data/coverage.json`.

## Verification

`tests/test_article42_semantics.py` checks the exact two-address inventory, official-advantage prohibition, conditional creation and commission registration, the six-month association rule, the political-party guarantee, extension of initiative-group rules, unknown facts and absence of `sorry` or axioms.
