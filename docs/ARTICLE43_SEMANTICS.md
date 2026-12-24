# Article 43 — executable legal semantics

**Federal Law No. 67-FZ, Article 43**, consolidated text checked against the edition dated 26 July 2026.

Primary text: ConsultantPlus  
https://www.consultant.ru/document/cons_doc_LAW_37119/2166982e05a363b3f22d655effa2d62c2933deaa/

## Coverage

The semantic inventory matches all four structural paragraph IDs.

## Temporal amendments

- The current Article 43 version amended by Federal Law No. 99-FZ of 15 May 2024 applies to legal relations connected with elections/referenda appointed after that date. The new foreign-agent and extremist/terrorist-register bars are date-conditioned.
- Paragraph 3 is noted as amended by Federal Law No. 184-FZ of 29 May 2023 for elections appointed after that date. Paragraphs 3–4 retain an explicit applicability input rather than silently applying the amended version retroactively.

## Modeled rules

- Paragraph 1: nomination by a candidate or nominating association; a written appointment and each citizen's own consent statement; commission registration within five days after the complete submission.
- Paragraph 2: ineligible categories (candidate, public/elected municipal office holder, local-administration head, commission-apparatus employee, and—within the 2024 transition scope—foreign agent or a person in the statutory extremist/terrorist-activity register). State/municipal servants are separately eligible when released from duties and the release order is submitted to the commission.
- Paragraph 3: certificate, campaigning in favor of the appointing candidate/association, absence of observer powers, unpaid leave upon request, and the number of trusted persons as fixed by law. Campaigning is modeled as a permission, not an obligation.
- Paragraph 3: appointing candidates/associations may revoke their trusted persons at any time; the commission then annuls the certificate.
- Paragraph 4: powers end with the agitation period, early revocation, loss of candidate status by the appointing candidate, or loss of status by the candidates in the nominating association's list.

## Limits

The module does not authenticate consent statements, service-release orders, registers, appointment decisions or status-loss facts. Unknown inputs remain `.unresolved`. The archived statutory source is a user-supplied HTTP copy without TLS authentication. No change is made to `data/coverage.json`.

## Verification

`tests/test_article43_semantics.py` checks the exact four-address inventory, five-day registration, every disqualification category, the service-release condition, both transition dates, the campaign/observer distinction, unpaid leave, certificate revocation and statutory termination events; it also checks the absence of `sorry` or axioms.
