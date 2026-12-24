# Article 63 — executable legal semantics

**Federal Law No. 67-FZ, Article 63.** Structural register: 39 addresses, 35 active and 4 retained as repealed historical fragments.

## Implemented clause groups

The Lean module separates the right to receive a ballot; commission-authorised printing, the ban on individual numbering and the 1.5% printing ceiling; tactile/Braille templates; anti-counterfeit paper and the 60-day special-mark procedure; the municipal-election security-paper exception for districts of at most 5,000 electors; approval of ballot form/text/print run at least 20 days before voting; one-sided printing, statutory booklet exceptions and secrecy for transparent ballot boxes.

Candidate ballots cover alphabetic ordering and every item of required candidate data, including full/former names, birth year, locality, workplace/position, non-permanent deputy status, party nomination and self-nomination. Directly nominated candidate affiliation, the optional special sheet where more than ten candidates appear, equal-font list entries, the top-three/all-short-list names, one-colour emblems, and the analogous optional sheet for more than ten lists are separate checks. Conviction and foreign-agent-affiliation disclosures remain independent. Response squares, local "against all" rules, single-candidate "For/Against" ballots, referendum questions/options and the Russian-language requirement are modelled separately.

The chain of custody is also executable: printer-to-purchasing-commission transfer acts, surplus destruction, the two-day advance decision on transfer place/time, inter-commission distribution acts, precinct delivery deadline and quantity limits, the 70% minimum relative to the current voter list, special/DEG quantity exceptions, defective-ballot rejection/destruction, observer notification and attendance, chairperson custody responsibility, two-member signatures and precinct seal, post-print corrections, late-registration amendments, exceptional precinct printing, unused-ballot cancellation and electronic ballots.

The numerical tests use exact integer arithmetic: 1.5% print-run limit; 60-day special-mark procedure; 20-day ordinary/electronic ballot approval; the precinct transfer tolerance of 0.5% with a two-ballot minimum; 70% of the current voter list; two days for the printer transfer decision; and the strict less-than-ten-days late-registration power. The 0.5% tolerance is evaluated without floating-point rounding: the excess is allowed when it is at most two ballots or when 200 times the excess does not exceed the registered electorate.

## Historical and temporal rules

Four Article 63 entries remain in the 39-address inventory as repealed: subparagraph 5(z), two repealed legacy fragments, and paragraph 5.2. They have no active semantic rule.

The secondary consolidated reference records that the version amended by Federal Law No. 99-FZ of 15 May 2024 applies to legal relations connected with elections/referenda appointed after that date. The amended paragraph 13 version introduced by Federal Law No. 130-FZ of 2 May 2026 applies to elections/referenda appointed after 2 May 2026. These appointment dates remain explicit external inputs.

Text cross-check: ConsultantPlus, Federal Law No. 67-FZ, edition dated 26 July 2026, Article 63:
https://www.consultant.ru/document/cons_doc_LAW_37119/0f580d48db85266b8d762d3c6124ba0d7157907d/

The consolidated base text in the repository is a user-provided MHTML copy received over unencrypted HTTP, not a TLS-authenticated capture. Commission orders, ballot forms, print runs, current voter lists, transfers, acts, candidate details and voting-day facts are external evidence. Missing facts remain `unresolved`. The module is not a legal-liability finding and does not change `data/coverage.json`.
