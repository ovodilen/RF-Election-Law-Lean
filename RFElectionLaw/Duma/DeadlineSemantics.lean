import RFElectionLaw.Article11_1Executable

/-!
Shared calendar-day boundary adapters for Federal Law No. 20-FZ.

These adapters deliberately delegate to the executable interpretation of
Federal Law No. 67-FZ, Article 11.1. Their inputs are date offsets from the
event day, not ordinal day numbers in the counted period.

The special Article 11.1 rule applies to election-law periods expressed in
calendar days. Working-day and operational-day periods remain separate and
must use an explicitly supplied working/operational-day coordinate.
-/

namespace RFElectionLaw.Duma.Deadlines

open RFElectionLaw.Article11_1Executable

private def query
    (kind : DeadlineKind)
    (eventDay actionDay requiredDays : Nat) : DeadlineCase :=
  {
    kind := kind
    eventDay := eventDay
    actionDay := actionDay
    eventMinute := ⟨0, by decide⟩
    actionMinute := ⟨0, by decide⟩
    requiredDays := requiredDays
    beforeMode := .noLaterThan
  }

/-- "No later than N days after the event": day 1 is the day after the event,
and Article 11.1(4) includes the date offset N+1 as the final day. -/
def withinCalendarDaysAfterEvent
    (calendarDayOffsetFromEvent allowedDays : Nat) : Bool :=
  paragraphAllows
    (query .afterEvent 0 calendarDayOffsetFromEvent allowedDays)

/-- "No later than N days before the event": Article 11.1(2) places the
last permissible date at offset N+1 before the event. -/
def noLaterThanCalendarDaysBeforeEvent
    (calendarDaysBeforeEvent requiredDays : Nat) : Bool :=
  paragraphAllows
    (query .beforeEvent calendarDaysBeforeEvent 0 requiredDays)

/-- A status or action required on the exact statutory date "N days before
the event" uses the exact-date form of Article 11.1(2). -/
def exactlyCalendarDaysBeforeEvent
    (calendarDaysBeforeEvent requiredDays : Nat) : Bool :=
  paragraphAllows
    ({ query .beforeEvent calendarDaysBeforeEvent 0 requiredDays with
      beforeMode := .exactly })

/-- "Not earlier than N days before the event": Article 11.1(3) makes the
first permissible date the date after which exactly N days remain, i.e.
offset N+1 before the event. Dates closer to the event are also permitted. -/
def notEarlierThanCalendarDaysBeforeEvent
    (calendarDaysBeforeEvent requiredDays : Nat) : Bool :=
  paragraphAllows
    (query .notBeforeEvent calendarDaysBeforeEvent 0 requiredDays)

theorem within_calendar_days_after_event_uses_next_day_and_n_plus_one :
    withinCalendarDaysAfterEvent 0 3 = false ∧
    withinCalendarDaysAfterEvent 1 3 = true ∧
    withinCalendarDaysAfterEvent 3 3 = true ∧
    withinCalendarDaysAfterEvent 4 3 = true ∧
    withinCalendarDaysAfterEvent 5 3 = false := by
  decide

theorem no_later_than_calendar_days_before_event_uses_n_plus_one :
    noLaterThanCalendarDaysBeforeEvent 5 4 = true ∧
    noLaterThanCalendarDaysBeforeEvent 4 4 = false ∧
    noLaterThanCalendarDaysBeforeEvent 6 4 = true := by
  decide

theorem exactly_calendar_days_before_event_uses_n_plus_one :
    exactlyCalendarDaysBeforeEvent 5 4 = false ∧
    exactlyCalendarDaysBeforeEvent 4 4 = false ∧
    exactlyCalendarDaysBeforeEvent 6 4 = true ∧
    exactlyCalendarDaysBeforeEvent 7 4 = false := by
  decide

theorem not_earlier_than_calendar_days_before_event_uses_n_plus_one :
    notEarlierThanCalendarDaysBeforeEvent 5 4 = true ∧
    notEarlierThanCalendarDaysBeforeEvent 4 4 = true ∧
    notEarlierThanCalendarDaysBeforeEvent 6 4 = false := by
  decide

/-- Federal Law No. 20-FZ, Article 80.1(2): a multi-day voting period
contains one to three consecutive calendar days. Deadlines before or after
voting are anchored to the last voting day unless the statute expressly says
"the first day of voting". -/
structure DumaVotingPeriod where
  firstVotingDay : Nat
  lastVotingDay : Nat
  deriving BEq, DecidableEq, Repr

namespace DumaVotingPeriod

def valid (period : DumaVotingPeriod) : Bool :=
  decide (period.firstVotingDay ≤ period.lastVotingDay ∧
    period.lastVotingDay ≤ period.firstVotingDay + 2)

