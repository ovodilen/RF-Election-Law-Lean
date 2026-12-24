import RFElectionLaw.Article37
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 37 of Federal Law No. 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/434b59bc5f3bef0ae12f0ca5454a6623f83a14f1/
Independent permitted-reference cross-check, GARANT:
https://base.garant.ru/184566/9db18ed28bd6c0256461e303941d7e7a/

The Constitutional Court's judgment of 17 May 2024 No. 23-P is modeled
for paragraph 6: sharing a building with a social-payment office, without
establishing targeted use of the prohibited place, is not by itself enough
to invalidate signatures.

The repository's base statutory export remains a user-supplied HTTP copy
without TLS authentication. This module does not authenticate that export
or advance data/coverage.json. Factual inputs, vote-register data, signatures,
and third-party documents are not authenticated by Lean.
-/

namespace RFElectionLaw.Article37Semantics

open RFElectionLaw.Article19Semantics

def article37SemanticProvisionIds : List String :=
  [ "article-37/paragraph-1"
  , "article-37/paragraph-1.1"
  , "article-37/paragraph-1.2"
  , "article-37/paragraph-2"
  , "article-37/paragraph-3"
  , "article-37/paragraph-4"
  , "article-37/paragraph-5"
  , "article-37/paragraph-6"
  , "article-37/paragraph-7"
  , "article-37/paragraph-8"
  , "article-37/paragraph-8.1"
  , "article-37/paragraph-9"
  , "article-37/paragraph-10"
  , "article-37/paragraph-11"
  , "article-37/paragraph-12"
  , "article-37/paragraph-13"
  , "article-37/paragraph-14"
  , "article-37/paragraph-15"
  , "article-37/paragraph-16"
  , "article-37/paragraph-16.1"
  , "article-37/paragraph-16.2"
  , "article-37/paragraph-16.3"
  , "article-37/paragraph-16.4"
  , "article-37/paragraph-16.5"
  , "article-37/paragraph-16.6"
  , "article-37/paragraph-16.7"
  , "article-37/paragraph-16.8"
  , "article-37/paragraph-16.9"
  , "article-37/paragraph-17"
  , "article-37/paragraph-18"
  , "article-37/paragraph-19"
  , "article-37/paragraph-20"
  ]

theorem article37_semantic_inventory_matches_structural_coverage :
    article37SemanticProvisionIds = RFElectionLaw.article37Coverage.expectedProvisionIds := by
  decide

theorem article37_structural_coverage_is_valid :
    RFElectionLaw.article37Coverage.valid = true := by
  decide

def article37ProvisionIsRepealed (id : String) : Bool :=
  match RFElectionLaw.article37Coverage.provisions.find? (fun p => p.id == id) with
  | some provision =>
      match provision.status with
      | .repealed => true
      | _ => false
  | none => false

def article37ProvisionHasNoRules (id : String) : Bool :=
  match RFElectionLaw.article37Coverage.provisions.find? (fun p => p.id == id) with
  | some provision => provision.rules.isEmpty
  | none => false

theorem article37_repealed_paragraph_14_has_no_current_rule :
    article37ProvisionIsRepealed "article-37/paragraph-14" = true ∧
    article37ProvisionHasNoRules "article-37/paragraph-14" = true ∧
    article37ProvisionIsRepealed "article-37/paragraph-13" = false := by
  decide

/-! Paragraphs 1, 1.1, 1.2 and 2: signature quotas. Percentages are
represented in basis points (50 = 0.5%, 200 = 2%, 300 = 3%, 500 = 5%).
The ratio comparisons use integer cross multiplication. They do not invent
a rounding rule for converting a fractional result into an integer quota. -/

def article37RatioAtLeast (count electorate basisPoints : Nat) : Bool :=
  electorate > 0 && decide (count * 10000 ≥ basisPoints * electorate)

def article37RatioAtMost (count electorate basisPoints : Nat) : Bool :=
  electorate > 0 && decide (count * 10000 ≤ basisPoints * electorate)

inductive Article37BaseQuotaKind where
  | unifiedList
  | singleMemberCandidate
  | regionalReferendum
  | localReferendum
  deriving BEq, DecidableEq, Repr

def article37BaseQuotaAssessment
    (kind : Article37BaseQuotaKind)
    (requiredSignatures electorate : Option Nat) : Assessment :=
  match requiredSignatures, electorate with
  | some required, some voters =>
      match kind with
      | .unifiedList =>
          assessmentOf (some (article37RatioAtLeast required voters 50))
      | .singleMemberCandidate =>
          allRequired
            [ some (article37RatioAtLeast required voters 50)
            , some (10 ≤ required)
            ]
      | .regionalReferendum =>
          assessmentOf (some (article37RatioAtMost required voters 200))
      | .localReferendum =>
          allRequired
            [ some (article37RatioAtMost required voters 500)
            , some (25 ≤ required)
            ]
  | _, _ => .unresolved

