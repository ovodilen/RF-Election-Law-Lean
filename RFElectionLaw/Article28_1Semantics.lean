import RFElectionLaw.Article28_1
import RFElectionLaw.Semantics.Assessment

/-!
Clause-level executable semantics for Article 28.1 of Federal Law No. 67-FZ.

Each of the nine structural paragraphs has a stable semantic address. Facts
that depend on an appeal file, commission records, CEC procedures or dates are
explicit inputs. Missing evidence remains unresolved and is not treated as
negative evidence.

Current-text cross-check: ConsultantPlus, edition dated 26 July 2026,
Article 28.1:
https://www.consultant.ru/document/cons_doc_LAW_37119/761609e395642ec20effff1a58d8af8988b3fe11/

The source export in the repository is a user-provided HTTP copy without
TLS authentication. This module does not authenticate that copy or advance
data/coverage.json.
FZ 115-FZ, Article 6(6), cross-act deadline:
https://www.consultant.ru/document/cons_doc_LAW_505824/46b4b351a6eb6bf3c553d41eb663011c2cb38810/
-/

namespace RFElectionLaw.Article28_1Semantics

open RFElectionLaw.Semantics

abbrev Assessment := RFElectionLaw.Semantics.Assessment

/-- Stable semantic addresses for all nine structural paragraphs. -/
inductive Article28_1Provision where
  | p1 | p2 | p3 | p4 | p5 | p6 | p7 | p8 | p9
  deriving BEq, DecidableEq, Repr

def provisionId : Article28_1Provision → String
  | .p1 => "article-28.1/paragraph-1"
  | .p2 => "article-28.1/paragraph-2"
  | .p3 => "article-28.1/paragraph-3"
  | .p4 => "article-28.1/paragraph-4"
  | .p5 => "article-28.1/paragraph-5"
  | .p6 => "article-28.1/paragraph-6"
  | .p7 => "article-28.1/paragraph-7"
  | .p8 => "article-28.1/paragraph-8"
  | .p9 => "article-28.1/paragraph-9"

def semanticProvisionInventory : List Article28_1Provision :=
  [.p1, .p2, .p3, .p4, .p5, .p6, .p7, .p8, .p9]

def semanticProvisionIds : List String :=
  semanticProvisionInventory.map provisionId

theorem article28_1_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article28_1Coverage.expectedProvisionIds := by
  decide

theorem article28_1_structural_coverage_is_valid :
    RFElectionLaw.article28_1Coverage.valid = true := by
  decide

/-- Combine independent duties while preserving the not-applicable result. -/
def combineIndependentAssessments (left right : Assessment) : Assessment :=
  match left, right with
  | .notApplicable, result => result
  | result, .notApplicable => result
  | _, _ =>
      allRequired
        [ assessmentAsRequiredFact left
        , assessmentAsRequiredFact right
        ]

/-! Paragraph 1: a commission considers an appeal within its statutory
competence and under the procedure established by Federal Law No. 67-FZ. -/

structure Paragraph1Case where
  appealReceived : Option Bool
  handlingWithinCompetenceOrProperlyReferred : Option Bool
  handlingFollowsThisFederalLaw : Option Bool
  deriving Repr

def article28_1Paragraph1Assessment (caseData : Paragraph1Case) : Assessment :=
  conditionalDuty caseData.appealReceived
    (andFact caseData.handlingWithinCompetenceOrProperlyReferred
      caseData.handlingFollowsThisFederalLaw)

theorem article28_1_p1_no_appeal_creates_no_handling_duty :
    article28_1Paragraph1Assessment
      { appealReceived := some false
        handlingWithinCompetenceOrProperlyReferred := none
        handlingFollowsThisFederalLaw := none } = .notApplicable := by
  rfl

theorem article28_1_p1_unknown_competence_stays_unresolved :
    article28_1Paragraph1Assessment
      { appealReceived := some true
        handlingWithinCompetenceOrProperlyReferred := none
        handlingFollowsThisFederalLaw := some true } = .unresolved := by
  rfl

theorem article28_1_p1_known_failure_to_respect_competence_is_violated :
    article28_1Paragraph1Assessment
      { appealReceived := some true
        handlingWithinCompetenceOrProperlyReferred := some false
        handlingFollowsThisFederalLaw := some true } = .violated := by
  rfl

/-! Paragraph 2: written submission is available to every commission.
Electronic submission to the CEC and subject commissions uses their official
websites and the prescribed identity/authentication route. The ConsultantPlus
transitional note is represented explicitly: until the capability exists,
authentication is not required. Other commissions and their electronic
submission methods must be designated/defined by the CEC. -/

inductive Article28_1CommissionKind where
  | centralElectionCommission
  | subjectElectionCommission
  | otherCommission
  deriving BEq, DecidableEq, Repr

inductive Article28_1SubmissionForm where
  | written
  | electronic
  deriving BEq, DecidableEq, Repr

structure Paragraph2Case where
  commissionKind : Option Article28_1CommissionKind
  submissionForm : Option Article28_1SubmissionForm
  sentThroughOfficialCommissionWebsite : Option Bool
  identityAuthenticationCapabilityAvailable : Option Bool
  identityAndAuthenticationCompletedThroughPermittedSystem : Option Bool
  commissionDesignatedByCecForElectronicAppeals : Option Bool
  electronicMethodAndProcessingFollowCecProcedure : Option Bool
  deriving Repr

def article28_1ElectronicAuthenticationAssessment
    (caseData : Paragraph2Case) : Option Bool :=
  match caseData.identityAuthenticationCapabilityAvailable with
  | some true => caseData.identityAndAuthenticationCompletedThroughPermittedSystem
  | some false => some true
  | none => none

