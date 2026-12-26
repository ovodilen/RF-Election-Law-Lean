import RFElectionLaw.Article18
import RFElectionLaw.Article19Semantics

/-!
Executable subject-matter semantics for Article 18 of Federal Law No. 67-FZ.

The legal text was cross-checked against ConsultantPlus (edition 26 July
2026) and GARANT. The repository's underlying 67-FZ export remains a
user-supplied, unauthenticated HTTP copy; this module does not promote the
act's source-coverage stage or claim that the export is an official archive.

Calendar-month deadlines are supplied as already evaluated legal facts.
They are deliberately not approximated by a fixed number of days.
-/

namespace RFElectionLaw.Article18Semantics

open RFElectionLaw.LegalNorm

abbrev Assessment := RFElectionLaw.Article19Semantics.Assessment

def article18AssessmentOf (fact : Option Bool) : Assessment :=
  RFElectionLaw.Article19Semantics.assessmentOf fact

def article18AllRequired (facts : List (Option Bool)) : Assessment :=
  RFElectionLaw.Article19Semantics.allRequired facts

def article18AnyGround (facts : List (Option Bool)) : Assessment :=
  RFElectionLaw.Article19Semantics.anyGround facts

def article18AndFact (left right : Option Bool) : Option Bool :=
  RFElectionLaw.Article19Semantics.andFact left right

def article18OrFact (left right : Option Bool) : Option Bool :=
  RFElectionLaw.Article19Semantics.orFact left right

def article18ConditionalDuty (trigger performance : Option Bool) : Assessment :=
  match trigger with
  | some false => .notApplicable
  | some true => article18AssessmentOf performance
  | none => .unresolved

def article18AssessmentAsFact : Assessment → Option Bool
  | .satisfied => some true
  | .violated => some false
  | .unresolved | .notApplicable => none

def article18AndFacts (facts : List (Option Bool)) : Option Bool :=
  article18AssessmentAsFact (article18AllRequired facts)

def article18RequiredWhen (condition requirement : Option Bool) : Option Bool :=
  match condition with
  | some false => some true
  | some true => requirement
  | none => none

def article18DaysAtLeast (days : Option Nat) (minimum : Nat) : Option Bool :=
  days.map (fun value => decide (minimum ≤ value))

def article18DaysAtMost (days : Option Nat) (maximum : Nat) : Option Bool :=
  days.map (fun value => decide (value ≤ maximum))

/-! ## Stable provision identity and legal force -/

inductive Article18Provision where
  | p1 | p2 | p3 | p31 | p4 | p4a | p4b | p4c | p5 | p6 | p7 | p71 | p72 | p8
  deriving BEq, DecidableEq, Repr

def provisionId : Article18Provision → String
  | .p1 => "article-18/paragraph-1"
  | .p2 => "article-18/paragraph-2"
  | .p3 => "article-18/paragraph-3"
  | .p31 => "article-18/paragraph-3.1"
  | .p4 => "article-18/paragraph-4"
  | .p4a => "article-18/paragraph-4.a"
  | .p4b => "article-18/paragraph-4.b"
  | .p4c => "article-18/paragraph-4.c"
  | .p5 => "article-18/paragraph-5"
  | .p6 => "article-18/paragraph-6"
  | .p7 => "article-18/paragraph-7"
  | .p71 => "article-18/paragraph-7.1"
  | .p72 => "article-18/paragraph-7.2"
  | .p8 => "article-18/paragraph-8"

def semanticProvisionInventory : List Article18Provision :=
  [.p1, .p2, .p3, .p31, .p4, .p4a, .p4b, .p4c, .p5, .p6, .p7, .p71, .p72, .p8]

def semanticProvisionIds : List String := semanticProvisionInventory.map provisionId

def provisionStatus : Article18Provision → ProvisionStatus
  | .p6 => .repealed
  | _ => .active

def provisionForce : Article18Provision → Option NormKind
  | .p1 => some .procedure
  | .p2 => some .duty
  | .p3 => some .duty
  | .p31 => some .duty
  | .p4 => some .procedure
  | .p4a => some .duty
  | .p4b => some .exception
  | .p4c => some .prohibition
  | .p5 => some .duty
  | .p6 => none
  | .p7 => some .duty
  | .p71 => some .power
  | .p72 => some .duty
  | .p8 => some .prohibition

def provisionQuoteAnchor : Article18Provision → String
  | .p1 => "определяется единый избирательный округ"
  | .p2 => "образуются сроком на десять лет"
  | .p3 => "не позднее чем через один месяц"
  | .p31 => "не позднее чем через пять дней"
  | .p4 => "должны образовываться с соблюдением"
  | .p4a => "не более чем на 10 процентов"
  | .p4b => "не должно составлять более 40 процентов"
  | .p4c => "должен составлять единую территорию"
  | .p5 => "учитываются административно-территориальное устройство"
  | .p6 => "Утратил силу"
  | .p7 => "не позднее чем через пять дней после ее утверждения"
  | .p71 => "не позднее чем через 30 дней"
  | .p72 => "не позднее чем за девять месяцев до дня голосования"
  | .p8 => "не может превышать пять"

theorem article18_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article18Coverage.expectedProvisionIds := by
  decide

theorem article18_structural_coverage_is_valid :
    RFElectionLaw.article18Coverage.valid = true := by
  decide

