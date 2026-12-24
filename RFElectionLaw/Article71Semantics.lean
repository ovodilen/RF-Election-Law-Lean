import RFElectionLaw.Article71
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 71 of Federal Law No. 67-FZ.

The model covers repeat voting, the local-government "against all"
condition, supplementary elections, the one-year bar for a repeat election,
vacant-list mandate proposal timing, and statutory candidate-list removal
events. Appointment and vacancy facts remain evidence supplied by a case.
-/

namespace RFElectionLaw.Article71Semantics

open RFElectionLaw.Article19Semantics

def article71SemanticProvisionIds : List String :=
  ["article-71/paragraph-1", "article-71/paragraph-1.legacy-1",
   "article-71/paragraph-2", "article-71/paragraph-3",
   "article-71/paragraph-4", "article-71/paragraph-5",
   "article-71/paragraph-6", "article-71/paragraph-7",
   "article-71/paragraph-8", "article-71/paragraph-9",
   "article-71/paragraph-10", "article-71/paragraph-10.1",
   "article-71/paragraph-11", "article-71/paragraph-12",
   "article-71/paragraph-13", "article-71/paragraph-14",
   "article-71/paragraph-15", "article-71/paragraph-16",
   "article-71/paragraph-17", "article-71/paragraph-18",
   "article-71/paragraph-18.a", "article-71/paragraph-18.b",
   "article-71/paragraph-18.v", "article-71/paragraph-18.g",
   "article-71/paragraph-18.d", "article-71/paragraph-18.e",
   "article-71/paragraph-18.zh", "article-71/paragraph-18.z",
   "article-71/paragraph-18.i"]

def article71ActiveSemanticProvisionIds : List String :=
  article71SemanticProvisionIds.filter (· != "article-71/paragraph-1.legacy-1")

theorem article71_semantic_inventory_matches_structural_coverage :
    article71SemanticProvisionIds = RFElectionLaw.article71Coverage.expectedProvisionIds := by
  decide

theorem article71_repealed_legacy_fragment_is_not_active :
    "article-71/paragraph-1.legacy-1" ∉ article71ActiveSemanticProvisionIds := by
  decide

theorem article71_structural_coverage_is_valid :
    RFElectionLaw.article71Coverage.valid = true := by
  decide

/-! Paragraphs 1-3: where the law provides a repeat vote, the higher-vote
candidate wins; for local-government elections, that candidate must also
outpoll the "against all candidates" option. -/

def article71RepeatVotingWinnerAssessment
    (candidateVotes otherCandidateVotes : Nat)
    (localGovernmentElection : Bool)
    (againstAllVotes : Nat) : Assessment :=
  if decide (candidateVotes ≤ otherCandidateVotes) then .violated
  else if localGovernmentElection && decide (candidateVotes ≤ againstAllVotes)
    then .violated
  else .satisfied

theorem article71_repeat_vote_winner_uses_both_local_thresholds :
    article71RepeatVotingWinnerAssessment 51 50 false 100 = .satisfied ∧
    article71RepeatVotingWinnerAssessment 50 50 false 0 = .violated ∧
    article71RepeatVotingWinnerAssessment 51 50 true 51 = .violated ∧
    article71RepeatVotingWinnerAssessment 52 50 true 51 = .satisfied := by
  decide

/-! Paragraphs 8-9: supplementary elections for a multi-member district
are available only under the statutory seat-vacancy condition. -/

def article71FilledSeatsBelowTwoThirds
    (filledSeats totalSeats : Nat) : Bool :=
  decide (totalSeats > 0 ∧ filledSeats * 3 < totalSeats * 2)

def article71SupplementaryElectionGround
    (singleMemberDistrict : Bool)
    (filledSeats totalSeats : Nat) : Bool :=
  singleMemberDistrict || article71FilledSeatsBelowTwoThirds filledSeats totalSeats

theorem article71_two_thirds_vacancy_boundary_is_strict :
    article71FilledSeatsBelowTwoThirds 1 3 = true ∧
    article71FilledSeatsBelowTwoThirds 2 3 = false ∧
    article71FilledSeatsBelowTwoThirds 0 0 = false := by
  decide

/-! Paragraph 10: repeat elections are not appointed where the replacement
deputy cannot be elected for more than one year. Paragraph 10.1 sets a
separate pre-regular-election restriction for supplementary elections. -/

def article71RepeatElectionPermitted (remainingTermYears : Nat) : Bool :=
  decide (remainingTermYears > 1)

def article71SupplementaryElectionNotInYearBeforeRegularElection
    (isYearBeforeRegularElection : Bool) : Bool :=
  !isYearBeforeRegularElection

theorem article71_repeat_election_one_year_cutoff_is_strict :
    article71RepeatElectionPermitted 2 = true ∧
    article71RepeatElectionPermitted 1 = false ∧
    article71SupplementaryElectionNotInYearBeforeRegularElection false = true ∧
    article71SupplementaryElectionNotInYearBeforeRegularElection true = false := by
  decide

/-! Paragraph 16: a candidate proposed to fill a list mandate must be
proposed within fourteen days from the statutory trigger date. -/

def article71MandateCandidateProposalAssessment
    (daysAfterLegislativeDecision : Nat)
    (candidateMeetsStatutoryRequirements : Option Bool) : Assessment :=
  if article71VacantMandateCandidateProposalWithinFourteenDays
      daysAfterLegislativeDecision then
    assessmentOf candidateMeetsStatutoryRequirements
  else
    .violated

theorem article71_vacant_mandate_proposal_deadline_is_fourteen_days :
    article71VacantMandateCandidateProposalWithinFourteenDays 14 = true ∧
    article71VacantMandateCandidateProposalWithinFourteenDays 15 = false := by
  decide

/-! Paragraphs 17-18: where the law limits participation in mandate
replacement to two occasions, the third is not permitted; listed exclusion
grounds are assessed as independent statutory triggers. -/

def article71MandateReplacementLimitRespected
    (replacementParticipations : Nat) (lawSetsTwoParticipationLimit : Bool) : Bool :=
  !lawSetsTwoParticipationLimit || decide (replacementParticipations ≤ 2)

def article71CandidateExclusionAssessment
    (writtenWithdrawal passiveRightLost joinedOtherParty failedCompatibility
      mandateAlreadyReceived courtDeclaredDead absentCandidate : List (Option Bool)) :
    Assessment :=
  anyGround (writtenWithdrawal ++ passiveRightLost ++ joinedOtherParty ++
    failedCompatibility ++ mandateAlreadyReceived ++ courtDeclaredDead ++ absentCandidate)

theorem article71_two_participation_limit_is_enforced_only_when_law_sets_it :
    article71MandateReplacementLimitRespected 2 true = true ∧
    article71MandateReplacementLimitRespected 3 true = false ∧
    article71MandateReplacementLimitRespected 3 false = true := by
  decide

end RFElectionLaw.Article71Semantics
