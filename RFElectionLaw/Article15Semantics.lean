import RFElectionLaw.Article15
import RFElectionLaw.Semantics.Assessment

/-!
Evidence-aware executable semantics for Article 15 of Federal Law No. 67-FZ.

All Boolean legal facts and numeric deadlines are Option-valued. Missing
calendar classification, authority, publication and timing evidence remains
unresolved. The legacy Bool API in Article15.lean is preserved.
-/

namespace RFElectionLaw.Article15Semantics

open RFElectionLaw.Semantics

abbrev Assessment := RFElectionLaw.Semantics.Assessment

/-! Article 15(1): appointment and conduct are mandatory when both the
applicable initiative procedure and its deadlines have been complied with. -/

structure Paragraph1Evidence where
  initiativeProcedureComplied : Option Bool
  initiativeDeadlinesComplied : Option Bool
  referendumAppointedOrConducted : Option Bool
  deriving Repr

def paragraph1Trigger (facts : Paragraph1Evidence) : Option Bool :=
  andFact facts.initiativeProcedureComplied facts.initiativeDeadlinesComplied

def paragraph1Assessment (facts : Paragraph1Evidence) : Assessment :=
  conditionalDuty (paragraph1Trigger facts)
    facts.referendumAppointedOrConducted

theorem article15_p1_unknown_procedure_stays_unresolved :
    paragraph1Assessment
      { initiativeProcedureComplied := none
        initiativeDeadlinesComplied := some true
        referendumAppointedOrConducted := some false } = .unresolved := by
  rfl

theorem article15_p1_noncompliant_initiative_creates_no_appointment_duty :
    paragraph1Assessment
      { initiativeProcedureComplied := some false
        initiativeDeadlinesComplied := none
        referendumAppointedOrConducted := some false } = .notApplicable := by
  rfl

theorem article15_p1_compliant_initiative_requires_appointment :
    paragraph1Assessment
      { initiativeProcedureComplied := some true
        initiativeDeadlinesComplied := some true
        referendumAppointedOrConducted := some false } = .violated := by
  rfl

/-! Article 15(2): a prior merits decision is not a lawful ground to exclude
a referendum on that question. -/

def paragraph2MeritsDecisionAssessment
    (refusalBasedOnPriorMeritsDecision : Option Bool) : Assessment :=
  assessmentOf (negateFact refusalBasedOnPriorMeritsDecision)

theorem article15_p2_merits_decision_is_not_a_refusal_ground :
    paragraph2MeritsDecisionAssessment (some true) = .violated := by
  rfl

theorem article15_p2_unknown_reason_stays_unresolved :
    paragraph2MeritsDecisionAssessment none = .unresolved := by
  rfl

/-! Paragraphs 3–5: the appointment authority depends on the referendum level,
and the local-court route is a fallback, not an unrestricted alternative. -/

def paragraph3FederalAppointmentAssessment
    (level : ReferendumLevel)
    (appointmentCompliesWithConstitutionAndFederalConstitutionalLaw : Option Bool) :
    Assessment :=
  conditionalDuty (some (level == .federal))
    appointmentCompliesWithConstitutionAndFederalConstitutionalLaw

def paragraph4SubjectAppointmentAssessment
    (level : ReferendumLevel)
    (appointedBySubjectLegislativeBody : Option Bool)
    (compliesWithThisFederalLaw : Option Bool)
    (compliesWithOtherFederalLaw : Option Bool)
    (compliesWithSubjectConstitutionOrCharter : Option Bool)
    (compliesWithSubjectLaw : Option Bool) : Assessment :=
  conditionalDuty (some (level == .subject))
    (andFacts
      [ appointedBySubjectLegislativeBody
      , compliesWithThisFederalLaw
      , compliesWithOtherFederalLaw
      , compliesWithSubjectConstitutionOrCharter
      , compliesWithSubjectLaw
      ])

structure Paragraph5Evidence where
  level : ReferendumLevel
  authority : Option Article15LocalAppointmentAuthority
  representativeBodyExists : Option Bool
  representativeBodyFailedToDecideWithinDeadline : Option Bool
  compliesWithThisFederalLaw : Option Bool
  compliesWithSubjectConstitutionOrCharter : Option Bool
  compliesWithSubjectLaw : Option Bool
  compliesWithMunicipalCharter : Option Bool
  deriving Repr

