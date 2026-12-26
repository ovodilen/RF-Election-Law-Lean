import RFElectionLaw.Article11
import RFElectionLaw.Article11Framework
import RFElectionLaw.Article11Fallback
import RFElectionLaw.Semantics.Assessment

/-!
Evidence-aware executable semantics for Article 11 of Federal Law No. 67-FZ.

The existing structural modules remain the source of the legacy Bool
predicates and source inventories. This layer adds explicit unknown evidence
for paragraph 3 applicability and paragraphs 4-5 fallback triggers and
implementation. It does not authenticate the supplied source copy or
advance data/coverage.json.

Current-text cross-check: ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/ba215d41c41dbe61ad32c8b6ec395afea59b7bdf/
-/

namespace RFElectionLaw.Article11Semantics

open RFElectionLaw.Semantics

abbrev Assessment := RFElectionLaw.Semantics.Assessment

/-! Paragraphs 1-2: a source category is checked against the separate
closed inventories. Classification of an actual legal instrument into one
of the broad "other acts" categories remains an external legal conclusion. -/

inductive Article11LegislativeDomain where
  | elections
  | referenda
  deriving BEq, DecidableEq, Repr

def sourceCategoryIsEnumerated
    (domain : Article11LegislativeDomain)
    (category : Article11SourceCategory) : Bool :=
  match domain with
  | .elections => article11Paragraph1ElectionSourceCategories.contains category
  | .referenda => article11Paragraph2ReferendumSourceCategories.contains category

def sourceCategoryAssessment
    (domain : Option Article11LegislativeDomain)
    (category : Option Article11SourceCategory) : Assessment :=
  match domain, category with
  | some domain, some category =>
      if sourceCategoryIsEnumerated domain category then
        .satisfied
      else
        .notApplicable
  | _, _ => .unresolved

theorem article11_p1_named_election_source_is_recognized :
    sourceCategoryAssessment (some .elections) (some .otherElectionRegulations) =
      .satisfied := by
  rfl

theorem article11_p2_named_referendum_source_is_recognized :
    sourceCategoryAssessment (some .referenda)
      (some .federalConstitutionalLawOnFederalReferendum) = .satisfied := by
  rfl

theorem article11_p1_does_not_confuse_referendum_specific_source :
    sourceCategoryAssessment (some .elections)
      (some .federalConstitutionalLawOnFederalReferendum) = .notApplicable := by
  rfl

theorem article11_p2_does_not_confuse_election_specific_source :
    sourceCategoryAssessment (some .referenda)
      (some .otherElectionRegulations) = .notApplicable := by
  rfl

theorem article11_p1_p2_unknown_source_classification_stays_unresolved :
    sourceCategoryAssessment (some .elections) none = .unresolved ∧
    sourceCategoryAssessment none (some .federalLaw67) = .unresolved := by
  constructor <;> rfl

theorem article11_p1_p2_source_inventories_retain_statutory_sizes :
    article11Paragraph1ElectionSourceCategories.length = 6 ∧
    article11Paragraph2ReferendumSourceCategories.length = 7 := by
  decide

/-! Paragraph 3: the procedural change applies only to a corresponding
election, subject referendum, or local referendum when adopted during that
campaign and effective strictly before the appointment/initiative date.
Federal referenda and mismatched campaign types are outside this rule. -/

structure Paragraph3Evidence where
  event : Option ElectoralProcessEvent
  changeCampaignScope : Option CampaignScope
  adoptedDuringCorrespondingCampaign : Option Bool
  basis : Option ProcedureChangeBasis
  effectiveDay : Option Nat
  deriving Repr

def paragraph3Assessment (facts : Paragraph3Evidence) : Assessment :=
  match facts.event with
  | none => .unresolved
  | some event =>
      match ElectoralProcessEvent.campaignScope? event with
      | none => .notApplicable
      | some eventScope =>
          match facts.changeCampaignScope with
          | none => .unresolved
          | some changeScope =>
              if changeScope != eventScope then
                .notApplicable
              else
                match facts.adoptedDuringCorrespondingCampaign with
                | some false => .notApplicable
                | none => .unresolved
                | some true =>
                    match facts.basis, facts.effectiveDay with
                    | some _, some effectiveDay =>
                        if effectiveDay < ElectoralProcessEvent.relevantTriggerDay event then
                          .satisfied
                        else
                          .notApplicable
                    | _, _ => .unresolved

