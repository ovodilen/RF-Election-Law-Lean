# Articles 13–16 of Federal Law No. 67-FZ: evidence-aware semantics

## Purpose and compatibility

The new modules add evidence-aware evaluation without deleting or changing the existing
Boolean functions in `Article13.lean` through `Article16.lean`:

- `RFElectionLaw/Article13Semantics.lean`
- `RFElectionLaw/Article14Semantics.lean`
- `RFElectionLaw/Article15Semantics.lean`
- `RFElectionLaw/Article16Semantics.lean`

They share `RFElectionLaw/Semantics/Assessment.lean`, which is also the source of the
assessment definitions reused by `Article19Semantics`. Article19 keeps its type and helper
aliases for downstream consumers; explicit constructor references in Article43 were moved
to the shared `RFElectionLaw.Semantics.Assessment` namespace.

The outcome is one of:

- `satisfied`: all applicable mandatory conditions are established;
- `violated`: at least one decisive breach is established;
- `unresolved`: the answer depends on a fact that is not established;
- `notApplicable`: the statutory trigger is known not to apply.

An unknown fact is represented by `none`, not by `false`. A known false mandatory
condition dominates unknowns in a cumulative requirement. A known true ground
dominates unknowns in an alternative-ground rule. A conditional duty is only assessed
when its trigger is established. A permission is not treated as an unconditional duty:
not exercising it is not itself a breach.

## Article 13 — exclusions and refusal grounds