def paragraph5AuthorityAllowed (facts : Paragraph5Evidence) : Option Bool :=
  match facts.authority with
  | none => none
  | some .municipalRepresentativeBody => facts.representativeBodyExists
  | some .court =>
      orFact (negateFact facts.representativeBodyExists)
        facts.representativeBodyFailedToDecideWithinDeadline
  | some .other => some false

def paragraph5Assessment (facts : Paragraph5Evidence) : Assessment :=
  conditionalDuty (some (facts.level == .local))
    (assessmentAsRequiredFact (allRequired
      [ paragraph5AuthorityAllowed facts
      , facts.compliesWithThisFederalLaw
      , facts.compliesWithSubjectConstitutionOrCharter
      , facts.compliesWithSubjectLaw
      , facts.compliesWithMunicipalCharter
      ]))

theorem article15_p3_nonfederal_referendum_is_not_applicable :
    paragraph3FederalAppointmentAssessment .subject none = .notApplicable := by
  rfl

theorem article15_p4_unknown_source_compliance_is_unresolved :
    paragraph4SubjectAppointmentAssessment .subject (some true) (some true)
      (some true) none (some true) = .unresolved := by
  rfl

theorem article15_p5_court_is_not_authorized_when_body_may_still_decide :
    paragraph5AuthorityAllowed
      { level := .local
        authority := some .court
        representativeBodyExists := some true
        representativeBodyFailedToDecideWithinDeadline := some false
        compliesWithThisFederalLaw := some true
        compliesWithSubjectConstitutionOrCharter := some true
        compliesWithSubjectLaw := some true
        compliesWithMunicipalCharter := some true } = some false := by
  rfl

theorem article15_p5_unknown_authority_stays_unresolved :
    paragraph5Assessment
      { level := .local
        authority := none
        representativeBodyExists := some true
        representativeBodyFailedToDecideWithinDeadline := some false
        compliesWithThisFederalLaw := some true
        compliesWithSubjectConstitutionOrCharter := some true
        compliesWithSubjectLaw := some true
        compliesWithMunicipalCharter := some true } = .unresolved := by
  rfl

theorem article15_p5_known_other_authority_remains_violated :
    paragraph5Assessment
      { level := .local
        authority := some .other
        representativeBodyExists := some true
        representativeBodyFailedToDecideWithinDeadline := some false
        compliesWithThisFederalLaw := some true
        compliesWithSubjectConstitutionOrCharter := some true
        compliesWithSubjectLaw := some true
        compliesWithMunicipalCharter := some true } = .violated := by
  rfl

theorem article15_p5_unknown_court_fallback_fact_stays_unresolved :
    paragraph5Assessment
      { level := .local
        authority := some .court
        representativeBodyExists := some true
        representativeBodyFailedToDecideWithinDeadline := none
        compliesWithThisFederalLaw := some true
        compliesWithSubjectConstitutionOrCharter := some true
        compliesWithSubjectLaw := some true
        compliesWithMunicipalCharter := some true } = .unresolved := by
  rfl

theorem article15_p5_is_only_applicable_to_local_referenda :
    paragraph5Assessment
      { level := .federal
        authority := some .municipalRepresentativeBody
        representativeBodyExists := some true
        representativeBodyFailedToDecideWithinDeadline := some false
        compliesWithThisFederalLaw := some true
        compliesWithSubjectConstitutionOrCharter := some true
        compliesWithSubjectLaw := some true
        compliesWithMunicipalCharter := some true } = .notApplicable ∧
    paragraph5Assessment
      { level := .subject
        authority := some .municipalRepresentativeBody
        representativeBodyExists := some true
        representativeBodyFailedToDecideWithinDeadline := some false
        compliesWithThisFederalLaw := some true
        compliesWithSubjectConstitutionOrCharter := some true
        compliesWithSubjectLaw := some true
        compliesWithMunicipalCharter := some true } = .notApplicable := by
  decide

theorem article15_p5_absent_body_allows_court_fallback :
    paragraph5Assessment
      { level := .local
        authority := some .court
        representativeBodyExists := some false
        representativeBodyFailedToDecideWithinDeadline := none
        compliesWithThisFederalLaw := some true
        compliesWithSubjectConstitutionOrCharter := some true
        compliesWithSubjectLaw := some true
        compliesWithMunicipalCharter := some true } = .satisfied := by
  rfl

/-! Article 15(6): Sunday and holiday exclusions are distinct facts.
Publication lead time is 60 days for federal/subject referenda and 45 days
for local referenda; both limits are inclusive. -/