theorem article37_paragraph_1_quota_rates_and_minima :
    article37BaseQuotaAssessment .unifiedList (some 50) (some 10000) = .satisfied ∧
    article37BaseQuotaAssessment .singleMemberCandidate (some 10) (some 2000) = .satisfied ∧
    article37BaseQuotaAssessment .singleMemberCandidate (some 9) (some 2000) = .violated ∧
    article37BaseQuotaAssessment .regionalReferendum (some 200) (some 10000) = .satisfied ∧
    article37BaseQuotaAssessment .regionalReferendum (some 201) (some 10000) = .violated ∧
    article37BaseQuotaAssessment .localReferendum (some 500) (some 10000) = .satisfied ∧
    article37BaseQuotaAssessment .localReferendum (some 24) (some 10000) = .violated := by
  decide

def article37SeniorOfficialSelfNominationQuotaAssessment
    (requiredSignatures electorate : Option Nat) : Assessment :=
  match requiredSignatures, electorate with
  | some required, some voters =>
      allRequired
        [ some (article37RatioAtLeast required voters 50)
        , some (article37RatioAtMost required voters 200)
        ]
  | _, _ => .unresolved

theorem article37_paragraph_1_1_quota_is_between_half_and_two_percent :
    article37SeniorOfficialSelfNominationQuotaAssessment (some 50) (some 10000) = .satisfied ∧
    article37SeniorOfficialSelfNominationQuotaAssessment (some 200) (some 10000) = .satisfied ∧
    article37SeniorOfficialSelfNominationQuotaAssessment (some 49) (some 10000) = .violated ∧
    article37SeniorOfficialSelfNominationQuotaAssessment (some 201) (some 10000) = .violated := by
  decide

def article37ThreePercentSingleMemberQuotaAssessment
    (requiredSignatures electorate : Option Nat) : Assessment :=
  match requiredSignatures, electorate with
  | some required, some voters =>
      assessmentOf (some (article37RatioAtLeast required voters 300))
  | _, _ => .unresolved

def article37ThreePercentMultiMemberQuotaAssessment
    (requiredSignatures electorate mandates : Option Nat) : Assessment :=
  match requiredSignatures, electorate, mandates with
  | some required, some voters, some seats =>
      if seats = 0 then .violated
      else
        allRequired
          [ some (required * seats * 10000 ≥ voters * 300)
          , some (60 ≤ required)
          ]
  | _, _, _ => .unresolved

theorem article37_paragraph_1_2_three_percent_and_sixty_signature_floor :
    article37ThreePercentSingleMemberQuotaAssessment (some 300) (some 10000) = .satisfied ∧
    article37ThreePercentMultiMemberQuotaAssessment (some 150) (some 10000) (some 2) = .satisfied ∧
    article37ThreePercentMultiMemberQuotaAssessment (some 44) (some 3000) (some 2) = .violated ∧
    article37ThreePercentMultiMemberQuotaAssessment (some 100) (some 10000) (some 0) = .violated := by
  decide

def article37OtherMultiMemberQuotaAssessment
    (requiredSignatures electorate mandates : Option Nat) : Assessment :=
  match requiredSignatures, electorate, mandates with
  | some required, some voters, some seats =>
      if seats = 0 then .violated
      else
        allRequired
          [ some (required * seats * 10000 ≥ voters * 50)
          , some (10 ≤ required)
          ]
  | _, _, _ => .unresolved

theorem article37_paragraph_2_half_percent_divided_by_mandates_and_ten_minimum :
    article37OtherMultiMemberQuotaAssessment (some 10) (some 10000) (some 10) = .satisfied ∧
    article37OtherMultiMemberQuotaAssessment (some 9) (some 10000) (some 10) = .violated ∧
    article37OtherMultiMemberQuotaAssessment (some 10) (some 10000) (some 0) = .violated := by
  decide

/-! Paragraphs 3-4: a quota within one constituent entity may be set by
federal law for federal elections; regional and local elections and
referenda may not impose a quota on only part of the relevant territory. -/

def article37FederalTerritorialQuotaAssessment
    (federalElection : Option Bool)
    (quotaSetByFederalLaw : Option Bool)
    (quotaStaysWithinOneSubject : Option Bool) : Assessment :=
  match federalElection with
  | some false => .notApplicable
  | some true => allRequired [quotaSetByFederalLaw, quotaStaysWithinOneSubject]
  | none => .unresolved

def article37RegionalOrLocalPartialQuotaAssessment
    (regionalOrLocalElectionOrReferendum : Option Bool)
    (quotaOnPartOfTerritory : Option Bool) : Assessment :=
  match regionalOrLocalElectionOrReferendum with
  | some false => .notApplicable
  | some true => assessmentOf (Option.map not quotaOnPartOfTerritory)
  | none => .unresolved

theorem article37_paragraphs_3_and_4_separate_federal_and_regional_quota_rules :
    article37FederalTerritorialQuotaAssessment (some true) (some true) (some true) = .satisfied ∧
    article37FederalTerritorialQuotaAssessment (some true) (some false) (some true) = .violated ∧
    article37FederalTerritorialQuotaAssessment (some false) none none = .notApplicable ∧
    article37RegionalOrLocalPartialQuotaAssessment (some true) (some true) = .violated ∧
    article37RegionalOrLocalPartialQuotaAssessment (some true) (some false) = .satisfied ∧
    article37RegionalOrLocalPartialQuotaAssessment (some false) (some true) = .notApplicable := by
  decide

