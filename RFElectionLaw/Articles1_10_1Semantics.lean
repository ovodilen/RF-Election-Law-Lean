import RFElectionLaw.Articles1_10_1
import RFElectionLaw.Article64_1
import RFElectionLaw.Article19Semantics

/-!
Executable subject-matter semantics for Federal Law No. 67-FZ, Articles 1–10.1
and Article 64.1.

The structural Norm records remain the text source. This module adds
case-sensitive legal predicates and three-valued assessments. It does not
rewrite source text, authenticate the user-provided MHTML, or advance
data/coverage.json.

Text cross-check for Article 5 and Article 64.1: ConsultantPlus, edition
dated 26 July 2026. Article 64.1 includes paragraph 13.1 introduced by
Federal Law No. 115-FZ of 23 May 2025.
-/

namespace RFElectionLaw.Articles1_10_1Semantics

open RFElectionLaw.Article19Semantics

/-! A stable, unified index of every structural provision in Articles 1–10.1.
The provision texts and IDs themselves remain in Articles1_10_1.lean. -/

def articles1To10_1ProvisionIds : List String :=
  article1Coverage.expectedProvisionIds ++
  article2Coverage.expectedProvisionIds ++
  article3Coverage.expectedProvisionIds ++
  article4Coverage.expectedProvisionIds ++
  article5Coverage.expectedProvisionIds ++
  article6Coverage.expectedProvisionIds ++
  article7Coverage.expectedProvisionIds ++
  article8Coverage.expectedProvisionIds ++
  article9Coverage.expectedProvisionIds ++
  article10Coverage.expectedProvisionIds ++
  article10_1Coverage.expectedProvisionIds

theorem articles1To10_1_inventory_has_137_provisions :
    articles1To10_1ProvisionIds.length = 137 := by
  decide

theorem articles1To10_1_all_article_coverages_valid :
    article1Coverage.valid = true ∧
    article2Coverage.valid = true ∧
    article3Coverage.valid = true ∧
    article4Coverage.valid = true ∧
    article5Coverage.valid = true ∧
    article6Coverage.valid = true ∧
    article7Coverage.valid = true ∧
    article8Coverage.valid = true ∧
    article9Coverage.valid = true ∧
    article10Coverage.valid = true ∧
    article10_1Coverage.valid = true := by
  decide

theorem articles1To10_1_all_article_coverages_complete :
    article1Coverage.complete = true ∧
    article2Coverage.complete = true ∧
    article3Coverage.complete = true ∧
    article4Coverage.complete = true ∧
    article5Coverage.complete = true ∧
    article6Coverage.complete = true ∧
    article7Coverage.complete = true ∧
    article8Coverage.complete = true ∧
    article9Coverage.complete = true ∧
    article10Coverage.complete = true ∧
    article10_1Coverage.complete = true := by
  decide

/-! Article 2 is a dictionary, not a list of obligations. Its 70 structural
entries include four expressly repealed definitions; all 66 remaining
definitions have their original Norm.what text in the source module. -/

def article2DefinitionRecordIds : List String :=
  article2Coverage.provisions.map (·.id)

def article2ActiveDefinitionIds : List String :=
  article2Coverage.provisions.filterMap fun provision =>
    if decide (provision.status = .active) then some provision.id else none

def article2RepealedDefinitionIds : List String :=
  article2Coverage.provisions.filterMap fun provision =>
    if decide (provision.status = .repealed) then some provision.id else none

theorem article2_dictionary_has_70_records_66_active_and_4_repealed :
    article2DefinitionRecordIds.length = 70 ∧
    article2ActiveDefinitionIds.length = 66 ∧
    article2RepealedDefinitionIds.length = 4 := by
  decide

theorem article2_dictionary_record_ids_match_expected :
    article2DefinitionRecordIds = article2Coverage.expectedProvisionIds := by
  decide

/-! Article 1: the law applies directly throughout the Russian Federation;
additional guarantees may supplement, but not silently replace, the
federal guarantees. The legal source of any additional guarantee is an
explicit case fact. -/

def article1DirectEffect : Bool := true
def article1TerritorialScopeIsFederationWide : Bool := true

def article1AdditionalGuaranteeAssessment
    (establishedByLegislativeAct : Option Bool)
    (supplementsFederalGuarantees : Option Bool) : Assessment :=
  allRequired [establishedByLegislativeAct, supplementsFederalGuarantees]