def article28_1Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  match caseData.submissionForm with
  | none => .unresolved
  | some .written => .satisfied
  | some .electronic =>
      match caseData.commissionKind with
      | none => .unresolved
      | some .centralElectionCommission | some .subjectElectionCommission =>
          allRequired
            [ caseData.sentThroughOfficialCommissionWebsite
            , article28_1ElectronicAuthenticationAssessment caseData
            ]
      | some .otherCommission =>
          allRequired
            [ caseData.commissionDesignatedByCecForElectronicAppeals
            , caseData.electronicMethodAndProcessingFollowCecProcedure
            ]

theorem article28_1_p2_written_submission_is_available_to_every_commission :
    article28_1Paragraph2Assessment
      { commissionKind := none
        submissionForm := some .written
        sentThroughOfficialCommissionWebsite := none
        identityAuthenticationCapabilityAvailable := none
        identityAndAuthenticationCompletedThroughPermittedSystem := none
        commissionDesignatedByCecForElectronicAppeals := none
        electronicMethodAndProcessingFollowCecProcedure := none } = .satisfied := by
  rfl

theorem article28_1_p2_cec_electronic_submission_requires_official_website :
    article28_1Paragraph2Assessment
      { commissionKind := some .centralElectionCommission
        submissionForm := some .electronic
        sentThroughOfficialCommissionWebsite := some false
        identityAuthenticationCapabilityAvailable := some false
        identityAndAuthenticationCompletedThroughPermittedSystem := some false
        commissionDesignatedByCecForElectronicAppeals := none
        electronicMethodAndProcessingFollowCecProcedure := none } = .violated := by
  rfl

theorem article28_1_p2_authentication_is_required_when_capability_exists :
    article28_1Paragraph2Assessment
      { commissionKind := some .subjectElectionCommission
        submissionForm := some .electronic
        sentThroughOfficialCommissionWebsite := some true
        identityAuthenticationCapabilityAvailable := some true
        identityAndAuthenticationCompletedThroughPermittedSystem := some false
        commissionDesignatedByCecForElectronicAppeals := none
        electronicMethodAndProcessingFollowCecProcedure := none } = .violated := by
  rfl

theorem article28_1_p2_transitional_no_capability_does_not_require_authentication :
    article28_1Paragraph2Assessment
      { commissionKind := some .centralElectionCommission
        submissionForm := some .electronic
        sentThroughOfficialCommissionWebsite := some true
        identityAuthenticationCapabilityAvailable := some false
        identityAndAuthenticationCompletedThroughPermittedSystem := some false
        commissionDesignatedByCecForElectronicAppeals := none
        electronicMethodAndProcessingFollowCecProcedure := none } = .satisfied := by
  rfl

theorem article28_1_p2_unknown_authentication_capability_stays_unresolved :
    article28_1Paragraph2Assessment
      { commissionKind := some .centralElectionCommission
        submissionForm := some .electronic
        sentThroughOfficialCommissionWebsite := some true
        identityAuthenticationCapabilityAvailable := none
        identityAndAuthenticationCompletedThroughPermittedSystem := some true
        commissionDesignatedByCecForElectronicAppeals := none
        electronicMethodAndProcessingFollowCecProcedure := none } = .unresolved := by
  rfl

theorem article28_1_p2_other_commission_needs_cec_designation_and_procedure :
    article28_1Paragraph2Assessment
      { commissionKind := some .otherCommission
        submissionForm := some .electronic
        sentThroughOfficialCommissionWebsite := none
        identityAuthenticationCapabilityAvailable := none
        identityAndAuthenticationCompletedThroughPermittedSystem := none
        commissionDesignatedByCecForElectronicAppeals := some true
        electronicMethodAndProcessingFollowCecProcedure := some false } = .violated := by
  rfl

/-! Paragraph 3: the applicant's name (or non-natural-person name) is
mandatory. Paper submissions also require a reply postal address, signature
by the applicant or an authorized representative, and signing date.
Electronic submissions require a reply email address. A patronymic is
required only where the applicant has one. -/

inductive Article28_1ApplicantKind where
  | naturalPerson
  | nonNaturalPerson
  deriving BEq, DecidableEq, Repr

inductive Article28_1SubmissionMedium where
  | paper
  | electronic
  deriving BEq, DecidableEq, Repr

structure Paragraph3Case where
  applicantKind : Option Article28_1ApplicantKind
  submissionMedium : Option Article28_1SubmissionMedium
  surnameProvided : Option Bool
  givenNameProvided : Option Bool
  applicantHasPatronymic : Option Bool
  patronymicProvided : Option Bool
  organizationNameProvided : Option Bool
  replyPostalAddressProvided : Option Bool
  signedByApplicantOrAuthorizedRepresentative : Option Bool
  signingDateProvided : Option Bool
  replyEmailAddressProvided : Option Bool
  deriving Repr

def article28_1ApplicantIdentityComplete (caseData : Paragraph3Case) : Option Bool :=
  match caseData.applicantKind with
  | none => none
  | some .naturalPerson =>
      andFacts
        [ caseData.surnameProvided
        , caseData.givenNameProvided
        , orFact (negateFact caseData.applicantHasPatronymic)
            caseData.patronymicProvided
        ]
  | some .nonNaturalPerson => caseData.organizationNameProvided

def article28_1FormatRequirementsComplete (caseData : Paragraph3Case) : Option Bool :=
  match caseData.submissionMedium with
  | none => none
  | some .paper =>
      andFacts
        [ caseData.replyPostalAddressProvided
        , caseData.signedByApplicantOrAuthorizedRepresentative
        , caseData.signingDateProvided
        ]
  | some .electronic => caseData.replyEmailAddressProvided

def article28_1Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  allRequired
    [ article28_1ApplicantIdentityComplete caseData
    , article28_1FormatRequirementsComplete caseData
    ]

