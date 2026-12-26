import RFElectionLaw.Article17Semantics
import RFElectionLaw.Article64Semantics
import RFElectionLaw.Article65Semantics
import RFElectionLaw.Article66Semantics

/-!
# Cross-article voting-procedure links for Article 17 of Federal Law No. 67-FZ

This module composes the already clause-specific models of Articles 17 and
64–66. It closes three concrete interface gaps:

* Article 17(4) consumes the actual Article 64(16) out-of-place application
  assessment rather than an unrelated hand-entered Boolean;
* Article 17(17)'s alternative branches derive availability of the
  Article 64(16) route from the election scope and regional-law switch;
* Article 17(17.2) is triggered by each of the separate detention routes in
  Articles 64(17), 65(17), and 66(19), and checks both that route's CEC
  procedure and the list procedure established by the CEC.

The module keeps the two assessment types used by the existing article
modules separate and converts them explicitly. A missing fact remains
unresolved. A route marked as used but assessed as inapplicable is reported
as a failed assertion about that route, not silently accepted.
-/

namespace RFElectionLaw.Article17VotingProcedureLinks

abbrev Article17Assessment := RFElectionLaw.Article17Semantics.Assessment
abbrev ProcedureAssessment := RFElectionLaw.Article19Semantics.Assessment

def toArticle17Assessment : ProcedureAssessment → Article17Assessment
  | .satisfied => .satisfied
  | .violated => .violated
  | .unresolved => .unresolved
  | .notApplicable => .notApplicable

def combineArticle17Assessments : List Article17Assessment → Article17Assessment
  | [] => .notApplicable
  | .violated :: _ => .violated
  | .unresolved :: rest =>
      match combineArticle17Assessments rest with
      | .violated => .violated
      | _ => .unresolved
  | .satisfied :: rest =>
      match combineArticle17Assessments rest with
      | .violated => .violated
      | .unresolved => .unresolved
      | _ => .satisfied
  | .notApplicable :: rest => combineArticle17Assessments rest

/-- Article 64(16) is available only in the statutory election scope and
when the regional law has not switched to the Article 65(2) alternative. -/
def article64Paragraph16LocationRouteAvailable
    (facts : RFElectionLaw.Article64Semantics.Article64OutOfPlaceVotingCase) :
    Option Bool :=
  match facts.electionOrReferendumWithinParagraph16Scope,
        facts.regionalLawDisappliesParagraph16 with
  | some false, _ => some false
  | some true, some false => some true
  | some true, some true =>
      match facts.regionalLawProvidesArticle65Paragraph2EarlyVoting with
      | some true => some false
      | some false => some true
      | none => none
  | _, _ => none

/-- A successful Article 64(16) route for Article 17(4) requires both an
actual application and a satisfied Article 64(16) assessment. In particular,
the Article 64 result "satisfied because no application was filed" cannot
justify inclusion on this route. -/
def article64Paragraph16RouteComplianceFact
    (facts : RFElectionLaw.Article64Semantics.Article64OutOfPlaceVotingCase) :
    Option Bool :=
  match article64Paragraph16LocationRouteAvailable facts with
  | some false => some false
  | none => none
  | some true =>
      match facts.applicationSubmitted,
            RFElectionLaw.Article64Semantics.article64OutOfPlaceVotingAssessment facts with
      | some true, .satisfied => some true
      | some true, .violated => some false
      | some true, .notApplicable => some false
      | some true, .unresolved => none
      | some false, _ => some false
      | none, .violated => some false
      | none, .notApplicable => some false
      | none, _ => none

def article17Paragraph4AssessmentWithArticle64
    (paragraph4 : RFElectionLaw.Article17Semantics.Paragraph4Case)
    (article64Facts : RFElectionLaw.Article64Semantics.Article64OutOfPlaceVotingCase) :
    Article17Assessment :=
  RFElectionLaw.Article17Semantics.article17Paragraph4Assessment
    { paragraph4 with
      article64Paragraph16Complied := article64Paragraph16RouteComplianceFact article64Facts }