theorem article11_p3_change_effective_before_election_appointment_applies :
    paragraph3Assessment
      { event := some (.election 20)
        changeCampaignScope := some .election
        adoptedDuringCorrespondingCampaign := some true
        basis := some .lawContainsProcedureRules
        effectiveDay := some 19 } = .satisfied := by
  rfl

theorem article11_p3_change_effective_on_appointment_day_does_not_apply :
    paragraph3Assessment
      { event := some (.election 20)
        changeCampaignScope := some .election
        adoptedDuringCorrespondingCampaign := some true
        basis := some .amendmentChangesProcedureRules
        effectiveDay := some 20 } = .notApplicable := by
  rfl

theorem article11_p3_change_not_adopted_during_campaign_does_not_apply :
    paragraph3Assessment
      { event := some (.subjectReferendum 30)
        changeCampaignScope := some .subjectReferendum
        adoptedDuringCorrespondingCampaign := some false
        basis := none
        effectiveDay := none } = .notApplicable := by
  rfl

theorem article11_p3_mismatched_campaign_type_does_not_apply :
    paragraph3Assessment
      { event := some (.localReferendum 30)
        changeCampaignScope := some .subjectReferendum
        adoptedDuringCorrespondingCampaign := none
        basis := none
        effectiveDay := none } = .notApplicable := by
  rfl

theorem article11_p3_federal_referendum_is_outside_paragraph_3 :
    paragraph3Assessment
      { event := some (.federalReferendum 30)
        changeCampaignScope := none
        adoptedDuringCorrespondingCampaign := none
        basis := none
        effectiveDay := none } = .notApplicable := by
  rfl

theorem article11_p3_unknown_adoption_or_effective_day_stays_unresolved :
    paragraph3Assessment
      { event := some (.election 30)
        changeCampaignScope := some .election
        adoptedDuringCorrespondingCampaign := none
        basis := some .lawContainsProcedureRules
        effectiveDay := some 20 } = .unresolved ∧
    paragraph3Assessment
      { event := some (.election 30)
        changeCampaignScope := some .election
        adoptedDuringCorrespondingCampaign := some true
        basis := some .lawContainsProcedureRules
        effectiveDay := none } = .unresolved := by
  constructor <;> rfl

theorem article11_p3_unknown_event_or_basis_stays_unresolved :
    paragraph3Assessment
      { event := none
        changeCampaignScope := some .election
        adoptedDuringCorrespondingCampaign := some true
        basis := some .lawContainsProcedureRules
        effectiveDay := some 10 } = .unresolved ∧
    paragraph3Assessment
      { event := some (.election 30)
        changeCampaignScope := some .election
        adoptedDuringCorrespondingCampaign := some true
        basis := none
        effectiveDay := some 10 } = .unresolved := by
  constructor <;> rfl

/-! Paragraphs 4-5: fallback applies only to the statutory subject matter and
only when the corresponding regional law is absent or the relevant provision
has been declared invalid and inapplicable by a court. An ended mandate is
an additional trigger for paragraph 4, not for paragraph 5. -/

inductive Article11Paragraph4BodyKind where
  | subjectStateAuthority
  | localSelfGovernmentBody
  | other
  deriving BEq, DecidableEq, Repr

def paragraph4BodyIsCovered
    (body : Option Article11Paragraph4BodyKind) : Option Bool :=
  match body with
  | none => none
  | some .subjectStateAuthority | some .localSelfGovernmentBody => some true
  | some .other => some false

def mandateHasEnded
    (mandate : Option PublicBodyMandateState) : Option Bool :=
  match mandate with
  | none => none
  | some .stillInTerm => some false
  | some .termExpired | some .powersTerminatedEarly => some true

def regionalLawNeedsFallback
    (law : Option RegionalLawStatus) : Option Bool :=
  law.map (fun status => (regionalFallbackExtent? status).isSome)

/-- Compare provision identifiers as sets, requiring a non-empty,
duplicate-free inventory on both sides. Order is immaterial. -/
def sameNonEmptyProvisionSet (expected actual : List String) : Bool :=
  !expected.isEmpty &&
    decide (List.Nodup expected) &&
    decide (List.Nodup actual) &&
    expected.length == actual.length &&
    expected.all (fun provisionId => actual.contains provisionId)

