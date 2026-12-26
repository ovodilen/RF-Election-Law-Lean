import RFElectionLaw.Article65
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 65 of Federal Law No. 67-FZ.

The model separates statutory early-voting routes, their independent start
windows, daily access and observer safeguards, sealed-envelope custody,
transfer to precinct commissions, the ballot-stamping threshold, and the
special detention route. Unknown facts remain unresolved. Repealed paragraph
3 is inventoried but is not treated as an active rule.

The source-intake record identifies the consolidated base text as a
user-provided MHTML copy received over unencrypted HTTP. This module does not
authenticate that copy and does not advance data/coverage.json.
-/

namespace RFElectionLaw.Article65Semantics

open RFElectionLaw.Article19Semantics

/-! Correct temporal interpretation of "not earlier than N days before
voting": the authorised window is from one day before voting through day N.
The legacy structural helpers in Article65.lean are retained unchanged for
inventory reproducibility; executable legal evaluation uses these predicates. -/

def article65EarlyVotingNotEarlierThanTwentyDays (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ 1 ∧ daysBeforeVoting ≤ 20)

def article65ForeignPrecinctVotingNotEarlierThanFifteenDays (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ 1 ∧ daysBeforeVoting ≤ 15)


def article65SemanticProvisionIds : List String :=
  ["article-65/paragraph-1", "article-65/paragraph-2",
   "article-65/paragraph-3", "article-65/paragraph-4",
   "article-65/paragraph-5", "article-65/paragraph-6",
   "article-65/paragraph-7", "article-65/paragraph-8",
   "article-65/paragraph-9", "article-65/paragraph-10",
   "article-65/paragraph-11", "article-65/paragraph-12",
   "article-65/paragraph-13", "article-65/paragraph-14",
   "article-65/paragraph-15", "article-65/paragraph-16",
   "article-65/paragraph-17"]

def article65ActiveSemanticProvisionIds : List String :=
  article65SemanticProvisionIds.filter (· != "article-65/paragraph-3")

theorem article65_semantic_inventory_matches_structural_coverage :
    article65SemanticProvisionIds = RFElectionLaw.article65Coverage.expectedProvisionIds := by
  decide

theorem article65_repealed_paragraph_three_is_not_active :
    "article-65/paragraph-3" ∉ article65ActiveSemanticProvisionIds := by
  decide

theorem article65_structural_coverage_is_valid :
    RFElectionLaw.article65Coverage.valid = true := by
  decide

/-! Paragraph 1: specially authorised early voting at remote sites and
overseas precincts uses distinct minimum advance periods. -/

def article65SpecialTerritoryAuthorizationAssessment
    (siteIsStatutorilyEligible commissionAuthorized : Option Bool)
    (daysBeforeVoting : Nat) : Assessment :=
  match siteIsStatutorilyEligible, commissionAuthorized with
  | some false, _ => .notApplicable
  | some true, some false => .violated
  | some true, some true =>
      if article65EarlyVotingNotEarlierThanTwentyDays daysBeforeVoting
      then .satisfied else .violated
  | _, _ => .unresolved

def article65OverseasAuthorizationAssessment
    (federalElectionOrReferendum : Option Bool)
    (centralCommissionAuthorized : Option Bool)
    (daysBeforeVoting : Nat) : Assessment :=
  match federalElectionOrReferendum, centralCommissionAuthorized with
  | some false, _ => .notApplicable
  | some true, some false => .violated
  | some true, some true =>
      if article65ForeignPrecinctVotingNotEarlierThanFifteenDays daysBeforeVoting
      then .satisfied else .violated
  | _, _ => .unresolved

/-! Paragraphs 2 and 16: the individual early-voting route and the special
CEC procedure have their own timing windows; they are not interchangeable
with the 20-day and 15-day routes in paragraph 1. -/

def article65IndividualEarlyVotingTimingAssessment
    (daysBeforeVoting : Nat)
    (territorialCommissionRoute : Option Bool)
    (precinctCommissionRoute : Option Bool) : Assessment :=
  match territorialCommissionRoute, precinctCommissionRoute with
  | some true, some false =>
      if decide (daysBeforeVoting ≥ 4 ∧ daysBeforeVoting ≤ 10) then .satisfied else .violated
  | some false, some true =>
      if decide (daysBeforeVoting ≥ 1 ∧ daysBeforeVoting ≤ 3) then .satisfied else .violated
  | some true, some true => .unresolved
  | some false, some false => .violated
  | _, _ => .unresolved

