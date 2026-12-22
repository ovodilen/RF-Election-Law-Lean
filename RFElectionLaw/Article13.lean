import RFElectionLaw.Article12

namespace RFElectionLaw

/-- Facts needed to assess the emergency-related bar in Article 13(1).
The territorial scope, existence of a relevant regime, dates, and statutory
exceptions are externally established legal facts. -/
structure Article13Paragraph1Facts where
  referendumTerritoryCovered : Bool
  martialOrEmergencyRegimeInForce : Bool
  withinThreeMonthsAfterCancellation : Bool
  exceptionUnderArticle10_1Paragraph8 : Bool
  exceptionUnderArticle10_1Paragraph11 : Bool
  deriving Repr

/-- Article 13(1) bars appointment and conduct while the relevant regime is
in force or during the three-month post-cancellation period, except for the
cases referred to in Article 10.1(8) and (11). -/
def article13Paragraph1BarsReferendum
    (facts : Article13Paragraph1Facts) : Bool :=
  facts.referendumTerritoryCovered &&
    (facts.martialOrEmergencyRegimeInForce ||
      facts.withinThreeMonthsAfterCancellation) &&
    !(facts.exceptionUnderArticle10_1Paragraph8 ||
      facts.exceptionUnderArticle10_1Paragraph11)

theorem article13Paragraph1_bars_during_relevant_emergency_regime
    (facts : Article13Paragraph1Facts)
    (hTerritory : facts.referendumTerritoryCovered = true)
    (hRegime : facts.martialOrEmergencyRegimeInForce = true)
    (hNoException :
      facts.exceptionUnderArticle10_1Paragraph8 = false ∧
        facts.exceptionUnderArticle10_1Paragraph11 = false) :
    article13Paragraph1BarsReferendum facts = true := by
  simp [article13Paragraph1BarsReferendum, hTerritory, hRegime,
    hNoException.1, hNoException.2]

theorem article13Paragraph1_allows_article10_1_paragraph8_exception
    (facts : Article13Paragraph1Facts)
    (hException : facts.exceptionUnderArticle10_1Paragraph8 = true) :
    article13Paragraph1BarsReferendum facts = false := by
  simp [article13Paragraph1BarsReferendum, hException]

theorem article13Paragraph1_allows_article10_1_paragraph11_exception
    (facts : Article13Paragraph1Facts)
    (hException : facts.exceptionUnderArticle10_1Paragraph11 = true) :
    article13Paragraph1BarsReferendum facts = false := by
  simp [article13Paragraph1BarsReferendum, hException]

theorem article13Paragraph1_does_not_bar_after_three_month_period
    (facts : Article13Paragraph1Facts)
    (hNoRegime : facts.martialOrEmergencyRegimeInForce = false)
    (hExpired : facts.withinThreeMonthsAfterCancellation = false) :
    article13Paragraph1BarsReferendum facts = false := by
  simp [article13Paragraph1BarsReferendum, hNoRegime, hExpired]

theorem article13Paragraph1_does_not_bar_outside_covered_territory
    (facts : Article13Paragraph1Facts)
    (hOutside : facts.referendumTerritoryCovered = false) :
    article13Paragraph1BarsReferendum facts = false := by
  simp [article13Paragraph1BarsReferendum, hOutside]

/-- The kinds of bodies named by Article 13(2). Whether a body is empowered
to appoint the particular referendum is an additional legal input. -/
inductive AppointmentDecisionAuthority where
  | subjectStateAuthority
  | localGovernment
  | other
  deriving DecidableEq, Repr

structure Article13Paragraph2Facts where
  authority : AppointmentDecisionAuthority
  authorizedToAppointThisReferendum : Bool
  initiativeViolatesApplicablePreparationOrConductActs : Bool
  deriving Repr

/-- Refusal is permitted only to a named kind of authority that is empowered
to appoint this referendum, and only for a violation at the initiative stage. -/
def article13Paragraph2MayRefuse
    (facts : Article13Paragraph2Facts) : Bool :=
  match facts.authority with
  | .subjectStateAuthority | .localGovernment =>
      facts.authorizedToAppointThisReferendum &&
        facts.initiativeViolatesApplicablePreparationOrConductActs
  | .other => false

theorem article13Paragraph2_requires_authorized_subject_or_local_body
    (facts : Article13Paragraph2Facts)
    (hAuthority : facts.authority = .other) :
    article13Paragraph2MayRefuse facts = false := by
  simp [article13Paragraph2MayRefuse, hAuthority]

theorem article13Paragraph2_does_not_allow_refusal_without_initiative_violation
    (facts : Article13Paragraph2Facts)
    (hNoViolation :
      facts.initiativeViolatesApplicablePreparationOrConductActs = false) :
    article13Paragraph2MayRefuse facts = false := by
  cases h : facts.authority <;>
    simp [article13Paragraph2MayRefuse, h, hNoViolation]