def fallbackScopeMatches
    (regionalLaw : Option RegionalLawStatus)
    (fallbackExtent : Option RegionalFallbackExtent)
    (courtInapplicableProvisionIds fallbackAppliedProvisionIds :
      Option (List String)) : Option Bool :=
  match regionalLaw, fallbackExtent with
  | some .lawAbsent, some .entireRegionalLawMissing => some true
  | some .lawAbsent, some _ => some false
  | some .provisionsInapplicableByCourt, some .courtInapplicableProvisions =>
      match courtInapplicableProvisionIds, fallbackAppliedProvisionIds with
      | some inapplicable, some applied =>
          some (sameNonEmptyProvisionSet inapplicable applied)
      | _, _ => none
  | some .provisionsInapplicableByCourt, some _ => some false
  | some .lawApplicable, _ => some false
  | _, _ => none

structure Paragraph4Evidence where
  body : Option Article11Paragraph4BodyKind
  mandate : Option PublicBodyMandateState
  regionalElectionLaw : Option RegionalLawStatus
  fallbackExtent : Option RegionalFallbackExtent := none
  courtInapplicableProvisionIds : Option (List String) := none
  fallbackAppliedProvisionIds : Option (List String) := none
  commission : Option Article11Commission
  basedOnFederalLaw67 : Option Bool
  basedOnOtherFederalElectoralRightsLaws : Option Bool
  existingLegalBasisSufficient : Option Bool
  presidentialDecreeSupplementCoversOnlyUnregulatedPart : Option Bool
  deriving Repr


def paragraph4Trigger (facts : Paragraph4Evidence) : Option Bool :=
  andFacts
    [ paragraph4BodyIsCovered facts.body
    , mandateHasEnded facts.mandate
    , regionalLawNeedsFallback facts.regionalElectionLaw
    ]

/-- A decree supplement is required only when the federal legal basis is
known to be insufficient. It then covers only the part not regulated by law. -/
def presidentialDecreeSupplementCondition
    (existingLegalBasisSufficient decreeSupplementCoversOnlyUnregulatedPart :
      Option Bool) : Option Bool :=
  match existingLegalBasisSufficient with
  | some true => some true
  | some false => decreeSupplementCoversOnlyUnregulatedPart
  | none => none

def paragraph4ImplementationAssessment (facts : Paragraph4Evidence) : Assessment :=
  allRequired
    [ fallbackScopeMatches facts.regionalElectionLaw facts.fallbackExtent
        facts.courtInapplicableProvisionIds facts.fallbackAppliedProvisionIds
    , facts.commission.map
        (fun actual => actual == .correspondingElectionCommission)
    , facts.basedOnFederalLaw67
    , facts.basedOnOtherFederalElectoralRightsLaws
    , presidentialDecreeSupplementCondition
        facts.existingLegalBasisSufficient
        facts.presidentialDecreeSupplementCoversOnlyUnregulatedPart
    ]

def paragraph4Assessment (facts : Paragraph4Evidence) : Assessment :=
  conditionalDuty (paragraph4Trigger facts)
    (assessmentAsRequiredFact (paragraph4ImplementationAssessment facts))

theorem article11_p4_subject_body_expired_mandate_and_absent_law_satisfy_fallback :
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := some .termExpired
        regionalElectionLaw := some .lawAbsent
        fallbackExtent := some .entireRegionalLawMissing
        commission := some .correspondingElectionCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalElectoralRightsLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .satisfied := by
  rfl

theorem article11_p4_municipal_body_with_early_termination_satisfies_fallback :
    paragraph4Assessment
      { body := some .localSelfGovernmentBody
        mandate := some .powersTerminatedEarly
        regionalElectionLaw := some .provisionsInapplicableByCourt
        fallbackExtent := some .courtInapplicableProvisions
        courtInapplicableProvisionIds := some ["Article11(4):appointment-rule"]
        fallbackAppliedProvisionIds := some ["Article11(4):appointment-rule"]
        commission := some .correspondingElectionCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalElectoralRightsLaws := some true
        existingLegalBasisSufficient := some false
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := some true } =
      .satisfied := by
  rfl

theorem article11_p4_still_active_mandate_is_not_applicable :
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := some .stillInTerm
        regionalElectionLaw := some .lawAbsent
        commission := none
        basedOnFederalLaw67 := none
        basedOnOtherFederalElectoralRightsLaws := none
        existingLegalBasisSufficient := none
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .notApplicable := by
  rfl