theorem article28_1_p3_patronymic_is_optional_when_absent :
    article28_1Paragraph3Assessment
      { applicantKind := some .naturalPerson
        submissionMedium := some .paper
        surnameProvided := some true
        givenNameProvided := some true
        applicantHasPatronymic := some false
        patronymicProvided := some false
        organizationNameProvided := none
        replyPostalAddressProvided := some true
        signedByApplicantOrAuthorizedRepresentative := some true
        signingDateProvided := some true
        replyEmailAddressProvided := none } = .satisfied := by
  rfl

theorem article28_1_p3_patronymic_is_required_when_present :
    article28_1Paragraph3Assessment
      { applicantKind := some .naturalPerson
        submissionMedium := some .paper
        surnameProvided := some true
        givenNameProvided := some true
        applicantHasPatronymic := some true
        patronymicProvided := some false
        organizationNameProvided := none
        replyPostalAddressProvided := some true
        signedByApplicantOrAuthorizedRepresentative := some true
        signingDateProvided := some true
        replyEmailAddressProvided := none } = .violated := by
  rfl

theorem article28_1_p3_non_natural_person_uses_organization_name :
    article28_1Paragraph3Assessment
      { applicantKind := some .nonNaturalPerson
        submissionMedium := some .electronic
        surnameProvided := none
        givenNameProvided := none
        applicantHasPatronymic := none
        patronymicProvided := none
        organizationNameProvided := some true
        replyPostalAddressProvided := none
        signedByApplicantOrAuthorizedRepresentative := none
        signingDateProvided := none
        replyEmailAddressProvided := some true } = .satisfied := by
  rfl

theorem article28_1_p3_unknown_applicant_kind_stays_unresolved :
    article28_1Paragraph3Assessment
      { applicantKind := none
        submissionMedium := some .electronic
        surnameProvided := none
        givenNameProvided := none
        applicantHasPatronymic := none
        patronymicProvided := none
        organizationNameProvided := none
        replyPostalAddressProvided := none
        signedByApplicantOrAuthorizedRepresentative := none
        signingDateProvided := none
        replyEmailAddressProvided := some true } = .unresolved := by
  rfl

/-! Paragraph 4: a question outside the receiving commission's competence is
forwarded with simultaneous notice. Five days apply to an appeal related to
the relevant campaign and received before that commission establishes its
voting totals/election or referendum results; seven days apply in other
periods or to an appeal unrelated to that campaign. If the deadline has not
yet expired and forwarding has not yet occurred, the result stays unresolved. -/

structure Paragraph4Case where
  appealReceived : Option Bool
  relatedToRelevantCampaign : Option Bool
  receivedBeforeCommissionEstablishedResults : Option Bool
  questionOutsideCommissionCompetence : Option Bool
  daysElapsedAfterReceiptDay : Option Nat
  forwardedToCompetentRecipient : Option Bool
  applicantNotifiedSimultaneously : Option Bool
  deriving Repr

def article28_1ForwardingAssessment
    (daysElapsed : Option Nat)
    (forwarded : Option Bool)
    (notified : Option Bool)
    (limit : Nat) : Assessment :=
  match daysElapsed, forwarded with
  | some days, some true =>
      allRequired [some (decide (days ≤ limit)), notified]
  | some days, some false =>
      if days ≤ limit then .unresolved else .violated
  | _, _ => .unresolved

def article28_1Paragraph4Assessment (caseData : Paragraph4Case) : Assessment :=
  match caseData.appealReceived, caseData.questionOutsideCommissionCompetence with
  | some false, _ | _, some false => .notApplicable
  | some true, some true =>
      match andFact caseData.relatedToRelevantCampaign
          caseData.receivedBeforeCommissionEstablishedResults with
      | some true =>
          article28_1ForwardingAssessment caseData.daysElapsedAfterReceiptDay
            caseData.forwardedToCompetentRecipient
            caseData.applicantNotifiedSimultaneously 5
      | some false =>
          article28_1ForwardingAssessment caseData.daysElapsedAfterReceiptDay
            caseData.forwardedToCompetentRecipient
            caseData.applicantNotifiedSimultaneously 7
      | none => .unresolved
  | _, _ => .unresolved

theorem article28_1_p4_campaign_pre_result_referral_uses_five_days :
    article28_1Paragraph4Assessment
      { appealReceived := some true
        relatedToRelevantCampaign := some true
        receivedBeforeCommissionEstablishedResults := some true
        questionOutsideCommissionCompetence := some true
        daysElapsedAfterReceiptDay := some 5
        forwardedToCompetentRecipient := some true
        applicantNotifiedSimultaneously := some true } = .satisfied := by
  rfl

theorem article28_1_p4_sixth_day_campaign_referral_is_late :
    article28_1Paragraph4Assessment
      { appealReceived := some true
        relatedToRelevantCampaign := some true
        receivedBeforeCommissionEstablishedResults := some true
        questionOutsideCommissionCompetence := some true
        daysElapsedAfterReceiptDay := some 6
        forwardedToCompetentRecipient := some true
        applicantNotifiedSimultaneously := some true } = .violated := by
  rfl

theorem article28_1_p4_other_period_referral_uses_seven_days :
    article28_1Paragraph4Assessment
      { appealReceived := some true
        relatedToRelevantCampaign := some true
        receivedBeforeCommissionEstablishedResults := some false
        questionOutsideCommissionCompetence := some true
        daysElapsedAfterReceiptDay := some 7
        forwardedToCompetentRecipient := some true
        applicantNotifiedSimultaneously := some true } = .satisfied := by
  rfl