theorem article13Paragraph2_does_not_allow_refusal_without_appointment_authority
    (facts : Article13Paragraph2Facts)
    (hNotAuthorized : facts.authorizedToAppointThisReferendum = false) :
    article13Paragraph2MayRefuse facts = false := by
  cases h : facts.authority <;>
    simp [article13Paragraph2MayRefuse, h, hNotAuthorized]

/-- Legal instruments named by Article 13(3). Applicability of the instrument
to the particular referendum level is kept as an explicit legal input; this
module does not infer a competence distribution from the sentence's grammar. -/
inductive RepeatQuestionPeriodAuthority where
  | subjectLaw
  | municipalCharter
  | other
  deriving DecidableEq, Repr

structure Article13Paragraph3Facts where
  level : ReferendumLevel
  authority : RepeatQuestionPeriodAuthority
  authorityApplicableToThisReferendum : Bool
  sameWordingOrMeaningAsPreviousQuestion : Bool
  periodEstablishedByInstrument : Bool
  resultsOfficiallyPublished : Bool
  periodDoesNotExceedTwoYears : Bool
  periodStillInForce : Bool
  deriving Repr

/-- Article 13(3) permits a subject-level or local repeat-question standstill
when a listed, applicable instrument establishes it, the previous results
were officially published, and the period is within the two-year ceiling and
has not expired. Calendar-date arithmetic is an external input. -/
def article13Paragraph3BarsRepeatedQuestion
    (facts : Article13Paragraph3Facts) : Bool :=
  match facts.level with
  | .federal => false
  | .subject | .local =>
      facts.authority != .other &&
        facts.authorityApplicableToThisReferendum &&
        facts.sameWordingOrMeaningAsPreviousQuestion &&
        facts.periodEstablishedByInstrument &&
        facts.resultsOfficiallyPublished &&
        facts.periodDoesNotExceedTwoYears &&
        facts.periodStillInForce

theorem article13Paragraph3_applies_only_to_subject_or_local
    (facts : Article13Paragraph3Facts)
    (hFederal : facts.level = .federal) :
    article13Paragraph3BarsRepeatedQuestion facts = false := by
  simp [article13Paragraph3BarsRepeatedQuestion, hFederal]

theorem article13Paragraph3_requires_same_meaning_question
    (facts : Article13Paragraph3Facts)
    (hDifferent : facts.sameWordingOrMeaningAsPreviousQuestion = false) :
    article13Paragraph3BarsRepeatedQuestion facts = false := by
  cases h : facts.level <;>
    simp [article13Paragraph3BarsRepeatedQuestion, h, hDifferent]

theorem article13Paragraph3_caps_period_at_two_years
    (facts : Article13Paragraph3Facts)
    (hTooLong : facts.periodDoesNotExceedTwoYears = false) :
    article13Paragraph3BarsRepeatedQuestion facts = false := by
  cases h : facts.level <;>
    simp [article13Paragraph3BarsRepeatedQuestion, h, hTooLong]

theorem article13Paragraph3_requires_official_publication_and_current_period
    (facts : Article13Paragraph3Facts)
    (hPublished : facts.resultsOfficiallyPublished = true)
    (hCurrent : facts.periodStillInForce = true)
    (hLevel : facts.level ≠ .federal)
    (hAuthority : facts.authority ≠ .other)
    (hApplicable : facts.authorityApplicableToThisReferendum = true)
    (hSame : facts.sameWordingOrMeaningAsPreviousQuestion = true)
    (hEstablished : facts.periodEstablishedByInstrument = true)
    (hWithinLimit : facts.periodDoesNotExceedTwoYears = true) :
    article13Paragraph3BarsRepeatedQuestion facts = true := by
  cases h : facts.level with
  | federal => exact (hLevel h).elim
  | subject =>
      simp [article13Paragraph3BarsRepeatedQuestion, h, hAuthority,
        hApplicable, hSame, hEstablished, hPublished, hCurrent, hWithinLimit]
  | «local» =>
      simp [article13Paragraph3BarsRepeatedQuestion, h, hAuthority,
        hApplicable, hSame, hEstablished, hPublished, hCurrent, hWithinLimit]

/-- The only statutory grounds or refusal circumstances represented by
Article 13(1)-(3). Paragraph 2 is discretionary refusal, not an automatic bar. -/
inductive Article13StatutoryGround where
  | emergencyRegimeOrThreeMonthPeriod
  | violationAtInitiativeStage
  | repeatQuestionDuringEstablishedPeriod
  deriving DecidableEq, Repr

theorem article13Paragraph4_ground_list_is_exhaustive
    (ground : Article13StatutoryGround) :
    ground = .emergencyRegimeOrThreeMonthPeriod ∨
      ground = .violationAtInitiativeStage ∨
      ground = .repeatQuestionDuringEstablishedPeriod := by
  cases ground <;> simp

end RFElectionLaw