def article65HealthConvenienceRouteWithinTenDays (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ 1 ∧ daysBeforeVoting ≤ 10)

theorem article65_early_voting_windows_have_distinct_boundaries :
    article65EarlyVotingNotEarlierThanTwentyDays 20 = true ∧
    article65EarlyVotingNotEarlierThanTwentyDays 19 = true ∧
    article65EarlyVotingNotEarlierThanTwentyDays 21 = false ∧
    article65ForeignPrecinctVotingNotEarlierThanFifteenDays 15 = true ∧
    article65ForeignPrecinctVotingNotEarlierThanFifteenDays 14 = true ∧
    article65ForeignPrecinctVotingNotEarlierThanFifteenDays 16 = false ∧
    article65HealthConvenienceRouteWithinTenDays 10 = true ∧
    article65HealthConvenienceRouteWithinTenDays 9 = true ∧
    article65HealthConvenienceRouteWithinTenDays 11 = false ∧
    article65EarlyVotingNotEarlierThanTwentyDays 1 = true ∧
    article65EarlyVotingNotEarlierThanTwentyDays 0 = false ∧
    article65ForeignPrecinctVotingNotEarlierThanFifteenDays 1 = true ∧
    article65ForeignPrecinctVotingNotEarlierThanFifteenDays 0 = false ∧
    article65HealthConvenienceRouteWithinTenDays 1 = true ∧
    article65HealthConvenienceRouteWithinTenDays 0 = false := by
  decide

/-! Paragraph 4: sessions last at least four hours; on working days they
take place in the evening after 16:00 local time. Their schedule is published. -/

structure Article65DailySessionCase where
  hoursOpen : Nat
  workingDay : Bool
  startsAfterSixteenLocal : Option Bool
  schedulePublished : Option Bool
  observerAccessProvided : Option Bool
  secrecyAndBallotSafetyMaintained : Option Bool
  deriving Repr

def article65DailySessionAssessment (caseData : Article65DailySessionCase) : Assessment :=
  allRequired
    [some (decide (caseData.hoursOpen ≥ 4)),
     if caseData.workingDay then caseData.startsAfterSixteenLocal else some true,
     caseData.schedulePublished,
     caseData.observerAccessProvided,
     caseData.secrecyAndBallotSafetyMaintained]

theorem article65_four_hour_daily_minimum_is_exact :
    article65DailySessionAssessment
      { hoursOpen := 4, workingDay := true, startsAfterSixteenLocal := some true,
        schedulePublished := some true, observerAccessProvided := some true,
        secrecyAndBallotSafetyMaintained := some true } = .satisfied ∧
    article65DailySessionAssessment
      { hoursOpen := 3, workingDay := true, startsAfterSixteenLocal := some true,
        schedulePublished := some true, observerAccessProvided := some true,
        secrecyAndBallotSafetyMaintained := some true } = .violated := by
  decide

/-! Paragraphs 6-9: the voter's application and ballot are linked to a
sealed, signed, opaque envelope and secure custody by the commission. -/

structure Article65EnvelopeCase where
  reasonRecorded : Option Bool
  voterIdentityAndAddressRecorded : Option Bool
  votingDateAndTimeRecorded : Option Bool
  opaqueEnvelopeUsed : Option Bool
  ballotInsertedOutsideVotingBooth : Option Bool
  envelopeSealed : Option Bool
  twoDecisiveMembersSignedSeal : Option Bool
  storedByResponsibleSecretary : Option Bool
  deriving Repr

def article65EnvelopeAssessment (caseData : Article65EnvelopeCase) : Assessment :=
  allRequired
    [caseData.reasonRecorded, caseData.voterIdentityAndAddressRecorded,
     caseData.votingDateAndTimeRecorded, caseData.opaqueEnvelopeUsed,
     caseData.ballotInsertedOutsideVotingBooth, caseData.envelopeSealed,
     caseData.twoDecisiveMembersSignedSeal, caseData.storedByResponsibleSecretary]

theorem article65_missing_envelope_seal_is_a_violation :
    article65EnvelopeAssessment
      { reasonRecorded := some true, voterIdentityAndAddressRecorded := some true,
        votingDateAndTimeRecorded := some true, opaqueEnvelopeUsed := some true,
        ballotInsertedOutsideVotingBooth := some true, envelopeSealed := some false,
        twoDecisiveMembersSignedSeal := some true, storedByResponsibleSecretary := some true }
      = .violated := by
  decide

