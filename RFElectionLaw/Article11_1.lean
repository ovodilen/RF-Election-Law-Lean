/-!
Provisional formalization of Article 11.1 of Federal Law No. 67-FZ.

The model represents the four statutory time-computation rules as explicit
relations over a normalized day index and, for paragraph 1, an event/action
moment. It does not parse dates, determine the legal event, or classify a
statutory period as calendar or working days from external context.

Source under analysis: user-provided export recorded in data/source_intake.json,
original-file SHA-256
47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba.

The supplied export was received over unencrypted HTTP. The digest identifies
the bytes supplied for analysis but does not authenticate the portal origin.
The original file is not yet committed as an archive artifact. This module is
therefore a provisional model and does not advance data/coverage.json.
-/

namespace RFElectionLaw

/-- A normalized event or action moment. The minute is within the civil day;
timezone conversion is an external input. -/
structure ElectoralMoment where
  day : Nat
  minuteOfDay : Nat
  minuteOfDay_lt_1440 : minuteOfDay < 1440
  deriving Repr

/-- Moment ordering: a later calendar day is later regardless of its time;
on the same day, the minute-of-day is compared. -/
def ElectoralMoment.notBefore (eventMoment actionMoment : ElectoralMoment) : Prop :=
  eventMoment.day < actionMoment.day ∨
    (eventMoment.day = actionMoment.day ∧
      eventMoment.minuteOfDay ≤ actionMoment.minuteOfDay)

/-- Paragraph 1 starts on the calendar date of the event. -/
def article11_1Paragraph1FirstDay (eventMoment : ElectoralMoment) : Nat :=
  eventMoment.day

/-- Paragraph 1 allows an action only at or after the event's actual moment. -/
def article11_1Paragraph1Allows
    (eventMoment actionMoment : ElectoralMoment) : Prop :=
  ElectoralMoment.notBefore eventMoment actionMoment

theorem article11_1Paragraph1_allows_at_event_moment
    (eventMoment : ElectoralMoment) :
    article11_1Paragraph1Allows eventMoment eventMoment := by
  simp [article11_1Paragraph1Allows, ElectoralMoment.notBefore]

theorem article11_1Paragraph1_rejects_earlier_time_on_same_day
    (eventMoment actionMoment : ElectoralMoment)
    (hSameDay : actionMoment.day = eventMoment.day)
    (hEarlier : actionMoment.minuteOfDay < eventMoment.minuteOfDay) :
    ¬ article11_1Paragraph1Allows eventMoment actionMoment := by
  intro hAllowed
  rcases hAllowed with hLaterDay | ⟨hSameDay', hTime⟩
  · rw [hSameDay] at hLaterDay
    exact (Nat.lt_irrefl _ hLaterDay)
  · exact (Nat.not_le_of_gt hEarlier) hTime

/-- Paragraph 2 distinguishes two statutory formulations. -/
inductive Paragraph2DeadlineMode where
  | noLaterThan
  | exactly
  deriving DecidableEq, Repr

/-- The paragraph 2 boundary is the day after which exactly requiredDays
full day-indices remain before the event: actionDay + requiredDays + 1 =
eventDay. noLaterThan permits an earlier day; exactly requires the boundary
day itself. -/
def article11_1Paragraph2Allows
    (mode : Paragraph2DeadlineMode)
    (actionDay eventDay requiredDays : Nat) : Prop :=
  match mode with
  | .noLaterThan => actionDay + requiredDays + 1 ≤ eventDay
  | .exactly => actionDay + requiredDays + 1 = eventDay

theorem article11_1Paragraph2_boundary_is_last_day_in_no_later_than_case
    (actionDay eventDay requiredDays : Nat)
    (hBoundary : actionDay + requiredDays + 1 = eventDay) :
    article11_1Paragraph2Allows .noLaterThan actionDay eventDay requiredDays := by
  exact Nat.le_of_eq hBoundary

theorem article11_1Paragraph2_boundary_is_exact_day_in_exact_case
    (actionDay eventDay requiredDays : Nat)
    (hBoundary : actionDay + requiredDays + 1 = eventDay) :
    article11_1Paragraph2Allows .exactly actionDay eventDay requiredDays := by
  exact hBoundary

/-- Paragraph 3 makes the same statutory boundary the first permitted day:
actionDay + requiredDays + 1 must be at least eventDay. -/
def article11_1Paragraph3Allows
    (actionDay eventDay requiredDays : Nat) : Prop :=
  eventDay ≤ actionDay + requiredDays + 1

theorem article11_1Paragraph3_boundary_is_first_permitted_day
    (actionDay eventDay requiredDays : Nat)
    (hBoundary : actionDay + requiredDays + 1 = eventDay) :
    article11_1Paragraph3Allows actionDay eventDay requiredDays := by
  exact Nat.le_of_eq hBoundary.symm

/-- Paragraph 4 counts from the calendar day after the event and, following
the text literally, ends on the day after the stated number of days expires. -/
def article11_1Paragraph4FirstDay (eventDay : Nat) : Nat :=
  eventDay + 1

def article11_1Paragraph4LastDay (eventDay requiredDays : Nat) : Nat :=
  eventDay + requiredDays + 1

def article11_1Paragraph4Allows
    (eventDay actionDay requiredDays : Nat) : Prop :=
  article11_1Paragraph4FirstDay eventDay ≤ actionDay ∧
    actionDay ≤ article11_1Paragraph4LastDay eventDay requiredDays

theorem article11_1Paragraph4_allows_first_day
    (eventDay requiredDays : Nat) :
    article11_1Paragraph4Allows eventDay
      (article11_1Paragraph4FirstDay eventDay) requiredDays := by
  constructor
  · exact Nat.le_refl _
  · unfold article11_1Paragraph4FirstDay article11_1Paragraph4LastDay
    exact Nat.add_le_add_right (Nat.le_add_right eventDay requiredDays) 1

theorem article11_1Paragraph4_allows_last_day
    (eventDay requiredDays : Nat) :
    article11_1Paragraph4Allows eventDay
      (article11_1Paragraph4LastDay eventDay requiredDays) requiredDays := by
  constructor
  · unfold article11_1Paragraph4FirstDay article11_1Paragraph4LastDay
    exact Nat.add_le_add_right (Nat.le_add_right eventDay requiredDays) 1
  · exact Nat.le_refl _

theorem article11_1Paragraph4_excludes_event_day
    (eventDay requiredDays : Nat) :
    ¬ article11_1Paragraph4Allows eventDay eventDay requiredDays := by
  intro hAllowed
  exact (Nat.not_le_of_gt (Nat.lt_succ_self eventDay)) hAllowed.1

theorem article11_1Paragraph4_excludes_day_after_last_day
    (eventDay requiredDays : Nat) :
    ¬ article11_1Paragraph4Allows eventDay
      (article11_1Paragraph4LastDay eventDay requiredDays + 1) requiredDays := by
  intro hAllowed
  exact (Nat.not_le_of_gt
    (Nat.lt_succ_self (article11_1Paragraph4LastDay eventDay requiredDays))) hAllowed.2

end RFElectionLaw
