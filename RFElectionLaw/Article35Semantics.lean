import RFElectionLaw.Article35
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 35 of Federal Law No. 67-FZ.

Current consolidated text, edition 26 July 2026:
КонсультантПлюс:
https://www.consultant.ru/document/cons_doc_LAW_37119/669e131275baa0c84e52ad39ae2a3cafc4be1548/

Article 35 in the wording of Federal Laws No. 99-FZ, 130-FZ and 261-FZ
has separate appointment-date transition rules. The source export in this
repository remains a user-supplied HTTP copy without TLS authentication.
This module does not authenticate that export or advance data/coverage.json.

Counts, elapsed times, external party-register status, and factual election
conditions are inputs. This module checks legal consequences over those
inputs; it does not authenticate the evidence.
-/

namespace RFElectionLaw.Article35Semantics

open RFElectionLaw.Article19Semantics

def article35SemanticProvisionIds : List String :=
  [ "article-35/paragraph-1"
  , "article-35/paragraph-1.1"
  , "article-35/paragraph-2"
  , "article-35/paragraph-2.1"
  , "article-35/paragraph-3"
  , "article-35/paragraph-4"
  , "article-35/paragraph-5"
  , "article-35/paragraph-6"
  , "article-35/paragraph-7"
  , "article-35/paragraph-8"
  , "article-35/paragraph-9"
  , "article-35/paragraph-10"
  , "article-35/paragraph-11"
  , "article-35/paragraph-12"
  , "article-35/paragraph-13"
  , "article-35/paragraph-13.1"
  , "article-35/paragraph-13.2"
  , "article-35/paragraph-14"
  , "article-35/paragraph-14.1"
  , "article-35/paragraph-14.1.a"
  , "article-35/paragraph-14.1.b"
  , "article-35/paragraph-14.1.v"
  , "article-35/paragraph-14.1.g"
  , "article-35/paragraph-14.1.d"
  , "article-35/paragraph-14.1.e"
  , "article-35/paragraph-14.1.zh"
  , "article-35/paragraph-14.2"
  , "article-35/paragraph-14.2-1"
  , "article-35/paragraph-14.3"
  , "article-35/paragraph-14.4"
  , "article-35/paragraph-14.5"
  , "article-35/paragraph-14.5.a"
  , "article-35/paragraph-14.5.b"
  , "article-35/paragraph-14.5.v"
  , "article-35/paragraph-14.5.g"
  , "article-35/paragraph-14.6"
  , "article-35/paragraph-15"
  , "article-35/paragraph-16"
  , "article-35/paragraph-17"
  , "article-35/paragraph-18"
  , "article-35/paragraph-19"
  , "article-35/paragraph-20"
  ]

theorem article35_semantic_inventory_matches_structural_coverage :
    article35SemanticProvisionIds = RFElectionLaw.article35Coverage.expectedProvisionIds := by
  decide

theorem article35_structural_coverage_is_valid :
    RFElectionLaw.article35Coverage.valid = true := by
  decide

def article35ProvisionIsRepealed (id : String) : Bool :=
  match RFElectionLaw.article35Coverage.provisions.find? (fun p => p.id == id) with
  | some provision =>
      match provision.status with
      | .repealed => true
      | _ => false
  | none => false

def article35ProvisionHasNoRules (id : String) : Bool :=
  match RFElectionLaw.article35Coverage.provisions.find? (fun p => p.id == id) with
  | some provision => provision.rules.isEmpty
  | none => false

theorem article35_repealed_paragraphs_and_subparagraph_have_no_current_rules :
    article35ProvisionIsRepealed "article-35/paragraph-3" = true ∧
    article35ProvisionIsRepealed "article-35/paragraph-4" = true ∧
    article35ProvisionIsRepealed "article-35/paragraph-5" = true ∧
    article35ProvisionIsRepealed "article-35/paragraph-6" = true ∧
    article35ProvisionIsRepealed "article-35/paragraph-7" = true ∧
    article35ProvisionIsRepealed "article-35/paragraph-8" = true ∧
    article35ProvisionIsRepealed "article-35/paragraph-11" = true ∧
    article35ProvisionIsRepealed "article-35/paragraph-14.1.b" = true ∧
    article35ProvisionIsRepealed "article-35/paragraph-17" = true ∧
    article35ProvisionHasNoRules "article-35/paragraph-3" = true ∧
    article35ProvisionHasNoRules "article-35/paragraph-14.1.b" = true := by
  decide

/-! Transitional rules use "appointed after", so each cutoff is strict. -/

structure Article35CivilDate where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

def article35DateAfter (date cutoff : Article35CivilDate) : Bool :=
  if date.year = cutoff.year then
    if date.month = cutoff.month then
      decide (date.day > cutoff.day)
    else
      decide (date.month > cutoff.month)
  else
    decide (date.year > cutoff.year)

def article35FZ99AppliesToAppointment (date : Article35CivilDate) : Bool :=
  article35DateAfter date { year := 2024, month := 5, day := 15 }

def article35FZ130AppliesToAppointment (date : Article35CivilDate) : Bool :=
  article35DateAfter date { year := 2026, month := 5, day := 2 }

def article35FZ261Paragraph14_2_1AppliesToAppointment
    (date : Article35CivilDate) : Bool :=
  article35DateAfter date { year := 2026, month := 7, day := 26 }

def article35FZ184Paragraph13_1AppliesToAppointment
    (date : Article35CivilDate) : Bool :=
  article35DateAfter date { year := 2023, month := 5, day := 29 }