def article1GuaranteeAmendmentAssessment
    (changeMadeByAmendmentToRelevantLaw : Option Bool) : Assessment :=
  assessmentOf changeMadeByAmendmentToRelevantLaw

def article1FederalGuaranteeConflictAssessment
    (conflictWithFederalGuaranteeEstablished : Option Bool)
    (lowerLevelElectionRuleAppliedInstead : Option Bool) : Assessment :=
  match conflictWithFederalGuaranteeEstablished with
  | some false => .notApplicable
  | some true =>
      match lowerLevelElectionRuleAppliedInstead with
      | some false => .satisfied
      | some true => .violated
      | none => .unresolved
  | none => .unresolved

theorem article1_direct_effect_is_unconditional :
    article1DirectEffect = true ∧
    article1TerritorialScopeIsFederationWide = true := by
  decide

theorem article1_additional_guarantees_must_supplement :
    article1AdditionalGuaranteeAssessment (some true) (some true) = .satisfied ∧
    article1AdditionalGuaranteeAssessment (some true) (some false) = .violated ∧
    article1AdditionalGuaranteeAssessment none (some true) = .unresolved := by
  decide

/-! Article 3: freedom, equality, directness and secrecy are independently
testable requirements. Unknown evidence about a factual safeguard stays
unresolved. -/

structure Article3ElectionPrinciplesCase where
  universalSuffrage : Option Bool
  equalSuffrage : Option Bool
  directSuffrage : Option Bool
  secretBallot : Option Bool
  freeAndVoluntaryParticipation : Option Bool
  noCoercionOrObstruction : Option Bool
  commissionActivityOpenAndTransparent : Option Bool
  noProhibitedExternalInterference : Option Bool
  deriving Repr

def article3ElectionPrinciplesAssessment
    (facts : Article3ElectionPrinciplesCase) : Assessment :=
  allRequired
    [facts.universalSuffrage, facts.equalSuffrage, facts.directSuffrage,
     facts.secretBallot, facts.freeAndVoluntaryParticipation,
     facts.noCoercionOrObstruction, facts.commissionActivityOpenAndTransparent,
     facts.noProhibitedExternalInterference]

def article3CoercionAssessment
    (coercionToVoteOrAbstainEstablished : Option Bool) : Assessment :=
  match coercionToVoteOrAbstainEstablished with
  | some true => .violated
  | some false => .satisfied
  | none => .unresolved

def article3CitizenAbroadFederalParticipationAssessment
    (citizenAbroad : Option Bool)
    (federalElectionOrRussianReferendum : Option Bool)
    (fullParticipationAccessProvided : Option Bool) : Assessment :=
  match citizenAbroad, federalElectionOrRussianReferendum with
  | some false, _ => .notApplicable
  | some true, some false => .notApplicable
  | some true, some true => assessmentOf fullParticipationAccessProvided
  | _, _ => .unresolved

theorem article3_all_principles_are_cumulative :
    article3ElectionPrinciplesAssessment
      { universalSuffrage := some true, equalSuffrage := some true,
        directSuffrage := some true, secretBallot := some true,
        freeAndVoluntaryParticipation := some true, noCoercionOrObstruction := some true,
        commissionActivityOpenAndTransparent := some true,
        noProhibitedExternalInterference := some true } = .satisfied ∧
    article3ElectionPrinciplesAssessment
      { universalSuffrage := some true, equalSuffrage := some true,
        directSuffrage := some true, secretBallot := some false,
        freeAndVoluntaryParticipation := some true, noCoercionOrObstruction := none,
        commissionActivityOpenAndTransparent := some true,
        noProhibitedExternalInterference := some true } = .violated := by
  decide

/-! Article 4: active suffrage, passive suffrage and special eligibility
routes are distinct. Age is supplied as age on the statutory anchor day;
the anchor can change for multi-day voting under paragraphs 11–12. -/

def article4GeneralElectoralAgeReached (ageOnVotingDay : Nat) : Bool :=
  decide (ageOnVotingDay ≥ article4GeneralElectoralAgeYears)

