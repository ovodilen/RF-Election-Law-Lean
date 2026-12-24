import RFElectionLaw.Article38
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 38 of Federal Law 67-FZ.

Consolidated text checked against ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/32f345a13c6ae8d5afd61eb2746dcd75354a2663/
Independent GARANT cross-check:
https://base.garant.ru/184566/31c8140a2e1dc585c5111b6d2281821d/

Constitutional Court interpretation:
- Resolution 30-P of 30 April 2026: paragraph 1.1 and subparagraph v.2
  of paragraph 24 do not prevent replacement, no later than one day
  before the registration meeting, of the consent-to-run statement that
  omitted a candidate's status as a deputy serving on a non-permanent basis.
  That omission, when cured in this manner, cannot itself ground refusal.
  https://www.consultant.ru/document/cons_doc_LAW_533399/

Paragraph 18.1 was introduced by Federal Law 261-FZ of 26 July 2026 and
applies only to elections appointed after that date. Its temporal
applicability is an explicit input, not inferred from a current date.

The repository's original consolidated MHTML is a user-supplied HTTP copy
without TLS authentication. This module cross-checks the current text
against ConsultantPlus and GARANT but does not authenticate the archived
bytes, external evidence, signatures, or voter-register data. It does not
change data/coverage.json.

Calendar-day and event facts are explicit inputs. The module does not
silently infer dates, evidence, regional legislation, or facts missing
from the record. Unknown facts remain unresolved.
-/

namespace RFElectionLaw.Article38Semantics

open RFElectionLaw.Article19Semantics

def article38SemanticProvisionIds : List String :=
  [
    "article-38/paragraph-1"
  ,     "article-38/paragraph-1.1"
  ,     "article-38/paragraph-1.2"
  ,     "article-38/paragraph-1.2.a"
  ,     "article-38/paragraph-1.2.b"
  ,     "article-38/paragraph-1.2.v"
  ,     "article-38/paragraph-1.2.g"
  ,     "article-38/paragraph-1.3"
  ,     "article-38/paragraph-1.4"
  ,     "article-38/paragraph-1.4.a"
  ,     "article-38/paragraph-1.4.b"
  ,     "article-38/paragraph-1.4.v"
  ,     "article-38/paragraph-1.4.g"
  ,     "article-38/paragraph-1.4.d"
  ,     "article-38/paragraph-1.4.e"
  ,     "article-38/paragraph-1.4.e.1"
  ,     "article-38/paragraph-1.4.zh"
  ,     "article-38/paragraph-1.5"
  ,     "article-38/paragraph-1.6"
  ,     "article-38/paragraph-1.7"
  ,     "article-38/paragraph-2"
  ,     "article-38/paragraph-3"
  ,     "article-38/paragraph-3.1"
  ,     "article-38/paragraph-4"
  ,     "article-38/paragraph-5"
  ,     "article-38/paragraph-6"
  ,     "article-38/paragraph-6.1"
  ,     "article-38/paragraph-6.2"
  ,     "article-38/paragraph-6.3"
  ,     "article-38/paragraph-6.4"
  ,     "article-38/paragraph-6.4.a"
  ,     "article-38/paragraph-6.4.b"
  ,     "article-38/paragraph-6.4.v"
  ,     "article-38/paragraph-6.4.g"
  ,     "article-38/paragraph-6.4.d"
  ,     "article-38/paragraph-6.4.e"
  ,     "article-38/paragraph-6.4.zh"
  ,     "article-38/paragraph-6.4.z"
  ,     "article-38/paragraph-6.4.i"
  ,     "article-38/paragraph-6.4.k"
  ,     "article-38/paragraph-6.4.l"
  ,     "article-38/paragraph-6.4.m"
  ,     "article-38/paragraph-6.4.n"
  ,     "article-38/paragraph-6.4.o"
  ,     "article-38/paragraph-6.5"
  ,     "article-38/paragraph-6.6"
  ,     "article-38/paragraph-7"
  ,     "article-38/paragraph-8"
  ,     "article-38/paragraph-9"
  ,     "article-38/paragraph-10"
  ,     "article-38/paragraph-11"
  ,     "article-38/paragraph-12"
  ,     "article-38/paragraph-13"
  ,     "article-38/paragraph-14"
  ,     "article-38/paragraph-15"
  ,     "article-38/paragraph-16"
  ,     "article-38/paragraph-16.1"
  ,     "article-38/paragraph-16.2"
  ,     "article-38/paragraph-16.3"
  ,     "article-38/paragraph-16.4"
  ,     "article-38/paragraph-16.5"
  ,     "article-38/paragraph-17"
  ,     "article-38/paragraph-18"
  ,     "article-38/paragraph-18.1"
  ,     "article-38/paragraph-19"
  ,     "article-38/paragraph-20"
  ,     "article-38/paragraph-21"
  ,     "article-38/paragraph-22"
  ,     "article-38/paragraph-23"
  ,     "article-38/paragraph-24"
  ,     "article-38/paragraph-24.a"
  ,     "article-38/paragraph-24.a.1"
  ,     "article-38/paragraph-24.a.2"
  ,     "article-38/paragraph-24.a.3"
  ,     "article-38/paragraph-24.b"
  ,     "article-38/paragraph-24.v"
  ,     "article-38/paragraph-24.v.1"
  ,     "article-38/paragraph-24.v.2"
  ,     "article-38/paragraph-24.g"
  ,     "article-38/paragraph-24.g.1"
  ,     "article-38/paragraph-24.d"
  ,     "article-38/paragraph-24.d.1"
  ,     "article-38/paragraph-24.e"
  ,     "article-38/paragraph-24.zh"
  ,     "article-38/paragraph-24.z"
  ,     "article-38/paragraph-24.i"
  ,     "article-38/paragraph-24.k"
  ,     "article-38/paragraph-24.l"
  ,     "article-38/paragraph-24.m"
  ,     "article-38/paragraph-24.n"
  ,     "article-38/paragraph-24.o"
  ,     "article-38/paragraph-25"
  ,     "article-38/paragraph-25.a"
  ,     "article-38/paragraph-25.b"
  ,     "article-38/paragraph-25.b.1"
  ,     "article-38/paragraph-25.b.2"
  ,     "article-38/paragraph-25.b.3"
  ,     "article-38/paragraph-25.v"
  ,     "article-38/paragraph-25.v.1"
  ,     "article-38/paragraph-25.g"
  ,     "article-38/paragraph-25.d"
  ,     "article-38/paragraph-25.e"
  ,     "article-38/paragraph-25.zh"
  ,     "article-38/paragraph-25.z"
  ,     "article-38/paragraph-25.i"
  ,     "article-38/paragraph-25.k"
  ,     "article-38/paragraph-25.l"
  ,     "article-38/paragraph-25.m"
  ,     "article-38/paragraph-25.n"
  ,     "article-38/paragraph-26"
  ,     "article-38/paragraph-26.a"
  ,     "article-38/paragraph-26.b"
  ,     "article-38/paragraph-26.v"
  ,     "article-38/paragraph-26.v.1"
  ,     "article-38/paragraph-26.v.2"
  ,     "article-38/paragraph-26.g"
  ,     "article-38/paragraph-26.d"
  ,     "article-38/paragraph-26.e"
  ,     "article-38/paragraph-26.zh"
  ,     "article-38/paragraph-26.z"
  ,     "article-38/paragraph-26.i"
  ,     "article-38/paragraph-27"
  ,     "article-38/paragraph-28"
  ,     "article-38/paragraph-29"
  ,     "article-38/paragraph-30"
  ,     "article-38/paragraph-30.1"
  ,     "article-38/paragraph-30.2"
  ,     "article-38/paragraph-31"
  ,     "article-38/paragraph-32"
  ,     "article-38/paragraph-33"
  ,     "article-38/paragraph-34"
  ,     "article-38/paragraph-35"
  ,     "article-38/paragraph-36"
  ,     "article-38/paragraph-37"
  ,     "article-38/paragraph-38"
  ]

def article38RepealedProvisionIds : List String :=
  [
    "article-38/paragraph-8"
  ,     "article-38/paragraph-9"
  ,     "article-38/paragraph-10"
  ,     "article-38/paragraph-11"
  ,     "article-38/paragraph-12"
  ,     "article-38/paragraph-13"
  ,     "article-38/paragraph-14"
  ,     "article-38/paragraph-15"
  ,     "article-38/paragraph-16.1"
  ,     "article-38/paragraph-16.2"
  ,     "article-38/paragraph-16.3"
  ,     "article-38/paragraph-16.4"
  ,     "article-38/paragraph-16.5"
  ,     "article-38/paragraph-24.n"
  ,     "article-38/paragraph-25.m"
  ]

theorem article38_semantic_inventory_matches_structural_coverage :
    article38SemanticProvisionIds = RFElectionLaw.article38Coverage.expectedProvisionIds := by
  decide

theorem article38_structural_coverage_is_valid :
    RFElectionLaw.article38Coverage.valid = true := by
  decide

def article38ProvisionIsRepealed (id : String) : Bool :=
  match RFElectionLaw.article38Coverage.provisions.find? (fun p => p.id == id) with
  | some provision =>
      match provision.status with
      | .repealed => true
      | _ => false
  | none => false

def article38ProvisionHasNoRules (id : String) : Bool :=
  match RFElectionLaw.article38Coverage.provisions.find? (fun p => p.id == id) with
  | some provision => provision.rules.isEmpty
  | none => false

theorem article38_all_repealed_nodes_are_history_only :
    article38RepealedProvisionIds.length = 15 ∧
    article38RepealedProvisionIds.all article38ProvisionIsRepealed = true ∧
    article38RepealedProvisionIds.all article38ProvisionHasNoRules = true := by
  decide

/-! Paragraph 1: candidate and list registration depends on the required
Article 33 documents and one legally sufficient support route. Referendum
signatures are a separate basis for referring the initiative to the
statutory appointment procedure. -/