theorem article35_transitional_dates_are_strict :
    article35FZ99AppliesToAppointment { year := 2024, month := 5, day := 15 } = false ∧
    article35FZ99AppliesToAppointment { year := 2024, month := 5, day := 16 } = true ∧
    article35FZ130AppliesToAppointment { year := 2026, month := 5, day := 2 } = false ∧
    article35FZ130AppliesToAppointment { year := 2026, month := 5, day := 3 } = true ∧
    article35FZ261Paragraph14_2_1AppliesToAppointment
      { year := 2026, month := 7, day := 26 } = false ∧
    article35FZ261Paragraph14_2_1AppliesToAppointment
      { year := 2026, month := 7, day := 27 } = true ∧
    article35FZ184Paragraph13_1AppliesToAppointment
      { year := 2023, month := 5, day := 29 } = false ∧
    article35FZ184Paragraph13_1AppliesToAppointment
      { year := 2023, month := 5, day := 30 } = true := by
  decide

/-! Paragraph 1: nomination quotas are different for single-member,
multi-member and unified constituencies. A candidate may occur only once in
one unified-district list. -/

inductive Article35NominationArrangement where
  | singleMemberDistrict
  | multiMemberDistrict
  | unifiedDistrictList
  | electedPublicOffice
  deriving BEq, DecidableEq, Repr

structure Article35NominationQuotaCase where
  arrangement : Article35NominationArrangement
  candidatesNominated : Nat
  mandatesToFill : Nat
  listsNominated : Nat
  candidatesForOfficeNominated : Nat
  candidateOccurrencesInUnifiedList : Nat
  deriving Repr

def article35NominationQuotaAssessment (facts : Article35NominationQuotaCase) :
    Assessment :=
  match facts.arrangement with
  | .singleMemberDistrict =>
      assessmentOf (some (facts.candidatesNominated ≤ 1))
  | .multiMemberDistrict =>
      assessmentOf (some (facts.candidatesNominated ≤ facts.mandatesToFill))
  | .unifiedDistrictList =>
      allRequired
        [ some (facts.listsNominated ≤ 1)
        , some (facts.candidateOccurrencesInUnifiedList ≤ 1)
        ]
  | .electedPublicOffice =>
      assessmentOf (some (facts.candidatesForOfficeNominated ≤ 1))

theorem article35_nomination_quotas_are_separate :
    article35NominationQuotaAssessment
      { arrangement := .singleMemberDistrict
        candidatesNominated := 1
        mandatesToFill := 1
        listsNominated := 0
        candidatesForOfficeNominated := 0
        candidateOccurrencesInUnifiedList := 0 } = .satisfied ∧
    article35NominationQuotaAssessment
      { arrangement := .singleMemberDistrict
        candidatesNominated := 2
        mandatesToFill := 1
        listsNominated := 0
        candidatesForOfficeNominated := 0
        candidateOccurrencesInUnifiedList := 0 } = .violated ∧
    article35NominationQuotaAssessment
      { arrangement := .multiMemberDistrict
        candidatesNominated := 3
        mandatesToFill := 3
        listsNominated := 0
        candidatesForOfficeNominated := 0
        candidateOccurrencesInUnifiedList := 0 } = .satisfied ∧
    article35NominationQuotaAssessment
      { arrangement := .multiMemberDistrict
        candidatesNominated := 4
        mandatesToFill := 3
        listsNominated := 0
        candidatesForOfficeNominated := 0
        candidateOccurrencesInUnifiedList := 0 } = .violated := by
  decide

theorem article35_candidate_occurs_only_once_in_unified_list :
    article35NominationQuotaAssessment
      { arrangement := .unifiedDistrictList
        candidatesNominated := 0
        mandatesToFill := 0
        listsNominated := 1
        candidatesForOfficeNominated := 0
        candidateOccurrencesInUnifiedList := 1 } = .satisfied ∧
    article35NominationQuotaAssessment
      { arrangement := .unifiedDistrictList
        candidatesNominated := 0
        mandatesToFill := 0
        listsNominated := 1
        candidatesForOfficeNominated := 0
        candidateOccurrencesInUnifiedList := 2 } = .violated := by
  decide

/-! Paragraph 1.1: subject law may authorize lists of candidates for
single- and multi-member districts and may require their certification by the
organizing commission. -/

structure Article35DistrictListRouteCase where
  subjectLawAllowsDistrictList : Option Bool
  everyCandidateHasDistrictSpecified : Option Bool
  subjectLawRequiresCommissionCertification : Bool
  listCertifiedByOrganizingCommission : Option Bool
  deriving Repr

def article35DistrictListRouteAssessment (facts : Article35DistrictListRouteCase) :
    Assessment :=
  match facts.subjectLawAllowsDistrictList with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      allRequired
        [ facts.everyCandidateHasDistrictSpecified
        , if facts.subjectLawRequiresCommissionCertification then
            facts.listCertifiedByOrganizingCommission
          else
            some true
        ]

/-! Paragraph 2: political parties follow the Political Parties Act. Other
public associations nominate at a congress/conference/meeting by secret
ballot and also comply with federal requirements imposed on party nomination. -/

inductive Article35NominatorKind where
  | politicalParty
  | otherPublicAssociation
  deriving BEq, DecidableEq, Repr

structure Article35NominationProcedureCase where
  nominator : Article35NominatorKind
  politicalPartiesActRequirementsMet : Option Bool
  publicAssociationCongressConferenceOrMeetingHeld : Option Bool
  secretBallotUsed : Option Bool
  federalPartyNominationRequirementsMet : Option Bool
  deriving Repr