/-! Paragraph 5: the funding source and legal starting event differ by
election or referendum level. Subject and local referendum collection periods
have independent minimums of 30 and 20 days. -/

inductive Article37CollectionScenario where
  | federalOrSubjectElection
  | municipalElection
  | subjectReferendum
  | localReferendum
  deriving BEq, DecidableEq, Repr

def article37MinimumCollectionPeriod : Article37CollectionScenario → Option Nat
  | .subjectReferendum => some 30
  | .localReferendum => some 20
  | .federalOrSubjectElection => none
  | .municipalElection => none

def article37CollectionWindowAssessment
    (scenario : Article37CollectionScenario)
    (collectionPaidFromCorrectFund : Option Bool)
    (collectionStartedAfterStatutoryTrigger : Option Bool)
    (collectionPeriodDays : Option Nat) : Assessment :=
  let periodFact :=
    match article37MinimumCollectionPeriod scenario with
    | none => some true
    | some minimum =>
        Option.map (fun days => minimum ≤ days) collectionPeriodDays
  allRequired
    [ collectionPaidFromCorrectFund
    , collectionStartedAfterStatutoryTrigger
    , periodFact
    ]

theorem article37_paragraph_5_funding_start_events_and_referendum_periods :
    article37CollectionWindowAssessment .subjectReferendum (some true) (some true) (some 30) = .satisfied ∧
    article37CollectionWindowAssessment .subjectReferendum (some true) (some true) (some 29) = .violated ∧
    article37CollectionWindowAssessment .localReferendum (some true) (some true) (some 20) = .satisfied ∧
    article37CollectionWindowAssessment .localReferendum (some true) (some true) (some 19) = .violated ∧
    article37CollectionWindowAssessment .municipalElection (some true) (some false) none = .violated := by
  decide

/-! Paragraph 6: the signer must have the relevant active electoral right.
Collection by prohibited public actors, coercion, payment for the signature,
workplace collection, and collection at social-payment or charitable-aid
sites are prohibited. The 2024 Constitutional Court ruling requires evidence
of targeted use of a prohibited site: mere presence in another part of the
same building is not enough. -/

inductive Article37CollectionLocation where
  | ordinary
  | workplace
  | socialPaymentOrPensionSite
  | charitableAidSite
  | sameBuildingWithoutTargetedUse
  | sameBuildingWithTargetedUse
  deriving BEq, DecidableEq, Repr

def article37CollectionLocationAllowed : Article37CollectionLocation → Bool
  | .ordinary => true
  | .sameBuildingWithoutTargetedUse => true
  | .workplace => false
  | .socialPaymentOrPensionSite => false
  | .charitableAidSite => false
  | .sameBuildingWithTargetedUse => false

structure Article37CollectionConductCase where
  signerHasActiveRightInConstituencyOrReferendum : Option Bool
  publicAuthoritiesOrDecisiveCommissionMembersParticipated : Option Bool
  coercionUsed : Option Bool
  paymentForSignatureUsed : Option Bool
  location : Option Article37CollectionLocation
  deriving Repr

def article37CollectionConductAssessment
    (facts : Article37CollectionConductCase) : Assessment :=
  allRequired
    [ facts.signerHasActiveRightInConstituencyOrReferendum
    , Option.map not facts.publicAuthoritiesOrDecisiveCommissionMembersParticipated
    , Option.map not facts.coercionUsed
    , Option.map not facts.paymentForSignatureUsed
    , Option.map article37CollectionLocationAllowed facts.location
    ]

theorem article37_paragraph_6_prohibited_conduct_invalidates_signatures :
    article37CollectionConductAssessment
      { signerHasActiveRightInConstituencyOrReferendum := some true
        publicAuthoritiesOrDecisiveCommissionMembersParticipated := some false
        coercionUsed := some false
        paymentForSignatureUsed := some false
        location := some .ordinary } = .satisfied ∧
    article37CollectionConductAssessment
      { signerHasActiveRightInConstituencyOrReferendum := some true
        publicAuthoritiesOrDecisiveCommissionMembersParticipated := some false
        coercionUsed := some false
        paymentForSignatureUsed := some false
        location := some .workplace } = .violated := by
  decide

theorem article37_constitutional_court_23p_same_building_alone_is_not_enough :
    article37CollectionLocationAllowed .sameBuildingWithoutTargetedUse = true ∧
    article37CollectionLocationAllowed .sameBuildingWithTargetedUse = false := by
  decide

/-! Paragraph 7: a collector must be a legally capable citizen of Russia
aged at least 18 at collection time. If paid, remuneration comes only from
the relevant election or referendum fund. -/

structure Article37CollectorCase where
  isRussianCitizen : Option Bool
  legallyCapable : Option Bool
  ageAtCollection : Option Nat
  remunerationPaid : Option Bool
  remunerationFromRelevantFund : Option Bool
  deriving Repr

