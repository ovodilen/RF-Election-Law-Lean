import RFElectionLaw.Semantics.Core
import RFElectionLaw.Article11_1

/-!
# Executable semantics of Article 11.1 of Federal Law No. 67-FZ

The four statutory deadline patterns are evaluated through the shared
Semantics.Law engine. Calendar parsing, timezone conversion, classification
of a statutory period, and working-day calendars remain explicit upstream
inputs. The examples use normalized day coordinates.

Text cross-check: ConsultantPlus, edition of Federal Law No. 67-FZ dated
26 July 2026, Article 11.1. The repository source-intake record remains
unchanged: this module does not claim that the existing user-supplied export
has been replaced by an authenticated official archive.
-/

namespace RFElectionLaw.Article11_1Executable

open RFElectionLaw.Semantics

inductive DeadlineKind where
  | fromEventMoment
  | beforeEvent
  | notBeforeEvent
  | afterEvent
  deriving BEq, DecidableEq, Repr

inductive DeadlineOutcome where
  | permitted
  | outsideWindow
  deriving BEq, DecidableEq, Repr

/-- A deadline query. Minutes are Fin 1440, so invalid civil-day times cannot
enter this model. beforeMode distinguishes the two formulations in paragraph 2. -/
structure DeadlineCase where
  kind : DeadlineKind
  eventDay : Nat
  actionDay : Nat
  eventMinute : Fin 1440
  actionMinute : Fin 1440
  requiredDays : Nat
  beforeMode : Paragraph2DeadlineMode
  deriving BEq, DecidableEq, Repr

def eventMoment (query : DeadlineCase) : ElectoralMoment :=
  ⟨query.eventDay, query.eventMinute.val, query.eventMinute.isLt⟩

def actionMoment (query : DeadlineCase) : ElectoralMoment :=
  ⟨query.actionDay, query.actionMinute.val, query.actionMinute.isLt⟩

/-- The statutory permission test for each paragraph, written directly
as Boolean arithmetic so it can be evaluated by the executable kernel. -/
def paragraphAllows (query : DeadlineCase) : Bool :=
  match query.kind with
  | .fromEventMoment =>
      Nat.blt query.eventDay query.actionDay ||
        (query.eventDay == query.actionDay &&
          Nat.ble query.eventMinute.val query.actionMinute.val)
  | .beforeEvent =>
      match query.beforeMode with
      | .noLaterThan =>
          Nat.ble (query.actionDay + query.requiredDays + 1) query.eventDay
      | .exactly =>
          (query.actionDay + query.requiredDays + 1) == query.eventDay
  | .notBeforeEvent =>
      Nat.ble query.eventDay (query.actionDay + query.requiredDays + 1)
  | .afterEvent =>
      Nat.ble (query.eventDay + 1) query.actionDay &&
        Nat.ble query.actionDay (query.eventDay + query.requiredDays + 1)

private def paragraph1Rule : Rule DeadlineCase DeadlineOutcome :=
  {
    provisionId := "67-FZ:11.1(1)"
    quote := "Если какое-либо действие может (должно) осуществляться со дня наступления какого-либо события, то первым днем, в который это действие может (должно) быть осуществлено, является календарная дата наступления соответствующего события, но не ранее времени наступления этого события."
    covers := fun query => match query.kind with
      | .fromEventMoment => true
      | _ => false
    yields := fun query =>
      if paragraphAllows query then .permitted else .outsideWindow
  }

private def paragraph2Rule : Rule DeadlineCase DeadlineOutcome :=
  {
    provisionId := "67-FZ:11.1(2)"
    quote := "Если какое-либо действие может (должно) осуществляться не позднее чем за определенное количество дней или за определенное количество дней до дня наступления какого-либо события, то соответственно последним днем или днем, когда данное действие может (должно) быть осуществлено, является день, после которого остается указанное в настоящем Федеральном законе количество дней до дня наступления соответствующего события."
    covers := fun query => match query.kind with
      | .beforeEvent => true
      | _ => false
    yields := fun query =>
      if paragraphAllows query then .permitted else .outsideWindow
  }

private def paragraph3Rule : Rule DeadlineCase DeadlineOutcome :=
  {
    provisionId := "67-FZ:11.1(3)"
    quote := "Если какое-либо действие может (должно) осуществляться не ранее чем за определенное количество дней до дня наступления какого-либо события, то первым днем, когда данное действие может (должно) быть осуществлено, является день, после которого остается указанное в настоящем Федеральном законе количество дней до дня наступления соответствующего события."
    covers := fun query => match query.kind with
      | .notBeforeEvent => true
      | _ => false
    yields := fun query =>
      if paragraphAllows query then .permitted else .outsideWindow
  }

private def paragraph4Rule : Rule DeadlineCase DeadlineOutcome :=
  {
    provisionId := "67-FZ:11.1(4)"
    quote := "Если какое-либо действие может (должно) осуществляться не позднее чем через определенное количество дней после дня наступления какого-либо события, то данное действие может (должно) быть осуществлено в течение указанного в настоящем Федеральном законе количества дней. При этом первым днем считается день, следующий после календарной даты наступления этого события, а последним - день, следующий за днем, в который истекает указанное количество дней."
    covers := fun query => match query.kind with
      | .afterEvent => true
      | _ => false
    yields := fun query =>
      if paragraphAllows query then .permitted else .outsideWindow
  }