def lastVotingDayOffsetBefore
    (period : DumaVotingPeriod) (actionDay : Nat) : Option Nat :=
  if !period.valid || actionDay > period.lastVotingDay then none
  else some (period.lastVotingDay - actionDay)

def firstVotingDayOffsetBefore
    (period : DumaVotingPeriod) (actionDay : Nat) : Option Nat :=
  if !period.valid || actionDay > period.firstVotingDay then none
  else some (period.firstVotingDay - actionDay)

def lastVotingDayOffsetAfter
    (period : DumaVotingPeriod) (actionDay : Nat) : Option Nat :=
  if !period.valid || actionDay ≤ period.lastVotingDay then none
  else some (actionDay - period.lastVotingDay)

/-- For actions that may take place on a voting day or the preceding day,
Article 80.1(2) allows the day before the first voting day and each voting day. -/
def votingDayOrPrecedingDayAllowed
    (period : DumaVotingPeriod) (actionDay : Nat) : Bool :=
  period.valid &&
    (actionDay = period.firstVotingDay - 1 ||
      (period.firstVotingDay ≤ actionDay && actionDay ≤ period.lastVotingDay))

end DumaVotingPeriod

/-- Apply an N-day pre-voting deadline to the last voting day by default. -/
def noLaterThanNDaysBeforeLastVotingDay
    (period : DumaVotingPeriod) (actionDay requiredDays : Nat) : Option Bool :=
  match period.lastVotingDayOffsetBefore actionDay with
  | none => none
  | some offset => some (noLaterThanCalendarDaysBeforeEvent offset requiredDays)

/-- Apply a deadline that expressly refers to the first voting day. -/
def noLaterThanNDaysBeforeFirstVotingDay
    (period : DumaVotingPeriod) (actionDay requiredDays : Nat) : Option Bool :=
  match period.firstVotingDayOffsetBefore actionDay with
  | none => none
  | some offset => some (noLaterThanCalendarDaysBeforeEvent offset requiredDays)

/-- Apply a post-voting deadline to the last voting day. -/
def withinNDaysAfterLastVotingDay
    (period : DumaVotingPeriod) (actionDay allowedDays : Nat) : Option Bool :=
  match period.lastVotingDayOffsetAfter actionDay with
  | none => none
  | some offset => some (withinCalendarDaysAfterEvent offset allowedDays)

/-- Apply an exact-date trigger relative to the last voting day. -/
def exactlyNDaysBeforeLastVotingDay
    (period : DumaVotingPeriod) (actionDay requiredDays : Nat) : Option Bool :=
  match period.lastVotingDayOffsetBefore actionDay with
  | none => none
  | some offset => some (exactlyCalendarDaysBeforeEvent offset requiredDays)

def threeDayVotingPeriod : DumaVotingPeriod :=
  { firstVotingDay := 100, lastVotingDay := 102 }

def invalidFourDayVotingPeriod : DumaVotingPeriod :=
  { firstVotingDay := 100, lastVotingDay := 103 }

theorem article80_1_multi_day_deadlines_use_last_voting_day :
    threeDayVotingPeriod.valid = true ∧
    threeDayVotingPeriod.firstVotingDayOffsetBefore 96 = some 4 ∧
    threeDayVotingPeriod.lastVotingDayOffsetBefore 96 = some 6 ∧
    noLaterThanNDaysBeforeLastVotingDay threeDayVotingPeriod 96 5 = some true ∧
    noLaterThanNDaysBeforeLastVotingDay threeDayVotingPeriod 97 5 = some false ∧
    noLaterThanNDaysBeforeFirstVotingDay threeDayVotingPeriod 96 5 = some false ∧
    withinNDaysAfterLastVotingDay threeDayVotingPeriod 103 3 = some true ∧
    withinNDaysAfterLastVotingDay threeDayVotingPeriod 106 3 = some true ∧
    withinNDaysAfterLastVotingDay threeDayVotingPeriod 107 3 = some false ∧
    exactlyNDaysBeforeLastVotingDay threeDayVotingPeriod 96 5 = some true ∧
    threeDayVotingPeriod.votingDayOrPrecedingDayAllowed 99 = true ∧
    threeDayVotingPeriod.votingDayOrPrecedingDayAllowed 100 = true ∧
    threeDayVotingPeriod.votingDayOrPrecedingDayAllowed 102 = true ∧
    threeDayVotingPeriod.votingDayOrPrecedingDayAllowed 103 = false ∧
    invalidFourDayVotingPeriod.valid = false ∧
    noLaterThanNDaysBeforeLastVotingDay invalidFourDayVotingPeriod 96 5 = none := by
  decide


end RFElectionLaw.Duma.Deadlines