def article35NominationProcedureAssessment (facts : Article35NominationProcedureCase) :
    Assessment :=
  match facts.nominator with
  | .politicalParty =>
      assessmentOf facts.politicalPartiesActRequirementsMet
  | .otherPublicAssociation =>
      allRequired
        [ facts.publicAssociationCongressConferenceOrMeetingHeld
        , facts.secretBallotUsed
        , facts.federalPartyNominationRequirementsMet
        ]

/-! Paragraph 2.1: a registered non-party public association may propose
candidates for inclusion in lists only at municipal representative-body
elections; inclusion then follows the Political Parties Act. -/

structure Article35NonPartyCandidateProposalCase where
  municipalRepresentativeBodyElection : Bool
  publicAssociationIsRegisteredUnderApplicableLaw : Option Bool
  inclusionCompliesWithPoliticalPartiesAct : Option Bool
  deriving Repr

def article35NonPartyCandidateProposalAssessment
    (facts : Article35NonPartyCandidateProposalCase) : Assessment :=
  if !facts.municipalRepresentativeBodyElection then
    .notApplicable
  else
    allRequired
      [ facts.publicAssociationIsRegisteredUnderApplicableLaw
      , facts.inclusionCompliesWithPoliticalPartiesAct
      ]

/-! Paragraph 9: the authorized federal executive body compiles the list as
of official publication of the appointment decision, posts it and sends it
to the organizing commission within three days. Included association
categories vary by the level of election. -/

inductive Article35ElectionLevel where
  | federal
  | subject
  | municipal
  deriving BEq, DecidableEq, Repr

structure Article35EligibleAssociationCategories where
  eligiblePoliticalPartiesIncluded : Option Bool
  eligibleCorrespondingRegionalBranchesIncluded : Option Bool
  eligibleOtherPartySubdivisionsIncluded : Option Bool
  eligibleOtherPublicAssociationsIncluded : Option Bool
  deriving Repr

def article35EligibleAssociationListAssessment
    (level : Article35ElectionLevel) (facts : Article35EligibleAssociationCategories) :
    Assessment :=
  match level with
  | .federal =>
      assessmentOf facts.eligiblePoliticalPartiesIncluded
  | .subject =>
      allRequired
        [ facts.eligiblePoliticalPartiesIncluded
        , facts.eligibleCorrespondingRegionalBranchesIncluded
        ]
  | .municipal =>
      allRequired
        [ facts.eligiblePoliticalPartiesIncluded
        , facts.eligibleCorrespondingRegionalBranchesIncluded
        , facts.eligibleOtherPartySubdivisionsIncluded
        , facts.eligibleOtherPublicAssociationsIncluded
        ]

structure Article35Paragraph9Case where
  listReflectsEligibilityOnOfficialPublicationDate : Option Bool
  categories : Article35EligibleAssociationCategories
  postedOnOfficialWebsite : Option Bool
  sentToOrganizingCommission : Option Bool
  daysElapsedFromOfficialPublication : Nat
  deriving Repr

def article35Paragraph9Assessment (level : Article35ElectionLevel)
    (facts : Article35Paragraph9Case) : Assessment :=
  allRequired
    [ facts.listReflectsEligibilityOnOfficialPublicationDate
    , assessmentAsRequiredFact (article35EligibleAssociationListAssessment level facts.categories)
    , some (RFElectionLaw.article35PartyEligibilityListPublishedWithinDays
        facts.daysElapsedFromOfficialPublication)
    , facts.postedOnOfficialWebsite
    , facts.sentToOrganizingCommission
    ]

/-! Paragraph 10: the ballot/protocol name is sourced from the registration
document or EGRUL for a legal entity and from the creation decision for an
association without legal-entity status. The used name is at most seven
words and, where necessary, is agreed and consists only of words from the
charter name. -/

inductive Article35AssociationNameSource where
  | registrationDocument
  | egrul
  | creationDecision
  deriving BEq, DecidableEq, Repr

inductive Article35BallotNameChoice where
  | fullName
  | shortName
  | agreedShortName
  deriving BEq, DecidableEq, Repr

structure Article35AssociationNameCase where
  associationIsLegalEntity : Bool
  source : Article35AssociationNameSource
  fullNameWords : Nat
  shortNameWords : Nat
  ballotChoice : Article35BallotNameChoice
  agreedShortName : Option Bool
  agreedNameUsesOnlyConstituentWords : Option Bool
  federalLaw130EgrulOnlyRouteAppliesAfterNameChange : Bool
  deriving Repr

def article35AssociationNameAssessment (facts : Article35AssociationNameCase) :
    Assessment :=
  allRequired
    [ some (if facts.associationIsLegalEntity then
        (facts.source == .registrationDocument || facts.source == .egrul) &&
          (!facts.federalLaw130EgrulOnlyRouteAppliesAfterNameChange ||
            facts.source == .egrul)
      else
        facts.source == .creationDecision)
    , match facts.ballotChoice with
      | .fullName => some (facts.fullNameWords ≤ 7)
      | .shortName => some (facts.fullNameWords > 7 && facts.shortNameWords ≤ 7)
      | .agreedShortName =>
          assessmentAsRequiredFact (allRequired
            [ some (facts.fullNameWords > 7 && facts.shortNameWords > 7)
            , facts.agreedShortName
            , some (facts.shortNameWords ≤ 7)
            , facts.agreedNameUsesOnlyConstituentWords
            ])
    ]

/-! Paragraph 12: an association may submit its emblem only in cases and
under the procedure established by law; the emblem description must be in
the association's charter. Paragraph 13 freezes the submitted name/emblem. -/