/-- One applicable rule is selected by the statutory deadline formulation. -/
def article11_1Law : Law DeadlineCase DeadlineOutcome :=
  {
    domain := fun _ => true
    rules := [paragraph1Rule, paragraph2Rule, paragraph3Rule, paragraph4Rule]
    clashes := fun _ _ => false
  }

def evaluate (query : DeadlineCase) : Evaluation DeadlineOutcome :=
  article11_1Law.evaluate query

def p1AtEventMinute : DeadlineCase :=
  {
    kind := .fromEventMoment
    eventDay := 100
    actionDay := 100
    eventMinute := ⟨600, by decide⟩
    actionMinute := ⟨600, by decide⟩
    requiredDays := 0
    beforeMode := .noLaterThan
  }

def p1OneMinuteEarly : DeadlineCase :=
  { p1AtEventMinute with actionMinute := ⟨599, by decide⟩ }

def p1NextDay : DeadlineCase :=
  { p1AtEventMinute with actionDay := 101, actionMinute := ⟨0, by decide⟩ }

def p2Boundary : DeadlineCase :=
  {
    kind := .beforeEvent
    eventDay := 15
    actionDay := 10
    eventMinute := ⟨0, by decide⟩
    actionMinute := ⟨0, by decide⟩
    requiredDays := 4
    beforeMode := .noLaterThan
  }

def p2Earlier : DeadlineCase := { p2Boundary with actionDay := 9 }
def p2TooLate : DeadlineCase := { p2Boundary with actionDay := 11 }
def p2ExactFormulation : DeadlineCase :=
  { p2Boundary with beforeMode := .exactly }

def p3FirstPermittedDay : DeadlineCase :=
  {
    kind := .notBeforeEvent
    eventDay := 15
    actionDay := 10
    eventMinute := ⟨0, by decide⟩
    actionMinute := ⟨0, by decide⟩
    requiredDays := 4
    beforeMode := .noLaterThan
  }

def p3TooEarly : DeadlineCase :=
  { p3FirstPermittedDay with actionDay := 9 }

def p4FirstDay : DeadlineCase :=
  {
    kind := .afterEvent
    eventDay := 10
    actionDay := 11
    eventMinute := ⟨0, by decide⟩
    actionMinute := ⟨0, by decide⟩
    requiredDays := 3
    beforeMode := .noLaterThan
  }

def p4LastDay : DeadlineCase := { p4FirstDay with actionDay := 14 }
def p4EventDay : DeadlineCase := { p4FirstDay with actionDay := 10 }
def p4AfterLastDay : DeadlineCase := { p4FirstDay with actionDay := 15 }

theorem p1_action_at_event_moment_is_permitted :
    (evaluate p1AtEventMinute).outcomes = [.permitted] := by decide

theorem p1_action_one_minute_before_event_is_rejected :
    (evaluate p1OneMinuteEarly).outcomes = [.outsideWindow] := by decide

theorem p1_action_on_following_day_is_permitted :
    (evaluate p1NextDay).outcomes = [.permitted] := by decide

theorem p2_last_permitted_day_is_included :
    (evaluate p2Boundary).outcomes = [.permitted] := by decide

theorem p2_earlier_action_is_permitted_in_no_later_than_formulation :
    (evaluate p2Earlier).outcomes = [.permitted] := by decide

theorem p2_action_after_last_day_is_rejected :
    (evaluate p2TooLate).outcomes = [.outsideWindow] := by decide

theorem p2_exact_day_formulation_accepts_boundary :
    (evaluate p2ExactFormulation).outcomes = [.permitted] := by decide

theorem p3_first_permitted_day_is_included :
    (evaluate p3FirstPermittedDay).outcomes = [.permitted] := by decide

theorem p3_day_before_first_permitted_day_is_rejected :
    (evaluate p3TooEarly).outcomes = [.outsideWindow] := by decide

theorem p4_first_day_is_included :
    (evaluate p4FirstDay).outcomes = [.permitted] := by decide

theorem p4_last_day_is_included :
    (evaluate p4LastDay).outcomes = [.permitted] := by decide

theorem p4_event_day_is_excluded :
    (evaluate p4EventDay).outcomes = [.outsideWindow] := by decide

theorem p4_day_after_last_day_is_excluded :
    (evaluate p4AfterLastDay).outcomes = [.outsideWindow] := by decide

theorem every_query_is_traced_to_exactly_one_paragraph
    (query : DeadlineCase) :
    (evaluate query).applicableProvisions.length = 1 := by
  cases query with
  | mk kind eventDay actionDay eventMinute actionMinute requiredDays beforeMode =>
      cases kind <;>
        simp [evaluate, Law.evaluate, article11_1Law,
          paragraph1Rule, paragraph2Rule, paragraph3Rule, paragraph4Rule]

theorem evaluated_deadline_is_covered_and_consistent
    (query : DeadlineCase) :
    (evaluate query).complete = true ∧
      (evaluate query).consistent = true := by
  cases query with
  | mk kind eventDay actionDay eventMinute actionMinute requiredDays beforeMode =>
      cases kind <;>
        simp [evaluate, Law.evaluate, article11_1Law,
          Evaluation.complete, Evaluation.consistent,
          paragraph1Rule, paragraph2Rule, paragraph3Rule, paragraph4Rule]

end RFElectionLaw.Article11_1Executable
