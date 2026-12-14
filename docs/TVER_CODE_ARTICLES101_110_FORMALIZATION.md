# Tver Election Code: Articles 101–110

## Actual source headings and numbering

The preserved MHTML contains the following headings in the requested interval:

- Articles 101, 101-1 and 102;
- Article 103 (repealed);
- Articles 104 and 104-1 (104-1 repealed);
- Article 105 (repealed);
- two consecutive Article 106 heading events: an exclusion line followed by a separate substantive Article 106;
- Article 106-1;
- Article 107 (excluded);
- Articles 108, 109 and 110 (110 excluded).

The first Article 106 line is preserved as a historical heading event rather than being merged into the later substantive Article 106. The source's final two headings are malformed by Word layout as "Статья 10 9." and "Статья 1 10."; the parser maps them to labels 109 and 110 while preserving the original heading strings. No article text is invented.

## Structural inventory policy

Numbered provisions and numbered subitems retain their source identifiers and parent links where the source clearly supplies them. Whole-article repeals/exclusions and numbered repealed paragraphs are status records, not active Norm values. Historical notes such as "(Абзац второй утратил силу...)" are emitted separately from normative text. Editorial amendment notes are retained in a separate JSONL stream.

An unresolved structural issue is preserved in Article 101-1: the source marks paragraph 3 as repealed by Law No. 39-ZO of 1 July 2025, but a following unnumbered election-system rule remains in the extracted text, carries an editorial note identifying paragraph 3 as revised in 2012, and is referred to from paragraph 5. The rule remains an unnumbered body record; no paragraph number is assigned by inference.

Article 108 retains its entry-into-force rule, its historical list of repealed regional statutes, and its own repealed paragraphs 3–5 as distinct status records.

## Inventory outputs

The generator creates:
- provision-level Lean Norm and ArticleCoverage definitions;
- deterministic metadata JSON;
- provision JSONL and CSV;
- editorial-note, status-reference, amendment-evidence and boundary-heading JSONL;
- a separate historical-heading JSONL and unresolved-structural-conflict JSONL;
- a summary JSON.

The exported NormKind and generic actor values are lexical navigation labels only. Lean theorems check inventory shape, statuses, counts, completeness and internal consistency. They do not prove legal interpretation or the currency of the unauthenticated source copy.

## Source and provenance

Source: sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht

- Size: 1,316,092 bytes.
- Source SHA-256: 0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747.
- HTML payload size: 1,303,598 bytes.
- HTML payload SHA-256: 0c69fce565192c19ff3318e6945390037240651b4da364a5fdd2fbd67a2c196b.

The intake record says the copy was retrieved over unencrypted HTTP. The hash pins the exact supplied bytes but does not authenticate the official server or transport. data/coverage.json therefore remains at locator_recorded; this package does not promote source coverage.

## Amendment review through 14 December 2026

The amendment registry records the source's change annotations, repeal notes and a screening of later amendments. Notable direct references include Laws No. 20-ZO of 12 May 2022 (Articles 101, 102, 104 and 106-1), No. 82-ZO of 25 December 2023 (Article 108), No. 54-ZO of 21 December 2024 (Article 103), and No. 39-ZO of 1 July 2025 (Article 101-1 and Article 104). Publication locators are included where identified, but official binary copies are not archived in this package.

The checked 2026 amendment records (Laws No. 1-ZO, 30-ZO, 34-ZO and 58-ZO) did not identify direct amendments to Articles 101–110. This is a scope-screening note, not proof based on authenticated official binaries.

## Reproduction

~~~sh
python tools/export_tver_code_articles101_110_rules.py
python tools/export_tver_code_articles101_110_rules.py --check
python -m unittest tests.test_tver_code_articles101_110_rules -v
lake build
~~~
