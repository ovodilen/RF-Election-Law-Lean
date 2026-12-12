# FCL No. 5-FKZ — Articles 31–40: provisional formalization

## Scope

This batch covers Articles 31–40 of Federal Constitutional Law No. 5-FKZ of 28 June 2004, “On the Referendum of the Russian Federation”. It continues the provision-level inventory after the already formalized Articles 1–30.

The consolidated text cross-check available on 12 December 2026 identifies the edition dated 30 December 2021 (Federal Constitutional Law No. 4-FKZ). ConsultantPlus is recorded only as a secondary text cross-check; it is not represented as an official source capture.

## Inventory

| Article | Title | Structural nodes |
|---:|---|---:|
| 31 | Полномочия избирательной комиссии субъекта Российской Федерации | 22 |
| 32 | Полномочия территориальной и специальной территориальной комиссий референдума | 18 |
| 33 | Полномочия участковой комиссии | 16 |
| 34 | Гласность в деятельности комиссий референдума | 5 |
| 35 | Содействие комиссиям референдума в реализации их полномочий | 5 |
| 36 | Наблюдатели | 26 |
| 37 | Иностранные (международные) наблюдатели | 11 |
| 38 | Представители средств массовой информации | 7 |
| 39 | Округ референдума | 1 |
| 40 | Образование участков референдума | 7 |
| **Total** | **10 articles** | **118** |

All 118 nodes are active in the archived text; no repealed provision occurs in this range.

## Structural decisions

- Article 31 begins with an unnumbered article-body chapeau. Its 21 numbered regional election commission powers are children of that body; no synthetic part 1 is introduced.
- Articles 32(1) and 33(1) retain their lists of 16 and 14 powers as child provisions. Their independent second paragraphs are kept separate.
- Article 36(6) retains 11 observer rights; Article 36(7) retains eight prohibitions. The two lists have distinct parent provision IDs.
- Article 38(1) retains five media-representative rights as child provisions.
- Articles 34, 35, 37 and 40 retain numbered paragraphs. Article 39 remains a single unnumbered article-body node.
- The exporter derives complete provision text from the saved MHTML and preserves statutory numbering and parent-child links.

## Source and provenance

Source file: `sources/user-provided/2026-12-11/fkz-5-2004-referendum.mht`

- MHTML SHA-256: `0b934387caf7fab0a8a77d43ed654340d76c3d09b0d7b8267ae685fb841eb87f`
- Embedded HTML SHA-256: `4fea3176dab0d2e0cef64c5b8e74078e48780b60cd492b929802a9b24c71b59b`
- Reported consolidated edition: 30 December 2021.
- Official portal locator recorded in the source manifest: `https://pravo.gov.ru/proxy/ips/?docbody=&link_id=0&nd=102087594`
- The uploaded MHTML does not embed proof of origin. Transport security and TLS server authentication are unknown. The official raw portal response is not archived.

The hashes identify the supplied bytes only. The edition cross-check does not authenticate the MHTML. Accordingly, this batch does not advance `data/coverage.json` beyond `locator_recorded`.

## Generated outputs

Run:

```powershell
python tools/export_fkz5_articles31_40_rules.py
lake build
```

The exporter writes:
- `RFElectionLaw/FKZ5Referendum/Articles31_40.lean`
- `results/fkz5-articles31-40-rules.jsonl`
- `results/fkz5-articles31-40-rules.csv`
- `results/fkz5-articles31-40-summary.json`

CI uploads the same generated files as `fkz5-articles31-40-formalization`. Generated files are build artifacts and are not committed separately.

## Validation

- `python -m unittest tests.test_fkz5_articles31_40_rules -v`
- `python tools/export_fkz5_articles31_40_rules.py`
- `lake build`

Lean proves completeness and consistency of the represented structural inventory. It does not prove legal interpretation, legal applicability, constitutionality, or correctness of the provisional actor and rule-kind labels.