theorem article28_1_p4_unrelated_appeal_uses_seven_days :
    article28_1Paragraph4Assessment
      { appealReceived := some true
        relatedToRelevantCampaign := some false
        receivedBeforeCommissionEstablishedResults := none
        questionOutsideCommissionCompetence := some true
        daysElapsedAfterReceiptDay := some 7
        forwardedToCompetentRecipient := some true
        applicantNotifiedSimultaneously := some true } = .satisfied := by
  rfl

theorem article28_1_p4_missing_simultaneous_notice_is_violated :
    article28_1Paragraph4Assessment
      { appealReceived := some true
        relatedToRelevantCampaign := some true
        receivedBeforeCommissionEstablishedResults := some true
        questionOutsideCommissionCompetence := some true
        daysElapsedAfterReceiptDay := some 2
        forwardedToCompetentRecipient := some true
        applicantNotifiedSimultaneously := some false } = .violated := by
  rfl

theorem article28_1_p4_non_competence_is_not_assumed :
    article28_1Paragraph4Assessment
      { appealReceived := some true
        relatedToRelevantCampaign := some true
        receivedBeforeCommissionEstablishedResults := some true
        questionOutsideCommissionCompetence := none
        daysElapsedAfterReceiptDay := none
        forwardedToCompetentRecipient := none
        applicantNotifiedSimultaneously := none } = .unresolved := by
  rfl

theorem article28_1_p4_no_referral_due_while_deadline_is_open :
    article28_1ForwardingAssessment (some 4) (some false) (some false) 5 =
      .unresolved := by
  rfl

/-! Paragraph 5: the 30-day term applies to the two statutory classes:
non-electoral-rights matters received during the relevant campaign, and
appeals received outside the campaign or after the commission has established
the relevant voting totals/results. Exceptional extension is limited to
30 days, granted by an authorized commission official, and notified. -/

structure Paragraph5Case where
  appealReceived : Option Bool
  connectedWithElectoralOrReferendumRights : Option Bool
  receivedDuringRelevantCampaign : Option Bool
  receivedAfterCommissionEstablishedResults : Option Bool
  daysElapsedAfterReceiptDay : Option Nat
  considerationCompleted : Option Bool
  extensionGranted : Option Bool
  exceptionalCircumstances : Option Bool
  extensionGrantedByAuthorizedOfficial : Option Bool
  extensionDays : Option Nat
  applicantNotifiedOfExtension : Option Bool
  deriving Repr

def article28_1Paragraph5Trigger (caseData : Paragraph5Case) : Option Bool :=
  orFacts
    [ andFact (negateFact caseData.connectedWithElectoralOrReferendumRights)
        caseData.receivedDuringRelevantCampaign
    , negateFact caseData.receivedDuringRelevantCampaign
    , caseData.receivedAfterCommissionEstablishedResults
    ]

def article28_1Paragraph5ExtensionAssessment (caseData : Paragraph5Case) : Assessment :=
  match caseData.extensionGranted with
  | none => .unresolved
  | some false => .notApplicable
  | some true =>
      allRequired
        [ caseData.exceptionalCircumstances
        , caseData.extensionGrantedByAuthorizedOfficial
        , caseData.extensionDays.map (fun extension => decide (extension ≤ 30))
        , caseData.applicantNotifiedOfExtension
        ]

def article28_1Paragraph5MaximumDays (caseData : Paragraph5Case) : Option Nat :=
  match caseData.extensionGranted, caseData.extensionDays with
  | some false, _ => some 30
  | some true, some extension =>
      if extension ≤ 30 then some (30 + extension) else some 30
  | _, _ => none

def article28_1Paragraph5DeadlineAssessment (caseData : Paragraph5Case) : Assessment :=
  match caseData.daysElapsedAfterReceiptDay, caseData.considerationCompleted with
  | some days, some completed =>
      match article28_1Paragraph5MaximumDays caseData with
      | none => .unresolved
      | some maximumDays =>
          if completed then
            assessmentOf (some (decide (days ≤ maximumDays)))
          else if days ≤ maximumDays then
            .unresolved
          else
            .violated
  | _, _ => .unresolved

def article28_1Paragraph5Assessment (caseData : Paragraph5Case) : Assessment :=
  match caseData.appealReceived with
  | some false => .notApplicable
  | some true =>
      conditionalDuty (article28_1Paragraph5Trigger caseData)
        (assessmentAsRequiredFact
          (combineIndependentAssessments
            (article28_1Paragraph5DeadlineAssessment caseData)
            (article28_1Paragraph5ExtensionAssessment caseData)))
  | none => .unresolved

theorem article28_1_p5_campaign_non_rights_appeal_has_thirty_day_term :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := some false
        receivedDuringRelevantCampaign := some true
        receivedAfterCommissionEstablishedResults := some false
        daysElapsedAfterReceiptDay := some 30
        considerationCompleted := some true
        extensionGranted := some false
        exceptionalCircumstances := none
        extensionGrantedByAuthorizedOfficial := none
        extensionDays := none
        applicantNotifiedOfExtension := none } = .satisfied := by
  rfl

theorem article28_1_p5_rights_appeal_during_campaign_is_outside_this_deadline :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := some true
        receivedDuringRelevantCampaign := some true
        receivedAfterCommissionEstablishedResults := some false
        daysElapsedAfterReceiptDay := some 31
        considerationCompleted := some true
        extensionGranted := some false
        exceptionalCircumstances := none
        extensionGrantedByAuthorizedOfficial := none
        extensionDays := none
        applicantNotifiedOfExtension := none } = .notApplicable := by
  rfl

theorem article28_1_p5_outside_campaign_appeal_has_thirty_day_term :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := some true
        receivedDuringRelevantCampaign := some false
        receivedAfterCommissionEstablishedResults := some false
        daysElapsedAfterReceiptDay := some 30
        considerationCompleted := some true
        extensionGranted := some false
        exceptionalCircumstances := none
        extensionGrantedByAuthorizedOfficial := none
        extensionDays := none
        applicantNotifiedOfExtension := none } = .satisfied := by
  rfl

