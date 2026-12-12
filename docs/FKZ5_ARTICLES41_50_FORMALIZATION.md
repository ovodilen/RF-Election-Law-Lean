# FCL No. 5-FKZ — Articles 41–50: provisional formalization

## Scope

This batch covers Articles 41–50 of Federal Constitutional Law No. 5-FKZ of 28 June 2004, “On the Referendum of the Russian Federation”. It continues the provision-level inventory after the already formalized Articles 1–40.

The consolidated text cross-check available on 12 December 2026 identifies the edition dated 30 December 2021 (Federal Constitutional Law No. 4-FKZ). ConsultantPlus is recorded only as a secondary text cross-check; it is not represented as an official source capture.

## Inventory

| Article | Title | Structural nodes |
|---:|---|---:|
| 41 | Порядок доведения до участников референдума сведений об образовании участков референдума | 4 |
| 42 | Порядок составления списков участников референдума | 17 |
| 43 | Порядок включения в список участников референдума и исключения из списка участников референдума граждан Российской Федерации | 13 |
| 44 | Ознакомление участников референдума со списками участников референдума | 5 |
| 45 | Финансовое обеспечение подготовки и проведения референдума | 8 |
| 46 | Финансовое обеспечение комиссий референдума | 14 |
| 47 | Контрольно-ревизионные службы | 13 |
| 48 | Фонды референдума | 42 |
| 49 | Уполномоченные представители по финансовым вопросам | 6 |
| 50 | Специальный счет фонда референдума | 8 |
| **Total** | **10 articles** | **130** |

All 130 nodes are active in the archived text; no repealed provision occurs in this range.

## Structural decisions

- Articles 41–45 and 49–50 retain their numbered paragraphs as separate provisions.
- Article 46(2) preserves seven expense categories as children of paragraph 2.
- Article 47(5) preserves seven control-and-audit service powers as children of paragraph 5.
- Article 48 preserves the lists under paragraphs 2 (three items), 3 (two), 5 (three), and 9 (17 numeric items).
- Article 48(9)(15¹) has six lettered subitems а–е. These are represented as children of item 15¹; item 16 remains a sibling under paragraph 9.
- The inserted numbering 15¹ and 9¹ is preserved as written in the source.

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
python tools/export_fkz5_articles41_50_rules.py
lake build
```

The exporter writes:
- `RFElectionLaw/FKZ5Referendum/Articles41_50.lean`
- `results/fkz5-articles41-50-rules.jsonl`
- `results/fkz5-articles41-50-rules.csv`
- `results/fkz5-articles41-50-summary.json`

CI uploads the same generated files as `fkz5-articles41-50-formalization`. Generated files are build artifacts and are not committed separately.

## Validation

- `python -m unittest tests.test_fkz5_articles41_50_rules -v`
- `python tools/export_fkz5_articles41_50_rules.py`
- `lake build`

Lean proves completeness and consistency of the represented structural inventory. It does not prove legal interpretation, legal applicability, constitutionality, or correctness of the provisional actor and rule-kind labels.