inductive Article38RegistrationSupport where
  | voterSignatures
  | municipalDeputySignatures
  | partyDecision
  | statutoryNoSignatureRoute
  deriving BEq, DecidableEq, Repr

structure Article38CandidateRegistrationCase where
  requiredDocumentsComplete : Option Bool
  supportRoute : Option Article38RegistrationSupport
  selectedSupportRouteIsLegallySufficient : Option Bool
  deriving Repr

def article38CandidateRegistrationAssessment
    (facts : Article38CandidateRegistrationCase) : Assessment :=
  match facts.requiredDocumentsComplete, facts.supportRoute with
  | some false, _ => .violated
  | some true, some .statutoryNoSignatureRoute => .satisfied
  | some true, some _ => assessmentOf facts.selectedSupportRouteIsLegallySufficient
  | none, _ => .unresolved
  | _, none => .unresolved

def article38ReferendumAppointmentBasisAssessment
    (requiredReferendumSignaturesSubmitted : Option Bool)
    (otherAppointmentRequirementsSatisfied : Option Bool) : Assessment :=
  allRequired
    [ requiredReferendumSignaturesSubmitted
    , otherAppointmentRequirementsSatisfied
    ]

theorem article38_paragraph_1_registration_requires_documents_and_legal_support :
    article38CandidateRegistrationAssessment
      { requiredDocumentsComplete := some true
        supportRoute := some .voterSignatures
        selectedSupportRouteIsLegallySufficient := some true } = .satisfied ∧
    article38CandidateRegistrationAssessment
      { requiredDocumentsComplete := some true
        supportRoute := some .partyDecision
        selectedSupportRouteIsLegallySufficient := some false } = .violated ∧
    article38CandidateRegistrationAssessment
      { requiredDocumentsComplete := some true
        supportRoute := some .statutoryNoSignatureRoute
        selectedSupportRouteIsLegallySufficient := none } = .satisfied ∧
    article38CandidateRegistrationAssessment
      { requiredDocumentsComplete := some true
        supportRoute := none
        selectedSupportRouteIsLegallySufficient := none } = .unresolved ∧
    article38ReferendumAppointmentBasisAssessment (some true) (some true) = .satisfied := by
  decide

inductive Article38ElectionLevel where
  | federal
  | subject
  | municipal
  deriving BEq, DecidableEq, Repr

/-- Times are minutes after local midnight; subject and municipal filing
ends at 18:00. Federal closing time remains supplied by the relevant law. -/
def article38RegistrationFilingDeadlineAssessment
    (level : Article38ElectionLevel)
    (submittedAtMinute : Option Nat)
    (federalClosingMinute : Option Nat) : Assessment :=
  match level, submittedAtMinute with
  | .subject, some minute => assessmentOf (some (minute ≤ 18 * 60))
  | .municipal, some minute => assessmentOf (some (minute ≤ 18 * 60))
  | .federal, some minute =>
      assessmentOf (Option.map (fun closing => minute ≤ closing) federalClosingMinute)
  | _, none => .unresolved

theorem article38_paragraph_1_eighteen_hour_local_cutoff_is_not_federalized :
    article38RegistrationFilingDeadlineAssessment .subject (some 1080) none = .satisfied ∧
    article38RegistrationFilingDeadlineAssessment .subject (some 1081) none = .violated ∧
    article38RegistrationFilingDeadlineAssessment .municipal (some 1079) none = .satisfied ∧
    article38RegistrationFilingDeadlineAssessment .federal (some 1080) none = .unresolved ∧
    article38RegistrationFilingDeadlineAssessment .federal (some 1080) (some 1200) = .satisfied := by
  decide

/-! Paragraph 1.1: notice at least three days before the meeting and the
candidate's cure window through the day before it. Signatures and collector
lists are excluded from the general cure route; replacement of an existing
document is permitted only where it was defectively executed. -/

inductive Article38CorrectionKind where
  | clarifyCandidateInformation
  | supplementOtherRegistrationDocument
  | replaceDefectiveDocument
  | submitArticle33Paragraph22Copy
  | replaceDeputyStatusConsentUnder30P
  | signatureSheet
  | collectorList
  deriving BEq, DecidableEq, Repr

structure Article38CorrectionCase where
  kind : Article38CorrectionKind
  daysBeforeRegistrationMeeting : Option Nat
  documentWasDefectivelyExecuted : Option Bool
  Article33Paragraph22CopyWasMissing : Option Bool
  candidateIsNonPermanentDeputy : Option Bool
  originalConsentOmittedDeputyStatus : Option Bool
  correctedConsentSubmitted : Option Bool
  deriving Repr

def article38CommissionNoticeAssessment
    (daysBeforeMeetingWhenNotified : Option Nat)
    (candidateOrAssociationNotified : Option Bool) : Assessment :=
  allRequired
    [ Option.map (fun days => 3 ≤ days) daysBeforeMeetingWhenNotified
    , candidateOrAssociationNotified
    ]

def article38CorrectionAssessment (facts : Article38CorrectionCase) : Assessment :=
  match facts.daysBeforeRegistrationMeeting with
  | none => .unresolved
  | some days =>
      if days < 1 then .violated
      else
        match facts.kind with
        | .clarifyCandidateInformation => .satisfied
        | .supplementOtherRegistrationDocument => .satisfied
        | .replaceDefectiveDocument => assessmentOf facts.documentWasDefectivelyExecuted
        | .submitArticle33Paragraph22Copy =>
            assessmentOf facts.Article33Paragraph22CopyWasMissing
        | .replaceDeputyStatusConsentUnder30P =>
            allRequired
              [ facts.candidateIsNonPermanentDeputy
              , facts.originalConsentOmittedDeputyStatus
              , facts.correctedConsentSubmitted
              ]
        | .signatureSheet => .violated
        | .collectorList => .violated

theorem article38_paragraph_1_1_notice_and_correction_windows :
    article38CommissionNoticeAssessment (some 3) (some true) = .satisfied ∧
    article38CommissionNoticeAssessment (some 2) (some true) = .violated ∧
    article38CorrectionAssessment
      { kind := .clarifyCandidateInformation
        daysBeforeRegistrationMeeting := some 1
        documentWasDefectivelyExecuted := none
        Article33Paragraph22CopyWasMissing := none
        candidateIsNonPermanentDeputy := none
        originalConsentOmittedDeputyStatus := none
        correctedConsentSubmitted := none } = .satisfied ∧
    article38CorrectionAssessment
      { kind := .clarifyCandidateInformation
        daysBeforeRegistrationMeeting := some 0
        documentWasDefectivelyExecuted := none
        Article33Paragraph22CopyWasMissing := none
        candidateIsNonPermanentDeputy := none
        originalConsentOmittedDeputyStatus := none
        correctedConsentSubmitted := none } = .violated ∧
    article38CorrectionAssessment
      { kind := .signatureSheet
        daysBeforeRegistrationMeeting := some 2
        documentWasDefectivelyExecuted := some true
        Article33Paragraph22CopyWasMissing := none
        candidateIsNonPermanentDeputy := none
        originalConsentOmittedDeputyStatus := none
        correctedConsentSubmitted := none } = .violated ∧
    article38CorrectionAssessment
      { kind := .replaceDefectiveDocument
        daysBeforeRegistrationMeeting := some 1
        documentWasDefectivelyExecuted := some false
        Article33Paragraph22CopyWasMissing := none
        candidateIsNonPermanentDeputy := none
        originalConsentOmittedDeputyStatus := none
        correctedConsentSubmitted := none } = .violated := by
  decide

/-! Constitutional Court Resolution 30-P of 30 April 2026. A candidate who
is a deputy exercising powers on a non-permanent basis may, by the day
before the registration meeting, replace the consent-to-run statement that
omitted this status. That omission alone is not a refusal ground after a
timely correction. -/

def article38DeputyStatusOmissionGroundAfter30P
    (onlyMissingDeputyStatus : Option Bool)
    (correctedConsentSubmittedByDeadline : Option Bool) : Option Bool :=
  andFact onlyMissingDeputyStatus (negateFact correctedConsentSubmittedByDeadline)

def article38MissingCandidateInformationGround
    (otherMandatoryInformationMissing : Option Bool)
    (deputyStatusOmissionOnly : Option Bool)
    (correctedConsentSubmittedByDeadline : Option Bool) : Option Bool :=
  orFact otherMandatoryInformationMissing
    (article38DeputyStatusOmissionGroundAfter30P
      deputyStatusOmissionOnly correctedConsentSubmittedByDeadline)

theorem article38_constitutional_court_30p_prevents_refusal_after_timely_deputy_status_cure :
    article38CorrectionAssessment
      { kind := .replaceDeputyStatusConsentUnder30P
        daysBeforeRegistrationMeeting := some 1
        documentWasDefectivelyExecuted := none
        Article33Paragraph22CopyWasMissing := none
        candidateIsNonPermanentDeputy := some true
        originalConsentOmittedDeputyStatus := some true
        correctedConsentSubmitted := some true } = .satisfied ∧
    article38MissingCandidateInformationGround (some false) (some true) (some true) = some false ∧
    article38MissingCandidateInformationGround (some true) (some true) (some true) = some true ∧
    article38MissingCandidateInformationGround (some false) (some true) none = none := by
  decide

/-! Paragraphs 1.2-1.5: three Senate-candidate nominees for the highest
regional office, required identifying fields, unique prior presentation,
irrevocable written consent, compatibility undertaking and supporting
copies. The model accepts identity values as inputs; it does not authenticate
the documents or residence evidence. -/

structure Article38SenatorCandidateListCase where
  numberOfCandidates : Option Nat
  allNamesAndBirthDatesPresent : Option Bool
  allResidenceLocalitiesPresent : Option Bool
  allWorkOrOccupationFieldsPresent : Option Bool
  deriving Repr

def article38SenatorCandidateListAssessment
    (facts : Article38SenatorCandidateListCase) : Assessment :=
  allRequired
    [ Option.map (fun count => decide (count = 3)) facts.numberOfCandidates
    , facts.allNamesAndBirthDatesPresent
    , facts.allResidenceLocalitiesPresent
    , facts.allWorkOrOccupationFieldsPresent
    ]