theorem article28_1_p5_after_results_appeal_has_thirty_day_term :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := some true
        receivedDuringRelevantCampaign := some true
        receivedAfterCommissionEstablishedResults := some true
        daysElapsedAfterReceiptDay := some 30
        considerationCompleted := some true
        extensionGranted := some false
        exceptionalCircumstances := none
        extensionGrantedByAuthorizedOfficial := none
        extensionDays := none
        applicantNotifiedOfExtension := none } = .satisfied := by
  rfl

theorem article28_1_p5_extension_requires_exceptional_ground_and_authority :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := some false
        receivedDuringRelevantCampaign := some true
        receivedAfterCommissionEstablishedResults := some false
        daysElapsedAfterReceiptDay := some 35
        considerationCompleted := some true
        extensionGranted := some true
        exceptionalCircumstances := some true
        extensionGrantedByAuthorizedOfficial := some false
        extensionDays := some 10
        applicantNotifiedOfExtension := some true } = .violated := by
  rfl

theorem article28_1_p5_extension_cannot_exceed_thirty_days :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := some false
        receivedDuringRelevantCampaign := some true
        receivedAfterCommissionEstablishedResults := some false
        daysElapsedAfterReceiptDay := some 61
        considerationCompleted := some true
        extensionGranted := some true
        exceptionalCircumstances := some true
        extensionGrantedByAuthorizedOfficial := some true
        extensionDays := some 31
        applicantNotifiedOfExtension := some true } = .violated := by
  rfl

theorem article28_1_p5_pending_review_before_deadline_is_unresolved :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := some false
        receivedDuringRelevantCampaign := some true
        receivedAfterCommissionEstablishedResults := some false
        daysElapsedAfterReceiptDay := some 29
        considerationCompleted := some false
        extensionGranted := some false
        exceptionalCircumstances := none
        extensionGrantedByAuthorizedOfficial := none
        extensionDays := none
        applicantNotifiedOfExtension := none } = .unresolved := by
  rfl

theorem article28_1_p5_pending_review_after_deadline_is_violated :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := some false
        receivedDuringRelevantCampaign := some true
        receivedAfterCommissionEstablishedResults := some false
        daysElapsedAfterReceiptDay := some 31
        considerationCompleted := some false
        extensionGranted := some false
        exceptionalCircumstances := none
        extensionGrantedByAuthorizedOfficial := none
        extensionDays := none
        applicantNotifiedOfExtension := none } = .violated := by
  rfl

theorem article28_1_p5_lawful_ten_day_extension_allows_completion_by_day_forty :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := some false
        receivedDuringRelevantCampaign := some true
        receivedAfterCommissionEstablishedResults := some false
        daysElapsedAfterReceiptDay := some 40
        considerationCompleted := some true
        extensionGranted := some true
        exceptionalCircumstances := some true
        extensionGrantedByAuthorizedOfficial := some true
        extensionDays := some 10
        applicantNotifiedOfExtension := some true } = .satisfied := by
  rfl

theorem article28_1_p5_unlawful_extension_is_violated_even_if_review_is_timely :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := some false
        receivedDuringRelevantCampaign := some true
        receivedAfterCommissionEstablishedResults := some false
        daysElapsedAfterReceiptDay := some 20
        considerationCompleted := some true
        extensionGranted := some true
        exceptionalCircumstances := some false
        extensionGrantedByAuthorizedOfficial := some true
        extensionDays := some 10
        applicantNotifiedOfExtension := some true } = .violated := by
  rfl

theorem article28_1_p5_unknown_scope_fact_stays_unresolved :
    article28_1Paragraph5Assessment
      { appealReceived := some true
        connectedWithElectoralOrReferendumRights := none
        receivedDuringRelevantCampaign := some true
        receivedAfterCommissionEstablishedResults := some false
        daysElapsedAfterReceiptDay := some 15
        considerationCompleted := some true
        extensionGranted := none
        exceptionalCircumstances := none
        extensionGrantedByAuthorizedOfficial := none
        extensionDays := none
        applicantNotifiedOfExtension := none } = .unresolved := by
  rfl

/-! Paragraph 6: an answer is not given when the applicant's name (or
organization name) or reply address is missing. An unreadable appeal or one
whose substance cannot be determined also receives no answer. Where both
the name and reply address can be read, the applicant is notified within
seven days. -/

structure Paragraph6Case where
  applicantNameOrOrganizationReadable : Option Bool
  replyAddressReadable : Option Bool
  appealTextReadable : Option Bool
  appealSubstanceDeterminable : Option Bool
  responseSent : Option Bool
  daysUntilNoticeAfterReceiptDay : Option Nat
  deriving Repr

def article28_1Paragraph6NoAnswerTrigger (caseData : Paragraph6Case) : Option Bool :=
  orFacts
    [ negateFact caseData.applicantNameOrOrganizationReadable
    , negateFact caseData.replyAddressReadable
    , negateFact caseData.appealTextReadable
    , negateFact caseData.appealSubstanceDeterminable
    ]

def article28_1Paragraph6NoticeRequirement (caseData : Paragraph6Case) : Option Bool :=
  match andFact caseData.applicantNameOrOrganizationReadable
      caseData.replyAddressReadable with
  | some true =>
      caseData.daysUntilNoticeAfterReceiptDay.map
        (fun days => decide (days ≤ 7))
  | some false => some true
  | none => none

def article28_1Paragraph6Assessment (caseData : Paragraph6Case) : Assessment :=
  conditionalDuty (article28_1Paragraph6NoAnswerTrigger caseData)
    (andFact (negateFact caseData.responseSent)
      (article28_1Paragraph6NoticeRequirement caseData))

