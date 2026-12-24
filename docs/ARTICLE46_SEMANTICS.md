# Article 46 — executable legal semantics

**Federal Law No. 67-FZ, Article 46**, consolidated text checked against the edition dated 26 July 2026.

Primary text: ConsultantPlus  
https://www.consultant.ru/document/cons_doc_LAW_37119/5855150a3243ff90107d515b418b19b7f1d166a0/

## Coverage

The semantic inventory matches all three structural paragraph IDs.

## Modeled rules

- Paragraph 1: publication of opinion-poll results related to elections/referenda is classified as election/referendum information.
- Paragraph 2: for the version applicable to elections/referenda appointed after 15 May 2024 (Federal Law No. 99-FZ), poll publications must disclose nine separate matters: polling organization; time/period; sample size; collection method; region; exact question; possible statistical error; person(s) who ordered the poll; person(s) who paid for publication.
- Paragraph 3: poll results, forecasts and other election/referendum research may not be published within five days before voting or until voting ends on voting day in the corresponding district.

## Territorial and temporal precision

The blackout is not modeled as an all-country clock. It ends for the relevant territory only when voting has ended there. The temporal gate for the current amendment is explicit; elections/referenda outside its transition scope are not silently evaluated under the new version.

## Limits

The module does not authenticate survey methodology, polling records, the sponsor, payment or publication time. It does not determine whether a publication is in fact an election-related forecast; that characterization is an input. The archived source is a user-supplied HTTP copy without TLS authentication. No change is made to `data/coverage.json`.

## Verification

`tests/test_article46_semantics.py` checks the three-address inventory, all nine disclosures, missing/unknown fields, the post-15-May-2024 transition and both sides of the five-day/local-voting-end blackout.