def article38SenatorCandidatePriority
    (firstSubmissionOrder secondSubmissionOrder : Nat) : Bool :=
  firstSubmissionOrder < secondSubmissionOrder

def article38SenatorDuplicatePresentationAssessment
    (sameNomineePresentedByAnotherCandidate : Option Bool)
    (thisCandidatePresentedFirst : Option Bool)
    (replacementSubmittedBeforeRegistration : Option Bool) : Assessment :=
  match sameNomineePresentedByAnotherCandidate with
  | some false => .satisfied
  | some true =>
      match thisCandidatePresentedFirst with
      | some true => .satisfied
      | some false => assessmentOf replacementSubmittedBeforeRegistration
      | none => .unresolved
  | none => .unresolved

structure Article38SenatorConsentCase where
  irrevocableWrittenConsent : Option Bool
  compatibilityUndertakingGiven : Option Bool
  identityAndPassportDataComplete : Option Bool
  citizenshipAndWorkDataComplete : Option Bool
  statutoryResidenceEvidencePresent : Option Bool
  absenceOfSenatorDisqualificationDeclared : Option Bool
  supportingDocumentCopiesSubmitted : Option Bool
  deriving Repr

def article38SenatorConsentAssessment
    (facts : Article38SenatorConsentCase) : Assessment :=
  allRequired
    [ facts.irrevocableWrittenConsent
    , facts.compatibilityUndertakingGiven
    , facts.identityAndPassportDataComplete
    , facts.citizenshipAndWorkDataComplete
    , facts.statutoryResidenceEvidencePresent
    , facts.absenceOfSenatorDisqualificationDeclared
    , facts.supportingDocumentCopiesSubmitted
    ]

theorem article38_paragraphs_1_2_to_1_5_senator_candidate_package :
    article38SenatorCandidateListAssessment
      { numberOfCandidates := some 3
        allNamesAndBirthDatesPresent := some true
        allResidenceLocalitiesPresent := some true
        allWorkOrOccupationFieldsPresent := some true } = .satisfied ∧
    article38SenatorCandidateListAssessment
      { numberOfCandidates := some 2
        allNamesAndBirthDatesPresent := some true
        allResidenceLocalitiesPresent := some true
        allWorkOrOccupationFieldsPresent := some true } = .violated ∧
    article38SenatorCandidatePriority 10 11 = true ∧
    article38SenatorCandidatePriority 11 10 = false ∧
    article38SenatorDuplicatePresentationAssessment (some true) (some false) (some true) = .satisfied ∧
    article38SenatorDuplicatePresentationAssessment (some true) (some false) (some false) = .violated ∧
    article38SenatorDuplicatePresentationAssessment (some true) none (some true) = .unresolved ∧
    article38SenatorConsentAssessment
      { irrevocableWrittenConsent := some true
        compatibilityUndertakingGiven := some true
        identityAndPassportDataComplete := some true
        citizenshipAndWorkDataComplete := some true
        statutoryResidenceEvidencePresent := some true
        absenceOfSenatorDisqualificationDeclared := some true
        supportingDocumentCopiesSubmitted := some true } = .satisfied := by
  decide

/-! Paragraphs 1.6-1.7: foreign-account and foreign-agent documentation is
conditional on the election category and on the status stated in the
candidate's consent application. -/

def article38ConditionalRequirement
    (requirementApplies requiredFactProvided : Option Bool) : Assessment :=
  match requirementApplies with
  | some false => .notApplicable
  | some true => assessmentOf requiredFactProvided
  | none => .unresolved

def article38ForeignAgentRegistrationEvidenceAssessment
    (foreignAgentStatusStatedAtNomination : Option Bool)
    (removedFromRegisterNotificationProvided : Option Bool)
    (courtDecisionProvided : Option Bool) : Assessment :=
  match foreignAgentStatusStatedAtNomination with
  | some false => .notApplicable
  | some true =>
      assessmentOf (orFact removedFromRegisterNotificationProvided courtDecisionProvided)
  | none => .unresolved

theorem article38_paragraphs_1_6_and_1_7_foreign_status_disclosures_are_conditional :
    article38ConditionalRequirement (some false) none = .notApplicable ∧
    article38ConditionalRequirement (some true) (some true) = .satisfied ∧
    article38ForeignAgentRegistrationEvidenceAssessment (some false) none none = .notApplicable ∧
    article38ForeignAgentRegistrationEvidenceAssessment (some true) (some false) (some true) = .satisfied ∧
    article38ForeignAgentRegistrationEvidenceAssessment (some true) (some false) (some false) = .violated ∧
    article38ForeignAgentRegistrationEvidenceAssessment (some true) none none = .unresolved := by
  decide

/-! Paragraph 2: extra submitted signatures are capped at 10%; where fewer
than 40 signatures are required, the absolute cap is four additional
signatures. The minimum required signature count is enforced separately. -/

def article38SignatureSubmissionWithinLimit
    (requiredSignatures submittedSignatures : Nat) : Bool :=
  requiredSignatures ≤ submittedSignatures &&
    if requiredSignatures < 40 then
      submittedSignatures ≤ requiredSignatures + 4
    else
      10 * submittedSignatures ≤ 11 * requiredSignatures

theorem article38_paragraph_2_excess_signature_caps :
    article38SignatureSubmissionWithinLimit 100 110 = true ∧
    article38SignatureSubmissionWithinLimit 100 111 = false ∧
    article38SignatureSubmissionWithinLimit 39 43 = true ∧
    article38SignatureSubmissionWithinLimit 39 44 = false ∧
    article38SignatureSubmissionWithinLimit 40 44 = true ∧
    article38SignatureSubmissionWithinLimit 40 45 = false := by
  decide

/-! Paragraphs 3 and 3.1: signature verification must include all submitted
signatures or a random sample of at least 20 percent of the number required
by law. Experts may participate; their conclusions must be written.
The state system and voter register are mandatory for the categories listed
in paragraph 3.1 and optional for the additional categories only by a
decision of the subject election commission. -/

structure Article38SignatureVerificationCase where
  requiredSignatures : Option Nat
  submittedSignatures : Option Nat
  checkedSignatures : Option Nat
  allSignaturesChecked : Option Bool
  sampleSelectedRandomly : Option Bool
  expertsParticipated : Option Bool
  expertConclusionsWritten : Option Bool
  deriving Repr

def article38SignatureVerificationAssessment
    (facts : Article38SignatureVerificationCase) : Assessment :=
  allRequired
    [ match facts.requiredSignatures, facts.submittedSignatures, facts.checkedSignatures with
      | some required, some submitted, some checked =>
          some (checked ≤ submitted && required ≤ 5 * checked)
      | _, _, _ => none
    , match facts.allSignaturesChecked with
      | some true => some true
      | some false => facts.sampleSelectedRandomly
      | none => none
    , match facts.expertsParticipated with
      | some false => some true
      | some true => facts.expertConclusionsWritten
      | none => none
    ]

inductive Article38GasRegisterUse where
  | mandatory
  | commissionMayChoose
  | notRequiredByParagraph31
  deriving BEq, DecidableEq, Repr

def article38GasRegisterAssessment
    (route : Article38GasRegisterUse)
    (usedWhenMandatory : Option Bool)
    (authorizedCommissionDecision : Option Bool) : Assessment :=
  match route with
  | .mandatory => assessmentOf usedWhenMandatory
  | .commissionMayChoose =>
      match authorizedCommissionDecision with
      | some false => .satisfied
      | some true => assessmentOf usedWhenMandatory
      | none => .unresolved
  | .notRequiredByParagraph31 => .notApplicable

theorem article38_paragraphs_3_and_3_1_signature_checking_and_gas_register :
    article38SignatureVerificationAssessment
      { requiredSignatures := some 100
        submittedSignatures := some 110
        checkedSignatures := some 20
        allSignaturesChecked := some false
        sampleSelectedRandomly := some true
        expertsParticipated := some false
        expertConclusionsWritten := none } = .satisfied ∧
    article38SignatureVerificationAssessment
      { requiredSignatures := some 100
        submittedSignatures := some 110
        checkedSignatures := some 19
        allSignaturesChecked := some false
        sampleSelectedRandomly := some true
        expertsParticipated := some false
        expertConclusionsWritten := none } = .violated ∧
    article38SignatureVerificationAssessment
      { requiredSignatures := some 100
        submittedSignatures := some 110
        checkedSignatures := some 20
        allSignaturesChecked := some false
        sampleSelectedRandomly := some false
        expertsParticipated := some false
        expertConclusionsWritten := none } = .violated ∧
    article38GasRegisterAssessment .mandatory (some true) none = .satisfied ∧
    article38GasRegisterAssessment .commissionMayChoose (some false) (some false) = .satisfied ∧
    article38GasRegisterAssessment .commissionMayChoose none none = .unresolved := by
  decide

/-! Paragraphs 4-5: signatures excluded by the certifier before submission,
with an express notation, are outside checking and counting. Harmless
abbreviations and shortened dates that leave the information unambiguous
cannot themselves invalidate a signature. -/

def article38PreSubmissionExcludedSignatureAssessment
    (excludedByCertifierBeforeSubmission : Option Bool)
    (exclusionExpresslyNotedInSheetOrProtocol : Option Bool) : Assessment :=
  match excludedByCertifierBeforeSubmission with
  | some false => .notApplicable
  | some true => assessmentOf exclusionExpresslyNotedInSheetOrProtocol
  | none => .unresolved

def article38HarmlessAbbreviationInvalidityAssessment
    (abbreviationDoesNotPreventUnambiguousUnderstanding : Option Bool) : Assessment :=
  match abbreviationDoesNotPreventUnambiguousUnderstanding with
  | some true => .violated
  | some false => .unresolved
  | none => .unresolved