theorem article28_1_p6_missing_name_means_no_answer :
    article28_1Paragraph6Assessment
      { applicantNameOrOrganizationReadable := some false
        replyAddressReadable := some true
        appealTextReadable := some true
        appealSubstanceDeterminable := some true
        responseSent := some false
        daysUntilNoticeAfterReceiptDay := none } = .satisfied := by
  rfl

theorem article28_1_p6_unreadable_text_requires_notice_when_addressable :
    article28_1Paragraph6Assessment
      { applicantNameOrOrganizationReadable := some true
        replyAddressReadable := some true
        appealTextReadable := some false
        appealSubstanceDeterminable := some true
        responseSent := some false
        daysUntilNoticeAfterReceiptDay := some 7 } = .satisfied := by
  rfl

theorem article28_1_p6_late_notice_is_violated :
    article28_1Paragraph6Assessment
      { applicantNameOrOrganizationReadable := some true
        replyAddressReadable := some true
        appealTextReadable := some true
        appealSubstanceDeterminable := some false
        responseSent := some false
        daysUntilNoticeAfterReceiptDay := some 8 } = .violated := by
  rfl

theorem article28_1_p6_answer_to_unreadable_appeal_is_violated :
    article28_1Paragraph6Assessment
      { applicantNameOrOrganizationReadable := some true
        replyAddressReadable := some true
        appealTextReadable := some false
        appealSubstanceDeterminable := some false
        responseSent := some true
        daysUntilNoticeAfterReceiptDay := some 2 } = .violated := by
  rfl

/-! Paragraph 7: two independent discretionary powers exist. An abusive
appeal may be left unanswered with notice. Correspondence may be terminated
when substantive written answers were repeatedly given and the new appeal
contains no new arguments/circumstances; termination also requires notice. -/

structure Paragraph7Case where
  containsObsceneOrOffensiveExpressions : Option Bool
  containsThreatsToLifeHealthOrProperty : Option Bool
  commissionLeftAbusiveAppealUnanswered : Option Bool
  applicantNotifiedOfAbusiveAppealNonResponse : Option Bool
  substantiveWrittenAnswersRepeatedlyGiven : Option Bool
  newArgumentsOrCircumstancesProvided : Option Bool
  correspondenceTerminated : Option Bool
  applicantNotifiedOfCorrespondenceTermination : Option Bool
  deriving Repr

def article28_1Paragraph7AbuseTrigger (caseData : Paragraph7Case) : Option Bool :=
  orFact caseData.containsObsceneOrOffensiveExpressions
    caseData.containsThreatsToLifeHealthOrProperty

def article28_1Paragraph7AbuseAssessment (caseData : Paragraph7Case) : Assessment :=
  conditionalPermission (article28_1Paragraph7AbuseTrigger caseData)
    caseData.commissionLeftAbusiveAppealUnanswered
    caseData.applicantNotifiedOfAbusiveAppealNonResponse

def article28_1Paragraph7TerminationTrigger (caseData : Paragraph7Case) : Option Bool :=
  andFact caseData.substantiveWrittenAnswersRepeatedlyGiven
    (negateFact caseData.newArgumentsOrCircumstancesProvided)

def article28_1Paragraph7TerminationAssessment (caseData : Paragraph7Case) : Assessment :=
  conditionalPermission (article28_1Paragraph7TerminationTrigger caseData)
    caseData.correspondenceTerminated
    caseData.applicantNotifiedOfCorrespondenceTermination

def article28_1Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  combineIndependentAssessments
    (article28_1Paragraph7AbuseAssessment caseData)
    (article28_1Paragraph7TerminationAssessment caseData)

theorem article28_1_p7_abusive_nonresponse_requires_notice :
    article28_1Paragraph7Assessment
      { containsObsceneOrOffensiveExpressions := some true
        containsThreatsToLifeHealthOrProperty := some false
        commissionLeftAbusiveAppealUnanswered := some true
        applicantNotifiedOfAbusiveAppealNonResponse := some false
        substantiveWrittenAnswersRepeatedlyGiven := some false
        newArgumentsOrCircumstancesProvided := some true
        correspondenceTerminated := some false
        applicantNotifiedOfCorrespondenceTermination := none } = .violated := by
  rfl

theorem article28_1_p7_repeated_answers_without_new_arguments_allow_termination :
    article28_1Paragraph7Assessment
      { containsObsceneOrOffensiveExpressions := some false
        containsThreatsToLifeHealthOrProperty := some false
        commissionLeftAbusiveAppealUnanswered := some false
        applicantNotifiedOfAbusiveAppealNonResponse := none
        substantiveWrittenAnswersRepeatedlyGiven := some true
        newArgumentsOrCircumstancesProvided := some false
        correspondenceTerminated := some true
        applicantNotifiedOfCorrespondenceTermination := some true } = .satisfied := by
  rfl

theorem article28_1_p7_termination_with_new_arguments_is_violated :
    article28_1Paragraph7Assessment
      { containsObsceneOrOffensiveExpressions := some false
        containsThreatsToLifeHealthOrProperty := some false
        commissionLeftAbusiveAppealUnanswered := some false
        applicantNotifiedOfAbusiveAppealNonResponse := none
        substantiveWrittenAnswersRepeatedlyGiven := some true
        newArgumentsOrCircumstancesProvided := some true
        correspondenceTerminated := some true
        applicantNotifiedOfCorrespondenceTermination := some true } = .violated := by
  rfl