structure Paragraph6Evidence where
  level : ReferendumLevel
  isSunday : Option Bool
  isPreHoliday : Option Bool
  isNonWorkingHoliday : Option Bool
  isDayAfterNonWorkingHoliday : Option Bool
  sundayDeclaredWorkingDay : Option Bool
  officialPublicationLeadDays : Option Nat
  deriving Repr

def paragraph6VotingDayAllowed (facts : Paragraph6Evidence) : Option Bool :=
  andFacts
    [ facts.isSunday
    , negateFact facts.isPreHoliday
    , negateFact facts.isNonWorkingHoliday
    , negateFact facts.isDayAfterNonWorkingHoliday
    , negateFact facts.sundayDeclaredWorkingDay
    ]

def paragraph6PublicationLeadTimeAllowed (facts : Paragraph6Evidence) :
    Option Bool :=
  match facts.level with
  | .federal | .subject => atLeast facts.officialPublicationLeadDays 60
  | .local => atLeast facts.officialPublicationLeadDays 45

def paragraph6Assessment (facts : Paragraph6Evidence) : Assessment :=
  allRequired
    [ paragraph6VotingDayAllowed facts
    , paragraph6PublicationLeadTimeAllowed facts
    ]

theorem article15_p6_unknown_calendar_fact_is_unresolved :
    paragraph6Assessment
      { level := .local
        isSunday := some true
        isPreHoliday := none
        isNonWorkingHoliday := some false
        isDayAfterNonWorkingHoliday := some false
        sundayDeclaredWorkingDay := some false
        officialPublicationLeadDays := some 45 } = .unresolved := by
  rfl

theorem article15_p6_local_exact_45_day_lead_time_is_satisfied :
    paragraph6PublicationLeadTimeAllowed
      { level := .local
        isSunday := none
        isPreHoliday := none
        isNonWorkingHoliday := none
        isDayAfterNonWorkingHoliday := none
        sundayDeclaredWorkingDay := none
        officialPublicationLeadDays := some 45 } = some true := by
  rfl

theorem article15_p6_subject_59_days_is_insufficient :
    paragraph6PublicationLeadTimeAllowed
      { level := .subject
        isSunday := none
        isPreHoliday := none
        isNonWorkingHoliday := none
        isDayAfterNonWorkingHoliday := none
        sundayDeclaredWorkingDay := none
        officialPublicationLeadDays := some 59 } = some false := by
  rfl

/-! Article 15(7): postponement is a permission for subject/local referenda
only, subject to the 25-day notice, later date, 90-day ceiling, competent
authority and one of the two statutory coincidence purposes. -/

inductive PostponementPurpose where
  | coincideWithAppointedElection
  | coincideWithAnotherAppointedReferendum
  | other
  deriving DecidableEq, Repr

structure Paragraph7Evidence where
  level : ReferendumLevel
  legalInstrumentAllowsPostponement : Option Bool
  bodyAuthorizedToPostpone : Option Bool
  decisionLeadDays : Option Nat
  postponementDelayDays : Option Nat
  purpose : Option PostponementPurpose
  postponementAttempted : Option Bool
  deriving Repr

def paragraph7Conditions (facts : Paragraph7Evidence) : Option Bool :=
  andFacts
    [ facts.legalInstrumentAllowsPostponement
    , facts.bodyAuthorizedToPostpone
    , atLeast facts.decisionLeadDays 25
    , atLeast facts.postponementDelayDays 1
    , atMost facts.postponementDelayDays 90
    , facts.purpose.map (fun purpose => purpose != .other)
    ]

def paragraph7Assessment (facts : Paragraph7Evidence) : Assessment :=
  let levelTrigger := some (facts.level != .federal)
  conditionalPermission levelTrigger facts.postponementAttempted
    (paragraph7Conditions facts)

theorem article15_p7_federal_postponement_is_not_applicable :
    paragraph7Assessment
      { level := .federal
        legalInstrumentAllowsPostponement := some true
        bodyAuthorizedToPostpone := some true
        decisionLeadDays := some 30
        postponementDelayDays := some 30
        purpose := some .coincideWithAppointedElection
        postponementAttempted := some false } = .notApplicable := by
  rfl

