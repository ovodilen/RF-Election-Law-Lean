# Tver Election Code: Articles 71–80 (actual current labels)

## Scope and numbering

The consolidated source has 13 actual article headings in the requested range: Articles 71–75 and inserted Articles 75-1 through 75-8. It does not contain headings 76–80. Between Article 75 and Article 75-1, the former Section III is expressly marked repealed by Law No. 91-ZO of 21 June 2005, followed by the current Section 3-1. The repeal is a separate section-status record; no synthetic Articles 76–80 are created. The next Section IV heading is kept as an out-of-scope boundary, not swallowed into Article 75-8.

## Formalized inventory

- 13 article records and 145 article-body text blocks;
- 141 provision/status records: 140 active and 1 repealed;
- 4 standalone editorial notes;
- 1 separate repealed-section status record;
- 4 section/part boundary headings.

Article 75-5 paragraph 3 is explicitly repealed in the source. It remains in the historical inventory without an active Lean `Norm`. Numbered child clauses in Article 75-7(6), including 2-1), are represented as nested subitems under paragraph 6.

## Source and evidentiary status

Source: `sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht`

- SHA-256: `0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747`
- Size: 1,316,092 bytes; the Windows-1251 HTML part is 1,303,598 bytes.

The intake record reports acquisition over unencrypted HTTP. This is not a TLS-authenticated official capture. The package remains provisional, and `data/coverage.json` stays at `locator_recorded`. Lean theorems prove inventory completeness and internal validity only, not legal interpretation or currency.

## Amendment review

Law No. 39-ZO of 1 July 2025 (official publication No. 6900202507020003; published and effective 2 July 2025) changes Articles 75-4 through 75-7. Checks preserve the repealed Article 75-5(3) and the notarization condition in Article 75-7(6), subitem 2-1.

Law No. 34-ZO of 16 June 2026 (publication No. 6900202606160002) concerns Article 61, outside this package. The latest checked Law No. 58-ZO of 9 November 2026 (publication No. 6900202611100014; effective 10 November 2026) adds provisions to Articles 32, 34 and 36; it does not directly amend the articles in this package. A cross-reference to Article 71 is not itself an amendment to Article 71. Official binary texts of the amending acts have not been archived here.

## Generation and checks

```sh
python tools/export_tver_code_articles71_80_rules.py
python tools/export_tver_code_articles71_80_rules.py --check
python -m unittest discover -s tests -p "test_tver_code_articles71_80_rules.py" -v
lake build
```

The canonical inventory is `results/tver-code-articles71-80-rules.jsonl`; CSV and summary are deterministic exports. The repealed section is separately exported to `results/tver-code-articles71-80-repealed-sections.jsonl`.

## Model limitations

`NormKind` and actor annotations are lexical and generic. Structural nesting follows source punctuation and order; it is not legal interpretation. No missing statutory text is inferred.