def article37CollectorAssessment (facts : Article37CollectorCase) : Assessment :=
  allRequired
    [ facts.isRussianCitizen
    , facts.legallyCapable
    , Option.map (fun age => 18 ≤ age) facts.ageAtCollection
    , match facts.remunerationPaid with
      | some false => some true
      | some true => facts.remunerationFromRelevantFund
      | none => none
    ]

theorem article37_paragraph_7_collector_must_be_capable_russian_citizen_at_least_eighteen :
    article37CollectorAssessment
      { isRussianCitizen := some true
        legallyCapable := some true
        ageAtCollection := some 18
        remunerationPaid := some true
        remunerationFromRelevantFund := some true } = .satisfied ∧
    article37CollectorAssessment
      { isRussianCitizen := some true
        legallyCapable := some true
        ageAtCollection := some 17
        remunerationPaid := some false
        remunerationFromRelevantFund := none } = .violated ∧
    article37CollectorAssessment
      { isRussianCitizen := some true
        legallyCapable := some true
        ageAtCollection := some 18
        remunerationPaid := some true
        remunerationFromRelevantFund := none } = .unresolved := by
  decide

/-! Paragraphs 8 and 8.1: competent legislation sets the applicable form
and filling, certification and verification rules; the organizing
commission approves a specimen for the variable territorial particulars. -/

def article37SignatureSheetFrameworkAssessment
    (statutoryFormEstablished : Option Bool)
    (fillingAndCertificationProcedureEstablished : Option Bool)
    (verificationProcedureAndInvalidityGroundsEstablished : Option Bool) : Assessment :=
  allRequired
    [ statutoryFormEstablished
    , fillingAndCertificationProcedureEstablished
    , verificationProcedureAndInvalidityGroundsEstablished
    ]

def article37CommissionSpecimenAssessment
    (commissionApprovedVariablePartSpecimen : Option Bool) : Assessment :=
  assessmentOf commissionApprovedVariablePartSpecimen

theorem article37_paragraphs_8_and_8_1_require_forms_procedures_and_commission_specimen :
    article37SignatureSheetFrameworkAssessment (some true) (some true) (some true) = .satisfied ∧
    article37SignatureSheetFrameworkAssessment (some true) (some false) (some true) = .violated ∧
    article37CommissionSpecimenAssessment (some true) = .satisfied ∧
    article37CommissionSpecimenAssessment none = .unresolved := by
  decide

/-! Paragraph 9: candidate disclosures are conditional. Criminal-history,
party-affiliation and foreign-agent information is included only when the
corresponding legal fact makes that disclosure applicable. -/

def article37ConditionalDisclosure
    (disclosureRequired : Option Bool)
    (disclosureProvided : Option Bool) : Option Bool :=
  match disclosureRequired with
  | some false => some true
  | some true => disclosureProvided
  | none => none

def article37CandidateDisclosureAssessment
    (convictionDisclosureRequired convictionDisclosureProvided : Option Bool)
    (partyDisclosureRequired partyDisclosureProvided : Option Bool)
    (foreignAgentDisclosureRequired foreignAgentDisclosureProvided : Option Bool) :
    Assessment :=
  allRequired
    [ article37ConditionalDisclosure convictionDisclosureRequired convictionDisclosureProvided
    , article37ConditionalDisclosure partyDisclosureRequired partyDisclosureProvided
    , article37ConditionalDisclosure foreignAgentDisclosureRequired foreignAgentDisclosureProvided
    ]

theorem article37_paragraph_9_disclosures_follow_the_candidate_status_facts :
    article37CandidateDisclosureAssessment
      (some false) none (some true) (some true) (some false) none = .satisfied ∧
    article37CandidateDisclosureAssessment
      (some true) (some false) (some false) none (some false) none = .violated ∧
    article37CandidateDisclosureAssessment
      none (some true) (some false) none (some false) none = .unresolved := by
  decide

/-! Paragraph 10: special-account details apply only to the listed regional
legislative elections and subject-referendum initiatives. -/

def article37SpecialAccountDisclosureAssessment
    (specialAccountDisclosureApplies : Bool)
    (accountNumberIncluded : Option Bool) : Assessment :=
  if specialAccountDisclosureApplies then
    assessmentOf accountNumberIncluded
  else
    .notApplicable

theorem article37_paragraph_10_special_account_is_conditional :
    article37SpecialAccountDisclosureAssessment true (some true) = .satisfied ∧
    article37SpecialAccountDisclosureAssessment true (some false) = .violated ∧
    article37SpecialAccountDisclosureAssessment false none = .notApplicable := by
  decide

/-! Paragraph 11: the voter supplies their own signature and date, with
handwritten identity details. Assistance is narrow and conditional on
disability; one voter may sign for different candidates, but only once for
the same candidate, list or referendum initiative. -/

structure Article37VoterEntryCase where
  identityAndResidenceDataComplete : Option Bool
  signatureAndDateAreHandwrittenByVoter : Option Bool
  noPencilUsed : Option Bool
  disabilityPreventsIndependentEntry : Option Bool
  helperIsLegallyEligible : Option Bool
  helperIdentityRecorded : Option Bool
  noDuplicateForSameCandidateListOrInitiative : Option Bool
  deriving Repr

