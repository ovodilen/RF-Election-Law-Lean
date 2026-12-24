import RFElectionLaw.Article80
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 80 of Federal Law No. 67-FZ.

The model separates entry into force, the non-retroactivity rule for already
appointed elections, the interim survival and later repeal of the 1997 law,
and the remaining historical exceptions. Historical dates and appointment
acts are explicit case facts rather than inferred from the current date.
-/

namespace RFElectionLaw.Article80Semantics

open RFElectionLaw.Article19Semantics

def article80SemanticProvisionIds : List String :=
  ["article-80/paragraph-1", "article-80/paragraph-2",
   "article-80/paragraph-3", "article-80/paragraph-3.item-1",
   "article-80/paragraph-3.item-2", "article-80/paragraph-3.item-3",
   "article-80/paragraph-4", "article-80/paragraph-5",
   "article-80/paragraph-6", "article-80/paragraph-7"]

def article80ActiveSemanticProvisionIds : List String :=
  article80SemanticProvisionIds.filter (· != "article-80/paragraph-6")

theorem article80_semantic_inventory_matches_structural_coverage :
    article80SemanticProvisionIds = RFElectionLaw.article80Coverage.expectedProvisionIds := by
  decide

theorem article80_repealed_paragraph_six_is_not_active :
    "article-80/paragraph-6" ∉ article80ActiveSemanticProvisionIds := by
  decide

theorem article80_structural_coverage_is_valid :
    RFElectionLaw.article80Coverage.valid = true := by
  decide

/-! Paragraph 1: the new law takes effect after ten days from official
publication; its substantive regime does not govern elections/referenda
appointed before that entry-into-force event. -/

def article80EntryIntoForceAssessment
    (daysAfterOfficialPublication : Nat) : Bool :=
  article80EntryIntoForceWaitAtLeastTenDays daysAfterOfficialPublication

def article80NewLawAppliesToElectionRelations
    (lawHasEnteredIntoForce : Bool)
    (electionAppointedBeforeEntryIntoForce : Bool) : Bool :=
  lawHasEnteredIntoForce && !electionAppointedBeforeEntryIntoForce

theorem article80_entry_into_force_and_nonretroactivity_are_distinct :
    article80EntryIntoForceAssessment 10 = true ∧
    article80EntryIntoForceAssessment 9 = false ∧
    article80NewLawAppliesToElectionRelations true false = true ∧
    article80NewLawAppliesToElectionRelations true true = false ∧
    article80NewLawAppliesToElectionRelations false false = false := by
  decide

/-! Paragraph 2: the predecessor 1997 law continues to govern only the
relations connected with elections/referenda appointed before the new law
entered into force. -/

def article80PredecessorLawApplies
    (electionAppointedBeforeNewLaw : Bool)
    (newLawEntryIntoForceOccurred : Bool) : Bool :=
  electionAppointedBeforeNewLaw && newLawEntryIntoForceOccurred

/-! Paragraph 3: repeal of the predecessor law and the listed amending acts
occurs after six months, not simultaneously with the new law's entry into
force. -/

def article80PredecessorLawRepealed (monthsAfterEntryIntoForce : Nat) : Bool :=
  article80HistoricalRepealTakesEffectAfterSixMonths monthsAfterEntryIntoForce

theorem article80_predecessor_repeal_boundary_is_six_months :
    article80PredecessorLawRepealed 6 = true ∧
    article80PredecessorLawRepealed 5 = false := by
  decide

/-! Paragraph 4: a specific first-convocation Union State election is
outside Article 18, if that statutory election case is established. -/

def article80UnionStateFirstElectionException
    (firstConvocationElection : Option Bool)
    (electionConductedUnderSpecialFederalLaw : Option Bool) : Assessment :=
  match firstConvocationElection with
  | some false => .notApplicable
  | some true => assessmentOf electionConductedUnderSpecialFederalLaw
  | none => .unresolved

/-! Paragraph 5: application of Article 35(16) depends on the historical
appointment date and the separate registered-party-branch count condition. -/

def article80Article35Paragraph16TransitionAssessment
    (electionAppointedBefore14July2003 : Option Bool)
    (regionalLegislationWasInconsistent : Option Bool)
    (fewerThanThreeRegionalPartyBranches : Option Bool)
    (regionalLegislationBroughtIntoCompliance : Option Bool) : Assessment :=
  match electionAppointedBefore14July2003, regionalLegislationWasInconsistent with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true =>
      match fewerThanThreeRegionalPartyBranches with
      | some false => assessmentOf regionalLegislationBroughtIntoCompliance
      | some true => assessmentOf regionalLegislationBroughtIntoCompliance
      | none => .unresolved
  | _, _ => .unresolved

/-! Paragraph 7: two specified compatibility requirements do not apply
to the historical category of local elected officials elected before
13 May 2002. -/

def article80HistoricalLocalOfficialException
    (electedBefore13May2002 : Option Bool) : Assessment :=
  match electedBefore13May2002 with
  | some true => .notApplicable
  | some false => .satisfied
  | none => .unresolved

end RFElectionLaw.Article80Semantics
