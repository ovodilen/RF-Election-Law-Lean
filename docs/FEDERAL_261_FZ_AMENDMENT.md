# Federal Law No. 261-FZ: amendment layer for 67-FZ

## Scope

Federal Law of 26 July 2026 No. 261-FZ amended Articles 35 and 38 of Federal Law No. 67-FZ by adding:

- Article 35, paragraph 14.2-1;
- Article 38, paragraph 18.1.

The two complete paragraph texts are recorded in `data/federal_261_fz_amendment_operations.json` and `RFElectionLaw/Amendment261FZ.lean`. The Article 35 paragraph text is also the full source-backed quotation in `data/article35_37_metadata.json`. For Article 38, the generated article module retains a long quotation beginning inside the paragraph so it remains an exact match to the archived MHTML; the amendment ledger holds the full normalized paragraph.

## Source and normalization

The consolidated 67-FZ snapshot is `sources/user-provided/2026-12-11/fz-67-2002.mht`, SHA-256 `47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba`, 1,147,641 bytes. The reported retrieval URL uses HTTP, not HTTPS; the transfer was not authenticated by TLS. This establishes the identity of the supplied file, not an authenticated official origin.

The MHTML renders paragraph labels with separated characters (`14 2-1` and `18 1`); the ledger records their normalized legal labels (`14.2-1` and `18.1`). In the second paragraph, the archived MHTML renders its first letter as ASCII `B`; the ledger normalizes it to Cyrillic `В` after comparison with the full-text copies at Garant and Kontur. This character normalization is recorded explicitly rather than silently changing the archived source.

Official publication locator: [publication.pravo.gov.ru/document/0001202607260020](https://publication.pravo.gov.ru/document/0001202607260020). The binary of Law No. 261-FZ itself is not archived. The full amendment text and Article 2 transition clause are cross-checked against secondary copies at [Garant](https://base.garant.ru/414652982/1cafb24d049dcd1e7707a22d98e9858f/), [Kontur](https://www.kontur-extern.ru/info/normativ/document/1/507353-federalnyy-zakon-ot-26-07-2026-n-261-fz), and [ConsultantPlus Article 35](https://www.consultant.ru/document/cons_doc_LAW_37119/669e131275baa0c84e52ad39ae2a3cafc4be1548/) / [Article 38](https://www.consultant.ru/document/cons_doc_LAW_37119/32f345a13c6ae8d5afd61eb2746dcd75354a2663/). These are cross-checks, not an official-text archive.

## Temporal application

Article 2(1) states that Law No. 261-FZ enters into force on the day of its official publication, 26 July 2026. Article 2(2) restricts both inserted paragraphs to legal relations connected with elections appointed **after** the entry-into-force day. Thus, do not apply paragraphs 14.2-1 and 18.1 to elections appointed on or before 26 July 2026. The transition text is recorded as a secondary-source cross-check because Article 2 is not part of the archived consolidated 67-FZ MHTML.

## Validation boundary

The Lean layer counts the two amendment operations and their two temporal targets. Tests verify the full text, source fingerprint, metadata linkage, temporal condition, and the continued non-archived status of the official binary. This work does not promote `data/coverage.json`: Federal Law No. 67-FZ remains at `locator_recorded`.


## CI regeneration

On branch pushes, the Lean build job runs both existing Federal 67-FZ exporters (`export_articles35_37_rules.py` and `export_article38_rules.py`), compiles the resulting modules, and commits any generated Article 35/38 files. The inventory job then reruns the same exporters and retains its strict `git diff --exit-code` reproducibility checks.