theorem article18_every_active_provision_has_force_and_repeal_has_none :
    ∀ provision,
      (provisionForce provision = none) ↔ (provisionStatus provision = .repealed) := by
  intro provision
  cases provision <;> simp [provisionForce, provisionStatus]

theorem article18_every_provision_has_a_source_anchor :
    ∀ provision, (provisionQuoteAnchor provision).isEmpty = false := by
  intro provision
  cases provision <;> decide

/-! ## Paragraphs 1–3.1: district determination and scheme lifecycle -/

structure Paragraph1Case where
  electionHeld : Option Bool
  electionDistrictOrSingleDistrictDetermined : Option Bool
  referendumHeld : Option Bool
  referendumDistrictDetermined : Option Bool
  deriving Repr

def article18Paragraph1Assessment (facts : Paragraph1Case) : Assessment :=
  article18AllRequired
    [ article18RequiredWhen facts.electionHeld facts.electionDistrictOrSingleDistrictDetermined
    , article18RequiredWhen facts.referendumHeld facts.referendumDistrictDetermined
    ]

theorem article18_p1_referendum_district_is_not_required_without_referendum :
    article18Paragraph1Assessment
      { electionHeld := some true
        electionDistrictOrSingleDistrictDetermined := some true
        referendumHeld := some false
        referendumDistrictDetermined := none } = .satisfied := by
  rfl

/-- Paragraph 2: the ordinary term is ten years; a different term is used
only when another federal law has been checked and establishes that term. -/
def article18SchemeTermCompliance
    (actualTermYears : Nat)
    (alternativeTermEstablishedByFederalLaw : Option Bool)
    (alternativeTermYears : Option Nat) : Option Bool :=
  match alternativeTermEstablishedByFederalLaw with
  | some false => some (actualTermYears == 10)
  | some true => alternativeTermYears.map (fun expected => actualTermYears == expected)
  | none => none

structure Paragraph2Case where
  schemeIsRequiredForThisElection : Option Bool
  schemeTermYears : Nat
  alternativeTermEstablishedByFederalLaw : Option Bool
  alternativeTermYears : Option Nat
  schemeDeterminedByOrganizingElectionCommission : Option Bool
  basedOnArticle16Paragraph10RegistrationData : Option Bool
  districtBoundariesShown : Option Bool
  territorialUnitsOrMunicipalitiesOrSettlementsListed : Option Bool
  containsPartOfTerritorialUnit : Option Bool
  partialTerritoryBoundariesShown : Option Bool
  districtNumbersShown : Option Bool
  electorCountsShown : Option Bool
  containsMultiMemberDistricts : Option Bool
  mandatesShownForEveryMultiMemberDistrict : Option Bool
  schemeDeterminedAtLeast80DaysBeforeOldSchemeExpiry : Option Bool
  schemeApprovedByCompetentRepresentativeBody : Option Bool
  schemeApprovedAtLeast20DaysBeforeOldSchemeExpiry : Option Bool
  deriving Repr

def article18Paragraph2Assessment (facts : Paragraph2Case) : Assessment :=
  article18ConditionalDuty facts.schemeIsRequiredForThisElection
    (match article18SchemeTermCompliance facts.schemeTermYears
        facts.alternativeTermEstablishedByFederalLaw facts.alternativeTermYears with
      | some termOk =>
          article18AssessmentAsFact (article18AllRequired
            [ some termOk
            , facts.schemeDeterminedByOrganizingElectionCommission
            , facts.basedOnArticle16Paragraph10RegistrationData
            , facts.districtBoundariesShown
            , facts.territorialUnitsOrMunicipalitiesOrSettlementsListed
            , article18RequiredWhen facts.containsPartOfTerritorialUnit
                facts.partialTerritoryBoundariesShown
            , facts.districtNumbersShown
            , facts.electorCountsShown
            , article18RequiredWhen facts.containsMultiMemberDistricts
                facts.mandatesShownForEveryMultiMemberDistrict
            , facts.schemeDeterminedAtLeast80DaysBeforeOldSchemeExpiry
            , facts.schemeApprovedByCompetentRepresentativeBody
            , facts.schemeApprovedAtLeast20DaysBeforeOldSchemeExpiry
            ])
      | none => none)

theorem article18_p2_default_scheme_term_is_ten_years :
    article18SchemeTermCompliance 10 (some false) none = some true ∧
    article18SchemeTermCompliance 9 (some false) none = some false := by
  decide

theorem article18_p2_missing_term_exception_evidence_stays_unknown :
    article18SchemeTermCompliance 8 none none = none := by
  rfl

theorem article18_p2_partial_territory_requires_its_boundaries :
    article18RequiredWhen (some true) (some false) = some false ∧
    article18RequiredWhen (some false) none = some true := by
  decide

