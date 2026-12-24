# Article 55 — executable legal semantics

**Federal Law No. 67-FZ, Article 55.** Structural register: one technical address. The text of the article is not numbered; `article-55/paragraph-1` is an internal stable address only.

## Implemented duties

The semantic module separates three consequences of submitting a draft law or other normative act to a referendum:

1. Each referendum participant has the right to receive the text from the territorial commission no later than 30 days before voting.
2. The initiative group has the default duty to manufacture and distribute the text, unless another law provides otherwise.
3. The default source of payment is the corresponding referendum fund, unless another law provides otherwise.

The model checks the 30-day boundary independently (30 days passes; 29 days fails). An unknown referendum trigger or unknown statutory exception is not treated as false.

Text cross-check: ConsultantPlus, Federal Law No. 67-FZ, edition dated 26 July 2026, Article 55:
https://www.consultant.ru/document/cons_doc_LAW_37119/a3a1642e203ca533012066d4819e0d7cac7b5ce3/

The repository's base consolidated MHTML is a user-supplied copy retrieved over HTTP without TLS authentication. The module does not authenticate commission availability, delivery, production or spending records. Unknown facts remain `unresolved`. This is not a determination of legal liability and does not change `data/coverage.json`.

`tests/test_article55_semantics.py` checks inventory parity and the separation of access, production and financing.