def article37VoterEntryAssessment (facts : Article37VoterEntryCase) : Assessment :=
  allRequired
    [ facts.identityAndResidenceDataComplete
    , facts.signatureAndDateAreHandwrittenByVoter
    , facts.noPencilUsed
    , match facts.disabilityPreventsIndependentEntry with
      | some true =>
          match facts.helperIsLegallyEligible, facts.helperIdentityRecorded with
          | some true, some true => some true
          | some false, _ => some false
          | _, some false => some false
          | _, _ => none
      | some false => some true
      | none => none
    , facts.noDuplicateForSameCandidateListOrInitiative
    ]

theorem article37_paragraph_11_voter_entry_and_disability_assistance_are_narrow :
    article37VoterEntryAssessment
      { identityAndResidenceDataComplete := some true
        signatureAndDateAreHandwrittenByVoter := some true
        noPencilUsed := some true
        disabilityPreventsIndependentEntry := some false
        helperIsLegallyEligible := none
        helperIdentityRecorded := none
        noDuplicateForSameCandidateListOrInitiative := some true } = .satisfied ∧
    article37VoterEntryAssessment
      { identityAndResidenceDataComplete := some true
        signatureAndDateAreHandwrittenByVoter := some true
        noPencilUsed := some true
        disabilityPreventsIndependentEntry := some true
        helperIsLegallyEligible := some false
        helperIdentityRecorded := some true
        noDuplicateForSameCandidateListOrInitiative := some true } = .violated ∧
    article37VoterEntryAssessment
      { identityAndResidenceDataComplete := some true
        signatureAndDateAreHandwrittenByVoter := some true
        noPencilUsed := some true
        disabilityPreventsIndependentEntry := none
        helperIsLegallyEligible := none
        helperIdentityRecorded := none
        noDuplicateForSameCandidateListOrInitiative := some true } = .unresolved := by
  decide

/-! Paragraphs 12-13: each sheet is certified by the collector and then by
the actor specified for its type: candidate, party representative, or
referendum initiative-group representative. -/

def article37CollectorCertificationAssessment
    (collectorOwnSignatureAndDate : Option Bool)
    (collectorIdentityParticularsComplete : Option Bool) : Assessment :=
  allRequired [collectorOwnSignatureAndDate, collectorIdentityParticularsComplete]

inductive Article37SignatureSheetKind where
  | candidateOrSelfNominee
  | candidateList
  | referendumInitiative
  deriving BEq, DecidableEq, Repr

def article37RequiredSheetCertifier : Article37SignatureSheetKind → String
  | .candidateOrSelfNominee => "кандидат"
  | .candidateList => "уполномоченный представитель избирательного объединения"
  | .referendumInitiative => "уполномоченный представитель инициативной группы"

def article37FinalSheetCertificationAssessment
    (kind : Article37SignatureSheetKind)
    (correctAuthorizedCertifier : Option Bool)
    (certifierOwnSignatureAndDate : Option Bool) : Assessment :=
  allRequired [correctAuthorizedCertifier, certifierOwnSignatureAndDate]

theorem article37_paragraphs_12_and_13_require_both_certification_layers :
    article37CollectorCertificationAssessment (some true) (some true) = .satisfied ∧
    article37CollectorCertificationAssessment (some true) (some false) = .violated ∧
    article37FinalSheetCertificationAssessment .candidateList (some true) (some true) = .satisfied ∧
    article37FinalSheetCertificationAssessment .candidateList (some false) (some true) = .violated := by
  decide

/-! Paragraph 14 is repealed. Paragraph 15 requires a count and a protocol
signed by the actor responsible for the corresponding nomination or
referendum initiative. -/

structure Article37CollectionProtocolCase where
  actualTotalCountCalculated : Option Bool
  protocolUsesCommissionForm : Option Bool
  protocolSignedByResponsibleActor : Option Bool
  deriving Repr

def article37CollectionProtocolAssessment
    (facts : Article37CollectionProtocolCase) : Assessment :=
  allRequired
    [ facts.actualTotalCountCalculated
    , facts.protocolUsesCommissionForm
    , facts.protocolSignedByResponsibleActor
    ]

theorem article37_paragraph_15_requires_a_counted_and_signed_protocol :
    article37CollectionProtocolAssessment
      { actualTotalCountCalculated := some true
        protocolUsesCommissionForm := some true
        protocolSignedByResponsibleActor := some true } = .satisfied ∧
    article37CollectionProtocolAssessment
      { actualTotalCountCalculated := some true
        protocolUsesCommissionForm := some false
        protocolSignedByResponsibleActor := some true } = .violated := by
  decide

/-! Paragraph 16: sheets are numbered and bundled in folders of at most
100 sheets; the paper protocol is mandatory. A collector list and notarized
collector details are conditional on the applicable law, and a directly
self-nominated candidate's own signatures cannot trigger such a list duty. -/

structure Article37SubmissionPackageCase where
  sheetsPerFolder : Option Nat
  sheetsNumbered : Option Bool
  paperProtocolSubmitted : Option Bool
  machineReadableProtocolRequired : Option Bool
  machineReadableProtocolSubmitted : Option Bool
  collectorListRequiredByLaw : Option Bool
  collectorListSubmitted : Option Bool
  collectorDetailsNotarized : Option Bool
  collectorListMachineReadable : Option Bool
  allSignaturesCollectedByDirectlySelfNominatedCandidate : Option Bool
  deriving Repr

