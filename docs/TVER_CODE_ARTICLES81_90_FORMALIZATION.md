# Tver Election Code: Articles 81–90 (actual source headings)

## Scope and numbering

The supplied consolidated MHTML has eight article headings in the requested 81–90 range: Articles 82, 83, 84, 85, 86, 87, 87-1 and 87-2. Article 81 has no heading in this source. Articles 82 and 87 are marked repealed by Law No. 53-ZO of 6 July 2010. Article 87-1 is the inserted active article on allocation of mandates within a regional candidate list. Article 87-2 is repealed by Law No. 20-ZO of 12 May 2022. The source then expressly states that Articles 88–97 are excluded by Law No. 99-ZO of 10 October 2006. No absent article text is invented.

## Inventory

- 8 actual article headings.
- 40 article-body source blocks, each assigned once.
- 36 provision/status records: 33 active and 3 repealed.
- 6 standalone editorial/amendment notes.
- 1 explicit historical exclusion reference covering Articles 88–97.
- 33 active records represented by typed Lean `Norm` values.

Unnumbered material in Articles 83–85 is retained as source-order body/subitem records. Article 87-1(2) keeps its nested subitems 1)–3), including the percentage-share / vote-count / registered-list-order tie-break sequence. Article 87-1(4-2) preserves the 14-day nomination period and subsequent candidate response/document steps as distinct source blocks.

## Source and provenance

Source: `sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht`

- Source size: 1,316,092 bytes.
- Source SHA-256: `0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747`.
- HTML payload size: 1,303,598 bytes.
- HTML payload SHA-256: `0c69fce565192c19ff3318e6945390037240651b4da364a5fdd2fbd67a2c196b`.

The intake record says the copy was retrieved over unencrypted HTTP. The hash pins the bytes but does not authenticate the official server or transport. `data/coverage.json` remains at `locator_recorded`; this package does not promote source coverage.

## Amendment review through 14 December 2026

- Law No. 15-ZO of 5 April 2021 is recorded against Article 87-1(2)(3), whose source note identifies that amendment. Its official publication number is `6900202104060010` (6 April 2021).
- Law No. 20-ZO of 12 May 2022 is recorded against Article 87-1(4-2), Article 87-1(6), and repeal of Article 87-2. Its official publication number is `6900202205130006` (13 May 2022).
- Law No. 1-ZO of 20 February 2026 affects Article 22 only.
- Law No. 30-ZO of 29 May 2026 (published/effective 1 June 2026) changes other provisions, with no direct Article 81–90 amendment identified.
- Laws No. 34-ZO of 16 June 2026 and No. 58-ZO of 9 November 2026 address Articles 32, 34 and 36, outside this package.

Official publication locators are retained where independently identified; the official binaries are not archived in this package. The 2026 scope check also uses secondary legal publication notices, so it is a change-screening record, not an authenticated consolidated-text proof.

## Build and reproducibility

```sh
python tools/export_tver_code_articles81_90_rules.py
python tools/export_tver_code_articles81_90_rules.py --check
python -m unittest tests.test_tver_code_articles81_90_rules -v
lake build
```

Outputs: metadata JSON, Lean module, JSONL/CSV rules, editorial-note records, status-reference records, boundary-heading records and a summary JSON. CI checks deterministic regeneration and includes the Lean build.

## Limits

`NormKind` and actor annotations are lexical and generic. The Lean file proves inventory completeness and internal validity only; it does not prove legal interpretation, fact predicates, applicability to a particular election or currency of the unauthenticated source copy.