theorem article38_paragraphs_4_and_5_exclusions_and_harmless_abbreviations :
    article38PreSubmissionExcludedSignatureAssessment (some true) (some true) = .satisfied ∧
    article38PreSubmissionExcludedSignatureAssessment (some true) (some false) = .violated ∧
    article38PreSubmissionExcludedSignatureAssessment (some false) none = .notApplicable ∧
    article38HarmlessAbbreviationInvalidityAssessment (some true) = .violated := by
  decide

/-! Paragraph 6 and paragraphs 6.1-6.3: attendance at signature checks,
notification, the valid/unreliable/invalid distinction, duplicate-signature
handling and expert-based detection of another person's handwriting. -/

def article38SignatureCheckObserverRightAssessment
    (personSubmittedRequiredSignatures : Option Bool)
    (personIsCandidateOrAuthorizedRepresentative : Option Bool)
    (personWasAllowedToAttend : Option Bool)
    (personWasNotified : Option Bool) : Assessment :=
  match personSubmittedRequiredSignatures, personIsCandidateOrAuthorizedRepresentative with
  | some false, _ => .notApplicable
  | some true, some true => allRequired [personWasAllowedToAttend, personWasNotified]
  | some true, some false => .notApplicable
  | _, _ => .unresolved

inductive Article38SignatureStatus where
  | reliable
  | unreliable
  | invalid
  deriving BEq, DecidableEq, Repr

def article38DuplicateSignatureStatus
    (isDuplicateForSameNomination : Option Bool)
    (isFirstSignatureForThatNomination : Option Bool) : Assessment :=
  match isDuplicateForSameNomination with
  | some false => .satisfied
  | some true =>
      match isFirstSignatureForThatNomination with
      | some true => .satisfied
      | some false => .violated
      | none => .unresolved
  | none => .unresolved

def article38ForgedSignatureStatus
    (writtenByAnotherPerson : Option Bool)
    (expertConclusionSupportsFinding : Option Bool) : Assessment :=
  match writtenByAnotherPerson with
  | some false => .notApplicable
  | some true => assessmentOf expertConclusionSupportsFinding
  | none => .unresolved

theorem article38_paragraphs_6_to_6_3_observers_duplicates_and_forgery :
    article38SignatureCheckObserverRightAssessment (some true) (some true) (some true) (some true) = .satisfied ∧
    article38SignatureCheckObserverRightAssessment (some false) (some true) none none = .notApplicable ∧
    article38DuplicateSignatureStatus (some true) (some true) = .satisfied ∧
    article38DuplicateSignatureStatus (some true) (some false) = .violated ∧
    article38DuplicateSignatureStatus (some true) none = .unresolved ∧
    article38ForgedSignatureStatus (some true) (some true) = .satisfied ∧
    article38ForgedSignatureStatus (some true) none = .unresolved := by
  decide

/-! Paragraph 6.4: the legal invalidity grounds. Inputs denote an established
ground with the evidentiary prerequisite demanded by the statute (for
example, official confirmation or an expert conclusion where required).
They are not mere allegations or automatically inferred discrepancies. -/

structure Article38InvalidSignatureGrounds where
  outsideCollectionPeriod : Option Bool
  noActiveElectoralOrReferendumRight : Option Bool
  falsePersonalDataOfficiallyOrExpertConfirmed : Option Bool
  mandatoryParticularsOrHandwrittenDateMissing : Option Bool
  entriesNotHandwrittenOrWrittenInPencil : Option Bool
  unnotedOrExpertConfirmedDateDefect : Option Bool
  unnotedCorrectionsToSignerParticulars : Option Bool
  wholeSheetCertificationOrCertifierDefect : Option Bool
  wholeSheetFormOrManufacturingDefect : Option Bool
  breachOfArticle37Paragraph6 : Option Bool
  identityWrittenByUnauthorizedPersonOrNotBySigner : Option Bool
  certifierAbsentFromRequiredCollectorList : Option Bool
  signatureAddedAfterSheetWasCertified : Option Bool
  certificationEntriesInWrongOrder : Option Bool
  deriving Repr

def article38InvalidSignatureGroundAssessment
    (facts : Article38InvalidSignatureGrounds) : Assessment :=
  anyGround
    [ facts.outsideCollectionPeriod
    , facts.noActiveElectoralOrReferendumRight
    , facts.falsePersonalDataOfficiallyOrExpertConfirmed
    , facts.mandatoryParticularsOrHandwrittenDateMissing
    , facts.entriesNotHandwrittenOrWrittenInPencil
    , facts.unnotedOrExpertConfirmedDateDefect
    , facts.unnotedCorrectionsToSignerParticulars
    , facts.wholeSheetCertificationOrCertifierDefect
    , facts.wholeSheetFormOrManufacturingDefect
    , facts.breachOfArticle37Paragraph6
    , facts.identityWrittenByUnauthorizedPersonOrNotBySigner
    , facts.certifierAbsentFromRequiredCollectorList
    , facts.signatureAddedAfterSheetWasCertified
    , facts.certificationEntriesInWrongOrder
    ]

inductive Article38SignatureValidity where
  | valid
  | invalid
  | unresolved
  deriving BEq, DecidableEq, Repr

def article38SignatureValidityAssessment
    (facts : Article38InvalidSignatureGrounds) : Article38SignatureValidity :=
  match article38InvalidSignatureGroundAssessment facts with
  | .satisfied => .invalid
  | .violated => .valid
  | .unresolved => .unresolved
  | .notApplicable => .unresolved

theorem article38_paragraph_6_4_known_ground_invalidates_but_unknown_evidence_does_not :
    article38SignatureValidityAssessment
      { outsideCollectionPeriod := some false
        noActiveElectoralOrReferendumRight := some false
        falsePersonalDataOfficiallyOrExpertConfirmed := some false
        mandatoryParticularsOrHandwrittenDateMissing := some false
        entriesNotHandwrittenOrWrittenInPencil := some false
        unnotedOrExpertConfirmedDateDefect := some false
        unnotedCorrectionsToSignerParticulars := some false
        wholeSheetCertificationOrCertifierDefect := some false
        wholeSheetFormOrManufacturingDefect := some false
        breachOfArticle37Paragraph6 := some false
        identityWrittenByUnauthorizedPersonOrNotBySigner := some false
        certifierAbsentFromRequiredCollectorList := some false
        signatureAddedAfterSheetWasCertified := some false
        certificationEntriesInWrongOrder := some false } = .valid ∧
    article38SignatureValidityAssessment
      { outsideCollectionPeriod := some true
        noActiveElectoralOrReferendumRight := some false
        falsePersonalDataOfficiallyOrExpertConfirmed := some false
        mandatoryParticularsOrHandwrittenDateMissing := some false
        entriesNotHandwrittenOrWrittenInPencil := some false
        unnotedOrExpertConfirmedDateDefect := some false
        unnotedCorrectionsToSignerParticulars := some false
        wholeSheetCertificationOrCertifierDefect := some false
        wholeSheetFormOrManufacturingDefect := some false
        breachOfArticle37Paragraph6 := some false
        identityWrittenByUnauthorizedPersonOrNotBySigner := some false
        certifierAbsentFromRequiredCollectorList := some false
        signatureAddedAfterSheetWasCertified := some false
        certificationEntriesInWrongOrder := some false } = .invalid ∧
    article38SignatureValidityAssessment
      { outsideCollectionPeriod := none
        noActiveElectoralOrReferendumRight := some false
        falsePersonalDataOfficiallyOrExpertConfirmed := some false
        mandatoryParticularsOrHandwrittenDateMissing := some false
        entriesNotHandwrittenOrWrittenInPencil := some false
        unnotedOrExpertConfirmedDateDefect := some false
        unnotedCorrectionsToSignerParticulars := some false
        wholeSheetCertificationOrCertifierDefect := some false
        wholeSheetFormOrManufacturingDefect := some false
        breachOfArticle37Paragraph6 := some false
        identityWrittenByUnauthorizedPersonOrNotBySigner := some false
        certifierAbsentFromRequiredCollectorList := some false
        signatureAddedAfterSheetWasCertified := some false
        certificationEntriesInWrongOrder := some false } = .unresolved := by
  decide

/-! Paragraphs 6.5-6.6: row-specific defects invalidate only the affected
rows unless one of the expressly identified whole-sheet grounds exists.
Corrections and smudges expressly noted by the signer or certifier do not
invalidate signatures by themselves. -/

inductive Article38InvalidityScope where
  | none
  | affectedRowsOnly
  | wholeSheet
  | unresolved
  deriving BEq, DecidableEq, Repr

def article38InvalidityScopeAssessment
    (affectedRowDefect : Option Bool)
    (wholeSheetGround : Option Bool) : Article38InvalidityScope :=
  match wholeSheetGround, affectedRowDefect with
  | some true, _ => .wholeSheet
  | some false, some true => .affectedRowsOnly
  | some false, some false => .none
  | some false, none => .unresolved
  | none, some true => .unresolved
  | none, _ => .unresolved

def article38NotedCorrectionAssessment
    (correctionOrSmudgeExpresslyNoted : Option Bool)
    (independentWholeSheetGroundEstablished : Option Bool) : Assessment :=
  match independentWholeSheetGroundEstablished with
  | some true => .violated
  | some false =>
      match correctionOrSmudgeExpresslyNoted with
      | some true => .satisfied
      | some false => .unresolved
      | none => .unresolved
  | none => .unresolved

theorem article38_paragraphs_6_5_and_6_6_limit_the_effect_of_row_defects :
    article38InvalidityScopeAssessment (some true) (some false) = .affectedRowsOnly ∧
    article38InvalidityScopeAssessment (some true) (some true) = .wholeSheet ∧
    article38InvalidityScopeAssessment (some false) (some false) = .none ∧
    article38NotedCorrectionAssessment (some true) (some false) = .satisfied ∧
    article38NotedCorrectionAssessment (some true) (some true) = .violated ∧
    article38NotedCorrectionAssessment none none = .unresolved := by
  decide

/-! Paragraph 7: final protocol, delivery two days before the registration
meeting, access to signature verification sheets and underlying official
documents in specified adverse-result cases, and tightly limited repeat
verification after the commission decision. -/