/-- The paragraph-7 postponement power does not extend to federal referenda.
If the record does not establish whether an attempted postponement occurred,
the evaluator cannot infer non-exercise from the absent statutory power. -/
theorem article15_p7_unknown_federal_postponement_action_stays_unresolved :
    paragraph7Assessment
      { level := .federal
        legalInstrumentAllowsPostponement := some false
        bodyAuthorizedToPostpone := some false
        decisionLeadDays := none
        postponementDelayDays := none
        purpose := none
        postponementAttempted := none } = .unresolved := by
  rfl

theorem article15_p7_unknown_notice_is_unresolved :
    paragraph7Assessment
      { level := .subject
        legalInstrumentAllowsPostponement := some true
        bodyAuthorizedToPostpone := some true
        decisionLeadDays := none
        postponementDelayDays := some 30
        purpose := some .coincideWithAppointedElection
        postponementAttempted := some true } = .unresolved := by
  rfl

theorem article15_p7_unknown_purpose_stays_unresolved :
    paragraph7Assessment
      { level := .subject
        legalInstrumentAllowsPostponement := some true
        bodyAuthorizedToPostpone := some true
        decisionLeadDays := some 25
        postponementDelayDays := some 30
        purpose := none
        postponementAttempted := some true } = .unresolved := by
  rfl

theorem article15_p7_known_unauthorized_purpose_is_violated :
    paragraph7Assessment
      { level := .local
        legalInstrumentAllowsPostponement := some true
        bodyAuthorizedToPostpone := some true
        decisionLeadDays := some 25
        postponementDelayDays := some 30
        purpose := some .other
        postponementAttempted := some true } = .violated := by
  rfl

theorem article15_p7_both_enumerated_purposes_are_allowed :
    paragraph7Assessment
      { level := .subject
        legalInstrumentAllowsPostponement := some true
        bodyAuthorizedToPostpone := some true
        decisionLeadDays := some 25
        postponementDelayDays := some 90
        purpose := some .coincideWithAppointedElection
        postponementAttempted := some true } = .satisfied ∧
    paragraph7Assessment
      { level := .local
        legalInstrumentAllowsPostponement := some true
        bodyAuthorizedToPostpone := some true
        decisionLeadDays := some 25
        postponementDelayDays := some 90
        purpose := some .coincideWithAnotherAppointedReferendum
        postponementAttempted := some true } = .satisfied := by
  decide

theorem article15_p7_delay_over_90_days_is_violated :
    paragraph7Assessment
      { level := .local
        legalInstrumentAllowsPostponement := some true
        bodyAuthorizedToPostpone := some true
        decisionLeadDays := some 25
        postponementDelayDays := some 91
        purpose := some .coincideWithAnotherAppointedReferendum
        postponementAttempted := some true } = .violated := by
  rfl

theorem article15_p7_no_postponement_decision_is_not_a_breach :
    paragraph7Assessment
      { level := .subject
        legalInstrumentAllowsPostponement := none
        bodyAuthorizedToPostpone := none
        decisionLeadDays := none
        postponementDelayDays := none
        purpose := some .other
        postponementAttempted := some false } = .notApplicable := by
  rfl

/-! Article 15(8): the appointment decision and any paragraph-7 postponement
decision must be officially published in mass media within five days. -/

structure Paragraph8Evidence where
  decisionKind : Article15DecisionKind
  decisionAdopted : Option Bool
  officiallyPublishedInMassMedia : Option Bool
  daysAfterAdoption : Option Nat
  deriving Repr

def paragraph8Assessment (facts : Paragraph8Evidence) : Assessment :=
  conditionalDuty facts.decisionAdopted
    (andFact facts.officiallyPublishedInMassMedia
      (atMost facts.daysAfterAdoption 5))

theorem article15_p8_unknown_publication_date_stays_unresolved :
    paragraph8Assessment
      { decisionKind := .appointment
        decisionAdopted := some true
        officiallyPublishedInMassMedia := some true
        daysAfterAdoption := none } = .unresolved := by
  rfl

theorem article15_p8_absent_decision_is_not_applicable :
    paragraph8Assessment
      { decisionKind := .postponement
        decisionAdopted := some false
        officiallyPublishedInMassMedia := none
        daysAfterAdoption := none } = .notApplicable := by
  rfl

theorem article15_p8_publication_on_fifth_day_is_satisfied :
    paragraph8Assessment
      { decisionKind := .appointment
        decisionAdopted := some true
        officiallyPublishedInMassMedia := some true
        daysAfterAdoption := some 5 } = .satisfied := by
  rfl

end RFElectionLaw.Article15Semantics
