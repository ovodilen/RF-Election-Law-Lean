# State Duma election semantics — PR #195

This change adds three executable semantic layers to the existing Federal Law No. 20-FZ structural corpus.

| Module | Structural article inventories | Main executable rules |
|---|---|---|
| `DumaSemantics.lean` | 3–5, 8, 12, 14, 16, 18, 21 | Seat composition; suffrage; age and residence; conviction and organisation restrictions; district allocation; precinct/list deadlines; correction and complaint routes; commission formation |
| `DumaRegistrationSemantics.lean` | 27, 32, 33, 38, 41, 42, 48, 49, 50 | CEC powers; media and observer eligibility; party representatives; nomination; list submission; signature sampling and invalidity; registration, publication and postponement |
| `DumaCampaignFinanceSemantics.lean` | 62, 64–66, 68–71 | Campaign participants and synthetic image/voice exceptions; foreign-agent labels; airtime and print-space allocation; distribution distance; material cost; public funding; party, regional and candidate fund limits |
| `DumaFinanceReportingSemantics.lean` | 72–76 | Special-account opening and freeze; donations, returns and anonymous transfers; public financial disclosures; final reports; unused balances; commission budget reports |

The modules reuse the source `ArticleCoverage` identifiers. The combined inventories contain 415 structural provision IDs across 31 articles: 82 in the foundational package, 149 in nomination/registration, 141 in campaign/finance and 43 in special accounts/reporting.

## Numerical handling

Percentage tests use integer cross-multiplication. Regional party-fund prorating is expressed in rubles, preserving fractional-million limits. Timing tests are anchored to the specific event stated by the provision (official publication, appointment decision, voting day, receipt, or report presentation).

## Evidence and limits

External facts such as court decisions, candidate status, accreditation, consent, commission decisions and registration data remain inputs. A missing fact is not silently treated as true or false. The pinned consolidated Duma-law text is the upstream Git copy reported as of 2 May 2026; this document does not claim that a raw official portal response or complete signed amendment archive is present.
