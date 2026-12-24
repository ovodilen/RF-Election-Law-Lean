# Article 54 — executable legal semantics

**Federal Law No. 67-FZ, Article 54.** Structural register: 12 addresses, including repealed paragraph 4.

## Implemented clause groups

The Lean module keeps the following legal duties and scope decisions separate:

- paragraph 1: eligible campaign actor, lawful dissemination procedure, and manufacture in the Russian Federation;
- paragraph 1.1: equal payment conditions for eligible print-manufacturing providers, publication of tariffs, commission filing, and each 30-day deadline;
- paragraph 2: manufacturer/customer identification, print run/date, source-of-payment marking, and conditional special disclosures for foreign-agent/affiliation status and Article 48(9.5) statements;
- paragraph 3: copies, photographs, addresses and payment proof filed before dissemination; machine-readable electronic images when required;
- paragraph 5: provider compliance, prohibited non-entrepreneur contracts, advance payment from the relevant fund, applicable Article 48 manufacturing conditions, and paragraph 2 marking;
- paragraph 6: dissemination only after compliant manufacture and pre-filing, plus applicable Article 48 dissemination conditions;
- paragraph 7: special places after a commission proposal, at every precinct, at least 30 days before voting, with accessibility, sufficient/equal area and communication of the list;
- paragraph 8: owner consent and conditions outside paragraph 7 sites; equal access on state/municipal and qualifying public-share objects; no placement fee on state/municipal property;
- paragraph 9: equal payment conditions for providers preparing or placing campaign materials;
- paragraph 10: protected-object and commission/voting-premises prohibitions, including the 50-metre boundary;
- paragraph 11: scope and the exception for materials disseminated under Articles 51 and 52.

Paragraph 4 remains in the exact structural inventory as repealed and has no active semantic rule.

## Temporal and evidentiary limits

Federal Law No. 130-FZ of 2 May 2026 amended paragraph 5 and related references. Its transition note applies the amended version to legal relations connected with elections/referenda appointed after 2 May 2026. Therefore, `applicableArticle48ManufactureRequirementsSatisfied` and `applicableArticle48DisseminationRequirementsSatisfied` are evidence inputs that must already have been evaluated against the correct temporal edition. The model does not choose that edition from an incomplete date record.

Text cross-check: ConsultantPlus, Federal Law No. 67-FZ, edition dated 26 July 2026, Article 54:
https://www.consultant.ru/document/cons_doc_LAW_37119/01f8dbc11660bb722dd51556fe593d5855bb69f3/

The repository's base consolidated MHTML is a user-supplied copy retrieved over HTTP without TLS authentication. It is not authenticated by this semantic module. External facts (provider records, commission filing receipts, publication proofs, ownership/share records, location measurements and campaign conduct) are supplied as inputs. Unknowns remain `unresolved`. The module does not determine legal liability and does not change `data/coverage.json`.

`tests/test_article54_semantics.py` checks the semantic inventory and the required clause-level model entry points. Lean theorem examples exercise boundary and applicability cases.