/-- The Article 17(17) first branch is available only when Article 64(16)
is unavailable in the statutory scope. -/
def article17Paragraph17FirstBranchAssessmentWithArticle64
    (paragraph17 : RFElectionLaw.Article17Semantics.Paragraph17FirstBranchCase)
    (article64Facts : RFElectionLaw.Article64Semantics.Article64OutOfPlaceVotingCase) :
    Article17Assessment :=
  RFElectionLaw.Article17Semantics.article17Paragraph17FirstBranchAssessment
    { paragraph17 with
      article64Paragraph16LocationRouteAvailable :=
        article64Paragraph16LocationRouteAvailable article64Facts }

/-- The Article 17(17) second branch requires the Article 64(16) route to
be available, followed by inability to use that route and the separate
application/commission-decision conditions. -/
def article17Paragraph17SecondBranchAssessmentWithArticle64
    (paragraph17 : RFElectionLaw.Article17Semantics.Paragraph17SecondBranchCase)
    (article64Facts : RFElectionLaw.Article64Semantics.Article64OutOfPlaceVotingCase) :
    Article17Assessment :=
  RFElectionLaw.Article17Semantics.article17Paragraph17SecondBranchAssessment
    { paragraph17 with
      article64Paragraph16LocationRouteAvailable :=
        article64Paragraph16LocationRouteAvailable article64Facts }

/-- A special detention route is assessed only when the input says that
this exact statutory route was used. If a route is claimed to have been used
but its statutory scope says "not applicable", the cross-article assertion
fails. -/
def requireProcedureWhenUsed
    (used : Option Bool) (result : ProcedureAssessment) : ProcedureAssessment :=
  match used with
  | some false => .notApplicable
  | some true =>
      match result with
      | .notApplicable => .violated
      | other => other
  | none => .unresolved

structure Article17SpecialDetentionLinkCase where
  eventAppointedAfter29May2023 : Option Bool
  eventAppointedAfter15May2024 : Option Bool
  electionDateIsWithinArticle10Paragraph2Or3 : Option Bool
  regionalReferendum : Option Bool
  personHeldInDetentionOutsideRelevantConstituency : Option Bool

  article64Paragraph17WasUsed : Option Bool
  article64CecDecisionIncludesRegionAndElection : Option Bool
  article64VotingFollowsCecProcedure : Option Bool

  article65Paragraph17WasUsed : Option Bool
  article65CecDecisionIncludesRegionAndElection : Option Bool
  article65ProcedureAndTimingFollowCecOrder : Option Bool

  article66Paragraph19WasUsed : Option Bool
  article66CecDecisionIncludesRegionAndElection : Option Bool
  article66VotingFollowsCecProcedure : Option Bool

  listProcedureFollowsCecOrder : Option Bool
  deriving Repr

/-- The special detention provisions were first introduced by the 2023
amendment and their current wording was revised by Federal Law No. 99-FZ
of 15 May 2024. The interval between those amendment dates is deliberately
unresolved: its earlier wording is not modeled here. -/
def specialDetentionCurrentRevisionApplies
    (appointedAfter29May2023 appointedAfter15May2024 : Option Bool) : Option Bool :=
  match appointedAfter15May2024, appointedAfter29May2023 with
  | some true, some false => none
  | some true, _ => some true
  | _, some false => some false
  | _, _ => none

def requireCurrentSpecialRouteRevision
    (used currentRevisionApplies : Option Bool)
    (result : ProcedureAssessment) : ProcedureAssessment :=
  match used with
  | some false => .notApplicable
  | some true =>
      match currentRevisionApplies with
      | some true => requireProcedureWhenUsed used result
      | some false => .violated
      | none => .unresolved
  | none => .unresolved

theorem special_detention_revision_has_both_transition_boundaries :
    specialDetentionCurrentRevisionApplies (some false) (some false) = some false ∧
    specialDetentionCurrentRevisionApplies (some true) (some false) = none ∧
    specialDetentionCurrentRevisionApplies (some true) (some true) = some true ∧
    specialDetentionCurrentRevisionApplies (some false) (some true) = none ∧
    specialDetentionCurrentRevisionApplies none (some true) = some true ∧
    specialDetentionCurrentRevisionApplies (some false) none = some false := by
  decide

