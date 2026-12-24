# Article 39 — executable legal semantics

**Federal Law No. 67-FZ, Article 39**, consolidated text checked against the edition dated 26 July 2026.

Primary text: ConsultantPlus  
https://www.consultant.ru/document/cons_doc_LAW_37119/4a33530963c752e2a3610d31148ae5b53dc6140f/

## Modeled rules

The semantic inventory matches both structural paragraph IDs.

- Paragraph 1: equal rights and obligations are the baseline for all candidates. Unequal treatment is permitted only where the Federal Law expressly establishes the relevant exception.
- Paragraph 2: only a candidate's financial representatives and trusted persons may act on the candidate's behalf. Where the candidate is part of a list, authorized representatives and trusted persons of the association that nominated the list may also act on the candidate's behalf.

The role check depends on the candidate's nomination mode: an association representative cannot rely on the list-candidate exception when the candidate was nominated individually.

## Limits

The module checks a supplied legal classification and supplied facts; it does not authenticate appointments, powers of attorney or third-party acts. Unknown facts remain `.unresolved`. The archived statutory source remains a user-supplied HTTP copy without TLS authentication. No change is made to `data/coverage.json`.

## Verification

`tests/test_article39_semantics.py` checks exact provision coverage, equality and statutory exception branches, representative role restrictions, nomination-mode dependence, unknown facts and absence of `sorry` or axioms.