theorem article18_p2_requires_commission_determination_and_competent_body_approval :
    article18Paragraph2Assessment
      { schemeIsRequiredForThisElection := some true
        schemeTermYears := 10
        alternativeTermEstablishedByFederalLaw := some false
        alternativeTermYears := none
        schemeDeterminedByOrganizingElectionCommission := some true
        basedOnArticle16Paragraph10RegistrationData := some true
        districtBoundariesShown := some true
        territorialUnitsOrMunicipalitiesOrSettlementsListed := some true
        containsPartOfTerritorialUnit := some false
        partialTerritoryBoundariesShown := none
        districtNumbersShown := some true
        electorCountsShown := some true
        containsMultiMemberDistricts := some false
        mandatesShownForEveryMultiMemberDistrict := none
        schemeDeterminedAtLeast80DaysBeforeOldSchemeExpiry := some true
        schemeApprovedByCompetentRepresentativeBody := some true
        schemeApprovedAtLeast20DaysBeforeOldSchemeExpiry := some true } = .satisfied ∧
    article18Paragraph2Assessment
      { schemeIsRequiredForThisElection := some true
        schemeTermYears := 10
        alternativeTermEstablishedByFederalLaw := some false
        alternativeTermYears := none
        schemeDeterminedByOrganizingElectionCommission := some false
        basedOnArticle16Paragraph10RegistrationData := some true
        districtBoundariesShown := some true
        territorialUnitsOrMunicipalitiesOrSettlementsListed := some true
        containsPartOfTerritorialUnit := some false
        partialTerritoryBoundariesShown := none
        districtNumbersShown := some true
        electorCountsShown := some true
        containsMultiMemberDistricts := some false
        mandatesShownForEveryMultiMemberDistrict := none
        schemeDeterminedAtLeast80DaysBeforeOldSchemeExpiry := some true
        schemeApprovedByCompetentRepresentativeBody := some true
        schemeApprovedAtLeast20DaysBeforeOldSchemeExpiry := some true } = .violated ∧
    article18Paragraph2Assessment
      { schemeIsRequiredForThisElection := some true
        schemeTermYears := 10
        alternativeTermEstablishedByFederalLaw := some false
        alternativeTermYears := none
        schemeDeterminedByOrganizingElectionCommission := some true
        basedOnArticle16Paragraph10RegistrationData := some true
        districtBoundariesShown := some true
        territorialUnitsOrMunicipalitiesOrSettlementsListed := some true
        containsPartOfTerritorialUnit := some false
        partialTerritoryBoundariesShown := none
        districtNumbersShown := some true
        electorCountsShown := some true
        containsMultiMemberDistricts := some false
        mandatesShownForEveryMultiMemberDistrict := none
        schemeDeterminedAtLeast80DaysBeforeOldSchemeExpiry := some true
        schemeApprovedByCompetentRepresentativeBody := some false
        schemeApprovedAtLeast20DaysBeforeOldSchemeExpiry := some true } = .violated := by
  decide

structure Paragraph3Case where
  representativeBodyFailedToApproveByParagraph2Deadline : Option Bool
  organizingCommissionApprovedWithinOneCalendarMonthAfterDeadline : Option Bool
  deriving Repr

def article18Paragraph3Assessment (facts : Paragraph3Case) : Assessment :=
  article18ConditionalDuty facts.representativeBodyFailedToApproveByParagraph2Deadline
    facts.organizingCommissionApprovedWithinOneCalendarMonthAfterDeadline

theorem article18_p3_commission_fallback_is_not_triggered_when_body_approved :
    article18Paragraph3Assessment
      { representativeBodyFailedToApproveByParagraph2Deadline := some false
        organizingCommissionApprovedWithinOneCalendarMonthAfterDeadline := none } =
      .notApplicable := by
  rfl

theorem article18_p3_missing_failure_fact_is_unresolved :
    article18Paragraph3Assessment
      { representativeBodyFailedToApproveByParagraph2Deadline := none
        organizingCommissionApprovedWithinOneCalendarMonthAfterDeadline := some true } =
      .unresolved := by
  rfl

structure Paragraph31Case where
  firstConvocationElection : Option Bool
  schemeDeterminedByOrganizingElectionCommission : Option Bool
  designatedBodyApprovedWithinItsStatutoryPeriod : Option Bool
  organizingCommissionApprovedWithinFiveDaysAfterOfficialAppointmentPublication : Option Bool
  deriving Repr

def article18Paragraph3_1Assessment (facts : Paragraph31Case) : Assessment :=
  match facts.firstConvocationElection with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      match facts.designatedBodyApprovedWithinItsStatutoryPeriod with
      | some true => article18AssessmentOf facts.schemeDeterminedByOrganizingElectionCommission
      | some false =>
          article18AllRequired
            [ facts.schemeDeterminedByOrganizingElectionCommission
            , facts.organizingCommissionApprovedWithinFiveDaysAfterOfficialAppointmentPublication
            ]
      | none => .unresolved

theorem article18_p31_five_day_fallback_is_conditional :
    article18Paragraph3_1Assessment
      { firstConvocationElection := some false
        schemeDeterminedByOrganizingElectionCommission := some true
        designatedBodyApprovedWithinItsStatutoryPeriod := none
        organizingCommissionApprovedWithinFiveDaysAfterOfficialAppointmentPublication := some false } =
      .notApplicable ∧
    article18Paragraph3_1Assessment
      { firstConvocationElection := some true
        schemeDeterminedByOrganizingElectionCommission := some true
        designatedBodyApprovedWithinItsStatutoryPeriod := some false
        organizingCommissionApprovedWithinFiveDaysAfterOfficialAppointmentPublication := some true } =
      .satisfied := by
  decide

/-! ## Paragraph 4(a): exact representation arithmetic and statutory exceptions