def article37SubmissionPackageAssessment
    (facts : Article37SubmissionPackageCase) : Assessment :=
  allRequired
    [ Option.map (fun sheets => sheets ≤ 100) facts.sheetsPerFolder
    , facts.sheetsNumbered
    , facts.paperProtocolSubmitted
    , match facts.machineReadableProtocolRequired with
      | some false => some true
      | some true => facts.machineReadableProtocolSubmitted
      | none => none
    , match facts.collectorListRequiredByLaw, facts.allSignaturesCollectedByDirectlySelfNominatedCandidate with
      | some true, some true => some false
      | some false, _ => some true
      | some true, some false =>
          match facts.collectorListSubmitted, facts.collectorDetailsNotarized,
                facts.collectorListMachineReadable with
          | some true, some true, some true => some true
          | some false, _, _ => some false
          | _, some false, _ => some false
          | _, _, some false => some false
          | _, _, _ => none
      | _, _ => none
    ]

theorem article37_paragraph_16_folder_limit_and_conditional_collector_list :
    article37SubmissionPackageAssessment
      { sheetsPerFolder := some 100
        sheetsNumbered := some true
        paperProtocolSubmitted := some true
        machineReadableProtocolRequired := some false
        machineReadableProtocolSubmitted := none
        collectorListRequiredByLaw := some false
        collectorListSubmitted := none
        collectorDetailsNotarized := none
        collectorListMachineReadable := none
        allSignaturesCollectedByDirectlySelfNominatedCandidate := some false } = .satisfied ∧
    article37SubmissionPackageAssessment
      { sheetsPerFolder := some 101
        sheetsNumbered := some true
        paperProtocolSubmitted := some true
        machineReadableProtocolRequired := some false
        machineReadableProtocolSubmitted := none
        collectorListRequiredByLaw := some false
        collectorListSubmitted := none
        collectorDetailsNotarized := none
        collectorListMachineReadable := none
        allSignaturesCollectedByDirectlySelfNominatedCandidate := some false } = .violated ∧
    article37SubmissionPackageAssessment
      { sheetsPerFolder := some 10
        sheetsNumbered := some true
        paperProtocolSubmitted := some true
        machineReadableProtocolRequired := some false
        machineReadableProtocolSubmitted := none
        collectorListRequiredByLaw := some true
        collectorListSubmitted := some false
        collectorDetailsNotarized := some false
        collectorListMachineReadable := some false
        allSignaturesCollectedByDirectlySelfNominatedCandidate := some true } = .violated := by
  decide

/-! Paragraphs 16.1-16.9: electronic signatures via the federal portal are
conditional on a subject-level statute for elections to regional public
authorities. Portal signatures are capped at half the required total.
The common signature rules continue to apply, the elector must receive the
statutory candidate information, the candidate/party receives supporter
data, and the CEC sets the technical procedure in agreement with the portal
operator. -/

def article37PortalSignatureQuotaAssessment
    (regionalElection : Option Bool)
    (subjectLawAllowsPortal : Option Bool)
    (portalSignatures requiredSignatures : Option Nat) : Assessment :=
  match regionalElection, subjectLawAllowsPortal, portalSignatures, requiredSignatures with
  | some false, _, some count, _ =>
      if count = 0 then .notApplicable else .violated
  | some true, some false, some count, _ =>
      if count = 0 then .satisfied else .violated
  | some true, some true, some portal, some required =>
      assessmentOf (some (2 * portal ≤ required))
  | _, _, _, _ => .unresolved

def article37SupportModeAssessment
    (paperSignatureSheetUsed portalSystemUsed : Option Bool) : Assessment :=
  match paperSignatureSheetUsed, portalSystemUsed with
  | some true, some false => .satisfied
  | some false, some true => .satisfied
  | some false, some false => .violated
  | some true, some true => .satisfied
  | _, _ => .unresolved

def article37PortalCommonRulesAssessment
    (portalSignaturesUsed : Option Bool)
    (generalSignatureRulesApplied : Option Bool) : Assessment :=
  match portalSignaturesUsed with
  | some false => .notApplicable
  | some true => assessmentOf generalSignatureRulesApplied
  | none => .unresolved

def article37PortalElectorInformationAssessment
    (portalSignaturesUsed : Option Bool)
    (requiredCandidateInformationDisplayed : Option Bool) : Assessment :=
  match portalSignaturesUsed with
  | some false => .notApplicable
  | some true => assessmentOf requiredCandidateInformationDisplayed
  | none => .unresolved

def article37PortalSupporterDataAssessment
    (portalSignaturesUsed : Option Bool)
    (supporterDataProvidedToCandidateOrParty : Option Bool) : Assessment :=
  match portalSignaturesUsed with
  | some false => .notApplicable
  | some true => assessmentOf supporterDataProvidedToCandidateOrParty
  | none => .unresolved