def article4ActiveSuffrageAssessment
    (russianCitizen : Option Bool)
    (ageOnStatutoryVotingDay : Nat)
    (judiciallyIncapacitated : Option Bool)
    (servingImprisonmentByCourtSentence : Option Bool)
    (domicileInsideConstituency : Option Bool)
    (lawGrantsActiveSuffrageOutsideConstituency : Option Bool) : Assessment :=
  let locationAssessment :=
    match domicileInsideConstituency with
    | some true => .satisfied
    | some false => assessmentOf lawGrantsActiveSuffrageOutsideConstituency
    | none => .unresolved
  allRequired
    [russianCitizen, some (article4GeneralElectoralAgeReached ageOnStatutoryVotingDay),
     negateFact judiciallyIncapacitated,
     negateFact servingImprisonmentByCourtSentence,
     assessmentAsRequiredFact locationAssessment]

def article4TemporaryResidenceVotingAssessment
    (subjectElectionOrReferendum : Option Bool)
    (noResidenceRegistrationInRussia : Option Bool)
    (temporaryRegistrationInConstituencyAtLeastThreeMonths : Option Bool)
    (applicationToVoteAtLocationFiled : Option Bool) : Assessment :=
  match subjectElectionOrReferendum with
  | some false => .notApplicable
  | some true =>
      allRequired [noResidenceRegistrationInRussia,
        temporaryRegistrationInConstituencyAtLeastThreeMonths,
        applicationToVoteAtLocationFiled]
  | none => .unresolved

def article4ForeignCitizenshipPassiveSuffrageAssessment
    (hasForeignCitizenshipOrPermanentResidenceDocument : Option Bool)
    (localGovernmentElection : Option Bool)
    (internationalTreatyAllowsLocalParticipation : Option Bool) : Assessment :=
  match hasForeignCitizenshipOrPermanentResidenceDocument with
  | some false => .satisfied
  | some true =>
      match localGovernmentElection, internationalTreatyAllowsLocalParticipation with
      | some true, some true => .satisfied
      | some false, _ => .violated
      | some true, some false => .violated
      | some true, none => .unresolved
      | none, _ => .unresolved
  | none => .unresolved

inductive Article4ConvictionClass where
  | serious
  | especiallySerious
  | extremistOrListedOffence
  deriving BEq, DecidableEq, Repr

def article4ConvictionRestrictionStillActive
    (offenceClass : Article4ConvictionClass)
    (convictionNotExpunged : Bool)
    (yearsSinceExpungement : Nat) : Bool :=
  if convictionNotExpunged then true
  else
    match offenceClass with
    | .serious => decide (yearsSinceExpungement < 10)
    | .especiallySerious => decide (yearsSinceExpungement < 15)
    | .extremistOrListedOffence => decide (yearsSinceExpungement < 5)

def article4RestrictionExpiresDuringCampaignAssessment
    (restrictionExpiresBeforeVoting : Option Bool) : Assessment :=
  assessmentOf restrictionExpiresBeforeVoting

def article4ExtremistOrganisationRestrictionStillActive
    (leadershipRole : Bool)
    (yearsBeforeCourtBanForInvolvement : Nat)
    (yearsAfterCourtBan : Nat) : Bool :=
  if leadershipRole then
    decide (yearsBeforeCourtBanForInvolvement ≤ 3 ∧ yearsAfterCourtBan < 5)
  else
    decide (yearsBeforeCourtBanForInvolvement ≤ 1 ∧ yearsAfterCourtBan < 3)

def article4TemporaryAdministrativeDisqualificationActive
    (administrativePenaltyStillEffective : Bool) : Bool :=
  administrativePenaltyStillEffective

def article4HigherRegionalOfficialAgeReached (ageOnVotingDay : Nat) : Bool :=
  decide (ageOnVotingDay ≥ 30)

def article4RegionalLegislatureOrLocalHeadMinimumAgeLawful
    (minimumAgeSetByRegionalOrMunicipalLaw : Nat) : Bool :=
  decide (minimumAgeSetByRegionalOrMunicipalLaw ≤ 21)

def article4MultiDayActiveSuffrageAgeAssessment
    (multiDayVoting : Bool)
    (ageOnLastPossibleVotingDay : Nat)
    (ageOnSingleVotingDay : Nat) : Bool :=
  if multiDayVoting then article4GeneralElectoralAgeReached ageOnLastPossibleVotingDay
  else article4GeneralElectoralAgeReached ageOnSingleVotingDay

def article4MultiDayPassiveSuffrageAgeAssessment
    (multiDayVoting : Bool)
    (ageOnFirstPossibleVotingDay : Nat)
    (ageOnSingleVotingDay : Nat)
    (requiredAge : Nat) : Bool :=
  if multiDayVoting then decide (ageOnFirstPossibleVotingDay ≥ requiredAge)
  else decide (ageOnSingleVotingDay ≥ requiredAge)