/-- Exhaustive three-valued truth table for the two nested appointment
boundaries. It covers all nine combinations of known/unknown facts and makes
the monotone inference explicit in both directions. -/
theorem special_detention_revision_date_inputs_are_exhaustive :
    specialDetentionCurrentRevisionApplies (some false) (some false) = some false ∧
    specialDetentionCurrentRevisionApplies (some false) (some true) = none ∧
    specialDetentionCurrentRevisionApplies (some false) none = some false ∧
    specialDetentionCurrentRevisionApplies (some true) (some false) = none ∧
    specialDetentionCurrentRevisionApplies (some true) (some true) = some true ∧
    specialDetentionCurrentRevisionApplies (some true) none = none ∧
    specialDetentionCurrentRevisionApplies none (some false) = some false ∧
    specialDetentionCurrentRevisionApplies none (some true) = some true ∧
    specialDetentionCurrentRevisionApplies none none = none := by
  decide

def article17Article64Paragraph17LinkAssessment
    (facts : Article17SpecialDetentionLinkCase) : Article17Assessment :=
  toArticle17Assessment <|
    requireCurrentSpecialRouteRevision facts.article64Paragraph17WasUsed
      (specialDetentionCurrentRevisionApplies facts.eventAppointedAfter29May2023
        facts.eventAppointedAfter15May2024)
      (RFElectionLaw.Article64Semantics.article64PreTrialDetentionVotingAssessment
        facts.electionDateIsWithinArticle10Paragraph2Or3
        facts.regionalReferendum
        facts.personHeldInDetentionOutsideRelevantConstituency
        facts.article64CecDecisionIncludesRegionAndElection
        facts.article64VotingFollowsCecProcedure)

def article17Article65Paragraph17LinkAssessment
    (facts : Article17SpecialDetentionLinkCase) : Article17Assessment :=
  toArticle17Assessment <|
    requireCurrentSpecialRouteRevision facts.article65Paragraph17WasUsed
      (specialDetentionCurrentRevisionApplies facts.eventAppointedAfter29May2023
        facts.eventAppointedAfter15May2024)
      (RFElectionLaw.Article65Semantics.article65ScopedDetentionRouteAssessment
        facts.electionDateIsWithinArticle10Paragraph2Or3
        facts.regionalReferendum
        facts.personHeldInDetentionOutsideRelevantConstituency
        facts.article65CecDecisionIncludesRegionAndElection
        facts.article65ProcedureAndTimingFollowCecOrder)

def article17Article66Paragraph19LinkAssessment
    (facts : Article17SpecialDetentionLinkCase) : Article17Assessment :=
  toArticle17Assessment <|
    requireCurrentSpecialRouteRevision facts.article66Paragraph19WasUsed
      (specialDetentionCurrentRevisionApplies facts.eventAppointedAfter29May2023
        facts.eventAppointedAfter15May2024)
      (RFElectionLaw.Article66Semantics.article66PreTrialDetentionVotingAssessment
        facts.electionDateIsWithinArticle10Paragraph2Or3
        facts.regionalReferendum
        facts.personHeldInDetentionOutsideRelevantConstituency
        facts.article66CecDecisionIncludesRegionAndElection
        facts.article66VotingFollowsCecProcedure)

/-- Article 17(17.2) is triggered by any one of the three detention routes.
Each route is checked independently, then the list-formation procedure is
checked once for the resulting special-voting case. -/
def article17SpecialDetentionCrossArticleAssessment
    (facts : Article17SpecialDetentionLinkCase) : Article17Assessment :=
  combineArticle17Assessments
    [ article17Article64Paragraph17LinkAssessment facts
    , article17Article65Paragraph17LinkAssessment facts
    , article17Article66Paragraph19LinkAssessment facts
    , RFElectionLaw.Article17Semantics.article17Paragraph17_2Assessment
        { specialVotingUnderArticle64Paragraph17 := facts.article64Paragraph17WasUsed
          specialVotingUnderArticle66Paragraph19 := facts.article66Paragraph19WasUsed
          earlyVotingUnderArticle65Paragraph17 := facts.article65Paragraph17WasUsed
          listProcedureFollowsCentralElectionCommissionOrder :=
            facts.listProcedureFollowsCecOrder }
    ]