structure Article35EmblemSubmissionCase where
  emblemSubmitted : Bool
  lawProvidesThisCaseAndProcedure : Option Bool
  emblemDescriptionIsInCharter : Option Bool
  deriving Repr

def article35EmblemSubmissionAssessment (facts : Article35EmblemSubmissionCase) :
    Assessment :=
  if !facts.emblemSubmitted then
    .notApplicable
  else
    allRequired [facts.lawProvidesThisCaseAndProcedure, facts.emblemDescriptionIsInCharter]

def article35NameOrEmblemChangeAfterSubmissionAssessment
    (nameOrEmblemWasSubmitted : Bool) (changeMadeAfterSubmission : Option Bool) :
    Assessment :=
  if !nameOrEmblemWasSubmitted then
    .notApplicable
  else
    assessmentOf (negateFact changeMadeAfterSubmission)

/-! Paragraph 13.1: regional/municipal law may regulate number,
appointment and registration of authorized representatives. Paragraph
13.2 absolutely disqualifies foreign agents and persons in the extremist/
terrorist register from serving as authorized representatives. -/

structure Article35RepresentativeLocalRuleCase where
  electionLevel : Article35ElectionLevel
  localLawSetsNumberAppointmentOrRegistration : Bool
  rulesWereCompliedWith : Option Bool
  deriving Repr

def article35RepresentativeLocalRuleAssessment
    (facts : Article35RepresentativeLocalRuleCase) : Assessment :=
  match facts.electionLevel with
  | .federal => .notApplicable
  | .subject | .municipal =>
      if facts.localLawSetsNumberAppointmentOrRegistration then
        assessmentOf facts.rulesWereCompliedWith
      else
        .notApplicable

structure Article35AuthorizedRepresentativeEligibilityCase where
  enteredInForeignAgentRegister : Option Bool
  enteredInExtremistOrTerroristRegister : Option Bool
  deriving Repr

def article35AuthorizedRepresentativeEligibilityAssessment
    (facts : Article35AuthorizedRepresentativeEligibilityCase) : Assessment :=
  allRequired
    [ negateFact facts.enteredInForeignAgentRegister
    , negateFact facts.enteredInExtremistOrTerroristRegister
    ]

/-! Paragraph 14: a unified-district list is filed with the candidate
documents required by Article 33, the certified membership list, and (where
applicable) the agreement and candidates proposed by a non-party association.
Regional-group structure and optional regional requirements are separate.
A political-party charter copy may not be made a mandatory submission. -/

structure Article35UnifiedListSubmissionCase where
  article33Paragraph2DocumentsPresent : Option Bool
  article33Paragraph2_2DocumentsPresent : Option Bool
  article33Paragraph3DocumentsPresent : Option Bool
  subjectLegislatureElection : Bool
  article33Paragraph3_1DocumentsPresent : Option Bool
  partyMembershipListCertifiedByPermanentGoverningBody : Option Bool
  lawRequiresPartyMembersAtLeastHalf : Bool
  partyMembersCount : Nat
  candidateCount : Nat
  nonPartyAssociationCandidatesIncluded : Bool
  nonPartyAssociationAgreementNotarized : Option Bool
  candidatesIncludedUnderThatAgreementListed : Option Bool
  regionalGroupStructureRequiredByLaw : Bool
  regionalGroupStructureMeetsLaw : Option Bool
  additionalDocumentsRequiredByLaw : Bool
  additionalDocumentsPresent : Option Bool
  commissionRequiresPoliticalPartyCharterCopy : Bool
  deriving Repr

def article35UnifiedListSubmissionAssessment
    (facts : Article35UnifiedListSubmissionCase) : Assessment :=
  allRequired
    [ facts.article33Paragraph2DocumentsPresent
    , facts.article33Paragraph2_2DocumentsPresent
    , facts.article33Paragraph3DocumentsPresent
    , if facts.subjectLegislatureElection then facts.article33Paragraph3_1DocumentsPresent
      else some true
    , facts.partyMembershipListCertifiedByPermanentGoverningBody
    , if facts.lawRequiresPartyMembersAtLeastHalf then
        some (facts.candidateCount > 0 && 2 * facts.partyMembersCount >= facts.candidateCount)
      else
        some true
    , if facts.nonPartyAssociationCandidatesIncluded then
        assessmentAsRequiredFact (allRequired
          [ facts.nonPartyAssociationAgreementNotarized
          , facts.candidatesIncludedUnderThatAgreementListed
          ])
      else
        some true
    , if facts.regionalGroupStructureRequiredByLaw then facts.regionalGroupStructureMeetsLaw
      else some true
    , if facts.additionalDocumentsRequiredByLaw then facts.additionalDocumentsPresent
      else some true
    , some (!facts.commissionRequiresPoliticalPartyCharterCopy)
    ]

/-! Certification of the list under paragraph 14: the ordinary decision
period is three days after acceptance unless another federal law sets a
different period. The legal refusal grounds are missing legally required
documents or violations of the Political Parties Act/67-FZ. Missing
candidate-specific Article 33 documents are handled by removing that
candidate before certification, not by treating every case as a whole-list
refusal. -/

structure Article35UnifiedListCertificationCase where
  daysFromReceiptToDecision : Nat
  otherFederalCertificationDeadlineDays : Option Nat
  legallyRequiredDocumentsMissing : Bool
  politicalPartiesActOr67FZNominationViolation : Bool
  refusalIssued : Bool
  commissionDecisionIsReasoned : Option Bool
  candidatesMissingArticle33Paragraph2OrParagraph3DocumentsExist : Bool
  candidatesWithoutArticle33Paragraph2OrParagraph3DocumentsRemovedBeforeCertification : Option Bool
  deriving Repr