structure Article38FinalProtocolCase where
  declaredCountRecorded : Option Bool
  submittedCountRecorded : Option Bool
  checkedCountRecorded : Option Bool
  invalidAndUnreliableCountsWithReasonsRecorded : Option Bool
  copyDeliveredAtLeastTwoDaysBeforeMeeting : Option Bool
  reviewSheetsRequestedWhenSpecialGroundApplied : Option Bool
  reviewSheetsAndOfficialDocumentsProvided : Option Bool
  repeatVerificationOccurred : Option Bool
  repeatCheckWithinArticle76Paragraph6Authority : Option Bool
  repeatCheckLimitedToOriginallyCheckableSignatures : Option Bool
  deriving Repr

def article38FinalProtocolAssessment
    (facts : Article38FinalProtocolCase) : Assessment :=
  allRequired
    [ facts.declaredCountRecorded
    , facts.submittedCountRecorded
    , facts.checkedCountRecorded
    , facts.invalidAndUnreliableCountsWithReasonsRecorded
    , facts.copyDeliveredAtLeastTwoDaysBeforeMeeting
    , match facts.reviewSheetsRequestedWhenSpecialGroundApplied with
      | some false => some true
      | some true => facts.reviewSheetsAndOfficialDocumentsProvided
      | none => none
    , match facts.repeatVerificationOccurred with
      | some false => some true
      | some true =>
          match facts.repeatCheckWithinArticle76Paragraph6Authority,
                facts.repeatCheckLimitedToOriginallyCheckableSignatures with
          | some true, some true => some true
          | some false, _ => some false
          | _, some false => some false
          | _, _ => none
      | none => none
    ]

theorem article38_paragraph_7_final_protocol_and_access_to_evidence :
    article38FinalProtocolAssessment
      { declaredCountRecorded := some true
        submittedCountRecorded := some true
        checkedCountRecorded := some true
        invalidAndUnreliableCountsWithReasonsRecorded := some true
        copyDeliveredAtLeastTwoDaysBeforeMeeting := some true
        reviewSheetsRequestedWhenSpecialGroundApplied := some true
        reviewSheetsAndOfficialDocumentsProvided := some true
        repeatVerificationOccurred := some true
        repeatCheckWithinArticle76Paragraph6Authority := some true
        repeatCheckLimitedToOriginallyCheckableSignatures := some true } = .satisfied ∧
    article38FinalProtocolAssessment
      { declaredCountRecorded := some true
        submittedCountRecorded := some true
        checkedCountRecorded := some true
        invalidAndUnreliableCountsWithReasonsRecorded := some true
        copyDeliveredAtLeastTwoDaysBeforeMeeting := some false
        reviewSheetsRequestedWhenSpecialGroundApplied := some false
        reviewSheetsAndOfficialDocumentsProvided := none
        repeatVerificationOccurred := some false
        repeatCheckWithinArticle76Paragraph6Authority := none
        repeatCheckLimitedToOriginallyCheckableSignatures := some true } = .violated := by
  decide

/-! Paragraphs 16-18.1: party nominations without voter signatures for the
specified municipal executive offices; optional declarative registration
for small municipal constituencies; a maximum ten-day registration review;
and the special post-26-July-2026 late-filing route introduced by FZ 261-FZ. -/

def article38PartyNominationWithoutSignaturesAssessment
    (municipalExecutiveElection : Option Bool)
    (candidateNominatedByQualifiedPartyBody : Option Bool) : Assessment :=
  match municipalExecutiveElection with
  | some false => .notApplicable
  | some true =>
      match candidateNominatedByQualifiedPartyBody with
      | some true => .satisfied
      | some false => .notApplicable
      | none => .unresolved
  | none => .unresolved

def article38DeclarativeMunicipalRegistrationAssessment
    (averageRepresentationNorm : Option Nat)
    (subjectLawProvidesDeclarativeProcedure : Option Bool) : Assessment :=
  match averageRepresentationNorm with
  | some norm =>
      if norm > 10000 then .notApplicable
      else article38ConditionalRequirement subjectLawProvidesDeclarativeProcedure (some true)
  | none => .unresolved

def article38RegistrationDecisionDeadlineAssessment
    (daysFromDocumentsToDecision : Option Nat)
    (commissionIssuedRegistrationOrRefusalDecision : Option Bool) : Assessment :=
  allRequired
    [ Option.map (fun days => days ≤ 10) daysFromDocumentsToDecision
    , commissionIssuedRegistrationOrRefusalDecision
    ]

structure Article38Post261LateFilingCase where
  electionAppointedAfter26July2026 : Option Bool
  statutoryArticle35Paragraph1421Situation : Option Bool
  documentsSubmittedWithinFiveDaysOfCertification : Option Bool
  documentsSubmittedAtLeastFifteenDaysBeforeVoting : Option Bool
  decisionIssuedWithinTenDays : Option Bool
  decisionIssuedAtLeastEightDaysBeforeVoting : Option Bool
  deriving Repr

def article38Post261LateFilingAssessment
    (facts : Article38Post261LateFilingCase) : Assessment :=
  match facts.electionAppointedAfter26July2026 with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.statutoryArticle35Paragraph1421Situation
        , facts.documentsSubmittedWithinFiveDaysOfCertification
        , facts.documentsSubmittedAtLeastFifteenDaysBeforeVoting
        , facts.decisionIssuedWithinTenDays
        , facts.decisionIssuedAtLeastEightDaysBeforeVoting
        ]
  | none => .unresolved

theorem article38_paragraphs_16_to_18_1_registration_routes_and_deadlines :
    article38PartyNominationWithoutSignaturesAssessment (some true) (some true) = .satisfied ∧
    article38PartyNominationWithoutSignaturesAssessment (some false) none = .notApplicable ∧
    article38DeclarativeMunicipalRegistrationAssessment (some 10000) (some true) = .satisfied ∧
    article38DeclarativeMunicipalRegistrationAssessment (some 10001) (some true) = .notApplicable ∧
    article38RegistrationDecisionDeadlineAssessment (some 10) (some true) = .satisfied ∧
    article38RegistrationDecisionDeadlineAssessment (some 11) (some true) = .violated ∧
    article38Post261LateFilingAssessment
      { electionAppointedAfter26July2026 := some true
        statutoryArticle35Paragraph1421Situation := some true
        documentsSubmittedWithinFiveDaysOfCertification := some true
        documentsSubmittedAtLeastFifteenDaysBeforeVoting := some true
        decisionIssuedWithinTenDays := some true
        decisionIssuedAtLeastEightDaysBeforeVoting := some true } = .satisfied ∧
    article38Post261LateFilingAssessment
      { electionAppointedAfter26July2026 := some false
        statutoryArticle35Paragraph1421Situation := none
        documentsSubmittedWithinFiveDaysOfCertification := none
        documentsSubmittedAtLeastFifteenDaysBeforeVoting := none
        decisionIssuedWithinTenDays := none
        decisionIssuedAtLeastEightDaysBeforeVoting := none } = .notApplicable ∧
    article38Post261LateFilingAssessment
      { electionAppointedAfter26July2026 := none
        statutoryArticle35Paragraph1421Situation := some true
        documentsSubmittedWithinFiveDaysOfCertification := some true
        documentsSubmittedAtLeastFifteenDaysBeforeVoting := some true
        decisionIssuedWithinTenDays := some true
        decisionIssuedAtLeastEightDaysBeforeVoting := some true } = .unresolved := by
  decide

/-! Paragraphs 19-20: one district per candidate is the rule, with the
specific same-party simultaneous list and single/multi-member district
exception. Commission decisions identify the nominating association and
record both registration modes when the exception applies. -/

def article38DuplicateDistrictRegistrationAssessment
    (candidateRegisteredInAnotherDistrict : Option Bool)
    (sameElection : Option Bool)
    (sameNominatingAssociation : Option Bool)
    (oneRegistrationInDistrictAndOneInItsList : Option Bool) : Assessment :=
  match candidateRegisteredInAnotherDistrict, sameElection with
  | some false, _ => .satisfied
  | some true, some false => .satisfied
  | some true, some true =>
      allRequired
        [ sameNominatingAssociation
        , oneRegistrationInDistrictAndOneInItsList
        ]
  | _, _ => .unresolved

def article38RegistrationDecisionIdentificationAssessment
    (partyNomination : Option Bool)
    (partyNameRecorded : Option Bool)
    (dualDistrictAndListRegistration : Option Bool)
    (dualStatusRecorded : Option Bool) : Assessment :=
  allRequired
    [ match partyNomination with
      | some false => some true
      | some true => partyNameRecorded
      | none => none
    , match dualDistrictAndListRegistration with
      | some false => some true
      | some true => dualStatusRecorded
      | none => none
    ]

theorem article38_paragraphs_19_and_20_one_district_rule_and_documented_exception :
    article38DuplicateDistrictRegistrationAssessment
      (some true) (some true) (some true) (some true) = .satisfied ∧
    article38DuplicateDistrictRegistrationAssessment
      (some true) (some true) (some false) (some true) = .violated ∧
    article38DuplicateDistrictRegistrationAssessment
      (some true) (some false) none none = .satisfied ∧
    article38RegistrationDecisionIdentificationAssessment
      (some true) (some true) (some true) (some true) = .satisfied ∧
    article38RegistrationDecisionIdentificationAssessment
      (some true) (some false) (some false) none = .violated := by
  decide

/-! Paragraphs 21-23: referendum signature submissions go to the
constitutionally or statutorily authorized representative body within
15 days; a competence dispute between federal and regional authorities
suspends preparation pending the Constitutional Court; refusal and
exclusion decisions are delivered with reasons within one day. -/

def article38ReferendumMaterialsForwardingAssessment
    (daysFromSignaturePackageToForwarding : Option Nat)
    (materialsSentToCompetentRepresentativeBody : Option Bool)
    (commissionResolutionCopySentToInitiativeGroup : Option Bool) : Assessment :=
  allRequired
    [ Option.map (fun days => days ≤ 15) daysFromSignaturePackageToForwarding
    , materialsSentToCompetentRepresentativeBody
    , commissionResolutionCopySentToInitiativeGroup
    ]

