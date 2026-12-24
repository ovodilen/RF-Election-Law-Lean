import RFElectionLaw.Article73
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 73 of Federal Law No. 67-FZ.

The model treats a referendum decision as binding without additional
approval, scopes its effect territorially, distinguishes the two-year
referendum reconsideration interval from the five-year normative-act rule,
and models judicial invalidation grounds and implementation deadlines.
-/

namespace RFElectionLaw.Article73Semantics

open RFElectionLaw.Article19Semantics

def article73SemanticProvisionIds : List String :=
  ["article-73/paragraph-1", "article-73/paragraph-2",
   "article-73/paragraph-3", "article-73/paragraph-4",
   "article-73/paragraph-5", "article-73/paragraph-6",
   "article-73/paragraph-7", "article-73/paragraph-7.ground-1",
   "article-73/paragraph-7.ground-2", "article-73/paragraph-7.ground-3",
   "article-73/paragraph-8", "article-73/paragraph-9",
   "article-73/paragraph-10"]

theorem article73_semantic_inventory_matches_structural_coverage :
    article73SemanticProvisionIds = RFElectionLaw.article73Coverage.expectedProvisionIds := by
  decide

theorem article73_structural_coverage_is_valid :
    RFElectionLaw.article73Coverage.valid = true := by
  decide

inductive Article73ReferendumLevel where
  | russianFederation
  | subject
  | local
  deriving BEq, DecidableEq, Repr

inductive Article73DecisionTerritory where
  | entireFederation
  | subjectTerritory
  | municipalTerritory
  deriving BEq, DecidableEq, Repr

def article73DecisionTerritory : Article73ReferendumLevel → Article73DecisionTerritory
  | .russianFederation => .entireFederation
  | .subject => .subjectTerritory
  | .local => .municipalTerritory

def article73DecisionIsBinding (decisionHasBeenAdopted : Bool) : Bool :=
  decisionHasBeenAdopted

def article73DecisionChangeAssessment
    (yearsElapsed : Nat) (changeByLaterReferendum : Option Bool) : Assessment :=
  match changeByLaterReferendum with
  | some false => .notApplicable
  | some true =>
      if article73ReferendumDecisionChangeNotEarlierThanTwoYears yearsElapsed
      then .satisfied else .violated
  | none => .unresolved

def article73NormativeActChangeAssessment
    (yearsElapsed : Nat) (changeIsByNormativeAct : Option Bool) : Assessment :=
  match changeIsByNormativeAct with
  | some false => .notApplicable
  | some true =>
      if article73NormativeActChangeNotEarlierThanFiveYears yearsElapsed
      then .satisfied else .violated
  | none => .unresolved

theorem article73_change_intervals_are_not_conflated :
    article73ReferendumDecisionChangeNotEarlierThanTwoYears 2 = true ∧
    article73ReferendumDecisionChangeNotEarlierThanTwoYears 1 = false ∧
    article73NormativeActChangeNotEarlierThanFiveYears 5 = true ∧
    article73NormativeActChangeNotEarlierThanFiveYears 4 = false := by
  decide

/-! Paragraph 7: judicial cancellation uses one or more enumerated legal
grounds; a procedural breach without an effect on determining the actual
will does not satisfy ground 1 by itself. -/

def article73JudicialCancellationGroundsAssessment
    (breachPreventedDeterminingActualWill : Option Bool)
    (legalBasisActContradictedHigherLaw : Option Bool)
    (referendumDecisionContradictsHigherLaw : Option Bool) : Assessment :=
  anyGround
    [breachPreventedDeterminingActualWill,
     legalBasisActContradictedHigherLaw,
     referendumDecisionContradictsHigherLaw]

/-! Paragraph 9: where a further normative act is needed, the competent
authority must set the implementation timetable and adopt the required
act within the respective statutory periods. -/

def article73ImplementationAssessment
    (daysToSetDeadline monthsToAdoptAct : Nat)
    (implementationDeadlineSet : Option Bool)
    (requiredActAdopted : Option Bool) : Assessment :=
  allRequired
    [if article73ImplementationDeadlineSetWithinFifteenDays daysToSetDeadline
      then implementationDeadlineSet else some false,
     if article73ImplementationActDeadlineWithinThreeMonths monthsToAdoptAct
      then requiredActAdopted else some false]

theorem article73_implementation_deadlines_are_exact :
    article73ImplementationDeadlineSetWithinFifteenDays 15 = true ∧
    article73ImplementationDeadlineSetWithinFifteenDays 16 = false ∧
    article73ImplementationActDeadlineWithinThreeMonths 3 = true ∧
    article73ImplementationActDeadlineWithinThreeMonths 4 = false := by
  decide

/-! Paragraph 10: a later federal law in a joint-competence area takes
priority over an inconsistent subject-level referendum decision. -/

def article73LaterFederalLawSupersedes
    (subjectDecisionInJointCompetenceArea : Bool)
    (laterFederalLawExists : Bool)
    (decisionContradictsFederalLaw : Bool) : Bool :=
  subjectDecisionInJointCompetenceArea &&
    laterFederalLawExists && decisionContradictsFederalLaw

theorem article73_federal_conflict_nonapplication_requires_all_triggers :
    article73LaterFederalLawSupersedes true true true = true ∧
    article73LaterFederalLawSupersedes true true false = false ∧
    article73LaterFederalLawSupersedes false true true = false := by
  decide

end RFElectionLaw.Article73Semantics