def article35UnifiedListRefusalHasGround (facts : Article35UnifiedListCertificationCase) :
    Bool :=
  facts.legallyRequiredDocumentsMissing ||
    facts.politicalPartiesActOr67FZNominationViolation

def article35UnifiedListCertificationAssessment
    (facts : Article35UnifiedListCertificationCase) : Assessment :=
  allRequired
    [ some (facts.daysFromReceiptToDecision ≤
        (facts.otherFederalCertificationDeadlineDays.getD 3))
    , if facts.refusalIssued then
        assessmentAsRequiredFact (allRequired
          [ some (article35UnifiedListRefusalHasGround facts)
          , facts.commissionDecisionIsReasoned
          ])
      else
        some true
    , if facts.candidatesMissingArticle33Paragraph2OrParagraph3DocumentsExist then
        facts.candidatesWithoutArticle33Paragraph2OrParagraph3DocumentsRemovedBeforeCertification
      else
        some true
    ]

def article35RefusalLawfulnessAssessment
    (refusalIssued : Bool) (aLegalRefusalGroundExists : Bool)
    (refusalIsReasoned : Option Bool) : Assessment :=
  if !refusalIssued then
    .notApplicable
  else
    allRequired [some aLegalRefusalGroundExists, refusalIsReasoned]

theorem article35_unified_list_ordinary_certification_period_is_three_days :
    RFElectionLaw.article35PartyListEndorsementWithinDays 3 = true ∧
    RFElectionLaw.article35PartyListEndorsementWithinDays 4 = false := by
  decide

theorem article35_absence_of_candidate_documents_is_candidate_removal_route :
    article35UnifiedListCertificationAssessment
      { daysFromReceiptToDecision := 3
        otherFederalCertificationDeadlineDays := none
        legallyRequiredDocumentsMissing := false
        politicalPartiesActOr67FZNominationViolation := false
        refusalIssued := false
        commissionDecisionIsReasoned := none
        candidatesMissingArticle33Paragraph2OrParagraph3DocumentsExist := false
        candidatesWithoutArticle33Paragraph2OrParagraph3DocumentsRemovedBeforeCertification := none
      } = .satisfied := by
  rfl

/-! Paragraph 14.1: when subject law requires certification of a district
candidate list, the organizer receives candidate identity/district data, the
authorized representative appointment, association registration evidence,
a charter for a non-party association, the nomination decision and any
approval required by the association charter. Subparagraph 14.1.b is repealed. -/

structure Article35DistrictListDocumentsCase where
  allCandidatesIdentityAndDistrictFieldsPresent : Option Bool
  authorizedRepresentativeAppointmentDecisionPresent : Option Bool
  associationRegistrationEvidencePresent : Option Bool
  associationIsLegalEntity : Bool
  associationCreationDecisionPresentIfNotLegalEntity : Option Bool
  associationIsOtherPublicAssociation : Bool
  charterCopyCertifiedIfRequired : Option Bool
  congressConferenceOrMeetingNominationDecisionPresent : Option Bool
  associationCharterRequiresCandidateApproval : Bool
  candidateApprovalDocumentPresentIfRequired : Option Bool
  deriving Repr

def article35DistrictListDocumentsAssessment
    (facts : Article35DistrictListDocumentsCase) : Assessment :=
  allRequired
    [ facts.allCandidatesIdentityAndDistrictFieldsPresent
    , facts.authorizedRepresentativeAppointmentDecisionPresent
    , facts.associationRegistrationEvidencePresent
    , if facts.associationIsLegalEntity then some true
      else facts.associationCreationDecisionPresentIfNotLegalEntity
    , if facts.associationIsOtherPublicAssociation then facts.charterCopyCertifiedIfRequired
      else some true
    , facts.congressConferenceOrMeetingNominationDecisionPresent
    , if facts.associationCharterRequiresCandidateApproval then
        facts.candidateApprovalDocumentPresentIfRequired
      else
        some true
    ]

/-! Paragraph 14.2: an organizing commission decides on a district list
within three days, giving reasons for refusal. Individual candidates are
removed before certification for missing Article 33(2) consent or
unidentifiable identity; all candidates of an overrepresented district are
removed when its count exceeds the number of seats. -/

def article35EveryDistrictWithinMandates (candidateCountsAndSeats : List (Nat × Nat)) :
    Bool :=
  candidateCountsAndSeats.all (fun district => district.1 ≤ district.2)

structure Article35DistrictListCertificationCase where
  daysFromReceiptToDecision : Nat
  allSubparagraph14_1DocumentsPresent : Bool
  PoliticalPartiesActAnd67FZNominationRulesFollowed : Bool
  refusalIssued : Bool
  refusalIsReasoned : Option Bool
  candidatesMissingArticle33ConsentExist : Bool
  candidatesWithoutArticle33ConsentRemoved : Option Bool
  candidatesWithUnidentifiableIdentityExist : Bool
  candidatesWhoseIdentityCannotBeEstablishedRemoved : Option Bool
  candidateCountsAndSeatsByDistrict : List (Nat × Nat)
  allCandidatesInOverrepresentedDistrictsRemoved : Option Bool
  deriving Repr