theorem article28_1_p7_unknown_grounds_for_termination_stay_unresolved :
    article28_1Paragraph7Assessment
      { containsObsceneOrOffensiveExpressions := some false
        containsThreatsToLifeHealthOrProperty := some false
        commissionLeftAbusiveAppealUnanswered := some false
        applicantNotifiedOfAbusiveAppealNonResponse := none
        substantiveWrittenAnswersRepeatedlyGiven := none
        newArgumentsOrCircumstancesProvided := none
        correspondenceTerminated := some true
        applicantNotifiedOfCorrespondenceTermination := some true } = .unresolved := by
  rfl

/-! Paragraph 8: commissions that are state bodies must hold personal
receptions. Oral appeals receive an oral response during the reception; where
the circumstances require verification, a written answer is due under the
applicable statutory deadline. A written appeal can also be submitted during
the reception. -/

structure Paragraph8Case where
  commissionIsStateBody : Option Bool
  personalReceptionHeld : Option Bool
  oralAppealMade : Option Bool
  oralAppealRequiresVerification : Option Bool
  oralAnswerGivenDuringReception : Option Bool
  writtenAnswerWithinApplicableStatutoryDeadline : Option Bool
  writtenAppealSubmittedDuringReception : Option Bool
  writtenAppealAccepted : Option Bool
  deriving Repr

def article28_1Paragraph8ReceptionAssessment (caseData : Paragraph8Case) : Assessment :=
  conditionalDuty caseData.commissionIsStateBody caseData.personalReceptionHeld

def article28_1Paragraph8OralResponseAssessment (caseData : Paragraph8Case) : Assessment :=
  match caseData.commissionIsStateBody, caseData.oralAppealMade with
  | some false, _ | _, some false => .notApplicable
  | some true, some true =>
      match caseData.oralAppealRequiresVerification with
      | some true =>
          assessmentOf caseData.writtenAnswerWithinApplicableStatutoryDeadline
      | some false => assessmentOf caseData.oralAnswerGivenDuringReception
      | none => .unresolved
  | _, _ => .unresolved

def article28_1Paragraph8WrittenSubmissionAssessment
    (caseData : Paragraph8Case) : Assessment :=
  conditionalDuty
    (andFact caseData.commissionIsStateBody
      caseData.writtenAppealSubmittedDuringReception)
    caseData.writtenAppealAccepted

def article28_1Paragraph8Assessment (caseData : Paragraph8Case) : Assessment :=
  combineIndependentAssessments
    (combineIndependentAssessments
      (article28_1Paragraph8ReceptionAssessment caseData)
      (article28_1Paragraph8OralResponseAssessment caseData))
    (article28_1Paragraph8WrittenSubmissionAssessment caseData)

theorem article28_1_p8_non_state_commission_has_no_personal_reception_duty :
    article28_1Paragraph8Assessment
      { commissionIsStateBody := some false
        personalReceptionHeld := some false
        oralAppealMade := some false
        oralAppealRequiresVerification := none
        oralAnswerGivenDuringReception := none
        writtenAnswerWithinApplicableStatutoryDeadline := none
        writtenAppealSubmittedDuringReception := none
        writtenAppealAccepted := none } = .notApplicable := by
  rfl

theorem article28_1_p8_state_body_must_hold_personal_reception :
    article28_1Paragraph8ReceptionAssessment
      { commissionIsStateBody := some true
        personalReceptionHeld := some false
        oralAppealMade := some false
        oralAppealRequiresVerification := none
        oralAnswerGivenDuringReception := none
        writtenAnswerWithinApplicableStatutoryDeadline := none
        writtenAppealSubmittedDuringReception := none
        writtenAppealAccepted := none } = .violated := by
  rfl

theorem article28_1_p8_oral_appeal_needs_immediate_oral_answer_when_no_verification :
    article28_1Paragraph8OralResponseAssessment
      { commissionIsStateBody := some true
        personalReceptionHeld := some true
        oralAppealMade := some true
        oralAppealRequiresVerification := some false
        oralAnswerGivenDuringReception := some false
        writtenAnswerWithinApplicableStatutoryDeadline := none
        writtenAppealSubmittedDuringReception := some false
        writtenAppealAccepted := none } = .violated := by
  rfl

theorem article28_1_p8_verification_uses_applicable_written_deadline :
    article28_1Paragraph8OralResponseAssessment
      { commissionIsStateBody := some true
        personalReceptionHeld := some true
        oralAppealMade := some true
        oralAppealRequiresVerification := some true
        oralAnswerGivenDuringReception := none
        writtenAnswerWithinApplicableStatutoryDeadline := some true
        writtenAppealSubmittedDuringReception := some false
        writtenAppealAccepted := none } = .satisfied := by
  rfl

theorem article28_1_p8_unknown_verification_need_stays_unresolved :
    article28_1Paragraph8OralResponseAssessment
      { commissionIsStateBody := some true
        personalReceptionHeld := some true
        oralAppealMade := some true
        oralAppealRequiresVerification := none
        oralAnswerGivenDuringReception := some true
        writtenAnswerWithinApplicableStatutoryDeadline := some true
        writtenAppealSubmittedDuringReception := some false
        writtenAppealAccepted := none } = .unresolved := by
  rfl

theorem article28_1_p8_written_appeal_during_reception_is_registered :
    article28_1Paragraph8WrittenSubmissionAssessment
      { commissionIsStateBody := some true
        personalReceptionHeld := some true
        oralAppealMade := some false
        oralAppealRequiresVerification := none
        oralAnswerGivenDuringReception := none
        writtenAnswerWithinApplicableStatutoryDeadline := none
        writtenAppealSubmittedDuringReception := some true
        writtenAppealAccepted := some false } = .violated := by
  rfl

/-! Paragraph 9: Article 28.1 does not govern an appeal for which another
procedure is established by Federal Law No. 67-FZ. Such an appeal must be
routed to that specific statutory procedure; the underlying alternative
procedure is not evaluated here. -/