theorem article4_general_active_suffrage_age_is_18 :
    article4GeneralElectoralAgeReached 18 = true ∧
    article4GeneralElectoralAgeReached 17 = false := by
  decide

theorem article4_conviction_exclusion_windows_are_strict :
    article4ConvictionRestrictionStillActive .serious false 9 = true ∧
    article4ConvictionRestrictionStillActive .serious false 10 = false ∧
    article4ConvictionRestrictionStillActive .especiallySerious false 14 = true ∧
    article4ConvictionRestrictionStillActive .especiallySerious false 15 = false ∧
    article4ConvictionRestrictionStillActive .extremistOrListedOffence false 4 = true ∧
    article4ConvictionRestrictionStillActive .extremistOrListedOffence false 5 = false := by
  decide

theorem article4_foreign_status_exception_is_only_local_and_treaty_based :
    article4ForeignCitizenshipPassiveSuffrageAssessment
      (some true) (some true) (some true) = .satisfied ∧
    article4ForeignCitizenshipPassiveSuffrageAssessment
      (some true) (some false) (some true) = .violated ∧
    article4ForeignCitizenshipPassiveSuffrageAssessment
      (some true) (some true) (some false) = .violated := by
  decide

theorem article4_extremist_organisation_windows_are_distinct :
    article4ExtremistOrganisationRestrictionStillActive true 3 4 = true ∧
    article4ExtremistOrganisationRestrictionStillActive true 3 5 = false ∧
    article4ExtremistOrganisationRestrictionStillActive false 1 2 = true ∧
    article4ExtremistOrganisationRestrictionStillActive false 1 3 = false := by
  decide

theorem article4_multi_day_age_anchors_differ :
    article4MultiDayActiveSuffrageAgeAssessment true 17 18 = false ∧
    article4MultiDayActiveSuffrageAgeAssessment true 18 17 = true ∧
    article4MultiDayPassiveSuffrageAgeAssessment true 30 29 30 = true ∧
    article4MultiDayPassiveSuffrageAgeAssessment true 29 30 30 = false := by
  decide

/-! Article 5: in multi-member elections with different district magnitudes,
each voter receives either one vote or a number equal to the mandates in the
district with the smallest number of mandates. -/

def article5EqualSuffrageAssessment
    (equalLegalVotingConditionsForAllVoters : Option Bool) : Assessment :=
  assessmentOf equalLegalVotingConditionsForAllVoters

def article5NumberOfVotesAllowed
    (votesGiven : Nat) (minimumDistrictMandates : Nat) : Bool :=
  decide (votesGiven = 1 ∨
    (minimumDistrictMandates > 0 ∧ votesGiven = minimumDistrictMandates))

theorem article5_multi_member_ballot_vote_count_is_one_or_minimum_mandates :
    article5NumberOfVotesAllowed 1 3 = true ∧
    article5NumberOfVotesAllowed 3 3 = true ∧
    article5NumberOfVotesAllowed 2 3 = false ∧
    article5NumberOfVotesAllowed 3 0 = false := by
  decide

/-! Article 6: voting is personal and direct. A vote for/against a candidate
or referendum question is available only where the applicable law permits
that ballot form. -/

def article6DirectExpressionAssessment
    (voterMarksChoicePersonally : Option Bool)
    (noProxyOrRepresentativeVote : Option Bool)
    (againstOptionAuthorisedByLaw : Option Bool)
    (againstOptionUsed : Option Bool) : Assessment :=
  allRequired
    [voterMarksChoicePersonally, noProxyOrRepresentativeVote,
     if againstOptionUsed = some true then againstOptionAuthorisedByLaw else some true]

theorem article6_against_option_requires_legal_authorisation :
    article6DirectExpressionAssessment
      (some true) (some true) (some false) (some true) = .violated ∧
    article6DirectExpressionAssessment
      (some true) (some true) none (some true) = .unresolved ∧
    article6DirectExpressionAssessment
      (some true) (some true) none (some false) = .satisfied := by
  decide

/-! Article 7: ballot secrecy is an operative safeguard, not merely a
declaration. It is tested as absence of control over voter choice and
absence of a link between the voter and the marked choice. -/

def article7SecretBallotAssessment
    (noControlOverVoterChoice : Option Bool)
    (identityCannotBeLinkedToMarkedChoice : Option Bool) : Assessment :=
  allRequired [noControlOverVoterChoice, identityCannotBeLinkedToMarkedChoice]