For a single-member district the comparison base is the average representation
norm. For a multi-member district the expected electorate is that norm
multiplied by the number of mandates, but the permitted absolute deviation
remains the specified percentage of the average norm (not of the multiplied
district total). All comparisons use cross-multiplication; no rounded
percentage or floating-point value is used.
-/

def article18NatDistance (left right : Nat) : Nat :=
  if left ≤ right then right - left else left - right

def article18DeviationWithinPercent
    (actual averageNorm allowedPercent : Nat) : Bool :=
  averageNorm > 0 &&
    decide (100 * article18NatDistance actual averageNorm ≤ averageNorm * allowedPercent)

def article18MultiMemberDeviationWithinPercent
    (actualElectors averageNorm mandates allowedPercent : Nat) : Bool :=
  averageNorm > 0 && mandates > 0 &&
    decide
      (100 * article18NatDistance actualElectors (averageNorm * mandates)
        ≤ averageNorm * allowedPercent)

def article18DeviationExceedsPercent
    (absoluteDeviation averageNorm thresholdPercent : Nat) : Bool :=
  averageNorm > 0 &&
    decide (100 * absoluteDeviation > averageNorm * thresholdPercent)

/-- This eligibility fact includes the statutory requirement that the
remote/difficult area be included in a subject law effective before the
official publication of the election-appointment decision. -/
structure Paragraph4aSingleMemberCase where
  actualElectors : Nat
  averageRepresentationNorm : Nat
  remoteAreaQualifiesUnderSubjectLaw : Option Bool
  compactIndigenousTerritoryDesignatedBySubjectLaw : Option Bool
  subjectLawAuthorizesFortyPercentIndigenousDeviation : Option Bool
  municipalFragmentTwentyPercentExceptionApplies : Option Bool
  autonomousOkrugWholeTerritoryExceptionApplies : Option Bool
  federalElectionHasStatutoryOneDistrictPerSubjectRequirement : Option Bool
  deriving Repr

def article18LimitGround (eligibility : Option Bool) (withinLimit : Bool) : Option Bool :=
  match eligibility with
  | some true => some withinLimit
  | some false => some false
  | none => none

def article18Paragraph4aSingleMemberAssessment
    (facts : Paragraph4aSingleMemberCase) : Assessment :=
  article18AnyGround
    [ some (article18DeviationWithinPercent facts.actualElectors
        facts.averageRepresentationNorm 10)
    , article18LimitGround facts.remoteAreaQualifiesUnderSubjectLaw
        (article18DeviationWithinPercent facts.actualElectors
          facts.averageRepresentationNorm 30)
    , article18LimitGround
        (article18AndFact facts.compactIndigenousTerritoryDesignatedBySubjectLaw
          facts.subjectLawAuthorizesFortyPercentIndigenousDeviation)
        (article18DeviationWithinPercent facts.actualElectors
          facts.averageRepresentationNorm 40)
    , article18LimitGround facts.municipalFragmentTwentyPercentExceptionApplies
        (article18DeviationWithinPercent facts.actualElectors
          facts.averageRepresentationNorm 20)
    , facts.autonomousOkrugWholeTerritoryExceptionApplies
    , facts.federalElectionHasStatutoryOneDistrictPerSubjectRequirement
    ]

/-- For multi-member districts the expected count is average norm multiplied
by mandates, while the tolerance is still measured against one average norm. -/
structure Paragraph4aMultiMemberCase where
  actualElectors : Nat
  averageRepresentationNorm : Nat
  mandates : Nat
  remoteAreaQualifiesUnderSubjectLaw : Option Bool
  compactIndigenousTerritoryDesignatedBySubjectLaw : Option Bool
  subjectLawAuthorizesFortyPercentIndigenousDeviation : Option Bool
  federalElectionHasStatutoryOneDistrictPerSubjectRequirement : Option Bool
  deriving Repr

def article18Paragraph4aMultiMemberAssessment
    (facts : Paragraph4aMultiMemberCase) : Assessment :=
  article18AnyGround
    [ some (article18MultiMemberDeviationWithinPercent facts.actualElectors
        facts.averageRepresentationNorm facts.mandates 10)
    , article18LimitGround facts.remoteAreaQualifiesUnderSubjectLaw
        (article18MultiMemberDeviationWithinPercent facts.actualElectors
          facts.averageRepresentationNorm facts.mandates 15)
    , article18LimitGround
        (article18AndFact facts.compactIndigenousTerritoryDesignatedBySubjectLaw
          facts.subjectLawAuthorizesFortyPercentIndigenousDeviation)
        (article18MultiMemberDeviationWithinPercent facts.actualElectors
          facts.averageRepresentationNorm facts.mandates 40)
    , facts.federalElectionHasStatutoryOneDistrictPerSubjectRequirement
    ]

theorem article18_p4a_single_member_ten_percent_boundary_is_exact :
    article18DeviationWithinPercent 1100 1000 10 = true ∧
    article18DeviationWithinPercent 1101 1000 10 = false := by
  decide

theorem article18_p4a_remote_single_member_may_use_thirty_percent :
    article18Paragraph4aSingleMemberAssessment
      { actualElectors := 1300
        averageRepresentationNorm := 1000
        remoteAreaQualifiesUnderSubjectLaw := some true
        compactIndigenousTerritoryDesignatedBySubjectLaw := some false
        subjectLawAuthorizesFortyPercentIndigenousDeviation := some false
        municipalFragmentTwentyPercentExceptionApplies := some false
        autonomousOkrugWholeTerritoryExceptionApplies := some false
        federalElectionHasStatutoryOneDistrictPerSubjectRequirement := some false } = .satisfied := by
  decide

