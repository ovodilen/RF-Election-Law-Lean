# FCL No. 5-FKZ — Articles 51–60: provisional formalization

## Scope

This batch covers Articles 51–60 of Federal Constitutional Law No. 5-FKZ of 28 June 2004, “On the Referendum of the Russian Federation”. It continues the provision-level inventory after the already formalized Articles 1–50.

The consolidated text cross-check available on 12 December 2026 identifies the edition dated 30 December 2021 (Federal Constitutional Law No. 4-FKZ). ConsultantPlus is recorded only as a secondary text cross-check; it is not represented as an official source capture.

## Inventory

| Article | Title | Structural nodes |
|---:|---|---:|
| 51 | Добровольные пожертвования в фонд референдума | 10 |
| 52 | Отчетность по средствам фонда референдума | 20 |
| 53 | Возврат средств инициативной группой по проведению референдума, инициативной агитационной группой | 2 |
| 54 | Информационное обеспечение референдума | 1 |
| 55 | Информирование участников референдума | 6 |
| 56 | Опубликование (обнародование) результатов опросов общественного мнения | 3 |
| 57 | Опубликование текста проекта новой Конституции Российской Федерации, проекта нормативного акта, вынесенных на референдум | 2 |
| 58 | Участие комиссий референдума в информационном обеспечении референдума | 3 |
| 59 | Организации телерадиовещания и периодические печатные издания, используемые для информационного обеспечения референдума | 16 |
| 60 | Агитация по вопросам референдума | 23 |
| **Total** | **10 articles** | **86** |

All 86 nodes are active in the archived text; no repealed provision occurs in this range.

## Structural decisions

- Article 52 preserves the financial-report lists under paragraphs 2 (three items), 3 (two items), and 9 (five items).
- Article 54 is one unnumbered article-body provision; no synthetic paragraph 1 is introduced.
- Article 59 preserves the media categories under paragraph 5 (four items) and the reporting destinations under paragraph 10 (two items).
- Article 60 preserves four campaign methods under paragraph 1, seven prohibited actors under paragraph 5, and three consent exceptions under paragraph 9 as separate child lists.
- Other numbered paragraphs are retained as independent provisions. Parent-child relationships are explicit in the provision IDs.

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
python tools/export_fkz5_articles51_60_rules.py
lake build
```

The exporter writes:
- `RFElectionLaw/FKZ5Referendum/Articles51_60.lean`
- `results/fkz5-articles51-60-rules.jsonl`
- `results/fkz5-articles51-60-rules.csv`
- `results/fkz5-articles51-60-summary.json`

CI uploads the same generated files as `fkz5-articles51-60-formalization`. Generated files are build artifacts and are not committed separately.

## Validation

- `python -m unittest tests.test_fkz5_articles51_60_rules -v`
- `python tools/export_fkz5_articles51_60_rules.py`
- `lake build`

Lean proves completeness and consistency of the represented structural inventory. It does not prove legal interpretation, legal applicability, constitutionality, or correctness of the provisional actor and rule-kind labels.