theorem article7_secret_ballot_requires_both_safeguards :
    article7SecretBallotAssessment (some true) (some true) = .satisfied ∧
    article7SecretBallotAssessment (some true) (some false) = .violated ∧
    article7SecretBallotAssessment none (some true) = .unresolved := by
  decide

/-! Article 8: the local-government term must be in the statutory 2–5 year
range. Existing mandates may not be extended or shortened except under
Articles 81.1 and 82; emergency/martial-law continuity is a separate rule. -/

def article8MunicipalTermLengthAllowed (termYears : Nat) : Bool :=
  decide (termYears ≥ 2 ∧ termYears ≤ 5)

def article8MandateAdjustmentAssessment
    (termChanged : Bool)
    (article81_1Case : Option Bool)
    (article82Case : Option Bool) : Assessment :=
  if !termChanged then .satisfied
  else anyGround [article81_1Case, article82Case]

def article8EmergencyContinuityAssessment
    (termExpiresDuringEmergencyOrMartialLaw : Option Bool)
    (incumbentsRemainUntilRegimeEndsAndSuccessorElected : Option Bool) : Assessment :=
  match termExpiresDuringEmergencyOrMartialLaw with
  | some false => .notApplicable
  | some true => assessmentOf incumbentsRemainUntilRegimeEndsAndSuccessorElected
  | none => .unresolved

theorem article8_municipal_term_bounds_are_inclusive :
    article8MunicipalTermLengthAllowed 2 = true ∧
    article8MunicipalTermLengthAllowed 5 = true ∧
    article8MunicipalTermLengthAllowed 1 = false ∧
    article8MunicipalTermLengthAllowed 6 = false := by
  decide

theorem article8_term_adjustment_requires_a_statutory_exception :
    article8MandateAdjustmentAssessment true (some false) (some false) = .violated ∧
    article8MandateAdjustmentAssessment true (some true) (some false) = .satisfied ∧
    article8MandateAdjustmentAssessment false none none = .satisfied := by
  decide

/-! Article 9: election scheduling is mandatory and periodic; failure to
appoint an election is not converted into a lawful discretionary choice. -/

def article9MandatoryPeriodicElectionAssessment
    (electionRequiredByTerm : Option Bool)
    (appointedWithinMandateCycle : Option Bool) : Assessment :=
  allRequired [electionRequiredByTerm, appointedWithinMandateCycle]

/-! Article 10: statutory appointment windows are inclusive and are measured
in days before voting. Distinct scopes and fallback authorities retain
distinct windows. -/

inductive Article10ElectionScope where
  | federal
  | subject
  | local
  deriving BEq, DecidableEq, Repr

def article10AppointmentWindowSatisfied
    (scope : Article10ElectionScope) (daysBeforeVoting : Nat) : Bool :=
  match scope with
  | .federal =>
      decide (daysBeforeVoting ≥ article10FederalAppointmentLatestDays ∧
        daysBeforeVoting ≤ article10FederalAppointmentEarliestDays)
  | .subject =>
      decide (daysBeforeVoting ≥ article10SubjectAppointmentLatestDays ∧
        daysBeforeVoting ≤ article10SubjectAppointmentEarliestDays)
  | .local =>
      decide (daysBeforeVoting ≥ article10LocalAppointmentLatestDays ∧
        daysBeforeVoting ≤ article10LocalAppointmentEarliestDays)

def article10EarlyElectionTimingAllowed (monthsAfterEarlyTermination : Nat) : Bool :=
  decide (monthsAfterEarlyTermination ≤ article10EarlyElectionMaximumDelayMonths)

def article10NewMunicipalityElectionTimingAllowed (yearsAfterCreation : Nat) : Bool :=
  decide (yearsAfterCreation ≤ article10NewMunicipalityElectionMaximumDelayYears)

def article10AppointmentPublicationAssessment
    (daysAfterAppointmentDecision : Nat)
    (published : Option Bool) : Assessment :=
  if decide (daysAfterAppointmentDecision ≤ article10AppointmentDecisionPublicationDeadlineDays)
  then assessmentOf published else .violated