def validArticle64Paragraph16Case :
    RFElectionLaw.Article64Semantics.Article64OutOfPlaceVotingCase :=
  { electionOrReferendumWithinParagraph16Scope := some true
    regionalLawDisappliesParagraph16 := some false
    regionalLawProvidesArticle65Paragraph2EarlyVoting := some true
    applicationSubmitted := some true
    daysBeforeFirstVotingDay := some 45
    hoursBeforePreviousDayCutoff := some 14
    applicationSubmittedPersonally := some true
    identityDocumentPresented := some true
    electronicPortalOrMfcUsed := some false
    portalOrMfcAllowedByCecProcedure := none
    applicationProtectedAgainstForgery := some true
    specialMarkRequiredByProcedure := some false
    requiredSpecialMarkAccountedFor := some true
    removedFromHomePrecinctList := some true
    includedInOnlyOneDestinationPrecinct := some true
    returnedToHomeListAfterVerifiedNoVoteAtDestination := some true
    commissionInformationProcessedAndCommunicated := some true
    gasVyboryUsedWhenRequired := some true
    applicationCountsPublishedOnline := some true
    earlyVotingUnderArticle65Paragraph2NotConducted := some true }

theorem article64_invalid_regional_exception_does_not_disable_paragraph16 :
    article64Paragraph16LocationRouteAvailable
      { validArticle64Paragraph16Case with
          regionalLawDisappliesParagraph16 := some true
          regionalLawProvidesArticle65Paragraph2EarlyVoting := some false } = some true ∧
    article64Paragraph16RouteComplianceFact
      { validArticle64Paragraph16Case with
          regionalLawDisappliesParagraph16 := some true
          regionalLawProvidesArticle65Paragraph2EarlyVoting := some false } = some false := by
  decide

theorem article17_p4_consumes_the_actual_article64_application_result :
    article17Paragraph4AssessmentWithArticle64
      { basis := .article64Paragraph16Location
        hasActiveRight := some true
        locationWithinPrecinct := some true
        locationEstablishedByAuthorizedActor := some true
        stayGroundAuthorizedByLaw := none
        article64Paragraph16Complied := some false
        inclusionMade := some true }
      validArticle64Paragraph16Case = .satisfied ∧
    article17Paragraph4AssessmentWithArticle64
      { basis := .article64Paragraph16Location
        hasActiveRight := some true
        locationWithinPrecinct := some true
        locationEstablishedByAuthorizedActor := some true
        stayGroundAuthorizedByLaw := none
        article64Paragraph16Complied := some true
        inclusionMade := some true }
      { validArticle64Paragraph16Case with applicationSubmitted := some false } = .violated ∧
    article17Paragraph4AssessmentWithArticle64
      { basis := .article64Paragraph16Location
        hasActiveRight := some true
        locationWithinPrecinct := some true
        locationEstablishedByAuthorizedActor := some true
        stayGroundAuthorizedByLaw := none
        article64Paragraph16Complied := some true
        inclusionMade := some true }
      { validArticle64Paragraph16Case with identityDocumentPresented := some false } = .violated := by
  decide