def article35DistrictListCertificationAssessment
    (facts : Article35DistrictListCertificationCase) : Assessment :=
  allRequired
    [ some (RFElectionLaw.article35PartyListEndorsementWithinDays
        facts.daysFromReceiptToDecision)
    , if facts.refusalIssued then
        assessmentAsRequiredFact (allRequired
          [ some (!facts.allSubparagraph14_1DocumentsPresent ||
              !facts.PoliticalPartiesActAnd67FZNominationRulesFollowed)
          , facts.refusalIsReasoned
          ])
      else
        some true
    , if facts.candidatesMissingArticle33ConsentExist then
        facts.candidatesWithoutArticle33ConsentRemoved
      else
        some true
    , if facts.candidatesWithUnidentifiableIdentityExist then
        facts.candidatesWhoseIdentityCannotBeEstablishedRemoved
      else
        some true
    , if article35EveryDistrictWithinMandates facts.candidateCountsAndSeatsByDistrict then
        some true
      else
        facts.allCandidatesInOverrepresentedDistrictsRemoved
    ]

theorem article35_district_list_requires_motivated_refusal_and_three_day_decision :
    article35DistrictListCertificationAssessment
      { daysFromReceiptToDecision := 3
        allSubparagraph14_1DocumentsPresent := false
        PoliticalPartiesActAnd67FZNominationRulesFollowed := true
        refusalIssued := true
        refusalIsReasoned := some true
        candidatesMissingArticle33ConsentExist := false
        candidatesWithoutArticle33ConsentRemoved := none
        candidatesWithUnidentifiableIdentityExist := false
        candidatesWhoseIdentityCannotBeEstablishedRemoved := none
        candidateCountsAndSeatsByDistrict := []
        allCandidatesInOverrepresentedDistrictsRemoved := some true } = .satisfied ∧
    article35DistrictListCertificationAssessment
      { daysFromReceiptToDecision := 4
        allSubparagraph14_1DocumentsPresent := true
        PoliticalPartiesActAnd67FZNominationRulesFollowed := true
        refusalIssued := false
        refusalIsReasoned := none
        candidatesMissingArticle33ConsentExist := false
        candidatesWithoutArticle33ConsentRemoved := none
        candidatesWithUnidentifiableIdentityExist := false
        candidatesWhoseIdentityCannotBeEstablishedRemoved := none
        candidateCountsAndSeatsByDistrict := []
        allCandidatesInOverrepresentedDistrictsRemoved := some true } = .violated := by
  decide

theorem article35_overrepresented_district_removes_all_candidates_of_that_district :
    article35EveryDistrictWithinMandates [(4, 3)] = false ∧
    article35EveryDistrictWithinMandates [(3, 3)] = true := by
  decide

/-! Paragraph 14.2-1: after a refusal is overturned by a higher commission
under Article 75(6–7) or by a court, the organizing commission reconsiders
within one day. The paragraph applies only to elections appointed after
26 July 2026. -/

inductive Article35RefusalReversalAuthority where
  | higherCommissionArticle75
  | court
  deriving BEq, DecidableEq, Repr

structure Article35RefusalReconsiderationCase where
  appointmentDate : Article35CivilDate
  refusalWasOverturned : Bool
  reversalAuthority : Article35RefusalReversalAuthority
  daysAfterReversalDecision : Nat
  deriving Repr

def article35RefusalReconsiderationAssessment
    (facts : Article35RefusalReconsiderationCase) : Assessment :=
  if !facts.refusalWasOverturned then
    .notApplicable
  else if !article35FZ261Paragraph14_2_1AppliesToAppointment facts.appointmentDate then
    .notApplicable
  else
    assessmentOf (some (RFElectionLaw.article35ListReconsiderationAfterReversalWithinDays
      facts.daysAfterReversalDecision))

theorem article35_new_reconsideration_rule_applies_only_after_261fz_date :
    article35RefusalReconsiderationAssessment
      { appointmentDate := { year := 2026, month := 7, day := 27 }
        refusalWasOverturned := true
        reversalAuthority := .court
        daysAfterReversalDecision := 1 } = .satisfied ∧
    article35RefusalReconsiderationAssessment
      { appointmentDate := { year := 2026, month := 7, day := 26 }
        refusalWasOverturned := true
        reversalAuthority := .court
        daysAfterReversalDecision := 1 } = .notApplicable := by
  decide

theorem article35_reconsideration_deadline_is_one_day :
    article35RefusalReconsiderationAssessment
      { appointmentDate := { year := 2026, month := 7, day := 27 }
        refusalWasOverturned := true
        reversalAuthority := .higherCommissionArticle75
        daysAfterReversalDecision := 1 } = .satisfied ∧
    article35RefusalReconsiderationAssessment
      { appointmentDate := { year := 2026, month := 7, day := 27 }
        refusalWasOverturned := true
        reversalAuthority := .higherCommissionArticle75
        daysAfterReversalDecision := 2 } = .violated := by
  decide

/-! Paragraph 14.3: a decision and certified list/copy are issued to the
association's authorized representative within 24 hours; the organizing
commission also forwards the certified list and candidate materials to
district commissions in that period. A district-list candidate is treated
as nominated only after submission of the Article 33(2.2) and (3) documents,
and (for subject legislative elections) (3.1) documents. -/

structure Article35DecisionDeliveryCase where
  hoursToAuthorizedRepresentative : Nat
  hoursToDistrictCommissions : Nat
  certifiedListOrReasonedRefusalProvided : Option Bool
  deriving Repr

def article35DecisionDeliveryAssessment (facts : Article35DecisionDeliveryCase) :
    Assessment :=
  allRequired
    [ some (RFElectionLaw.article35DecisionDeliveredWithinHours facts.hoursToAuthorizedRepresentative)
    , some (RFElectionLaw.article35DecisionDeliveredWithinHours facts.hoursToDistrictCommissions)
    , facts.certifiedListOrReasonedRefusalProvided
    ]