def article38SubjectReferendumCompetenceDisputeAssessment
    (federalRegionalCompetenceDispute : Option Bool)
    (preparationSuspendedUntilConstitutionalCourtDecision : Option Bool) : Assessment :=
  match federalRegionalCompetenceDispute with
  | some false => .notApplicable
  | some true => assessmentOf preparationSuspendedUntilConstitutionalCourtDecision
  | none => .unresolved

def article38ReasonedRefusalCopyAssessment
    (refusalOrExclusionDecision : Option Bool)
    (copyDeliveredWithinOneDay : Option Bool)
    (groundsIncludedInCopy : Option Bool) : Assessment :=
  match refusalOrExclusionDecision with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ copyDeliveredWithinOneDay
        , groundsIncludedInCopy
        ]
  | none => .unresolved

theorem article38_paragraphs_21_to_23_referendum_forwarding_dispute_and_reasoned_decision :
    article38ReferendumMaterialsForwardingAssessment (some 15) (some true) (some true) = .satisfied ∧
    article38ReferendumMaterialsForwardingAssessment (some 16) (some true) (some true) = .violated ∧
    article38SubjectReferendumCompetenceDisputeAssessment (some true) (some true) = .satisfied ∧
    article38SubjectReferendumCompetenceDisputeAssessment (some false) none = .notApplicable ∧
    article38ReasonedRefusalCopyAssessment (some true) (some true) (some true) = .satisfied ∧
    article38ReasonedRefusalCopyAssessment (some true) (some false) (some true) = .violated := by
  decide

/-! Paragraph 24: candidate refusal is an OR of the exclusive statutory
grounds. A ground fact is true only when its legal and evidentiary elements
are established. The Article 30-P deputy-status correction is integrated
into the missing-information ground. -/

structure Article38CandidateRefusalGrounds where
  lacksPassiveElectoralRight : Option Bool
  missingSenatorCandidateInformation : Option Bool
  violationOfArticle33Paragraph33 : Option Bool
  violationOfArticle33Paragraph34 : Option Bool
  partyOrAssociationNominationViolation : Option Bool
  requiredRegistrationDocumentsMissing : Option Bool
  remainingDefectivelyExecutedDocuments : Option Bool
  otherMandatoryInformationStillMissing : Option Bool
  deputyStatusOmissionOnly : Option Bool
  correctedDeputyConsentSubmittedByDeadline : Option Bool
  forbiddenLocationSignaturesAboveFivePercent : Option Bool
  invalidOrUnreliableSampleAtLeastFivePercentWhen200Required : Option Bool
  insufficientValidVoterSignatures : Option Bool
  insufficientMunicipalSupportSignatures : Option Bool
  convictionInformationConcealed : Option Bool
  mandatoryCandidateFundNotCreated : Option Bool
  outsideFundMoneyAboveFivePercentOfCeiling : Option Bool
  spendingAboveCeilingByMoreThanFivePercent : Option Bool
  courtFoundCampaignRestrictionViolation : Option Bool
  repeatedOfficialPositionAdvantage : Option Bool
  incompatibleAnotherDistrictRegistration : Option Bool
  courtFoundVoterBribery : Option Bool
  deriving Repr

def article38CandidateRefusalGroundsAssessment
    (facts : Article38CandidateRefusalGrounds) : Assessment :=
  anyGround
    [ facts.lacksPassiveElectoralRight
    , facts.missingSenatorCandidateInformation
    , facts.violationOfArticle33Paragraph33
    , facts.violationOfArticle33Paragraph34
    , facts.partyOrAssociationNominationViolation
    , facts.requiredRegistrationDocumentsMissing
    , facts.remainingDefectivelyExecutedDocuments
    , article38MissingCandidateInformationGround
        facts.otherMandatoryInformationStillMissing
        facts.deputyStatusOmissionOnly
        facts.correctedDeputyConsentSubmittedByDeadline
    , facts.forbiddenLocationSignaturesAboveFivePercent
    , facts.invalidOrUnreliableSampleAtLeastFivePercentWhen200Required
    , facts.insufficientValidVoterSignatures
    , facts.insufficientMunicipalSupportSignatures
    , facts.convictionInformationConcealed
    , facts.mandatoryCandidateFundNotCreated
    , facts.outsideFundMoneyAboveFivePercentOfCeiling
    , facts.spendingAboveCeilingByMoreThanFivePercent
    , facts.courtFoundCampaignRestrictionViolation
    , facts.repeatedOfficialPositionAdvantage
    , facts.incompatibleAnotherDistrictRegistration
    , facts.courtFoundVoterBribery
    ]

theorem article38_paragraph_24_candidate_refusal_requires_a_listed_ground :
    article38CandidateRefusalGroundsAssessment
      { lacksPassiveElectoralRight := some false
        missingSenatorCandidateInformation := some false
        violationOfArticle33Paragraph33 := some false
        violationOfArticle33Paragraph34 := some false
        partyOrAssociationNominationViolation := some false
        requiredRegistrationDocumentsMissing := some false
        remainingDefectivelyExecutedDocuments := some false
        otherMandatoryInformationStillMissing := some false
        deputyStatusOmissionOnly := some true
        correctedDeputyConsentSubmittedByDeadline := some true
        forbiddenLocationSignaturesAboveFivePercent := some false
        invalidOrUnreliableSampleAtLeastFivePercentWhen200Required := some false
        insufficientValidVoterSignatures := some false
        insufficientMunicipalSupportSignatures := some false
        convictionInformationConcealed := some false
        mandatoryCandidateFundNotCreated := some false
        outsideFundMoneyAboveFivePercentOfCeiling := some false
        spendingAboveCeilingByMoreThanFivePercent := some false
        courtFoundCampaignRestrictionViolation := some false
        repeatedOfficialPositionAdvantage := some false
        incompatibleAnotherDistrictRegistration := some false
        courtFoundVoterBribery := some false } = .violated ∧
    article38CandidateRefusalGroundsAssessment
      { lacksPassiveElectoralRight := some true
        missingSenatorCandidateInformation := some false
        violationOfArticle33Paragraph33 := some false
        violationOfArticle33Paragraph34 := some false
        partyOrAssociationNominationViolation := some false
        requiredRegistrationDocumentsMissing := some false
        remainingDefectivelyExecutedDocuments := some false
        otherMandatoryInformationStillMissing := some false
        deputyStatusOmissionOnly := some false
        correctedDeputyConsentSubmittedByDeadline := some false
        forbiddenLocationSignaturesAboveFivePercent := some false
        invalidOrUnreliableSampleAtLeastFivePercentWhen200Required := some false
        insufficientValidVoterSignatures := some false
        insufficientMunicipalSupportSignatures := some false
        convictionInformationConcealed := some false
        mandatoryCandidateFundNotCreated := some false
        outsideFundMoneyAboveFivePercentOfCeiling := some false
        spendingAboveCeilingByMoreThanFivePercent := some false
        courtFoundCampaignRestrictionViolation := some false
        repeatedOfficialPositionAdvantage := some false
        incompatibleAnotherDistrictRegistration := some false
        courtFoundVoterBribery := some false } = .satisfied ∧
    article38CandidateRefusalGroundsAssessment
      { lacksPassiveElectoralRight := none
        missingSenatorCandidateInformation := some false
        violationOfArticle33Paragraph33 := some false
        violationOfArticle33Paragraph34 := some false
        partyOrAssociationNominationViolation := some false
        requiredRegistrationDocumentsMissing := some false
        remainingDefectivelyExecutedDocuments := some false
        otherMandatoryInformationStillMissing := some false
        deputyStatusOmissionOnly := some false
        correctedDeputyConsentSubmittedByDeadline := some false
        forbiddenLocationSignaturesAboveFivePercent := some false
        invalidOrUnreliableSampleAtLeastFivePercentWhen200Required := some false
        insufficientValidVoterSignatures := some false
        insufficientMunicipalSupportSignatures := some false
        convictionInformationConcealed := some false
        mandatoryCandidateFundNotCreated := some false
        outsideFundMoneyAboveFivePercentOfCeiling := some false
        spendingAboveCeilingByMoreThanFivePercent := some false
        courtFoundCampaignRestrictionViolation := some false
        repeatedOfficialPositionAdvantage := some false
        incompatibleAnotherDistrictRegistration := some false
        courtFoundVoterBribery := some false } = .unresolved := by
  decide

/-! Paragraph 25: list-registration and referendum-appointment refusal
grounds are distinct from the grounds for refusing an individual candidate.
Paragraph 26: removal of a candidate from a certified list also has its own
exclusive ground set. -/

structure Article38ListOrReferendumRefusalGrounds where
  partyListNominationViolation : Option Bool
  listRegistrationDocumentsMissing : Option Bool
  remainingDefectiveListDocuments : Option Bool
  listMandatoryInformationMissing : Option Bool
  referendumAppointmentDocumentsMissing : Option Bool
  forbiddenLocationSignaturesAboveFivePercent : Option Bool
  invalidOrUnreliableSampleAtLeastFivePercentWhen200Required : Option Bool
  insufficientValidSignatures : Option Bool
  mandatoryPartyOrReferendumFundNotCreated : Option Bool
  outsideFundMoneyAboveFivePercentOfCeiling : Option Bool
  spendingAboveCeilingByMoreThanFivePercent : Option Bool
  excludedCandidatesAboveApplicableListThreshold : Option Bool
  courtFoundCampaignRestrictionViolation : Option Bool
  repeatedOfficialPositionAdvantageByAuthorizedActors : Option Bool
  regionalCandidateGroupsBelowLegalMinimum : Option Bool
  courtFoundVoterBribery : Option Bool
  deriving Repr

