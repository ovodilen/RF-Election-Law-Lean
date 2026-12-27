import RFElectionLaw.Article13
import RFElectionLaw.Semantics.Assessment

/-!
Evidence-aware executable semantics for Article 13 of Federal Law No. 67-FZ.

The existing Article13.lean Bool API remains unchanged. This module adds
Option-valued evidence and four-valued legal assessments so missing facts are
not silently interpreted as false. It evaluates the actual appointment or
conduct of a referendum separately from the facts that trigger a statutory
bar or permission.

Current-text cross-check: ConsultantPlus, Federal Law No. 67-FZ, edition
dated 26 July 2026, Article 13:
https://www.consultant.ru/document/cons_doc_LAW_37119/2315e9160e817aa99b91720c6a3bb3757502a15d/

The provider's transition note mentions election-appointed relationships;
this module does not silently extend that note to referendum relationships.
The repository's base-law copy remains a user-provided HTTP copy and is not
authenticated by this semantic module.
-/

namespace RFElectionLaw.Article13Semantics

open RFElectionLaw.Semantics

abbrev Assessment := RFElectionLaw.Semantics.Assessment

/-! Article 13(1): territorial scope, an emergency/martial-law interval, and
the two express Article 10.1 exceptions are separate input facts. -/

structure Paragraph1Evidence where
  referendumTerritoryCovered : Option Bool
  martialOrEmergencyRegimeInForce : Option Bool
  withinThreeMonthsAfterCancellation : Option Bool
  exceptionUnderArticle10_1Paragraph8 : Option Bool
  exceptionUnderArticle10_1Paragraph11 : Option Bool
  referendumAppointedOrConducted : Option Bool
  deriving Repr

def paragraph1BarTrigger (facts : Paragraph1Evidence) : Option Bool :=
  andFacts
    [ facts.referendumTerritoryCovered
    , orFact facts.martialOrEmergencyRegimeInForce
        facts.withinThreeMonthsAfterCancellation
    , negateFact (orFact facts.exceptionUnderArticle10_1Paragraph8
        facts.exceptionUnderArticle10_1Paragraph11)
    ]

def paragraph1Assessment (facts : Paragraph1Evidence) : Assessment :=
  prohibitionAssessment (paragraph1BarTrigger facts)
    facts.referendumAppointedOrConducted

theorem article13_p1_unknown_trigger_is_not_assumed_absent :
    paragraph1Assessment
      { referendumTerritoryCovered := some true
        martialOrEmergencyRegimeInForce := none
        withinThreeMonthsAfterCancellation := none
        exceptionUnderArticle10_1Paragraph8 := none
        exceptionUnderArticle10_1Paragraph11 := none
        referendumAppointedOrConducted := some true } = .unresolved := by
  rfl

theorem article13_p1_express_exception_defeats_unknown_emergency_fact :
    paragraph1Assessment
      { referendumTerritoryCovered := some true
        martialOrEmergencyRegimeInForce := none
        withinThreeMonthsAfterCancellation := none
        exceptionUnderArticle10_1Paragraph8 := some true
        exceptionUnderArticle10_1Paragraph11 := none
        referendumAppointedOrConducted := some true } = .notApplicable := by
  rfl

theorem article13_p1_no_referendum_action_is_not_a_prohibition_breach :
    paragraph1Assessment
      { referendumTerritoryCovered := some true
        martialOrEmergencyRegimeInForce := some true
        withinThreeMonthsAfterCancellation := some false
        exceptionUnderArticle10_1Paragraph8 := some false
        exceptionUnderArticle10_1Paragraph11 := some false
        referendumAppointedOrConducted := some false } = .satisfied := by
  rfl

/-! Article 13(2): refusal is a permission, not a duty. A refusal is lawful
only when the actor is a named appointing authority and initiative-stage
illegality is established. -/

structure Paragraph2Evidence where
  authority : Option AppointmentDecisionAuthority
  authorizedToAppointThisReferendum : Option Bool
  initiativeViolatesApplicablePreparationOrConductActs : Option Bool
  refusalMade : Option Bool
  deriving Repr

def paragraph2PermissionTrigger (facts : Paragraph2Evidence) : Option Bool :=
  match facts.authority with
  | none => none
  | some .subjectStateAuthority | some .localGovernment =>
      facts.authorizedToAppointThisReferendum
  | some .other => some false

def paragraph2RefusalAssessment (facts : Paragraph2Evidence) : Assessment :=
  conditionalPermission (paragraph2PermissionTrigger facts) facts.refusalMade
    facts.initiativeViolatesApplicablePreparationOrConductActs

theorem article13_p2_no_refusal_is_not_a_duty_breach :
    paragraph2RefusalAssessment
      { authority := some .subjectStateAuthority
        authorizedToAppointThisReferendum := none
        initiativeViolatesApplicablePreparationOrConductActs := none
        refusalMade := some false } = .notApplicable := by
  rfl

theorem article13_p2_unknown_authority_stays_unresolved :
    paragraph2RefusalAssessment
      { authority := none
        authorizedToAppointThisReferendum := some true
        initiativeViolatesApplicablePreparationOrConductActs := some true
        refusalMade := some true } = .unresolved := by
  rfl

theorem article13_p2_known_other_authority_remains_violated :
    paragraph2RefusalAssessment
      { authority := some .other
        authorizedToAppointThisReferendum := some true
        initiativeViolatesApplicablePreparationOrConductActs := some true
        refusalMade := some true } = .violated := by
  rfl

theorem article13_p2_unknown_refusal_by_unauthorized_authority_stays_unresolved :
    paragraph2RefusalAssessment
      { authority := some .other
        authorizedToAppointThisReferendum := some false
        initiativeViolatesApplicablePreparationOrConductActs := none
        refusalMade := none } = .unresolved := by
  rfl