structure Article35DistrictCandidateDocumentsCase where
  candidateIncludedInCertifiedDistrictList : Bool
  article33Paragraph2_2DocumentsSubmittedToDistrictCommission : Option Bool
  article33Paragraph3DocumentsSubmittedToDistrictCommission : Option Bool
  subjectLegislatureElection : Bool
  article33Paragraph3_1DocumentsSubmittedToDistrictCommission : Option Bool
  deriving Repr

def article35DistrictCandidateNominatedAssessment
    (facts : Article35DistrictCandidateDocumentsCase) : Assessment :=
  if !facts.candidateIncludedInCertifiedDistrictList then
    .notApplicable
  else
    allRequired
      [ facts.article33Paragraph2_2DocumentsSubmittedToDistrictCommission
      , facts.article33Paragraph3DocumentsSubmittedToDistrictCommission
      , if facts.subjectLegislatureElection then
          facts.article33Paragraph3_1DocumentsSubmittedToDistrictCommission
        else
          some true
      ]

theorem article35_decision_delivery_deadline_is_24_hours :
    article35DecisionDeliveryAssessment
      { hoursToAuthorizedRepresentative := 24
        hoursToDistrictCommissions := 24
        certifiedListOrReasonedRefusalProvided := some true } = .satisfied ∧
    article35DecisionDeliveryAssessment
      { hoursToAuthorizedRepresentative := 25
        hoursToDistrictCommissions := 24
        certifiedListOrReasonedRefusalProvided := some true } = .violated := by
  decide

/-! Paragraph 14.4: lists are filed on paper in the organizing commission's
form, stitched and numbered (unless one page), signed by the authorized
person and sealed when the association is a legal entity. -/

structure Article35PaperListCase where
  submittedOnPaper : Option Bool
  organizingCommissionFormUsed : Option Bool
  stitched : Option Bool
  onePageOnly : Bool
  numbered : Option Bool
  signedByAuthorizedPerson : Option Bool
  associationIsLegalEntity : Bool
  associationSealPresentWhenRequired : Option Bool
  deriving Repr

def article35PaperListAssessment (facts : Article35PaperListCase) : Assessment :=
  allRequired
    [ facts.submittedOnPaper
    , facts.organizingCommissionFormUsed
    , facts.stitched
    , if facts.onePageOnly then some true else facts.numbered
    , facts.signedByAuthorizedPerson
    , if facts.associationIsLegalEntity then facts.associationSealPresentWhenRequired
      else some true
    ]

/-! Paragraph 14.5: if subject law does not require certification of the
district list, candidates submit Article 33 documents and association
documents directly to the district commission. Paragraph 14.6 permits shared
association documents to be submitted by the authorized representative or
the first candidate for the statutory multi-candidate cases. -/

structure Article35UncertifiedDistrictListCase where
  subjectLawRequiresCertification : Bool
  article33Paragraph2DocumentsPresent : Option Bool
  article33Paragraph2_2DocumentsPresent : Option Bool
  article33Paragraph3DocumentsPresent : Option Bool
  subjectLegislatureElection : Bool
  article33Paragraph3_1DocumentsPresent : Option Bool
  associationRegistrationEvidencePresent : Option Bool
  associationIsLegalEntity : Bool
  associationCreationDecisionPresentIfNotLegalEntity : Option Bool
  associationIsOtherPublicAssociation : Bool
  charterCopyCertifiedIfRequired : Option Bool
  congressConferenceOrMeetingDecisionPresent : Option Bool
  associationCharterRequiresCandidateApproval : Bool
  approvalDocumentPresentIfRequired : Option Bool
  deriving Repr

def article35UncertifiedDistrictListAssessment
    (facts : Article35UncertifiedDistrictListCase) : Assessment :=
  if facts.subjectLawRequiresCertification then
    .notApplicable
  else
    allRequired
      [ facts.article33Paragraph2DocumentsPresent
      , facts.article33Paragraph2_2DocumentsPresent
      , facts.article33Paragraph3DocumentsPresent
      , if facts.subjectLegislatureElection then facts.article33Paragraph3_1DocumentsPresent
        else some true
      , facts.associationRegistrationEvidencePresent
      , if facts.associationIsLegalEntity then some true
        else facts.associationCreationDecisionPresentIfNotLegalEntity
      , if facts.associationIsOtherPublicAssociation then facts.charterCopyCertifiedIfRequired
        else some true
      , facts.congressConferenceOrMeetingDecisionPresent
      , if facts.associationCharterRequiresCandidateApproval then facts.approvalDocumentPresentIfRequired
        else some true
      ]

structure Article35SharedAssociationDocumentsCase where
  statutoryMultipleCandidateCase : Bool
  sharedDocumentsAlreadySubmittedByAuthorizedRepresentativeOrFirstCandidate : Option Bool
  laterCandidateWasRequiredToRepeatRegistrationAndCharterDocuments : Option Bool
  deriving Repr

def article35SharedAssociationDocumentsAssessment
    (facts : Article35SharedAssociationDocumentsCase) : Assessment :=
  if !facts.statutoryMultipleCandidateCase then
    .notApplicable
  else
    allRequired
      [ facts.sharedDocumentsAlreadySubmittedByAuthorizedRepresentativeOrFirstCandidate
      , negateFact facts.laterCandidateWasRequiredToRepeatRegistrationAndCharterDocuments
      ]

/-! Paragraph 15: the composition/order of a submitted list is immutable
except for candidate withdrawal/removal. A district change requires both a
subject-law authorization and the candidate's consent. -/