def article37PortalCollectionStartAssessment
    (portalSignaturesUsed : Option Bool)
    (daysAfterFilingOrListCertification : Option Nat) : Assessment :=
  match portalSignaturesUsed with
  | some false => .notApplicable
  | some true =>
      match daysAfterFilingOrListCertification with
      | some days => assessmentOf (some (2 ≤ days))
      | none => .unresolved
  | none => .unresolved

def article37PortalExclusionAssessment
    (portalSignaturesExcluded submittedPortalSignatures : Option Nat) : Assessment :=
  match portalSignaturesExcluded, submittedPortalSignatures with
  | some excluded, some submitted =>
      assessmentOf (some (excluded ≤ submitted))
  | _, _ => .unresolved

def article37PortalProtocolDisclosureAssessment
    (portalSignaturesSubmitted : Option Nat)
    (portalCountRecordedInProtocol : Option Nat) : Assessment :=
  match portalSignaturesSubmitted, portalCountRecordedInProtocol with
  | some submitted, some recorded =>
      assessmentOf (some (submitted = recorded))
  | _, _ => .unresolved

def article37PortalProcedureAssessment
    (portalSignaturesUsed : Option Bool)
    (cecProcedureAgreedWithPortalOperator : Option Bool) : Assessment :=
  match portalSignaturesUsed with
  | some false => .notApplicable
  | some true => assessmentOf cecProcedureAgreedWithPortalOperator
  | none => .unresolved

theorem article37_paragraph_16_1_portal_signatures_are_capped_at_half :
    article37PortalSignatureQuotaAssessment (some true) (some true) (some 50) (some 100) = .satisfied ∧
    article37PortalSignatureQuotaAssessment (some true) (some true) (some 51) (some 100) = .violated ∧
    article37PortalSignatureQuotaAssessment (some true) (some false) (some 0) (some 100) = .satisfied ∧
    article37PortalSignatureQuotaAssessment (some true) (some false) (some 1) (some 100) = .violated := by
  decide

theorem article37_paragraph_16_3_permits_paper_or_portal_support :
    article37SupportModeAssessment (some true) (some false) = .satisfied ∧
    article37SupportModeAssessment (some false) (some true) = .satisfied ∧
    article37SupportModeAssessment (some false) (some false) = .violated ∧
    article37SupportModeAssessment none (some true) = .unresolved := by
  decide

theorem article37_paragraphs_16_2_to_16_9_portal_guarantees_are_conditional :
    article37PortalCommonRulesAssessment (some true) (some true) = .satisfied ∧
    article37PortalElectorInformationAssessment (some true) (some false) = .violated ∧
    article37PortalSupporterDataAssessment (some true) none = .unresolved ∧
    article37PortalCollectionStartAssessment (some true) (some 1) = .violated ∧
    article37PortalCollectionStartAssessment (some true) (some 2) = .satisfied ∧
    article37PortalExclusionAssessment (some 5) (some 4) = .violated ∧
    article37PortalProtocolDisclosureAssessment (some 5) (some 5) = .satisfied ∧
    article37PortalProcedureAssessment (some true) (some true) = .satisfied ∧
    article37PortalProcedureAssessment (some false) none = .notApplicable := by
  decide

/-! Paragraphs 17-18: municipal deputy and elected municipal-head support
applies to a candidate for the highest regional office. The subject law
sets the quota. Support sheets contain the candidate and supporter data;
the supporter signs personally and the signature is notarized. -/

def article37MunicipalSupportApplicabilityAssessment
    (highestRegionalOfficeElection : Option Bool)
    (signerIsMunicipalDeputyOrElectedHead : Option Bool)
    (supportQuotaSetBySubjectLaw : Option Bool)
    (collectionStartedOnOrAfterNomination : Option Bool) : Assessment :=
  match highestRegionalOfficeElection with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ signerIsMunicipalDeputyOrElectedHead
        , supportQuotaSetBySubjectLaw
        , collectionStartedOnOrAfterNomination
        ]
  | none => .unresolved

structure Article37MunicipalSupportSheetCase where
  candidateDataComplete : Option Bool
  supporterDataComplete : Option Bool
  convictionAndNominationDetailsComplete : Option Bool
  supporterOwnSignature : Option Bool
  signatureDateAndTimeRecorded : Option Bool
  signatureNotarized : Option Bool
  deriving Repr

def article37MunicipalSupportSheetAssessment
    (facts : Article37MunicipalSupportSheetCase) : Assessment :=
  allRequired
    [ facts.candidateDataComplete
    , facts.supporterDataComplete
    , facts.convictionAndNominationDetailsComplete
    , facts.supporterOwnSignature
    , facts.signatureDateAndTimeRecorded
    , facts.signatureNotarized
    ]

theorem article37_paragraphs_17_and_18_regional_candidate_support_sheets :
    article37MunicipalSupportApplicabilityAssessment (some true) (some true) (some true) (some true) = .satisfied ∧
    article37MunicipalSupportApplicabilityAssessment (some false) none none none = .notApplicable ∧
    article37MunicipalSupportSheetAssessment
      { candidateDataComplete := some true
        supporterDataComplete := some true
        convictionAndNominationDetailsComplete := some true
        supporterOwnSignature := some true
        signatureDateAndTimeRecorded := some true
        signatureNotarized := some true } = .satisfied ∧
    article37MunicipalSupportSheetAssessment
      { candidateDataComplete := some true
        supporterDataComplete := some true
        convictionAndNominationDetailsComplete := some true
        supporterOwnSignature := some true
        signatureDateAndTimeRecorded := some true
        signatureNotarized := some false } = .violated := by
  decide