theorem article11_p4_unlisted_body_is_not_applicable :
    paragraph4Assessment
      { body := some .other
        mandate := some .termExpired
        regionalElectionLaw := some .lawAbsent
        commission := none
        basedOnFederalLaw67 := none
        basedOnOtherFederalElectoralRightsLaws := none
        existingLegalBasisSufficient := none
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .notApplicable := by
  rfl

theorem article11_p4_existing_regional_law_defeats_fallback :
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := some .termExpired
        regionalElectionLaw := some .lawApplicable
        commission := none
        basedOnFederalLaw67 := none
        basedOnOtherFederalElectoralRightsLaws := none
        existingLegalBasisSufficient := none
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .notApplicable := by
  rfl

theorem article11_p4_wrong_commission_is_violated :
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := some .termExpired
        regionalElectionLaw := some .lawAbsent
        commission := some .correspondingReferendumCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalElectoralRightsLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .violated := by
  rfl

theorem article11_p4_court_fallback_cannot_extend_to_other_regional_provisions :
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := some .termExpired
        regionalElectionLaw := some .provisionsInapplicableByCourt
        fallbackExtent := some .courtInapplicableProvisions
        courtInapplicableProvisionIds := some
          ["Article11(4):invalidated-appointment-rule"]
        fallbackAppliedProvisionIds := some
          ["Article11(4):invalidated-appointment-rule",
            "Article11(4):still-applicable-rule"]
        commission := some .correspondingElectionCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalElectoralRightsLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .violated := by
  rfl

theorem article11_p4_court_fallback_requires_the_precise_court_invalidated_set :
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := some .termExpired
        regionalElectionLaw := some .provisionsInapplicableByCourt
        fallbackExtent := some .courtInapplicableProvisions
        courtInapplicableProvisionIds := some
          ["Article11(4):appointment-rule", "Article11(4):nomination-rule"]
        fallbackAppliedProvisionIds := some
          ["Article11(4):nomination-rule", "Article11(4):appointment-rule"]
        commission := some .correspondingElectionCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalElectoralRightsLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .satisfied := by
  rfl

structure Paragraph5Evidence where
  level : Option Article11ReferendumLevel
  regionalReferendumLaw : Option RegionalLawStatus
  fallbackExtent : Option RegionalFallbackExtent := none
  courtInapplicableProvisionIds : Option (List String) := none
  fallbackAppliedProvisionIds : Option (List String) := none
  commission : Option Article11Commission
  basedOnFederalLaw67 : Option Bool
  basedOnOtherFederalReferendumParticipationLaws : Option Bool
  existingLegalBasisSufficient : Option Bool
  presidentialDecreeSupplementCoversOnlyUnregulatedPart : Option Bool
  deriving Repr

def paragraph5LevelIsCovered
    (level : Option Article11ReferendumLevel) : Option Bool :=
  match level with
  | none => none
  | some .subject | some .local => some true

def paragraph5Trigger (facts : Paragraph5Evidence) : Option Bool :=
  andFact (paragraph5LevelIsCovered facts.level)
    (regionalLawNeedsFallback facts.regionalReferendumLaw)

def paragraph5ImplementationAssessment (facts : Paragraph5Evidence) : Assessment :=
  allRequired
    [ fallbackScopeMatches facts.regionalReferendumLaw facts.fallbackExtent
        facts.courtInapplicableProvisionIds facts.fallbackAppliedProvisionIds
    , facts.commission.map
        (fun actual => actual == .correspondingReferendumCommission)
    , facts.basedOnFederalLaw67
    , facts.basedOnOtherFederalReferendumParticipationLaws
    , presidentialDecreeSupplementCondition
        facts.existingLegalBasisSufficient
        facts.presidentialDecreeSupplementCoversOnlyUnregulatedPart
    ]

def paragraph5Assessment (facts : Paragraph5Evidence) : Assessment :=
  conditionalDuty (paragraph5Trigger facts)
    (assessmentAsRequiredFact (paragraph5ImplementationAssessment facts))


theorem article11_p5_court_fallback_cannot_extend_to_other_regional_provisions :
    paragraph5Assessment
      { level := some .local
        regionalReferendumLaw := some .provisionsInapplicableByCourt
        fallbackExtent := some .courtInapplicableProvisions
        courtInapplicableProvisionIds := some
          ["Article11(5):invalidated-question-rule"]
        fallbackAppliedProvisionIds := some
          ["Article11(5):other-still-applicable-rule"]
        commission := some .correspondingReferendumCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalReferendumParticipationLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .violated := by
  rfl

theorem article11_p5_court_fallback_matches_the_exact_invalidated_set :
    paragraph5Assessment
      { level := some .subject
        regionalReferendumLaw := some .provisionsInapplicableByCourt
        fallbackExtent := some .courtInapplicableProvisions
        courtInapplicableProvisionIds := some
          ["Article11(5):p2", "Article11(5):p1"]
        fallbackAppliedProvisionIds := some
          ["Article11(5):p1", "Article11(5):p2"]
        commission := some .correspondingReferendumCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalReferendumParticipationLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .satisfied := by
  rfl

theorem article11_p4_insufficient_basis_requires_decree_supplement_for_unregulated_part :
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := some .termExpired
        regionalElectionLaw := some .lawAbsent
        commission := some .correspondingElectionCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalElectoralRightsLaws := some true
        existingLegalBasisSufficient := some false
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .unresolved ∧
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := some .termExpired
        regionalElectionLaw := some .lawAbsent
        commission := some .correspondingElectionCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalElectoralRightsLaws := some true
        existingLegalBasisSufficient := some false
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := some false } =
      .violated := by
  constructor <;> rfl

theorem article11_p4_unknown_body_mandate_or_regional_law_stays_unresolved :
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := none
        regionalElectionLaw := some .lawAbsent
        commission := some .correspondingElectionCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalElectoralRightsLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .unresolved ∧
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := some .termExpired
        regionalElectionLaw := none
        commission := some .correspondingElectionCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalElectoralRightsLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .unresolved := by
  constructor <;> rfl

theorem article11_p5_subject_referendum_fallback_is_satisfied :
    paragraph5Assessment
      { level := some .subject
        regionalReferendumLaw := some .lawAbsent
        fallbackExtent := some .entireRegionalLawMissing
        commission := some .correspondingReferendumCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalReferendumParticipationLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .satisfied := by
  rfl

theorem article11_p5_local_referendum_fallback_is_satisfied :
    paragraph5Assessment
      { level := some .local
        regionalReferendumLaw := some .provisionsInapplicableByCourt
        fallbackExtent := some .courtInapplicableProvisions
        courtInapplicableProvisionIds := some ["Article11(5):referendum-rule"]
        fallbackAppliedProvisionIds := some ["Article11(5):referendum-rule"]
        commission := some .correspondingReferendumCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalReferendumParticipationLaws := some true
        existingLegalBasisSufficient := some false
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := some true } =
      .satisfied := by
  rfl

theorem article11_p5_domain_contains_only_subject_and_local_referenda
    (level : Article11ReferendumLevel) :
    level = .subject ∨ level = .local := by
  cases level <;> simp

theorem article11_p5_regional_law_that_still_applies_is_not_applicable :
    paragraph5Assessment
      { level := some .subject
        regionalReferendumLaw := some .lawApplicable
        commission := none
        basedOnFederalLaw67 := none
        basedOnOtherFederalReferendumParticipationLaws := none
        existingLegalBasisSufficient := none
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .notApplicable := by
  rfl

theorem article11_p5_wrong_commission_is_violated :
    paragraph5Assessment
      { level := some .local
        regionalReferendumLaw := some .lawAbsent
        commission := some .correspondingElectionCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalReferendumParticipationLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .violated := by
  rfl

theorem article11_p5_unknown_referendum_level_or_law_stays_unresolved :
    paragraph5Assessment
      { level := none
        regionalReferendumLaw := some .lawAbsent
        commission := some .correspondingReferendumCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalReferendumParticipationLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .unresolved ∧
    paragraph5Assessment
      { level := some .subject
        regionalReferendumLaw := none
        commission := some .correspondingReferendumCommission
        basedOnFederalLaw67 := some true
        basedOnOtherFederalReferendumParticipationLaws := some true
        existingLegalBasisSufficient := some true
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } =
      .unresolved := by
  constructor <;> rfl

theorem article11_paragraph3_to_5_unknown_facts_are_not_coerced_to_false :
    paragraph3Assessment
      { event := some (.election 40)
        changeCampaignScope := some .election
        adoptedDuringCorrespondingCampaign := none
        basis := some .lawContainsProcedureRules
        effectiveDay := some 20 } = .unresolved ∧
    paragraph4Assessment
      { body := some .subjectStateAuthority
        mandate := none
        regionalElectionLaw := some .lawAbsent
        commission := none
        basedOnFederalLaw67 := none
        basedOnOtherFederalElectoralRightsLaws := none
        existingLegalBasisSufficient := none
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } = .unresolved ∧
    paragraph5Assessment
      { level := some .local
        regionalReferendumLaw := none
        commission := none
        basedOnFederalLaw67 := none
        basedOnOtherFederalReferendumParticipationLaws := none
        existingLegalBasisSufficient := none
        presidentialDecreeSupplementCoversOnlyUnregulatedPart := none } = .unresolved := by
  decide

end RFElectionLaw.Article11Semantics