structure Article35PostSubmissionListChangeCase where
  listAlreadySubmitted : Bool
  changeCausedByCandidateWithdrawalOrRemoval : Bool
  changeIsDistrictReassignment : Bool
  subjectLawAllowsDistrictReassignment : Option Bool
  candidateConsentsToDistrictReassignment : Option Bool
  deriving Repr

def article35PostSubmissionListChangeAssessment
    (facts : Article35PostSubmissionListChangeCase) : Assessment :=
  if !facts.listAlreadySubmitted || facts.changeCausedByCandidateWithdrawalOrRemoval then
    .satisfied
  else if facts.changeIsDistrictReassignment then
    allRequired
      [ facts.subjectLawAllowsDistrictReassignment
      , facts.candidateConsentsToDistrictReassignment
      ]
  else
    .violated

/-! Paragraphs 16 and 18: if a regional or municipal law sets a threshold
for proportional mandate distribution, it may not exceed 5%. At least two
lists admitted by that threshold must together receive strictly more than
50% of votes cast. Percentages are represented in basis points (500 = 5%). -/

def article35AdmittedListVotes (listVotes : List Nat) (totalVotes thresholdBasisPoints : Nat) :
    List Nat :=
  listVotes.filter (fun votes => votes * 10000 ≥ thresholdBasisPoints * totalVotes)

def article35SumVotes (votes : List Nat) : Nat :=
  votes.foldl (fun total value => total + value) 0

def article35ProportionalThresholdIsLawful
    (listVotes : List Nat) (totalVotes thresholdBasisPoints : Nat) : Bool :=
  let admitted := article35AdmittedListVotes listVotes totalVotes thresholdBasisPoints
  totalVotes > 0 && thresholdBasisPoints ≤ 500 &&
    admitted.length ≥ 2 && 2 * article35SumVotes admitted > totalVotes

def article35ProportionalThresholdAssessment (proportionalMandateDistribution : Bool)
    (minimumThresholdSet : Option Nat) (listVotes : List Nat) (totalVotes : Nat) :
    Assessment :=
  if !proportionalMandateDistribution then
    .notApplicable
  else
    match minimumThresholdSet with
    | none => .notApplicable
    | some threshold =>
        assessmentOf (some (article35ProportionalThresholdIsLawful listVotes totalVotes threshold))

theorem article35_proportional_threshold_cannot_exceed_five_percent :
    article35ProportionalThresholdIsLawful [60, 40] 100 500 = true ∧
    article35ProportionalThresholdIsLawful [60, 40] 100 501 = false := by
  decide

theorem article35_at_least_two_admitted_lists_must_exceed_half_together :
    article35ProportionalThresholdIsLawful [30, 25, 45] 100 500 = true ∧
    article35ProportionalThresholdIsLawful
      [20, 20, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4] 100 500 = false ∧
    article35ProportionalThresholdIsLawful [60] 100 500 = false := by
  decide

/-! Paragraph 19: specified small municipal representative bodies must use
single-member and/or multi-member constituencies only. -/

inductive Article35MunicipalBodyKind where
  | settlement
  | urbanOkrug
  | municipalOkrug
  | other
  deriving BEq, DecidableEq, Repr

structure Article35SmallMunicipalBodyCase where
  bodyKind : Article35MunicipalBodyKind
  population : Nat
  deputies : Nat
  districtSystemUsesOnlySingleOrMultiMemberDistricts : Option Bool
  deriving Repr

def article35SmallMunicipalBodyRestrictionApplies
    (facts : Article35SmallMunicipalBodyCase) : Bool :=
  (facts.bodyKind == .settlement && RFElectionLaw.article35MunicipalPopulationBelowThreshold facts.population) ||
  ((facts.bodyKind == .settlement || facts.bodyKind == .urbanOkrug ||
      facts.bodyKind == .municipalOkrug) &&
    RFElectionLaw.article35MunicipalBodyBelowSeatThreshold facts.deputies)

def article35SmallMunicipalBodyAssessment
    (facts : Article35SmallMunicipalBodyCase) : Assessment :=
  if article35SmallMunicipalBodyRestrictionApplies facts then
    assessmentOf facts.districtSystemUsesOnlySingleOrMultiMemberDistricts
  else
    .notApplicable

theorem article35_small_settlement_population_trigger_is_strict :
    article35MunicipalPopulationBelowThreshold 2999 = true ∧
    article35MunicipalPopulationBelowThreshold 3000 = false := by
  decide

theorem article35_small_municipal_body_seat_trigger_is_strict :
    article35MunicipalBodyBelowSeatThreshold 14 = true ∧
    article35MunicipalBodyBelowSeatThreshold 15 = false := by
  decide

/-! Paragraph 20: where a municipal representative body allocates any part
of its mandates proportionally among political-party lists, at least ten
mandates must be distributed in that way. -/

def article35MunicipalProportionalMandatesAssessment
    (someMunicipalMandatesDistributedProportionally : Bool) (mandates : Nat) :
    Assessment :=
  if !someMunicipalMandatesDistributedProportionally then
    .notApplicable
  else
    assessmentOf (some (RFElectionLaw.article35MinimumProportionalMandates mandates))

theorem article35_municipal_proportional_distribution_requires_ten_mandates :
    article35MunicipalProportionalMandatesAssessment true 10 = .satisfied ∧
    article35MunicipalProportionalMandatesAssessment true 9 = .violated ∧
    article35MunicipalProportionalMandatesAssessment false 0 = .notApplicable := by
  decide

end RFElectionLaw.Article35Semantics
