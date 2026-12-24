# Article 45 — executable legal semantics

**Federal Law No. 67-FZ, Article 45**, consolidated text checked against the edition dated 26 July 2026.

Primary text: ConsultantPlus  
https://www.consultant.ru/document/cons_doc_LAW_37119/9ba96b8e4a92f87d4450c661505e30bb7966a0bd/

Interpretive context:
- Constitutional Court Resolution No. 15-P of 30 October 2003: https://www.consultant.ru/document/cons_doc_LAW_44858/ca1820d99f2c758e82d835816b28c0a34417dc33/
- Supreme Court Plenum Resolution No. 17 of 25 June 2024: https://www.consultant.ru/document/cons_doc_LAW_479579/

## Coverage

The semantic inventory matches all eight structural addresses, including paragraph 5.1.

## Modeled rules

- Paragraph 1: the listed public authorities, commissions, media/online editors, individuals and legal entities may inform in accordance with federal law. A state or municipal authority may not provide information about candidates or electoral associations; commission powers are modeled separately under paragraph 3.
- Paragraph 2: information materials must be objective, reliable and preserve equality of candidates and electoral associations.
- Paragraph 3: commissions inform about election/referendum preparation and conduct, deadlines and procedures, governing law, candidates and nominating associations, and take necessary measures to inform voters/participants with disabilities.
- Paragraph 4: media organizations and online editors are free to inform under federal law and may publish interviews, reports, programs and joint candidate broadcasts subject to paragraph 2. Publication is a right, not an obligation.
- Paragraph 5: campaign-event notices must appear in a separate information block, without comment, unpaid by campaign actors, without preference and without discrimination by coverage time or print area.
- Paragraph 5.1: when a commission or media entity informs about a candidate who is a foreign agent or affiliated with one, the corresponding status must be stated.
- Paragraph 6: participating journalists, creative staff and media officials are protected from employer-initiated dismissal and transfer without consent during the campaign and one year after it, subject to the statutory disciplinary-sanction exception.
- Paragraph 7: publication of voting totals and election/referendum results is prohibited on voting day until voting ends throughout the relevant district.

## Important boundaries

Article 45 separates neutral informing from election campaigning. The prohibition on public authorities informing about candidates is not a blanket prohibition on explaining election procedures, applicable legislation or the progress of the election. The module does not itself classify a specific item as information or campaigning; that requires the statutory definition and the facts of the communication.

The paragraph 6 exception is modeled only where a disciplinary sanction was imposed and is not challenged or is upheld as lawful by a court. The paragraph 7 cutoff is territorial: the supplied fact concerns the relevant electoral/referendum district, not an assumed nationwide clock.

## Limits

External publications, audience reach, employment acts, equal-access facts, foreign-agent status and voting-end times are inputs, not facts authenticated by Lean. Unknown facts remain `.unresolved`. The archived source is a user-supplied HTTP copy without TLS authentication. No change is made to `data/coverage.json`.

## Verification

`tests/test_article45_semantics.py` checks exact inventory, actor restrictions, material quality, commission duties, media freedoms, event notices, paragraph 5.1 labels, employment protections/exception, territorial result-publication cutoff, unknown facts and absence of `sorry` or axioms.