theorem article18_p4a_municipal_fragment_exception_is_twenty_percent :
    article18Paragraph4aSingleMemberAssessment
      { actualElectors := 1200
        averageRepresentationNorm := 1000
        remoteAreaQualifiesUnderSubjectLaw := some false
        compactIndigenousTerritoryDesignatedBySubjectLaw := some false
        subjectLawAuthorizesFortyPercentIndigenousDeviation := some false
        municipalFragmentTwentyPercentExceptionApplies := some true
        autonomousOkrugWholeTerritoryExceptionApplies := some false
        federalElectionHasStatutoryOneDistrictPerSubjectRequirement := some false } = .satisfied := by
  decide

theorem article18_p4a_multi_member_tolerance_is_based_on_one_average_norm :
    article18MultiMemberDeviationWithinPercent 3100 1000 3 10 = true ∧
    article18MultiMemberDeviationWithinPercent 3101 1000 3 10 = false := by
  decide

theorem article18_p4a_forty_percent_exception_requires_designation :
    article18Paragraph4aSingleMemberAssessment
      { actualElectors := 1400
        averageRepresentationNorm := 1000
        remoteAreaQualifiesUnderSubjectLaw := some false
        compactIndigenousTerritoryDesignatedBySubjectLaw := some false
        subjectLawAuthorizesFortyPercentIndigenousDeviation := some false
        municipalFragmentTwentyPercentExceptionApplies := some false
        autonomousOkrugWholeTerritoryExceptionApplies := some false
        federalElectionHasStatutoryOneDistrictPerSubjectRequirement := some false } = .violated ∧
    article18Paragraph4aSingleMemberAssessment
      { actualElectors := 1400
        averageRepresentationNorm := 1000
        remoteAreaQualifiesUnderSubjectLaw := some false
        compactIndigenousTerritoryDesignatedBySubjectLaw := some true
        subjectLawAuthorizesFortyPercentIndigenousDeviation := some true
        municipalFragmentTwentyPercentExceptionApplies := some false
        autonomousOkrugWholeTerritoryExceptionApplies := some false
        federalElectionHasStatutoryOneDistrictPerSubjectRequirement := some false } = .satisfied := by
  decide

theorem article18_p4a_unknown_exception_is_not_assumed :
    article18Paragraph4aSingleMemberAssessment
      { actualElectors := 1200
        averageRepresentationNorm := 1000
        remoteAreaQualifiesUnderSubjectLaw := none
        compactIndigenousTerritoryDesignatedBySubjectLaw := some false
        subjectLawAuthorizesFortyPercentIndigenousDeviation := some false
        municipalFragmentTwentyPercentExceptionApplies := some false
        autonomousOkrugWholeTerritoryExceptionApplies := some false
        federalElectionHasStatutoryOneDistrictPerSubjectRequirement := some false } = .unresolved := by
  decide

/-! Paragraph 4(b): the special 40% ceiling is available only for compact
indigenous-population territories designated by a law of the subject. -/

structure Paragraph4bCase where
  territoryDesignatedBySubjectLaw : Option Bool
  subjectLawAuthorizesDeviationAboveGeneralLimit : Option Bool
  actualElectors : Nat
  averageRepresentationNorm : Nat
  deriving Repr

def article18Paragraph4bAssessment (facts : Paragraph4bCase) : Assessment :=
  match facts.territoryDesignatedBySubjectLaw with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      match facts.subjectLawAuthorizesDeviationAboveGeneralLimit with
      | some false => .notApplicable
      | none => .unresolved
      | some true =>
          article18AssessmentOf
            (some (article18DeviationWithinPercent facts.actualElectors
              facts.averageRepresentationNorm 40))

theorem article18_p4b_undesignated_territory_does_not_get_special_ceiling :
    article18Paragraph4bAssessment
      { territoryDesignatedBySubjectLaw := some false
        subjectLawAuthorizesDeviationAboveGeneralLimit := some false
        actualElectors := 1400
        averageRepresentationNorm := 1000 } = .notApplicable := by
  rfl

theorem article18_p4b_forty_percent_cap_requires_both_territory_and_authorizing_law :
    article18Paragraph4bAssessment
      { territoryDesignatedBySubjectLaw := some true
        subjectLawAuthorizesDeviationAboveGeneralLimit := some true
        actualElectors := 1400
        averageRepresentationNorm := 1000 } = .satisfied ∧
    article18Paragraph4bAssessment
      { territoryDesignatedBySubjectLaw := some true
        subjectLawAuthorizesDeviationAboveGeneralLimit := some false
        actualElectors := 1400
        averageRepresentationNorm := 1000 } = .notApplicable ∧
    article18Paragraph4bAssessment
      { territoryDesignatedBySubjectLaw := some true
        subjectLawAuthorizesDeviationAboveGeneralLimit := none
        actualElectors := 1400
        averageRepresentationNorm := 1000 } = .unresolved ∧
    article18Paragraph4bAssessment
      { territoryDesignatedBySubjectLaw := some true
        subjectLawAuthorizesDeviationAboveGeneralLimit := some true
        actualElectors := 1401
        averageRepresentationNorm := 1000 } = .violated := by
  decide