/-! Paragraph 19: support sheets and the candidate-signed supporter list are
submitted together with registration documents. The regional commission
publishes the list within three days. -/

def article37MunicipalSupportSubmissionAssessment
    (submittedWithRegistrationDocuments : Option Bool)
    (candidateSignedSupporterListSubmitted : Option Bool)
    (daysUntilOfficialPublication : Option Nat) : Assessment :=
  allRequired
    [ submittedWithRegistrationDocuments
    , candidateSignedSupporterListSubmitted
    , Option.map (fun days => days ≤ 3) daysUntilOfficialPublication
    ]

theorem article37_paragraph_19_simultaneous_submission_and_three_day_publication :
    article37MunicipalSupportSubmissionAssessment (some true) (some true) (some 3) = .satisfied ∧
    article37MunicipalSupportSubmissionAssessment (some true) (some true) (some 4) = .violated ∧
    article37MunicipalSupportSubmissionAssessment (some false) (some true) (some 2) = .violated := by
  decide

/-! Paragraph 20: over-submission is capped at five percent, or at two
additional signatures where fewer than 40 are required. The commission
checks signatures within at most ten days and notifies the candidate at
least three days before the registration meeting. If a supporter signed
for multiple candidates, the earliest signature is counted. A written
statement submitted before the verification period ends establishes that
supporter's signature as authentic. -/

def article37MunicipalSupportCountWithinLimit
    (requiredSignatures submittedSignatures : Nat) : Bool :=
  requiredSignatures ≤ submittedSignatures &&
    if requiredSignatures < 40 then
      submittedSignatures ≤ requiredSignatures + 2
    else
      100 * submittedSignatures ≤ 105 * requiredSignatures

structure Article37MunicipalSupportVerificationCase where
  requiredSignatures : Option Nat
  submittedSignatures : Option Nat
  verificationDays : Option Nat
  daysBeforeRegistrationMeetingWhenNotified : Option Nat
  supporterSignedForMultipleCandidates : Option Bool
  thisIsEarliestSupportSignature : Option Bool
  writtenStatementProvided : Option Bool
  writtenStatementBeforeVerificationEnd : Option Bool
  deriving Repr

def article37MunicipalSupportVerificationAssessment
    (facts : Article37MunicipalSupportVerificationCase) : Assessment :=
  allRequired
    [ match facts.requiredSignatures, facts.submittedSignatures with
      | some required, some submitted =>
          some (article37MunicipalSupportCountWithinLimit required submitted)
      | _, _ => none
    , Option.map (fun days => days ≤ 10) facts.verificationDays
    , Option.map (fun days => 3 ≤ days)
        facts.daysBeforeRegistrationMeetingWhenNotified
    , match facts.supporterSignedForMultipleCandidates with
      | some false => some true
      | some true => facts.thisIsEarliestSupportSignature
      | none => none
    , match facts.writtenStatementProvided, facts.writtenStatementBeforeVerificationEnd with
      | some false, _ => some true
      | some true, some true => some true
      | some true, some false => some true
      | _, _ => none
    ]

theorem article37_paragraph_20_excess_limits_and_procedure :
    article37MunicipalSupportCountWithinLimit 100 105 = true ∧
    article37MunicipalSupportCountWithinLimit 100 106 = false ∧
    article37MunicipalSupportCountWithinLimit 39 41 = true ∧
    article37MunicipalSupportCountWithinLimit 39 42 = false ∧
    article37MunicipalSupportVerificationAssessment
      { requiredSignatures := some 100
        submittedSignatures := some 105
        verificationDays := some 10
        daysBeforeRegistrationMeetingWhenNotified := some 3
        supporterSignedForMultipleCandidates := some true
        thisIsEarliestSupportSignature := some true
        writtenStatementProvided := some true
        writtenStatementBeforeVerificationEnd := some true } = .satisfied ∧
    article37MunicipalSupportVerificationAssessment
      { requiredSignatures := some 100
        submittedSignatures := some 106
        verificationDays := some 10
        daysBeforeRegistrationMeetingWhenNotified := some 3
        supporterSignedForMultipleCandidates := some false
        thisIsEarliestSupportSignature := none
        writtenStatementProvided := some false
        writtenStatementBeforeVerificationEnd := none } = .violated ∧
    article37MunicipalSupportVerificationAssessment
      { requiredSignatures := some 100
        submittedSignatures := some 100
        verificationDays := some 10
        daysBeforeRegistrationMeetingWhenNotified := some 3
        supporterSignedForMultipleCandidates := some true
        thisIsEarliestSupportSignature := none
        writtenStatementProvided := some false
        writtenStatementBeforeVerificationEnd := none } = .unresolved := by
  decide

end RFElectionLaw.Article37Semantics
