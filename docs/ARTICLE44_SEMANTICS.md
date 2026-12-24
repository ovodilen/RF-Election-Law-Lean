# Article 44 — executable legal semantics

**Federal Law No. 67-FZ, Article 44**, consolidated text checked against the edition dated 26 July 2026.

Primary text: ConsultantPlus  
https://www.consultant.ru/document/cons_doc_LAW_37119/21ca4ccc4946950661f9cbbf99e61a743c96f5a2/

## Coverage

The semantic inventory matches the article's single structural paragraph.

## Modeled concept

Paragraph 1 defines information support of elections and referenda as a combination of:
- informing voters and referendum participants;
- election campaigning;
- referendum campaigning.

The statutory purpose is conscious voter/participant will-expression and publicity/transparency of elections and referenda.

The Lean module deliberately models a conceptual classification, not a checklist imposed on each individual information provider. An individual publisher is not required by Article 44 itself to perform all three types of activity. The combined statutory system contains those components.

## Limits

The module does not determine whether a concrete publication is information or campaigning under Articles 2, 45 and 48–56. That classification needs its own legal and factual predicates. The archived source is a user-supplied HTTP copy without TLS authentication. No change is made to `data/coverage.json`.

## Verification

`tests/test_article44_semantics.py` checks the single provision inventory, all three components, both statutory purposes, unknown facts and absence of `sorry` or axioms.