/-! Paragraph 4(c): non-contiguous territory is allowed only for an enclave. -/

structure Paragraph4cCase where
  districtIsOneContiguousTerritory : Option Bool
  districtIncludesEnclaveTerritory : Option Bool
  deriving Repr

def article18Paragraph4cAssessment (facts : Paragraph4cCase) : Assessment :=
  article18AssessmentOf
    (article18OrFact facts.districtIsOneContiguousTerritory
      facts.districtIncludesEnclaveTerritory)

theorem article18_p4c_noncontiguous_non_enclave_is_prohibited :
    article18Paragraph4cAssessment
      { districtIsOneContiguousTerritory := some false
        districtIncludesEnclaveTerritory := some false } = .violated ∧
    article18Paragraph4cAssessment
      { districtIsOneContiguousTerritory := some false
        districtIncludesEnclaveTerritory := some true } = .satisfied := by
  decide

/-! Paragraph 5: territorial and municipal organization are additional
mandatory considerations; they do not replace the paragraph 4 constraints. -/

structure Paragraph5Case where
  paragraph4RequirementsSatisfied : Option Bool
  subjectAdministrativeTerritorialStructureConsidered : Option Bool
  municipalTerritoriesConsidered : Option Bool
  deriving Repr

def article18Paragraph5Assessment (facts : Paragraph5Case) : Assessment :=
  article18AllRequired
    [ facts.paragraph4RequirementsSatisfied
    , facts.subjectAdministrativeTerritorialStructureConsidered
    , facts.municipalTerritoriesConsidered
    ]

/-! Paragraph 7: publication includes the graphic scheme and occurs within
five days after approval. -/

structure Paragraph7Case where
  schemeApproved : Option Bool
  publishedByStatutorilyAuthorizedBody : Option Bool
  schemeAndGraphicImagePublished : Option Bool
  daysAfterApproval : Option Nat
  deriving Repr

def article18Paragraph7Assessment (facts : Paragraph7Case) : Assessment :=
  match facts.schemeApproved with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      article18AllRequired
        [ facts.publishedByStatutorilyAuthorizedBody
        , facts.schemeAndGraphicImagePublished
        , article18DaysAtMost facts.daysAfterApproval 5
        ]

theorem article18_p7_publication_deadline_is_five_days :
    article18DaysAtMost (some 5) 5 = some true ∧
    article18DaysAtMost (some 6) 5 = some false := by
  decide

/-! Paragraph 7.1: when a listed legal/municipal change makes the old scheme
unusable, a representative body may approve a replacement within 30 days.
If it does not, the organizing commission must approve it within ten further
days. -/

structure Paragraph71Case where
  existingSchemeCannotBeAppliedDueToListedChange : Option Bool
  representativeBodyApprovedReplacementWithin30Days : Option Bool
  representativeBodyApprovalWasOnOrganizingCommissionProposal : Option Bool
  commissionApprovedReplacementWithin10DaysAfterBodyDeadline : Option Bool
  deriving Repr

def article18Paragraph7_1Assessment (facts : Paragraph71Case) : Assessment :=
  match facts.existingSchemeCannotBeAppliedDueToListedChange with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      match facts.representativeBodyApprovedReplacementWithin30Days with
      | some true =>
          article18AssessmentOf
            facts.representativeBodyApprovalWasOnOrganizingCommissionProposal
      | some false =>
          article18AssessmentOf
            facts.commissionApprovedReplacementWithin10DaysAfterBodyDeadline
      | none => .unresolved

theorem article18_p71_commission_fallback_is_after_the_thirty_day_period :
    article18Paragraph7_1Assessment
      { existingSchemeCannotBeAppliedDueToListedChange := some true
        representativeBodyApprovedReplacementWithin30Days := some false
        representativeBodyApprovalWasOnOrganizingCommissionProposal := none
        commissionApprovedReplacementWithin10DaysAfterBodyDeadline := some true } =
      .satisfied ∧
    article18Paragraph7_1Assessment
      { existingSchemeCannotBeAppliedDueToListedChange := some true
        representativeBodyApprovedReplacementWithin30Days := some false
        representativeBodyApprovalWasOnOrganizingCommissionProposal := none
        commissionApprovedReplacementWithin10DaysAfterBodyDeadline := some false } =
      .violated := by
  decide

theorem article18_p71_representative_body_approval_requires_commission_proposal :
    article18Paragraph7_1Assessment
      { existingSchemeCannotBeAppliedDueToListedChange := some true
        representativeBodyApprovedReplacementWithin30Days := some true
        representativeBodyApprovalWasOnOrganizingCommissionProposal := some true
        commissionApprovedReplacementWithin10DaysAfterBodyDeadline := none } = .satisfied ∧
    article18Paragraph7_1Assessment
      { existingSchemeCannotBeAppliedDueToListedChange := some true
        representativeBodyApprovedReplacementWithin30Days := some true
        representativeBodyApprovalWasOnOrganizingCommissionProposal := some false
        commissionApprovedReplacementWithin10DaysAfterBodyDeadline := none } = .violated := by
  decide

/-! Paragraph 7.2: the monitoring date is 1 July of the year preceding the
year of main elections. The statutory thresholds are strict (>20%, or >40%
in legally qualifying remote/indigenous territories). The nine-month deadline
is represented as a calendar-month fact rather than 270 days. -/