theorem article13_p2_refusal_by_unnamed_authority_is_violated :
    paragraph2RefusalAssessment
      { authority := some .other
        authorizedToAppointThisReferendum := some true
        initiativeViolatesApplicablePreparationOrConductActs := some true
        refusalMade := some true } = .violated := by
  rfl

theorem article13_p2_unknown_authority_or_initiative_facts_stay_unresolved :
    paragraph2RefusalAssessment
      { authority := some .localGovernment
        authorizedToAppointThisReferendum := some true
        initiativeViolatesApplicablePreparationOrConductActs := none
        refusalMade := some true } = .unresolved := by
  rfl

/-! Article 13(3): the standstill applies only to subject/local referenda,
under a listed instrument, for the same-meaning question, after official
publication, and for a period not exceeding two years that is still in force.
Calendar arithmetic and legal applicability of the instrument remain inputs. -/

structure Paragraph3Evidence where
  level : ReferendumLevel
  authority : Option RepeatQuestionPeriodAuthority
  authorityApplicableToThisReferendum : Option Bool
  sameWordingOrMeaningAsPreviousQuestion : Option Bool
  periodEstablishedByInstrument : Option Bool
  resultsOfficiallyPublished : Option Bool
  periodDoesNotExceedTwoYears : Option Bool
  periodStillInForce : Option Bool
  repeatedQuestionAppointedOrConducted : Option Bool
  deriving Repr

def paragraph3StandstillTrigger (facts : Paragraph3Evidence) : Option Bool :=
  match facts.level, facts.authority with
  | .federal, _ => some false
  | _, none => none
  | _, some .other => some false
  | .subject, some _ | .local, some _ =>
      andFacts
        [ facts.authorityApplicableToThisReferendum
        , facts.sameWordingOrMeaningAsPreviousQuestion
        , facts.periodEstablishedByInstrument
        , facts.resultsOfficiallyPublished
        , facts.periodDoesNotExceedTwoYears
        , facts.periodStillInForce
        ]

def paragraph3Assessment (facts : Paragraph3Evidence) : Assessment :=
  prohibitionAssessment (paragraph3StandstillTrigger facts)
    facts.repeatedQuestionAppointedOrConducted

theorem article13_p3_federal_referendum_is_outside_local_standstill :
    paragraph3Assessment
      { level := .federal
        authority := some .subjectLaw
        authorityApplicableToThisReferendum := some true
        sameWordingOrMeaningAsPreviousQuestion := some true
        periodEstablishedByInstrument := some true
        resultsOfficiallyPublished := some true
        periodDoesNotExceedTwoYears := some true
        periodStillInForce := some true
        repeatedQuestionAppointedOrConducted := some true } = .notApplicable := by
  rfl

theorem article13_p3_unknown_authority_stays_unresolved :
    paragraph3Assessment
      { level := .subject
        authority := none
        authorityApplicableToThisReferendum := some true
        sameWordingOrMeaningAsPreviousQuestion := some true
        periodEstablishedByInstrument := some true
        resultsOfficiallyPublished := some true
        periodDoesNotExceedTwoYears := some true
        periodStillInForce := some true
        repeatedQuestionAppointedOrConducted := some true } = .unresolved := by
  rfl

theorem article13_p3_known_other_authority_does_not_establish_standstill :
    paragraph3Assessment
      { level := .subject
        authority := some .other
        authorityApplicableToThisReferendum := some true
        sameWordingOrMeaningAsPreviousQuestion := some true
        periodEstablishedByInstrument := some true
        resultsOfficiallyPublished := some true
        periodDoesNotExceedTwoYears := some true
        periodStillInForce := some true
        repeatedQuestionAppointedOrConducted := some true } = .notApplicable := by
  rfl

theorem article13_p3_unknown_same_meaning_fact_stays_unresolved :
    paragraph3Assessment
      { level := .subject
        authority := some .subjectLaw
        authorityApplicableToThisReferendum := some true
        sameWordingOrMeaningAsPreviousQuestion := none
        periodEstablishedByInstrument := some true
        resultsOfficiallyPublished := some true
        periodDoesNotExceedTwoYears := some true
        periodStillInForce := some true
        repeatedQuestionAppointedOrConducted := some true } = .unresolved := by
  rfl

theorem article13_p3_known_expired_period_defeats_unknown_other_facts :
    paragraph3Assessment
      { level := .local
        authority := some .municipalCharter
        authorityApplicableToThisReferendum := none
        sameWordingOrMeaningAsPreviousQuestion := none
        periodEstablishedByInstrument := none
        resultsOfficiallyPublished := none
        periodDoesNotExceedTwoYears := some true
        periodStillInForce := some false
        repeatedQuestionAppointedOrConducted := some true } = .notApplicable := by
  rfl

/-! Article 13(4): no additional circumstances may be established to exclude
the appointment or conduct of a referendum. -/

def paragraph4AdditionalExclusionAssessment
    (additionalExclusionUsed : Option Bool) : Assessment :=
  assessmentOf (negateFact additionalExclusionUsed)

theorem article13_p4_additional_exclusion_is_a_violation :
    paragraph4AdditionalExclusionAssessment (some true) = .violated := by
  rfl

theorem article13_p4_unknown_use_of_additional_exclusion_stays_unresolved :
    paragraph4AdditionalExclusionAssessment none = .unresolved := by
  rfl

theorem article13_p4_no_additional_exclusion_is_satisfied :
    paragraph4AdditionalExclusionAssessment (some false) = .satisfied := by
  rfl

end RFElectionLaw.Article13Semantics