def article10FallbackAppointmentAssessment
    (scope : Article10ElectionScope)
    (daysBeforeVoting : Nat)
    (fallbackAuthorityAppointed : Option Bool) : Assessment :=
  let timingAllowed :=
    match scope with
    | .federal => true
    | .subject => decide (daysBeforeVoting ≥ article10FallbackSubjectAppointmentLatestDays)
    | .local => decide (daysBeforeVoting ≥ article10FallbackLocalAppointmentLatestDays)
  if timingAllowed then assessmentOf fallbackAuthorityAppointed else .violated

def article10CommissionDecisionPublicationAssessment
    (daysAfterDecision : Nat) (published : Option Bool) : Assessment :=
  if decide (daysAfterDecision ≤ article10CommissionDecisionPublicationDeadlineDays)
  then assessmentOf published else .violated

def article10TemporaryCommissionFormationAssessment
    (daysAfterFallbackTrigger membersAppointed : Nat)
    (commissionActuallyFormed : Option Bool) : Assessment :=
  if decide (daysAfterFallbackTrigger ≤ article10TemporaryCommissionFormationDeadlineDays ∧
      membersAppointed ≤ article10TemporaryCommissionMaximumMembers)
  then assessmentOf commissionActuallyFormed else .violated

structure Article10VotingDayCase where
  isSunday : Option Bool
  isNonWorkingPublicHoliday : Option Bool
  isDayBeforeNonWorkingHoliday : Option Bool
  isDayAfterNonWorkingHoliday : Option Bool
  sundayDeclaredWorkingDay : Option Bool
  deriving Repr

def article10VotingDayAssessment (facts : Article10VotingDayCase) : Assessment :=
  allRequired
    [facts.isSunday, negateFact facts.isNonWorkingPublicHoliday,
     negateFact facts.isDayBeforeNonWorkingHoliday,
     negateFact facts.isDayAfterNonWorkingHoliday,
     negateFact facts.sundayDeclaredWorkingDay]

theorem article10_appointment_windows_have_inclusive_edges :
    article10AppointmentWindowSatisfied .federal 110 = true ∧
    article10AppointmentWindowSatisfied .federal 90 = true ∧
    article10AppointmentWindowSatisfied .federal 89 = false ∧
    article10AppointmentWindowSatisfied .subject 100 = true ∧
    article10AppointmentWindowSatisfied .subject 90 = true ∧
    article10AppointmentWindowSatisfied .subject 89 = false ∧
    article10AppointmentWindowSatisfied .local 90 = true ∧
    article10AppointmentWindowSatisfied .local 80 = true ∧
    article10AppointmentWindowSatisfied .local 79 = false := by
  decide

theorem article10_early_election_and_new_municipality_deadlines :
    article10EarlyElectionTimingAllowed 6 = true ∧
    article10EarlyElectionTimingAllowed 7 = false ∧
    article10NewMunicipalityElectionTimingAllowed 1 = true ∧
    article10NewMunicipalityElectionTimingAllowed 2 = false := by
  decide

theorem article10_temporary_commission_limits :
    article10TemporaryCommissionFormationAssessment 10 15 (some true) = .satisfied ∧
    article10TemporaryCommissionFormationAssessment 11 15 (some true) = .violated ∧
    article10TemporaryCommissionFormationAssessment 10 16 (some true) = .violated := by
  decide

/-! Article 10.1: emergency/high-readiness postponement and martial-law
arrangements are distinct legal routes. Authority, territory, the trigger
and the procedural deadlines are explicit inputs. -/

inductive Article10_1ElectionScope where
  | subject
  | local
  deriving BEq, DecidableEq, Repr

def article10_1MartialLawProposalWindowSatisfied
    (scope : Article10_1ElectionScope) (daysBeforeVoting : Nat) : Bool :=
  match scope with
  | .subject =>
      decide (daysBeforeVoting ≥ article10_1SubjectElectionProposalLatestDays ∧
        daysBeforeVoting ≤ article10_1SubjectElectionProposalEarliestDays)
  | .local =>
      decide (daysBeforeVoting ≥ article10_1LocalElectionProposalLatestDays ∧
        daysBeforeVoting ≤ article10_1LocalElectionProposalEarliestDays)

def article10_1ReferendumProposalWithinFiveDays (daysAfterTrigger : Nat) : Bool :=
  decide (daysAfterTrigger ≤ article10_1ReferendumProposalDeadlineDays)

def article10_1CecConsultationWithinFiveDays (daysAfterProposal : Nat) : Bool :=
  decide (daysAfterProposal ≤ article10_1ConsultationDeadlineDays)