def article18Paragraph7_2DeviationTrigger
    (absoluteDeviation averageNorm : Nat)
    (remoteOrIndigenousTerritory : Option Bool) : Option Bool :=
  if averageNorm = 0 then none else
    match remoteOrIndigenousTerritory with
    | some false => some (article18DeviationExceedsPercent absoluteDeviation averageNorm 20)
    | some true => some (article18DeviationExceedsPercent absoluteDeviation averageNorm 40)
    | none =>
        let exceedsOrdinary := article18DeviationExceedsPercent absoluteDeviation averageNorm 20
        let exceedsSpecial := article18DeviationExceedsPercent absoluteDeviation averageNorm 40
        if exceedsOrdinary == exceedsSpecial then some exceedsOrdinary else none

structure Paragraph72Case where
  mainElectionScheduled : Option Bool
  assessedOnFirstJulyOfYearBeforeMainElection : Option Bool
  absoluteDeviationFromAverageNorm : Nat
  averageRepresentationNorm : Nat
  remoteOrIndigenousTerritoryQualifiesUnderLaw : Option Bool
  allNonCompliantDistrictsWereChanged : Option Bool
  otherDistrictBoundariesChanged : Option Bool
  otherDistrictBoundariesChangedAsConsequenceOfRequiredChanges : Option Bool
  otherChangedDistrictsAlsoComplyWithParagraph4 : Option Bool
  totalDistrictCount : Nat
  districtsRequiringBoundaryChange : Nat
  representativeBodyChangesWereOnOrganizingCommissionProposal : Option Bool
  newSchemeApprovedWhenMoreThanHalfRequireChange : Option Bool
  representativeBodyCompletedChangesAtLeastNineCalendarMonthsBeforeVoting : Option Bool
  commissionCompletedChangesWithin30DaysAfterMissedDeadline : Option Bool
  deriving Repr

def article18Paragraph7_2Trigger (facts : Paragraph72Case) : Option Bool :=
  article18AndFact facts.mainElectionScheduled
    (article18AndFact facts.assessedOnFirstJulyOfYearBeforeMainElection
      (article18Paragraph7_2DeviationTrigger facts.absoluteDeviationFromAverageNorm
        facts.averageRepresentationNorm facts.remoteOrIndigenousTerritoryQualifiesUnderLaw))

def article18MoreThanHalfOfDistrictsRequireBoundaryChange
    (totalDistrictCount districtsRequiringBoundaryChange : Nat) : Option Bool :=
  if totalDistrictCount = 0 || totalDistrictCount < districtsRequiringBoundaryChange then none
  else some (2 * districtsRequiringBoundaryChange > totalDistrictCount)

def article18Paragraph7_2BoundaryScope (facts : Paragraph72Case) : Option Bool :=
  article18AndFacts
    [ facts.allNonCompliantDistrictsWereChanged
    , article18RequiredWhen facts.otherDistrictBoundariesChanged
        (article18AndFact facts.otherDistrictBoundariesChangedAsConsequenceOfRequiredChanges
          facts.otherChangedDistrictsAlsoComplyWithParagraph4)
    , article18RequiredWhen
        (article18MoreThanHalfOfDistrictsRequireBoundaryChange
          facts.totalDistrictCount facts.districtsRequiringBoundaryChange)
        facts.newSchemeApprovedWhenMoreThanHalfRequireChange
    ]

def article18Paragraph7_2Assessment (facts : Paragraph72Case) : Assessment :=
  match article18Paragraph7_2Trigger facts with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      article18AllRequired
        [ article18Paragraph7_2BoundaryScope facts
        , match facts.representativeBodyCompletedChangesAtLeastNineCalendarMonthsBeforeVoting with
          | some true => facts.representativeBodyChangesWereOnOrganizingCommissionProposal
          | some false => facts.commissionCompletedChangesWithin30DaysAfterMissedDeadline
          | none => none
        ]

theorem article18_p72_twenty_percent_threshold_is_strict :
    article18DeviationExceedsPercent 200 1000 20 = false ∧
    article18DeviationExceedsPercent 201 1000 20 = true := by
  decide

theorem article18_p72_remote_threshold_is_strictly_forty_percent :
    article18Paragraph7_2DeviationTrigger 400 1000 (some true) = some false ∧
    article18Paragraph7_2DeviationTrigger 401 1000 (some true) = some true := by
  decide

theorem article18_p72_unknown_territory_status_can_still_prove_no_trigger :
    article18Paragraph7_2DeviationTrigger 100 1000 none = some false ∧
    article18Paragraph7_2DeviationTrigger 500 1000 none = some true ∧
    article18Paragraph7_2DeviationTrigger 300 1000 none = none := by
  decide

theorem article18_p72_more_than_half_districts_test_is_strict :
    article18MoreThanHalfOfDistrictsRequireBoundaryChange 10 5 = some false ∧
    article18MoreThanHalfOfDistrictsRequireBoundaryChange 10 6 = some true ∧
    article18MoreThanHalfOfDistrictsRequireBoundaryChange 0 0 = none ∧
    article18MoreThanHalfOfDistrictsRequireBoundaryChange 10 11 = none := by
  decide