Current-text reference: [ConsultantPlus, Article 13 of Federal Law No. 67-FZ](https://www.consultant.ru/document/cons_doc_LAW_37119/2315e9160e817aa99b91720c6a3bb3757502a15d/).

| Provision | Evidence-aware model |
|---|---|
| 13(1) | Territorial scope, emergency/martial-law interval, three-month period after cancellation, both Article 10.1 exceptions and actual appointment/conduct are separate facts. |
| 13(2) | The named subject/local authority must be authorized to appoint this referendum; initiative-stage illegality and the fact of refusal are separate. A refusal power is not an obligation to refuse. |
| 13(3) | Federal referenda are outside this standstill. For subject/local referenda the model requires an applicable listed instrument, the same wording or meaning, an established period, official publication, a period no longer than two years and a period still in force. |
| 13(4) | Use of an additional exclusion ground beyond those in paragraphs 1–3 is assessed separately. |

The ConsultantPlus article page also contains an article-specific transition note referring to
elections appointed after 29 May 2023. The note is not silently generalized to referendum
relationships. This model does not determine the applicable historical edition without
an explicit legal transition analysis.

## Article 14 — initiative subjects and initiative group formation

Current-text reference: [ConsultantPlus, Article 14 of Federal Law No. 67-FZ](https://www.consultant.ru/document/cons_doc_LAW_37119/e8e63be9481f65dccf9fcce354ed9348bf8f4db1/).

| Provision | Evidence-aware model |
|---|---|
| 14(1) | Citizen/group status, Russian citizenship, referendum participation right and actual exercise of the initiative right are separate facts. |
| 14(2) | Another subject's initiative right must be granted by federal law; an unverified grant remains unresolved. |
| 14(3), citizen route | The citizen/group category, citizenship and referendum rights of every member are checked separately. The model requires a current, applicable threshold from the correct instrument (federal constitutional law for a federal referendum; subject law for subject/local referenda), then checks `actualMembers ≥ minimumRequiredMembers`. The legal threshold is an input taken from that instrument; no numeric value is invented. Unknown threshold/count stays unresolved. |
| 14(3), association route | Federal referendum is excluded from this association route. Subject/local routes distinguish electoral associations from other public associations, and require federal registration, registration at the same or higher level and at least one year before formation. Other public associations also require the relevant charter purpose. |
| 14(3), governing unit | The association's eligibility, the governing-body/structural-unit status and correspondence to referendum level are separate. |
| 14(4) | Submission is assessed only when the paragraph-3 group has reached the appointment-request stage. Before an appointment is sought, missing signatures are not treated as an overdue breach. Once appointment is sought, signatures must be submitted to the authority matching referendum level: federal constitutional law, subject law or municipal charter. The module does not infer a signature count or signature validity. |

## Article 15 — appointment, voting day, postponement and publication

Current-text reference: [ConsultantPlus, Article 15 of Federal Law No. 67-FZ](https://www.consultant.ru/document/cons_doc_LAW_37119/9ec43cf0357a7dc2a5c5d9b0b27912527bf40a61/).

| Provision | Evidence-aware model |
|---|---|
| 15(1) | Appointment duty is triggered only when both the initiative procedure and its deadlines are complied with. |
| 15(2) | A prior merits decision by a public authority is not by itself a ground to refuse the referendum. |
| 15(3)–(5) | Federal, subject and local appointment routes are distinct. A court is a local fallback only when the representative body is absent or misses the decision deadline. |
| 15(6) | Sunday status, pre-holiday status, non-working holiday status, the day after a non-working holiday and a Sunday declared a working day are separate facts. Publication lead time is at least 60 days for federal/subject and 45 days for local referenda. |
| 15(7) | Postponement is a permission for subject/local referenda only. It requires the enabling instrument, competent body, at least 25 days' notice, a later date no more than 90 days away, and one of the two statutory coincidence purposes. |
| 15(8) | The appointment or postponement decision must be officially published in mass media no later than five days after adoption. |

The 60/45-day, 25-day, 90-day and five-day boundaries are integer comparisons and preserve
the statutory inclusive/exclusive direction. Calendar-day counting, holiday calendars and
local time computations remain explicit external legal inputs where relevant.

## Article 16 — registration, information exchange and individual data rights

Current-text reference: [ConsultantPlus, Article 16 of Federal Law No. 67-FZ](https://www.consultant.ru/document/cons_doc_LAW_37119/d06567c4151e154115ddf0f7a286b2b703bc3230/).

| Provision | Evidence-aware model |
|---|---|
| 16(1) | A duty to register is triggered by established elector/referendum-participant status. |
| 16(2) | The municipal registration route separates federal-city alternative authority, forced-migrant status, residence, temporary stay and the registration-authority information that establishes the location fact. |
| 16(3) | Enumerated military-unit category, residence within the unit and service information are separate. |
| 16(4) | Permanent residence abroad and a long-term foreign business trip are alternative triggers; diplomatic/consular evidence and the competent head's authority are separate. |
| 16(5) | The event inventory, recipient, monthly frequency and all 13 personal-data fields are separate. No listed event is notApplicable; an unknown event inventory is unresolved. |
| 16(6) | The relevant civil-status event, competent authority, Unified State Register source and Federal Law No. 143-FZ procedure are separate. |
| 16(7) | The military/penitentiary event inventory, competent local authority by residence and quarterly reporting are separate. |
| 16(8) | A relevant court decision triggers reporting; the court origin and reporting to the local authority by residence are independently evaluated. |
| 16(9) | The source information kinds, competent sender, subject election commission recipient, monthly frequency and register-formation/maintenance purpose are separate. |
| 16(9.1) | CEC procedure approval and coordination with the competent federal executive authority are both required. |
| 16(10) | Snapshot date (1 January or 1 July), all four geographic scopes and use of GAS "Vybory" are separate facts. |
| 16(11) | CEC-approved regulation and compliance of registration, registered-population counting, register formation and maintenance are separate. |
| 16(12) | The covered person's status triggers the rights to access documented self-information (including machine-readable form), request correction and know data users, purposes, providers and recipients. |

Absence of reportable events is not treated as a reporting violation. A missing event list,
unknown registration status or unknown personal-data field remains unresolved rather than
being treated as a negative fact.

## Verification and evidentiary limits

The four new modules use `Option Bool` for external legal/evidentiary inputs. The Lean
proofs establish the behavior of the evaluators for known facts, unknown facts, explicit
exceptions and statutory boundaries. They do not authenticate documents, prove citizenship
or residence from real-world records, inspect GAS "Vybory", verify signatures, determine a
factual dispute or substitute for Federal Law No. 143-FZ, Federal Constitutional Law and
CEC regulations that the provisions incorporate by reference.

The repository's base 67-FZ MHTML is a user-provided copy received over unencrypted HTTP.
Its digest does not authenticate the source server. The secondary-reference pages above
are cross-checks, not an authenticated archival capture. These modules do not advance
`data/coverage.json` or claim that the official base-act text has been archived.

Run the Python regression tests with:

```sh
python -m unittest tests.test_semantic_assessment tests.test_articles13_16_semantics -v
```

The CI must also compile all new modules through the 16 Lean shards and the
`RFElectionLaw` root build.