def article10_1ConsultationAlsoBeforeVotingAssessment
    (daysAfterProposal : Nat)
    (consultationsCompleted : Option Bool)
    (isDayBeforeVotingOrEarlier : Option Bool) : Assessment :=
  if article10_1CecConsultationWithinFiveDays daysAfterProposal then
    allRequired [consultationsCompleted, isDayBeforeVotingOrEarlier]
  else
    .violated

structure Article10_1EmergencyPostponementCase where
  highReadinessOrEmergencyRegime : Option Bool
  statutoryTerritorialTriggerMet : Option Bool
  competentCommissionMadeDecision : Option Bool
  commissionSetCaseSpecificElectionActionSchedule : Option Bool
  deriving Repr

def article10_1EmergencyPostponementAssessment
    (facts : Article10_1EmergencyPostponementCase) : Assessment :=
  match facts.highReadinessOrEmergencyRegime with
  | some false => .notApplicable
  | some true =>
      allRequired
        [facts.statutoryTerritorialTriggerMet,
         facts.competentCommissionMadeDecision,
         facts.commissionSetCaseSpecificElectionActionSchedule]
  | none => .unresolved

def article10_1EmergencyContinuityAssessment
    (votePostponed : Option Bool)
    (incumbentsRemainUntilEmergencyEndsAndSuccessorElected : Option Bool) : Assessment :=
  match votePostponed with
  | some false => .notApplicable
  | some true => assessmentOf incumbentsRemainUntilEmergencyEndsAndSuccessorElected
  | none => .unresolved

structure Article10_1MartialLawCase where
  martialLawAppliesToRelevantTerritory : Option Bool
  competentRegionalOfficialSubmittedProposal : Option Bool
  proposalWithinStatutoryWindow : Option Bool
  cecConsultedWithinFiveDaysAndBeforeVoting : Option Bool
  cecConsideredSecurityAuthoritiesPosition : Option Bool
  cecDecisionIssued : Option Bool
  deriving Repr

def article10_1MartialLawProcedureAssessment
    (facts : Article10_1MartialLawCase) : Assessment :=
  match facts.martialLawAppliesToRelevantTerritory with
  | some false => .notApplicable
  | some true =>
      allRequired
        [facts.competentRegionalOfficialSubmittedProposal,
         facts.proposalWithinStatutoryWindow,
         facts.cecConsultedWithinFiveDaysAndBeforeVoting,
         facts.cecConsideredSecurityAuthoritiesPosition,
         facts.cecDecisionIssued]
  | none => .unresolved

def article10_1FederalElectionTerritorialSuspensionAssessment
    (lifeOrHealthThreatEstablished : Option Bool)
    (cecDecisionNotToConductOrToSuspendOnAffectedTerritory : Option Bool)
    (resumptionOnlyAfterArticle10_1Paragraph11Decision : Option Bool) : Assessment :=
  match lifeOrHealthThreatEstablished with
  | some false => .notApplicable
  | some true =>
      allRequired
        [cecDecisionNotToConductOrToSuspendOnAffectedTerritory,
         resumptionOnlyAfterArticle10_1Paragraph11Decision]
  | none => .unresolved

def article10_1ResumptionAssessment
    (circumstancesEliminated : Option Bool)
    (cecResumptionDecisionExists : Option Bool) : Assessment :=
  match circumstancesEliminated with
  | some false => .violated
  | some true => assessmentOf cecResumptionDecisionExists
  | none => .unresolved

theorem article10_1_martial_law_proposal_windows_are_inclusive :
    article10_1MartialLawProposalWindowSatisfied .subject 105 = true ∧
    article10_1MartialLawProposalWindowSatisfied .subject 95 = true ∧
    article10_1MartialLawProposalWindowSatisfied .subject 94 = false ∧
    article10_1MartialLawProposalWindowSatisfied .local 95 = true ∧
    article10_1MartialLawProposalWindowSatisfied .local 85 = true ∧
    article10_1MartialLawProposalWindowSatisfied .local 84 = false := by
  decide

theorem article10_1_five_day_procedural_deadlines :
    article10_1ReferendumProposalWithinFiveDays 5 = true ∧
    article10_1ReferendumProposalWithinFiveDays 6 = false ∧
    article10_1CecConsultationWithinFiveDays 5 = true ∧
    article10_1CecConsultationWithinFiveDays 6 = false := by
  decide

end RFElectionLaw.Articles1_10_1Semantics