def article28_1Paragraph9Assessment
    (anotherProcedureEstablishedByThisFederalLaw : Option Bool) : Assessment :=
  match anotherProcedureEstablishedByThisFederalLaw with
  | some true => .notApplicable
  | some false => .satisfied
  | none => .unresolved

theorem article28_1_p9_specific_67fz_procedure_excludes_article28_1 :
    article28_1Paragraph9Assessment (some true) = .notApplicable := by
  rfl

theorem article28_1_p9_no_other_procedure_leaves_article28_1_applicable :
    article28_1Paragraph9Assessment (some false) = .satisfied := by
  rfl

theorem article28_1_p9_unknown_alternative_procedure_stays_unresolved :
    article28_1Paragraph9Assessment none = .unresolved := by
  rfl

/-! Related transition in Article 6(6) of Federal Law No. 115-FZ of
23 May 2025: by 1 July 2025 the CEC had to define the other commissions that
may receive electronic appeals, the submission methods and the processing
procedure. This is a cross-act transition obligation, not a tenth paragraph
of Article 28.1. -/

structure Article28_1CivilDate where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

def article28_1DateOnOrBefore
    (date cutoff : Article28_1CivilDate) : Bool :=
  if date.year = cutoff.year then
    if date.month = cutoff.month then
      decide (date.day ≤ cutoff.day)
    else
      decide (date.month ≤ cutoff.month)
  else
    decide (date.year ≤ cutoff.year)

/-- Article 28.1 applies from the official publication date of
Federal Law No. 115-FZ; the actual publication date remains an explicit
source-backed input for historical case evaluation. -/
def article28_1EntryIntoForceAssessment
    (relationshipDate : Article28_1CivilDate)
    (officialPublicationDate : Option Article28_1CivilDate) : Assessment :=
  match officialPublicationDate with
  | none => .unresolved
  | some publicationDate =>
      if article28_1DateOnOrBefore publicationDate relationshipDate then
        .satisfied
      else
        .notApplicable

theorem article28_1_pre_publication_relationship_is_not_applicable :
    article28_1EntryIntoForceAssessment
      { year := 2025, month := 5, day := 22 }
      (some { year := 2025, month := 5, day := 23 }) = .notApplicable := by
  rfl

theorem article28_1_publication_day_is_in_scope :
    article28_1EntryIntoForceAssessment
      { year := 2025, month := 5, day := 23 }
      (some { year := 2025, month := 5, day := 23 }) = .satisfied := by
  rfl

theorem article28_1_unknown_publication_date_stays_unresolved :
    article28_1EntryIntoForceAssessment
      { year := 2025, month := 5, day := 23 } none = .unresolved := by
  rfl

structure CECParagraph2TransitionCase where
  otherElectronicCommissionsDefined : Option Bool
  electronicSubmissionMethodsDefined : Option Bool
  electronicProcessingProcedureDefined : Option Bool
  fullDefinitionDate : Option Article28_1CivilDate
  assessedOn : Article28_1CivilDate
  deriving Repr

def article28_1CecTransitionAssessment
    (caseData : CECParagraph2TransitionCase) : Assessment :=
  match andFacts
      [ caseData.otherElectronicCommissionsDefined
      , caseData.electronicSubmissionMethodsDefined
      , caseData.electronicProcessingProcedureDefined
      ] with
  | some true =>
      match caseData.fullDefinitionDate with
      | some date =>
          assessmentOf
            (some (article28_1DateOnOrBefore date
              { year := 2025, month := 7, day := 1 }))
      | none => .unresolved
  | some false =>
      if article28_1DateOnOrBefore caseData.assessedOn
          { year := 2025, month := 7, day := 1 } then
        .unresolved
      else
        .violated
  | none => .unresolved

theorem article28_1_fz115_cec_definition_on_deadline_is_satisfied :
    article28_1CecTransitionAssessment
      { otherElectronicCommissionsDefined := some true
        electronicSubmissionMethodsDefined := some true
        electronicProcessingProcedureDefined := some true
        fullDefinitionDate := some { year := 2025, month := 7, day := 1 }
        assessedOn := { year := 2026, month := 1, day := 1 } } = .satisfied := by
  rfl

theorem article28_1_fz115_cec_definition_after_deadline_is_violated :
    article28_1CecTransitionAssessment
      { otherElectronicCommissionsDefined := some true
        electronicSubmissionMethodsDefined := some true
        electronicProcessingProcedureDefined := some true
        fullDefinitionDate := some { year := 2025, month := 7, day := 2 }
        assessedOn := { year := 2026, month := 1, day := 1 } } = .violated := by
  rfl

theorem article28_1_fz115_cec_deadline_not_yet_expired_stays_unresolved :
    article28_1CecTransitionAssessment
      { otherElectronicCommissionsDefined := some false
        electronicSubmissionMethodsDefined := some false
        electronicProcessingProcedureDefined := some false
        fullDefinitionDate := none
        assessedOn := { year := 2025, month := 6, day := 30 } } = .unresolved := by
  rfl

theorem article28_1_fz115_cec_missing_framework_after_deadline_is_violated :
    article28_1CecTransitionAssessment
      { otherElectronicCommissionsDefined := some false
        electronicSubmissionMethodsDefined := some true
        electronicProcessingProcedureDefined := some false
        fullDefinitionDate := none
        assessedOn := { year := 2025, month := 7, day := 2 } } = .violated := by
  rfl

theorem article28_1_fz115_cec_unknown_transition_facts_stay_unresolved :
    article28_1CecTransitionAssessment
      { otherElectronicCommissionsDefined := none
        electronicSubmissionMethodsDefined := some true
        electronicProcessingProcedureDefined := some true
        fullDefinitionDate := none
        assessedOn := { year := 2026, month := 1, day := 1 } } = .unresolved := by
  rfl

end RFElectionLaw.Article28_1Semantics
