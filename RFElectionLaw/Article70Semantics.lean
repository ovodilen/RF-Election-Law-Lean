import RFElectionLaw.Article70
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 70 of Federal Law No. 67-FZ.

The model distinguishes an election that failed to take place from an invalid
result, applies the statutory one-candidate, list-threshold and referendum
participation tests, and preserves the one-quarter invalid-precinct threshold.
It also records minimum retention periods for election documentation.
-/

namespace RFElectionLaw.Article70Semantics

open RFElectionLaw.Article19Semantics

def article70SemanticProvisionIds : List String :=
  ["article-70/paragraph-1", "article-70/paragraph-2",
   "article-70/paragraph-2.a", "article-70/paragraph-2.b",
   "article-70/paragraph-2.v", "article-70/paragraph-2.g",
   "article-70/paragraph-2.d", "article-70/paragraph-2.e",
   "article-70/paragraph-2.zh", "article-70/paragraph-2.1",
   "article-70/paragraph-3", "article-70/paragraph-4",
   "article-70/paragraph-4.1", "article-70/paragraph-5",
   "article-70/paragraph-6", "article-70/paragraph-6.1",
   "article-70/paragraph-6.2", "article-70/paragraph-7",
   "article-70/paragraph-8", "article-70/paragraph-9",
   "article-70/paragraph-9.a", "article-70/paragraph-9.b",
   "article-70/paragraph-9.v", "article-70/paragraph-10",
   "article-70/paragraph-11"]

theorem article70_semantic_inventory_matches_structural_coverage :
    article70SemanticProvisionIds = RFElectionLaw.article70Coverage.expectedProvisionIds := by
  decide

theorem article70_structural_coverage_is_valid :
    RFElectionLaw.article70Coverage.valid = true := by
  decide

/-! Paragraph 2: grounds that make an election not held are disjunctive.
For a single-candidate ballot, fewer than one half of votes cast for the
candidate is the statutory failure threshold. -/

def article70SingleCandidateGround
    (singleCandidateElection : Bool)
    (votesForCandidate votesCast : Nat) : Bool :=
  singleCandidateElection &&
    article70SingleCandidateFailureThreshold votesForCandidate votesCast

def article70FewerThanTwoListsQualified (qualifiedLists : Nat) : Bool :=
  decide (qualifiedLists < 2)

def article70QualifiedListsReceivedAtMostHalf
    (qualifiedListsVotes votesCast : Nat) : Bool :=
  decide (qualifiedListsVotes * 2 ≤ votesCast)

def article70AllRunoffCandidatesWithdrew (remainingCandidates : Nat) : Bool :=
  decide (remainingCandidates = 0)

def article70MunicipalAgainstAllGround
    (leadingCandidateVotes againstAllVotes : Nat) : Bool :=
  decide (leadingCandidateVotes < againstAllVotes)

def article70ElectionNotHeldGrounds
    (singleCandidateGround listCountGround listVotesGround
      allCandidatesWithdrewGround againstAllGround : List Bool) : Bool :=
  (singleCandidateGround ++ listCountGround ++ listVotesGround ++
    allCandidatesWithdrewGround ++ againstAllGround).any id

theorem article70_election_failure_thresholds_are_exact :
    article70SingleCandidateGround true 49 100 = true ∧
    article70SingleCandidateGround true 50 100 = false ∧
    article70FewerThanTwoListsQualified 1 = true ∧
    article70FewerThanTwoListsQualified 2 = false ∧
    article70QualifiedListsReceivedAtMostHalf 50 100 = true ∧
    article70QualifiedListsReceivedAtMostHalf 51 100 = false := by
  decide

/-! Paragraph 8: a referendum fails for turnout of one half or less; a
question is not adopted when votes in favour are one half or less of those
who participated. -/

def article70ReferendumDecisionAccepted
    (participants registered votersFor participantsVoted : Nat) : Bool :=
  article70ReferendumParticipationMustExceedHalf participants registered &&
  decide (votersFor * 2 > participantsVoted)

theorem article70_referendum_requires_strict_majorities :
    article70ReferendumDecisionAccepted 51 100 26 51 = true ∧
    article70ReferendumDecisionAccepted 50 100 26 50 = false ∧
    article70ReferendumDecisionAccepted 60 100 25 60 = false := by
  decide

/-! Paragraph 9(b): invalid results at precincts whose lists together contain
at least one quarter of all voters on the district list are a distinct
statutory ground. Equality at 25 percent is included. -/

def article70InvalidPrecinctQuarterReached
    (votersOnInvalidPrecinctLists totalVoters : Nat) : Bool :=
  decide (totalVoters > 0 ∧ votersOnInvalidPrecinctLists * 4 ≥ totalVoters)

theorem article70_invalid_precinct_quarter_boundary_is_inclusive :
    article70InvalidPrecinctQuarterReached 25 100 = true ∧
    article70InvalidPrecinctQuarterReached 24 100 = false ∧
    article70InvalidPrecinctQuarterReached 0 0 = false := by
  decide

/-! Paragraphs 9(a) and 9(v): the other grounds require an inability to
reliably determine the voters' actual will or a court decision. -/

def article70InvalidityAssessment
    (volitionCannotBeReliablyDetermined : Option Bool)
    (invalidPrecinctQuarterReached : Option Bool)
    (courtInvalidityDecision : Option Bool) : Assessment :=
  anyGround
    [volitionCannotBeReliablyDetermined, invalidPrecinctQuarterReached,
     courtInvalidityDecision]

/-! Paragraph 10: statutory minimum retention periods differ by document
class and event anchor. -/

def article70BallotAndVoterListRetentionAtLeastOneYear
    (yearsAfterPublication : Nat) : Bool :=
  decide (yearsAfterPublication ≥ 1)

def article70ReferendumProtocolRetentionAtLeastFiveYears
    (yearsAfterPublication : Nat) : Bool :=
  decide (yearsAfterPublication ≥ 5)

theorem article70_document_retention_minima_are_exact :
    article70BallotAndVoterListRetentionAtLeastOneYear 1 = true ∧
    article70BallotAndVoterListRetentionAtLeastOneYear 0 = false ∧
    article70ReferendumProtocolRetentionAtLeastFiveYears 5 = true ∧
    article70ReferendumProtocolRetentionAtLeastFiveYears 4 = false := by
  decide

end RFElectionLaw.Article70Semantics
