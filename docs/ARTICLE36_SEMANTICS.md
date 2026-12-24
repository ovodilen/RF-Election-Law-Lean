# Article 36 — executable legal semantics

**Federal Law No. 67-FZ, Article 36**, consolidated text checked against the edition dated 26 July 2026.

Primary text used for this semantic pass:
- ConsultantPlus: https://www.consultant.ru/document/cons_doc_LAW_37119/75f367ee7e19a9b282b6610b17d892f7f855650f/
- GARANT cross-check: https://base.garant.ru/184566/d83dadc1d9eb82a4be83885f2efeee52/

## Modeled rules

The Lean module addresses all 13 paragraph IDs in `Article36.lean` and proves equality of the semantic and structural inventories.

- Paragraph 1: the initiative-group minimum is level-sensitive: 20 participants for a subject referendum and 10 for a local referendum; each must have the relevant referendum right.
- Paragraphs 2–4: filing with the competent electoral commission, its role from filing, petition content and signatories, and the meeting protocol.
- Paragraph 5: a 15-day commission decision window and the matching forwarding/refusal route.
- Paragraph 6: review of the proposed question against Article 12, within at most 20 days.
- Paragraph 7: five-day notice to the listed federal authorities only for a subject referendum.
- Paragraph 8: registration, certificate issuance and media notice within 15 days after a favorable Article 12 finding.
- Paragraph 9: certificate duration is set by the applicable regional law or municipal charter; no universal federal duration is invented.
- Paragraph 10: conditional conciliation commission, participation of initiative-group representatives and suspension of the registration period during its work.
- Paragraphs 11–13: refusal after an adverse Article 12 finding, reasoned refusal decision, exclusive legal grounds and the Article 75 appeal route.

## Deliberate limits

Elapsed-day counts, local legal rules, the wording and lawfulness of the referendum question, and documentary facts are supplied as inputs. Unknown inputs remain `.unresolved`; the module does not infer a fact from absence of evidence. It does not authenticate the repository's user-supplied HTTP copy/export, external records, or evidence, and it does not change `data/coverage.json`.

## Verification

`tests/test_article36_semantics.py` checks the exact 13-address inventory, root import, active coverage, boundary values for the 20/10 group-size minima and statutory deadlines, conditional branches, unknown facts, and the absence of `sorry` and axioms.