/-! Paragraphs 10-13: envelopes and lists are transferred to precincts by
the statutory pre-voting deadline, and the early-voting count is announced
before the precinct begins voting. -/

def article65TransferBeforeVotingAssessment
    (daysBeforeVoting : Nat)
    (listTransferred : Option Bool)
    (envelopesTransferred : Option Bool) : Assessment :=
  if decide (daysBeforeVoting ≥ 1) then
    allRequired [listTransferred, envelopesTransferred]
  else
    .violated

def article65PrecinctOpeningDisclosureAssessment
    (earlyVotersCountAnnounced : Option Bool)
    (disclosureMadeBeforeVoting : Option Bool)
    (disclosureMadeInObserversPresence : Option Bool) : Assessment :=
  allRequired [earlyVotersCountAnnounced, disclosureMadeBeforeVoting,
    disclosureMadeInObserversPresence]

/-! Paragraph 14: a stamp is required only when both the strict one-percent
threshold and the absolute minimum of ten early voters are reached. -/

def article65EarlyBallotStampRequired (earlyVoters precinctListSize : Nat) : Bool :=
  decide (earlyVoters ≥ 10 ∧ earlyVoters * 100 > precinctListSize)

theorem article65_one_percent_and_ten_voter_threshold_are_conjunctive :
    article65EarlyBallotStampRequired 10 999 = true ∧
    article65EarlyBallotStampRequired 10 1000 = false ∧
    article65EarlyBallotStampRequired 9 100 = false ∧
    article65EarlyBallotStampRequired 11 1000 = true := by
  decide

/-! Paragraph 15: a malformed envelope or more than one ballot of the
relevant kind causes all ballots from that envelope to be treated as invalid. -/

def article65EnvelopeBallotsInvalid
    (requiredEnvelopeDetailsPresent : Option Bool)
    (ballotsOfSameElectionOrQuestion : Nat) : Assessment :=
  match requiredEnvelopeDetailsPresent with
  | some false => .violated
  | some true =>
      if decide (ballotsOfSameElectionOrQuestion = 1) then .satisfied
      else .violated
  | none => .unresolved

/-! Paragraph 17 is a separate route for persons held in pre-trial detention
outside the relevant district. Its applicability depends on the CEC decision. -/

def article65DetentionRouteAssessment
    (personHeldInDetentionOutsideDistrict : Option Bool)
    (cecDecisionCoversSubjectAndElection : Option Bool)
    (cecProcedureAndTimingFollowed : Option Bool) : Assessment :=
  match personHeldInDetentionOutsideDistrict with
  | some false => .notApplicable
  | some true => allRequired [cecDecisionCoversSubjectAndElection,
      cecProcedureAndTimingFollowed]
  | none => .unresolved


/-! Paragraph 17 scope: the detention early-voting procedure is limited to
the election dates listed in Article 10(2) and (3), or a regional referendum.
The general paragraph-17 route checks the detainee, CEC decision, and the
CEC procedure/timing separately. -/

def article65ScopedDetentionRouteAssessment
    (electionDateIsWithinArticle10Paragraph2Or3 regionalReferendum : Option Bool)
    (personHeldInDetentionOutsideDistrict : Option Bool)
    (cecDecisionCoversSubjectAndElection : Option Bool)
    (cecProcedureAndTimingFollowed : Option Bool) : Assessment :=
  match orFact electionDateIsWithinArticle10Paragraph2Or3 regionalReferendum with
  | some false => .notApplicable
  | some true =>
      article65DetentionRouteAssessment
        personHeldInDetentionOutsideDistrict
        cecDecisionCoversSubjectAndElection
        cecProcedureAndTimingFollowed
  | none => .unresolved

theorem article65_paragraph17_is_scoped_to_article10_dates_or_regional_referendum :
    article65ScopedDetentionRouteAssessment
      (some false) (some false) (some true) (some true) (some true) = .notApplicable ∧
    article65ScopedDetentionRouteAssessment
      (some true) (some false) (some true) (some true) (some true) = .satisfied ∧
    article65ScopedDetentionRouteAssessment
      (some false) (some true) (some true) (some true) (some true) = .satisfied ∧
    article65ScopedDetentionRouteAssessment
      (none) (some false) (some true) (some true) (some true) = .unresolved := by
  decide

end RFElectionLaw.Article65Semantics