theorem article17_p17_branch_choice_is_derived_from_article64_law :
    article17Paragraph17FirstBranchAssessmentWithArticle64
      { article64Paragraph16LocationRouteAvailable := some true
        category := .temporaryStay
        personalWrittenApplication := some true
        daysBeforeVotingAtApplication := some 3
        commissionDecidedToInclude := some true
        includedAtTemporaryStayPrecinct := some true }
      { validArticle64Paragraph16Case with
          regionalLawDisappliesParagraph16 := some true } = .satisfied ∧
    article17Paragraph17SecondBranchAssessmentWithArticle64
      { article64Paragraph16LocationRouteAvailable := some false
        category := .hospital
        couldNotApplyForLocationInclusion := some true
        personalWrittenApplication := some true
        applicationSubmittedBy14LocalTimeOnPreviousDay := some true
        commissionDecidedToInclude := some true
        includedAtTemporaryStayPrecinct := some true }
      validArticle64Paragraph16Case = .satisfied := by
  decide

def validSpecialDetentionLinkCase : Article17SpecialDetentionLinkCase :=
  { eventAppointedAfter29May2023 := some true
    eventAppointedAfter15May2024 := some true
    electionDateIsWithinArticle10Paragraph2Or3 := some true
    regionalReferendum := some false
    personHeldInDetentionOutsideRelevantConstituency := some true
    article64Paragraph17WasUsed := some true
    article64CecDecisionIncludesRegionAndElection := some true
    article64VotingFollowsCecProcedure := some true
    article65Paragraph17WasUsed := some true
    article65CecDecisionIncludesRegionAndElection := some true
    article65ProcedureAndTimingFollowCecOrder := some true
    article66Paragraph19WasUsed := some true
    article66CecDecisionIncludesRegionAndElection := some true
    article66VotingFollowsCecProcedure := some true
    listProcedureFollowsCecOrder := some true }

theorem article17_p17_2_links_all_three_special_detention_routes :
    article17SpecialDetentionCrossArticleAssessment validSpecialDetentionLinkCase = .satisfied ∧
    article17SpecialDetentionCrossArticleAssessment
      { validSpecialDetentionLinkCase with
          article64VotingFollowsCecProcedure := some false } = .violated ∧
    article17SpecialDetentionCrossArticleAssessment
      { validSpecialDetentionLinkCase with
          article65ProcedureAndTimingFollowCecOrder := some false } = .violated ∧
    article17SpecialDetentionCrossArticleAssessment
      { validSpecialDetentionLinkCase with
          article66VotingFollowsCecProcedure := some false } = .violated ∧
    article17SpecialDetentionCrossArticleAssessment
      { validSpecialDetentionLinkCase with
          listProcedureFollowsCecOrder := some false } = .violated := by
  decide

theorem article17_p17_2_respects_the_special_route_transition_dates :
    article17SpecialDetentionCrossArticleAssessment
      { validSpecialDetentionLinkCase with
          eventAppointedAfter29May2023 := some true
          eventAppointedAfter15May2024 := some false } = .unresolved ∧
    article17SpecialDetentionCrossArticleAssessment
      { validSpecialDetentionLinkCase with
          eventAppointedAfter29May2023 := some false
          eventAppointedAfter15May2024 := some false } = .violated ∧
    article17SpecialDetentionCrossArticleAssessment
      { validSpecialDetentionLinkCase with
          eventAppointedAfter29May2023 := none } = .satisfied ∧
    article17SpecialDetentionCrossArticleAssessment
      { validSpecialDetentionLinkCase with
          eventAppointedAfter29May2023 := some false
          eventAppointedAfter15May2024 := none } = .violated := by
  decide

theorem article17_p17_2_is_not_triggered_without_any_special_route :
    article17SpecialDetentionCrossArticleAssessment
      { validSpecialDetentionLinkCase with
          article64Paragraph17WasUsed := some false
          article65Paragraph17WasUsed := some false
          article66Paragraph19WasUsed := some false
          listProcedureFollowsCecOrder := some false } = .notApplicable := by
  decide

theorem article17_p17_2_unknown_route_facts_remain_unresolved :
    article17SpecialDetentionCrossArticleAssessment
      { validSpecialDetentionLinkCase with
          article64Paragraph17WasUsed := none
          article65Paragraph17WasUsed := some false
          article66Paragraph19WasUsed := some false } = .unresolved := by
  decide

end RFElectionLaw.Article17VotingProcedureLinks
