import RFElectionLaw.Article77
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 77 of Federal Law No. 67-FZ.

The model separates precinct-result cancellation, cancellation of overall
election or referendum results, correction/repeat counting, and partial
cancellation. Grounds are not inferred from the mere existence of a breach:
where the statute requires that the actual will cannot be established, that
causal condition is an explicit input.
-/

namespace RFElectionLaw.Article77Semantics

open RFElectionLaw.Article19Semantics

def article77SemanticProvisionIds : List String :=
  ["article-77/paragraph-1", "article-77/paragraph-1.1",
   "article-77/paragraph-1.2", "article-77/paragraph-1.2.a",
   "article-77/paragraph-1.2.b", "article-77/paragraph-1.2.v",
   "article-77/paragraph-1.2.g", "article-77/paragraph-1.2.d",
   "article-77/paragraph-1.3", "article-77/paragraph-1.4",
   "article-77/paragraph-2", "article-77/paragraph-2.a",
   "article-77/paragraph-2.a.1", "article-77/paragraph-2.b",
   "article-77/paragraph-2.v", "article-77/paragraph-2.g",
   "article-77/paragraph-2.d", "article-77/paragraph-2.e",
   "article-77/paragraph-3", "article-77/paragraph-3.a",
   "article-77/paragraph-3.b", "article-77/paragraph-3.v",
   "article-77/paragraph-3.g", "article-77/paragraph-4",
   "article-77/paragraph-5", "article-77/paragraph-6",
   "article-77/paragraph-7", "article-77/paragraph-8",
   "article-77/paragraph-9", "article-77/paragraph-10",
   "article-77/paragraph-11"]

theorem article77_semantic_inventory_matches_structural_coverage :
    article77SemanticProvisionIds = RFElectionLaw.article77Coverage.expectedProvisionIds := by
  decide

theorem article77_structural_coverage_is_valid :
    RFElectionLaw.article77Coverage.valid = true := by
  decide

/-! Paragraphs 1 and 1.2: cancellation for a procedural breach is
contingent on whether the breach prevents reliable identification of the
actual will; the listed categories remain separate inputs. -/

def article77PrecinctResultCancellationAssessment
    (voterListViolation preventsReliableDetermination : Option Bool)
    (votingProcedureViolation : Option Bool)
    (observerObstruction : Option Bool)
    (commissionFormationViolation : Option Bool)
    (otherMaterialViolation : Option Bool) : Assessment :=
  let materialGrounds :=
    [andFact voterListViolation preventsReliableDetermination,
     andFact votingProcedureViolation preventsReliableDetermination,
     andFact observerObstruction preventsReliableDetermination,
     andFact commissionFormationViolation preventsReliableDetermination,
     andFact otherMaterialViolation preventsReliableDetermination]
  anyGround materialGrounds

/-! Paragraph 2: financial excess above ten percent is one distinct ground
for judicial cancellation of election results. Equality at ten percent is
not "more than ten percent". -/

def article77AdditionalFundsCancellationGround
    (additionalFunds statutoryLimit : Nat) : Bool :=
  article77AdditionalCampaignFundsExceedTenPercent additionalFunds statutoryLimit

def article77ElectionResultCancellationAssessment
    (enumeratedGrounds : List (Option Bool))
    (courtDecision : Option Bool) : Assessment :=
  match anyGround enumeratedGrounds with
  | .satisfied => assessmentOf courtDecision
  | .violated => .notApplicable
  | .unresolved => .unresolved
  | .notApplicable => .notApplicable

theorem article77_ten_percent_financial_threshold_is_strict :
    article77AdditionalFundsCancellationGround 11 100 = true ∧
    article77AdditionalFundsCancellationGround 10 100 = false := by
  decide

/-! Paragraph 3: referendum result cancellation uses the listed campaign,
financing, abuse-of-office, bribery, and other material-law grounds. -/

def article77ReferendumCancellationAssessment
    (campaignAndFinancingViolation abuseOfOffice bribery
      otherViolationPreventsIdentifyingWill : List (Option Bool))
    (courtDecision : Option Bool) : Assessment :=
  match anyGround (campaignAndFinancingViolation ++ abuseOfOffice ++ bribery ++
      otherViolationPreventsIdentifyingWill) with
  | .satisfied => assessmentOf courtDecision
  | .violated => .notApplicable
  | .unresolved => .unresolved
  | .notApplicable => .notApplicable

/-! Paragraphs 5-9: harmless breaches do not by themselves invalidate the
result, while cancellation for an unknowable actual will has the specified
legal consequences. -/

def article77BreachAffectedReliableResult
    (breachEstablished : Option Bool)
    (breachPreventsEstablishingActualWill : Option Bool) : Assessment :=
  match breachEstablished with
  | some false => .notApplicable
  | some true => assessmentOf breachPreventsEstablishingActualWill
  | none => .unresolved

def article77PartialCancellationScope
    (individualCandidateViolation : Bool)
    (individualResultCanBeSeparated : Option Bool) : Assessment :=
  if individualCandidateViolation then assessmentOf individualResultCanBeSeparated
  else .notApplicable

end RFElectionLaw.Article77Semantics