def article38ListOrReferendumRefusalGroundsAssessment
    (facts : Article38ListOrReferendumRefusalGrounds) : Assessment :=
  anyGround
    [ facts.partyListNominationViolation
    , facts.listRegistrationDocumentsMissing
    , facts.remainingDefectiveListDocuments
    , facts.listMandatoryInformationMissing
    , facts.referendumAppointmentDocumentsMissing
    , facts.forbiddenLocationSignaturesAboveFivePercent
    , facts.invalidOrUnreliableSampleAtLeastFivePercentWhen200Required
    , facts.insufficientValidSignatures
    , facts.mandatoryPartyOrReferendumFundNotCreated
    , facts.outsideFundMoneyAboveFivePercentOfCeiling
    , facts.spendingAboveCeilingByMoreThanFivePercent
    , facts.excludedCandidatesAboveApplicableListThreshold
    , facts.courtFoundCampaignRestrictionViolation
    , facts.repeatedOfficialPositionAdvantageByAuthorizedActors
    , facts.regionalCandidateGroupsBelowLegalMinimum
    , facts.courtFoundVoterBribery
    ]

structure Article38ListCandidateRemovalGrounds where
  candidateLacksPassiveRight : Option Bool
  convictionInformationConcealed : Option Bool
  courtFoundCampaignRestrictionViolation : Option Bool
  violationOfArticle33Paragraph33 : Option Bool
  violationOfArticle33Paragraph34 : Option Bool
  repeatedOfficialPositionAdvantage : Option Bool
  incompatibleOtherListOrDistrictRegistration : Option Bool
  membershipInAnotherPartyWhereProhibited : Option Bool
  requiredRegistrationDocumentsMissing : Option Bool
  remainingDefectiveDocumentsAtCutoff : Option Bool
  candidateMandatoryInformationMissingAtCutoff : Option Bool
  deriving Repr

def article38ListCandidateRemovalGroundsAssessment
    (facts : Article38ListCandidateRemovalGrounds) : Assessment :=
  anyGround
    [ facts.candidateLacksPassiveRight
    , facts.convictionInformationConcealed
    , facts.courtFoundCampaignRestrictionViolation
    , facts.violationOfArticle33Paragraph33
    , facts.violationOfArticle33Paragraph34
    , facts.repeatedOfficialPositionAdvantage
    , facts.incompatibleOtherListOrDistrictRegistration
    , facts.membershipInAnotherPartyWhereProhibited
    , facts.requiredRegistrationDocumentsMissing
    , facts.remainingDefectiveDocumentsAtCutoff
    , facts.candidateMandatoryInformationMissingAtCutoff
    ]

theorem article38_paragraphs_25_and_26_separate_list_refusal_and_candidate_removal :
    article38ListOrReferendumRefusalGroundsAssessment
      { partyListNominationViolation := some false
        listRegistrationDocumentsMissing := some false
        remainingDefectiveListDocuments := some false
        listMandatoryInformationMissing := some false
        referendumAppointmentDocumentsMissing := some false
        forbiddenLocationSignaturesAboveFivePercent := some false
        invalidOrUnreliableSampleAtLeastFivePercentWhen200Required := some false
        insufficientValidSignatures := some false
        mandatoryPartyOrReferendumFundNotCreated := some false
        outsideFundMoneyAboveFivePercentOfCeiling := some false
        spendingAboveCeilingByMoreThanFivePercent := some false
        excludedCandidatesAboveApplicableListThreshold := some false
        courtFoundCampaignRestrictionViolation := some false
        repeatedOfficialPositionAdvantageByAuthorizedActors := some false
        regionalCandidateGroupsBelowLegalMinimum := some false
        courtFoundVoterBribery := some false } = .violated ∧
    article38ListOrReferendumRefusalGroundsAssessment
      { partyListNominationViolation := some false
        listRegistrationDocumentsMissing := some false
        remainingDefectiveListDocuments := some false
        listMandatoryInformationMissing := some false
        referendumAppointmentDocumentsMissing := some false
        forbiddenLocationSignaturesAboveFivePercent := some false
        invalidOrUnreliableSampleAtLeastFivePercentWhen200Required := some false
        insufficientValidSignatures := some false
        mandatoryPartyOrReferendumFundNotCreated := some false
        outsideFundMoneyAboveFivePercentOfCeiling := some false
        spendingAboveCeilingByMoreThanFivePercent := some false
        excludedCandidatesAboveApplicableListThreshold := some false
        courtFoundCampaignRestrictionViolation := some false
        repeatedOfficialPositionAdvantageByAuthorizedActors := some false
        regionalCandidateGroupsBelowLegalMinimum := some false
        courtFoundVoterBribery := some true } = .satisfied ∧
    article38ListCandidateRemovalGroundsAssessment
      { candidateLacksPassiveRight := some false
        convictionInformationConcealed := some false
        courtFoundCampaignRestrictionViolation := some false
        violationOfArticle33Paragraph33 := some false
        violationOfArticle33Paragraph34 := some false
        repeatedOfficialPositionAdvantage := some false
        incompatibleOtherListOrDistrictRegistration := some false
        membershipInAnotherPartyWhereProhibited := some false
        requiredRegistrationDocumentsMissing := some false
        remainingDefectiveDocumentsAtCutoff := some false
        candidateMandatoryInformationMissingAtCutoff := some false } = .violated := by
  decide

/-! Paragraph 27 makes the grounds in paragraphs 24-26 exhaustive. A
commission cannot add a discretionary ground to this closed statutory set. -/

def article38RefusalGroundIsInStatutoryList
    (groundIsOneOfParagraphs24To26Grounds : Option Bool) : Assessment :=
  assessmentOf groundIsOneOfParagraphs24To26Grounds

theorem article38_paragraph_27_refusal_and_removal_lists_are_exhaustive :
    article38RefusalGroundIsInStatutoryList (some true) = .satisfied ∧
    article38RefusalGroundIsInStatutoryList (some false) = .violated ∧
    article38RefusalGroundIsInStatutoryList none = .unresolved := by
  decide

/-! Paragraphs 28-29: the same referendum question cannot be re-proposed
for two years after a refusal; a rejected candidate or list may be
renominated at the same election if the statutory procedure and deadlines
are observed. -/

def article38RepeatReferendumInitiativeAssessment
    (priorRefusal : Option Bool)
    (sameMeaningOrContentQuestion : Option Bool)
    (withinTwoYearPeriod : Option Bool) : Assessment :=
  match priorRefusal, sameMeaningOrContentQuestion, withinTwoYearPeriod with
  | some false, _, _ => .satisfied
  | some true, some false, _ => .satisfied
  | some true, some true, some true => .violated
  | some true, some true, some false => .satisfied
  | _, _, _ => .unresolved

def article38RenominationAfterRefusalAssessment
    (priorRegistrationRefusal : Option Bool)
    (sameElection : Option Bool)
    (statutoryNominationProcedureAndDeadlinesMet : Option Bool) : Assessment :=
  match priorRegistrationRefusal, sameElection with
  | some false, _ => .notApplicable
  | some true, some false => .notApplicable
  | some true, some true => assessmentOf statutoryNominationProcedureAndDeadlinesMet
  | _, _ => .unresolved

theorem article38_paragraphs_28_and_29_repeat_and_renomination_rules :
    article38RepeatReferendumInitiativeAssessment (some true) (some true) (some true) = .violated ∧
    article38RepeatReferendumInitiativeAssessment (some true) (some true) (some false) = .satisfied ∧
    article38RepeatReferendumInitiativeAssessment (some true) (some false) (some true) = .satisfied ∧
    article38RenominationAfterRefusalAssessment (some true) (some true) (some true) = .satisfied ∧
    article38RenominationAfterRefusalAssessment (some true) (some true) (some false) = .violated := by
  decide

/-! Paragraphs 30-32: withdrawal of candidates, replacement or withdrawal
of a regional-head senator nominee, party withdrawal of its candidate/list,
and the prohibition on adding new list members or moving names except to
reflect a departure. -/

inductive Article38CandidateNominationMode where
  | listCandidate
  | directlyNominatedCandidate
  deriving BEq, DecidableEq, Repr

structure Article38CandidateWithdrawalCase where
  mode : Article38CandidateNominationMode
  daysBeforeFirstVotingDay : Option Nat
  unavoidableCircumstances : Option Bool
  writtenStatementSubmitted : Option Bool
  withdrawalStatementRevoked : Option Bool
  deriving Repr

def article38CandidateWithdrawalAssessment
    (facts : Article38CandidateWithdrawalCase) : Assessment :=
  match facts.daysBeforeFirstVotingDay, facts.unavoidableCircumstances with
  | some days, some forced =>
      let limit :=
        if forced then 1
        else
          match facts.mode with
          | .listCandidate => 15
          | .directlyNominatedCandidate => 5
      allRequired
        [ some (limit ≤ days)
        , facts.writtenStatementSubmitted
        , Option.map not facts.withdrawalStatementRevoked
        ]
  | _, _ => .unresolved

def article38SenatorNomineeReplacementAssessment
    (senatorNomineeWithdrewAtLeastFifteenDaysBeforeVote : Option Bool)
    (replacementSubmittedWithinTwoDays : Option Bool)
    (requiredSupportingDocumentsSubmitted : Option Bool) : Assessment :=
  allRequired
    [ senatorNomineeWithdrewAtLeastFifteenDaysBeforeVote
    , replacementSubmittedWithinTwoDays
    , requiredSupportingDocumentsSubmitted
    ]

def article38SenatorNomineeForcedWithdrawalAssessment
    (unavoidableCircumstances : Option Bool)
    (withdrawalSubmittedAtLeastOneDayBeforeVote : Option Bool)
    (writtenStatementSubmitted : Option Bool) : Assessment :=
  allRequired
    [ unavoidableCircumstances
    , withdrawalSubmittedAtLeastOneDayBeforeVote
    , writtenStatementSubmitted
    ]

def article38PartyWithdrawalAssessment
    (decisionMadeByAuthorizedNominatingBody : Option Bool)
    (daysBeforeFirstVotingDay : Option Nat)
    (candidateOrListRegistered : Option Bool)
    (registrationAnnulledWhenNecessary : Option Bool) : Assessment :=
  allRequired
    [ decisionMadeByAuthorizedNominatingBody
    , Option.map (fun days => 5 ≤ days) daysBeforeFirstVotingDay
    , match candidateOrListRegistered with
      | some false => some true
      | some true => registrationAnnulledWhenNecessary
      | none => none
    ]