theorem article18_p72_neighbouring_district_changes_must_be_caused_and_compliant :
    article18Paragraph7_2BoundaryScope
      { mainElectionScheduled := some true
        assessedOnFirstJulyOfYearBeforeMainElection := some true
        absoluteDeviationFromAverageNorm := 250
        averageRepresentationNorm := 1000
        remoteOrIndigenousTerritoryQualifiesUnderLaw := some false
        allNonCompliantDistrictsWereChanged := some true
        otherDistrictBoundariesChanged := some true
        otherDistrictBoundariesChangedAsConsequenceOfRequiredChanges := some false
        otherChangedDistrictsAlsoComplyWithParagraph4 := some true
        totalDistrictCount := 10
        districtsRequiringBoundaryChange := 1
        representativeBodyChangesWereOnOrganizingCommissionProposal := some true
        newSchemeApprovedWhenMoreThanHalfRequireChange := none
        representativeBodyCompletedChangesAtLeastNineCalendarMonthsBeforeVoting := some true
        commissionCompletedChangesWithin30DaysAfterMissedDeadline := none } = some false ∧
    article18Paragraph7_2BoundaryScope
      { mainElectionScheduled := some true
        assessedOnFirstJulyOfYearBeforeMainElection := some true
        absoluteDeviationFromAverageNorm := 250
        averageRepresentationNorm := 1000
        remoteOrIndigenousTerritoryQualifiesUnderLaw := some false
        allNonCompliantDistrictsWereChanged := some true
        otherDistrictBoundariesChanged := some true
        otherDistrictBoundariesChangedAsConsequenceOfRequiredChanges := some true
        otherChangedDistrictsAlsoComplyWithParagraph4 := some true
        totalDistrictCount := 10
        districtsRequiringBoundaryChange := 1
        representativeBodyChangesWereOnOrganizingCommissionProposal := some true
        newSchemeApprovedWhenMoreThanHalfRequireChange := none
        representativeBodyCompletedChangesAtLeastNineCalendarMonthsBeforeVoting := some true
        commissionCompletedChangesWithin30DaysAfterMissedDeadline := none } = some true := by
  decide

theorem article18_p72_new_scheme_is_required_when_more_than_half_need_change :
    article18Paragraph7_2BoundaryScope
      { mainElectionScheduled := some true
        assessedOnFirstJulyOfYearBeforeMainElection := some true
        absoluteDeviationFromAverageNorm := 250
        averageRepresentationNorm := 1000
        remoteOrIndigenousTerritoryQualifiesUnderLaw := some false
        allNonCompliantDistrictsWereChanged := some true
        otherDistrictBoundariesChanged := some false
        otherDistrictBoundariesChangedAsConsequenceOfRequiredChanges := none
        otherChangedDistrictsAlsoComplyWithParagraph4 := none
        totalDistrictCount := 10
        districtsRequiringBoundaryChange := 6
        representativeBodyChangesWereOnOrganizingCommissionProposal := some true
        newSchemeApprovedWhenMoreThanHalfRequireChange := some false
        representativeBodyCompletedChangesAtLeastNineCalendarMonthsBeforeVoting := some true
        commissionCompletedChangesWithin30DaysAfterMissedDeadline := none } = some false := by
  decide

/-! Paragraph 8: the five-mandate ceiling is waived only for the two named
municipal-election cases. -/

structure Paragraph8Case where
  isMultiMemberDistrict : Option Bool
  mandates : Nat
  ruralSettlementElection : Option Bool
  municipalDistrictFormedWithinPollingPrecinct : Option Bool
  deriving Repr

def article18Paragraph8Exception (facts : Paragraph8Case) : Option Bool :=
  article18OrFact facts.ruralSettlementElection
    facts.municipalDistrictFormedWithinPollingPrecinct

def article18Paragraph8Assessment (facts : Paragraph8Case) : Assessment :=
  match facts.isMultiMemberDistrict with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      if facts.mandates ≤ 5 then .satisfied
      else article18AssessmentOf (article18Paragraph8Exception facts)

theorem article18_p8_five_mandate_boundary_and_both_exceptions :
    article18Paragraph8Assessment
      { isMultiMemberDistrict := some true
        mandates := 5
        ruralSettlementElection := some false
        municipalDistrictFormedWithinPollingPrecinct := some false } = .satisfied ∧
    article18Paragraph8Assessment
      { isMultiMemberDistrict := some true
        mandates := 6
        ruralSettlementElection := some true
        municipalDistrictFormedWithinPollingPrecinct := some false } = .satisfied ∧
    article18Paragraph8Assessment
      { isMultiMemberDistrict := some true
        mandates := 6
        ruralSettlementElection := some false
        municipalDistrictFormedWithinPollingPrecinct := some true } = .satisfied ∧
    article18Paragraph8Assessment
      { isMultiMemberDistrict := some true
        mandates := 6
        ruralSettlementElection := some false
        municipalDistrictFormedWithinPollingPrecinct := some false } = .violated := by
  decide

theorem article18_unknown_legal_facts_remain_unresolved :
    article18Paragraph7Assessment
      { schemeApproved := some true
        publishedByStatutorilyAuthorizedBody := none
        schemeAndGraphicImagePublished := none
        daysAfterApproval := some 3 } = .unresolved ∧
    article18Paragraph4cAssessment
      { districtIsOneContiguousTerritory := none
        districtIncludesEnclaveTerritory := some false } = .unresolved := by
  decide

end RFElectionLaw.Article18Semantics
