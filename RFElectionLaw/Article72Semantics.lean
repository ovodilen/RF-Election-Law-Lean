import RFElectionLaw.Article72
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 72 of Federal Law No. 67-FZ.

The model distinguishes public inspection of detailed results, one-day
transmission of summary data to media, one-month publication and the
three-month federal-election publication period, and disclosure of
lower-level protocol data. Each deadline is anchored to the event named
by the corresponding statutory paragraph.
-/

namespace RFElectionLaw.Article72Semantics

open RFElectionLaw.Article19Semantics

def article72SemanticProvisionIds : List String :=
  ["article-72/paragraph-1", "article-72/paragraph-2",
   "article-72/paragraph-3", "article-72/paragraph-4"]

theorem article72_semantic_inventory_matches_structural_coverage :
    article72SemanticProvisionIds = RFElectionLaw.article72Coverage.expectedProvisionIds := by
  decide

theorem article72_structural_coverage_is_valid :
    RFElectionLaw.article72Coverage.valid = true := by
  decide

def article72DetailedResultsInspectionAssessment
    (resultsMadeAvailableToEligiblePersons : Option Bool)
    (protocolAndPrecinctDetailIncluded : Option Bool) : Assessment :=
  allRequired [resultsMadeAvailableToEligiblePersons, protocolAndPrecinctDetailIncluded]

def article72SummaryToMediaAssessment
    (daysAfterResultsDetermined : Nat)
    (summaryDataSent : Option Bool) : Assessment :=
  if article72SummaryToMediaWithinOneDay daysAfterResultsDetermined then
    assessmentOf summaryDataSent
  else
    .violated

def article72OfficialPublicationAssessment
    (monthsAfterResultsDetermined : Nat)
    (resultsAndCandidateTotalsPublished : Option Bool) : Assessment :=
  if article72OfficialResultPublicationWithinOneMonth monthsAfterResultsDetermined then
    assessmentOf resultsAndCandidateTotalsPublished
  else
    .violated

def article72FederalPublicationAssessment
    (federalElectionOrReferendum : Bool)
    (monthsAfterResultsDetermined : Nat)
    (fullResultsPublished : Option Bool) : Assessment :=
  if federalElectionOrReferendum then
    if article72FullFederalResultsPublicationWithinThreeMonths monthsAfterResultsDetermined
    then assessmentOf fullResultsPublished else .violated
  else
    article72OfficialPublicationAssessment monthsAfterResultsDetermined fullResultsPublished

theorem article72_publication_deadlines_have_distinct_anchors :
    article72SummaryToMediaWithinOneDay 1 = true ∧
    article72SummaryToMediaWithinOneDay 2 = false ∧
    article72OfficialResultPublicationWithinOneMonth 1 = true ∧
    article72OfficialResultPublicationWithinOneMonth 2 = false ∧
    article72FullFederalResultsPublicationWithinThreeMonths 3 = true ∧
    article72FullFederalResultsPublicationWithinThreeMonths 4 = false := by
  decide

/-! Paragraph 4: commissions other than precinct commissions publish both
their own consolidated data and the data of immediately subordinate
commissions on which their result is based. -/

def article72LowerLevelProtocolDisclosureAssessment
    (commissionIsPrecinct : Bool)
    (ownProtocolDataPublished : Option Bool)
    (immediatelySubordinateProtocolDataPublished : Option Bool) : Assessment :=
  if commissionIsPrecinct then
    .notApplicable
  else
    allRequired [ownProtocolDataPublished, immediatelySubordinateProtocolDataPublished]

end RFElectionLaw.Article72Semantics