structure Article38ListMutationCase where
  singleDistrictWithdrawalDaysBeforeVote : Option Nat
  listExclusionDaysBeforeVote : Option Nat
  addingNewCandidate : Option Bool
  rearrangementUnrelatedToCandidateDeparture : Option Bool
  deriving Repr

def article38ListMutationAssessment
    (facts : Article38ListMutationCase) : Assessment :=
  allRequired
    [ Option.map (fun days => 5 ≤ days) facts.singleDistrictWithdrawalDaysBeforeVote
    , Option.map (fun days => 15 ≤ days) facts.listExclusionDaysBeforeVote
    , Option.map not facts.addingNewCandidate
    , Option.map not facts.rearrangementUnrelatedToCandidateDeparture
    ]

theorem article38_paragraphs_30_to_32_withdrawals_and_list_integrity :
    article38CandidateWithdrawalAssessment
      { mode := .listCandidate
        daysBeforeFirstVotingDay := some 15
        unavoidableCircumstances := some false
        writtenStatementSubmitted := some true
        withdrawalStatementRevoked := some false } = .satisfied ∧
    article38CandidateWithdrawalAssessment
      { mode := .directlyNominatedCandidate
        daysBeforeFirstVotingDay := some 4
        unavoidableCircumstances := some false
        writtenStatementSubmitted := some true
        withdrawalStatementRevoked := some false } = .violated ∧
    article38CandidateWithdrawalAssessment
      { mode := .directlyNominatedCandidate
        daysBeforeFirstVotingDay := some 1
        unavoidableCircumstances := some true
        writtenStatementSubmitted := some true
        withdrawalStatementRevoked := some false } = .satisfied ∧
    article38SenatorNomineeReplacementAssessment (some true) (some true) (some true) = .satisfied ∧
    article38SenatorNomineeForcedWithdrawalAssessment (some true) (some true) (some true) = .satisfied ∧
    article38PartyWithdrawalAssessment (some true) (some 5) (some true) (some true) = .satisfied ∧
    article38ListMutationAssessment
      { singleDistrictWithdrawalDaysBeforeVote := some 5
        listExclusionDaysBeforeVote := some 15
        addingNewCandidate := some false
        rearrangementUnrelatedToCandidateDeparture := some false } = .satisfied ∧
    article38ListMutationAssessment
      { singleDistrictWithdrawalDaysBeforeVote := some 5
        listExclusionDaysBeforeVote := some 15
        addingNewCandidate := some true
        rearrangementUnrelatedToCandidateDeparture := some false } = .violated := by
  decide

/-! Paragraphs 33-35: additional nomination may delay voting for no more
than three calendar months if competition falls below the stated statutory
level. A single-candidate vote is permitted only in the listed election
types; the candidate needs at least half of all participating voters. -/

structure Article38AdditionalNominationCase where
  statutoryCompetitionDeficitExists : Option Bool
  votePostponedForAdditionalNomination : Option Bool
  postponementWithinThreeCalendarMonths : Option Bool
  deriving Repr

def article38AdditionalNominationAssessment
    (facts : Article38AdditionalNominationCase) : Assessment :=
  match facts.statutoryCompetitionDeficitExists with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.votePostponedForAdditionalNomination
        , facts.postponementWithinThreeCalendarMonths
        ]
  | none => .unresolved

def article38SingleCandidateElectionThreshold
    (votesForCandidate votesCast : Nat) : Bool :=
  2 * votesForCandidate ≥ votesCast

def article38SingleCandidateVoteApplicabilityAssessment
    (repeatVotingOrLawfulMunicipalException : Option Bool)
    (votesForCandidate votesCast : Option Nat) : Assessment :=
  match repeatVotingOrLawfulMunicipalException, votesForCandidate, votesCast with
  | some false, _, _ => .notApplicable
  | some true, some votes, some total =>
      assessmentOf (some (article38SingleCandidateElectionThreshold votes total))
  | _, _, _ => .unresolved

theorem article38_paragraphs_33_to_35_additional_nomination_and_single_candidate_vote :
    article38AdditionalNominationAssessment
      { statutoryCompetitionDeficitExists := some true
        votePostponedForAdditionalNomination := some true
        postponementWithinThreeCalendarMonths := some true } = .satisfied ∧
    article38AdditionalNominationAssessment
      { statutoryCompetitionDeficitExists := some true
        votePostponedForAdditionalNomination := some true
        postponementWithinThreeCalendarMonths := some false } = .violated ∧
    article38SingleCandidateVoteApplicabilityAssessment (some true) (some 50) (some 100) = .satisfied ∧
    article38SingleCandidateVoteApplicabilityAssessment (some true) (some 49) (some 100) = .violated ∧
    article38SingleCandidateVoteApplicabilityAssessment (some false) (some 100) (some 100) = .notApplicable := by
  decide

/-! Paragraphs 34 and 36-37: reimbursement applies only when extra
nomination costs are caused by the statutory non-forced withdrawal or
cancellation circumstances. The forced-circumstance definitions preserve
separate thresholds for federal versus regional or municipal party lists. -/

def article38ElectionCommissionCostReimbursementAssessment
    (additionalNominationRequired : Option Bool)
    (causedByUnforcedWithdrawalOrSpecifiedCancellation : Option Bool)
    (commissionCostsIncurred : Option Bool)
    (responsibleCandidateOrAssociationIdentified : Option Bool) : Assessment :=
  match additionalNominationRequired with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ causedByUnforcedWithdrawalOrSpecifiedCancellation
        , commissionCostsIncurred
        , responsibleCandidateOrAssociationIdentified
        ]
  | none => .unresolved

inductive Article38ListElectionLevel where
  | federal
  | subjectOrMunicipal
  deriving BEq, DecidableEq, Repr

def article38ListUnforcedDepartureThresholdExceeded
    (level : Article38ListElectionLevel)
    (departedCandidates totalCandidates : Nat) : Bool :=
  totalCandidates > 0 &&
    match level with
    | .federal => 4 * departedCandidates > totalCandidates
    | .subjectOrMunicipal => 2 * departedCandidates > totalCandidates

def article38CandidateForceMajeureAssessment
    (judicialCapacityRestriction : Option Bool)
    (seriousIllnessOrPersistentHealthDisorder : Option Bool)
    (closeRelativeSeriousIllnessOrPersistentHealthDisorder : Option Bool)
    (regionalOrMunicipalLawAddsPublicAppointment : Option Bool)
    (candidateAppointedToCorrespondingPublicOffice : Option Bool) : Assessment :=
  match anyGround
      [ judicialCapacityRestriction
      , seriousIllnessOrPersistentHealthDisorder
      , closeRelativeSeriousIllnessOrPersistentHealthDisorder
      ] with
  | .satisfied => .satisfied
  | .unresolved => .unresolved
  | .violated =>
      match regionalOrMunicipalLawAddsPublicAppointment,
            candidateAppointedToCorrespondingPublicOffice with
      | some false, _ => .violated
      | some true, some true => .satisfied
      | some true, some false => .violated
      | _, _ => .unresolved
  | .notApplicable => .unresolved

def article38SenatorNomineeForceMajeureAssessment
    (death : Option Bool)
    (judicialCapacityRestriction : Option Bool)
    (statutorySenatorRestrictionArisen : Option Bool) : Assessment :=
  anyGround
    [ death
    , judicialCapacityRestriction
    , statutorySenatorRestrictionArisen
    ]

theorem article38_paragraphs_34_and_36_to_37_costs_and_forced_circumstances :
    article38ElectionCommissionCostReimbursementAssessment (some true) (some true) (some true) (some true) = .satisfied ∧
    article38ElectionCommissionCostReimbursementAssessment (some true) (some false) (some true) (some true) = .violated ∧
    article38ListUnforcedDepartureThresholdExceeded .federal 26 100 = true ∧
    article38ListUnforcedDepartureThresholdExceeded .federal 25 100 = false ∧
    article38ListUnforcedDepartureThresholdExceeded .subjectOrMunicipal 51 100 = true ∧
    article38ListUnforcedDepartureThresholdExceeded .subjectOrMunicipal 50 100 = false ∧
    article38SenatorNomineeForceMajeureAssessment (some true) (some false) (some false) = .satisfied ∧
    article38SenatorNomineeForceMajeureAssessment (some false) (some false) (some true) = .satisfied ∧
    article38SenatorNomineeForceMajeureAssessment (some false) (some false) (some false) = .violated := by
  decide

/-! Paragraph 38: when a registered candidate acquires a conviction, the
candidate must send written information to the registering commission by
18:00 local time on the following day. An authorized representative may
also file it. -/

def article38PostRegistrationConvictionDisclosureAssessment
    (newConvictionAppeared : Option Bool)
    (submittedOnFollowingDay : Option Bool)
    (submittedAtLocalMinute : Option Nat)
    (submittedByCandidateOrAuthorizedRepresentative : Option Bool) : Assessment :=
  match newConvictionAppeared with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ submittedOnFollowingDay
        , Option.map (fun minute => minute ≤ 18 * 60) submittedAtLocalMinute
        , submittedByCandidateOrAuthorizedRepresentative
        ]
  | none => .unresolved

theorem article38_paragraph_38_registered_candidate_conviction_notice_deadline :
    article38PostRegistrationConvictionDisclosureAssessment
      (some true) (some true) (some 1080) (some true) = .satisfied ∧
    article38PostRegistrationConvictionDisclosureAssessment
      (some true) (some true) (some 1081) (some true) = .violated ∧
    article38PostRegistrationConvictionDisclosureAssessment
      (some false) none none none = .notApplicable ∧
    article38PostRegistrationConvictionDisclosureAssessment
      none (some true) (some 1000) (some true) = .unresolved := by
  decide

end RFElectionLaw.Article38Semantics
