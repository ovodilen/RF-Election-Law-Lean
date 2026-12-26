import RFElectionLaw.Duma
import RFElectionLaw.Article19Semantics
import RFElectionLaw.Duma.DeadlineSemantics

/-!
Executable subject-matter semantics for the foundational stages of elections
to the State Duma under Federal Law No. 20-FZ, Articles 3–21.

The structural ArticleCoverage records remain the source of provision
identifiers. This module turns the most consequential eligibility,
appointment, district-formation, precinct-formation, voter-list and
commission-formation rules into executable predicates and three-valued
assessments. It deliberately does not convert an unproved court fact,
register fact or commission decision into a known true/false fact.

The Duma act text is the pinned consolidated upstream Git copy recorded in
the source file headers, reported as of 2 May 2026. A raw official portal
response and a complete signed amendment archive are not claimed here.
-/

namespace RFElectionLaw.DumaSemantics

open RFElectionLaw.Duma
open RFElectionLaw.Article19Semantics

/-! Exact provision identifiers for the articles operationalised in this
module. Articles 5 and 8 already contain executable timing predicates in
their structural modules; this file supplies additional boundary tests and
uses them rather than shadowing their definitions. -/

def dumaOperationalProvisionIds : List String :=
  dumaArticle3Coverage.expectedProvisionIds ++
  dumaArticle4Coverage.expectedProvisionIds ++
  dumaArticle5Coverage.expectedProvisionIds ++
  dumaArticle8Coverage.expectedProvisionIds ++
  dumaArticle12Coverage.expectedProvisionIds ++
  dumaArticle14Coverage.expectedProvisionIds ++
  dumaArticle16Coverage.expectedProvisionIds ++
  dumaArticle18Coverage.expectedProvisionIds ++
  dumaArticle21Coverage.expectedProvisionIds

theorem duma_operational_provision_count_is_exact :
    dumaOperationalProvisionIds.length = 82 := by
  decide

theorem duma_operational_article_coverages_are_valid :
    dumaArticle3Coverage.valid = true ∧
    dumaArticle4Coverage.valid = true ∧
    dumaArticle5Coverage.valid = true ∧
    dumaArticle8Coverage.valid = true ∧
    dumaArticle12Coverage.valid = true ∧
    dumaArticle14Coverage.valid = true ∧
    dumaArticle16Coverage.valid = true ∧
    dumaArticle18Coverage.valid = true ∧
    dumaArticle21Coverage.valid = true := by
  decide

/-! Article 3 — 450 deputies: 225 elected in single-member districts and
225 elected on the federal list. -/

def dumaCompositionIsValid
    (singleMemberSeats federalListSeats totalSeats : Nat) : Bool :=
  decide (singleMemberSeats + federalListSeats = totalSeats ∧
    totalSeats = dumaTotalDeputies ∧
    singleMemberSeats = dumaSingleMemberDistrictDeputies ∧
    federalListSeats = dumaFederalListDeputies)

theorem duma_article3_has_two_equal_225_seat_components :
    dumaCompositionIsValid 225 225 450 = true ∧
    dumaCompositionIsValid 224 226 450 = false ∧
    dumaCompositionIsValid 225 225 449 = false := by
  decide

/-! Article 4 — active and passive suffrage. The voting-day age threshold,
residence, legal capacity, imprisonment and foreign status are distinct
requirements; unknown evidence remains unresolved. -/

def dumaActiveSuffrageAssessment
    (isRussianCitizen : Option Bool)
    (ageOnRelevantVotingDay : Nat)
    (courtDeclaredIncapable : Option Bool)
    (servingImprisonmentUnderCourtSentence : Option Bool) : Assessment :=
  allRequired
    [isRussianCitizen,
     some (decide (ageOnRelevantVotingDay ≥ dumaActiveSuffrageMinimumAge)),
     negateFact courtDeclaredIncapable,
     negateFact servingImprisonmentUnderCourtSentence]

def dumaSingleMemberDistrictActiveSuffrageAssessment
    (isRussianCitizen : Option Bool)
    (ageOnRelevantVotingDay : Nat)
    (registeredResidenceWithinDistrict : Option Bool)
    (registeredTemporaryStayWithinDistrict : Option Bool)
    (temporaryStayRegistrationMonths : Nat)
    (locationVotingApplicationFiled : Option Bool) : Assessment :=
  match isRussianCitizen with
  | some false => .violated
  | some true =>
      if ageOnRelevantVotingDay < dumaActiveSuffrageMinimumAge then .violated
      else
        match registeredResidenceWithinDistrict,
            registeredTemporaryStayWithinDistrict with
        | some true, _ => .satisfied
        | some false, some true =>
            allRequired
              [some (decide (temporaryStayRegistrationMonths ≥
                dumaResidenceRegistrationLeadMonths)),
               locationVotingApplicationFiled]
        | some false, some false => .violated
        | _, _ => .unresolved
  | none => .unresolved

def dumaPassiveSuffrageAssessment
    (isRussianCitizen : Option Bool)
    (ageOnVotingDay : Nat)
    (permanentlyResidesInRussianFederation : Option Bool)
    (hasForeignCitizenshipOrPermanentForeignResidence : Option Bool)
    (otherStatutoryDisqualification : Option Bool) : Assessment :=
  allRequired
    [isRussianCitizen,
     some (decide (ageOnVotingDay ≥ dumaPassiveSuffrageMinimumAge)),
     permanentlyResidesInRussianFederation,
     negateFact hasForeignCitizenshipOrPermanentForeignResidence,
     negateFact otherStatutoryDisqualification]

inductive DumaConvictionClass where
  | serious
  | especiallySerious
  | listedExtremistOffence
  deriving BEq, DecidableEq, Repr

def dumaConvictionRestrictionYears (crimeClass : DumaConvictionClass) : Nat :=
  match crimeClass with
  | .serious => dumaHeavyCrimeRestrictionYears
  | .especiallySerious => dumaEspeciallyHeavyCrimeRestrictionYears
  | .listedExtremistOffence => dumaExtremistCrimeRestrictionYears

def dumaConvictionBarsPassiveSuffrage
    (crimeClass : DumaConvictionClass)
    (convictionUnexpungedOnVotingDay : Bool)
    (yearsSinceExpungement : Nat) : Bool :=
  convictionUnexpungedOnVotingDay ||
    decide (yearsSinceExpungement <
      dumaConvictionRestrictionYears crimeClass)

theorem duma_article4_age_and_residence_thresholds :
    dumaActiveSuffrageAssessment (some true) 18 (some false) (some false) =
      .satisfied ∧
    dumaActiveSuffrageAssessment (some true) 17 (some false) (some false) =
      .violated ∧
    dumaPassiveSuffrageAssessment (some true) 21 (some true) (some false)
      (some false) = .satisfied ∧
    dumaPassiveSuffrageAssessment (some true) 20 (some true) (some false)
      (some false) = .violated := by
  decide

theorem duma_article4_temporary_stay_requires_three_months_and_application :
    dumaSingleMemberDistrictActiveSuffrageAssessment
      (some true) 18 (some false) (some true) 3 (some true) = .satisfied ∧
    dumaSingleMemberDistrictActiveSuffrageAssessment
      (some true) 18 (some false) (some true) 2 (some true) = .violated ∧
    dumaSingleMemberDistrictActiveSuffrageAssessment
      (some true) 18 (some false) (some true) 3 (some false) = .violated := by
  decide

theorem duma_article4_conviction_restriction_periods_are_strict :
    dumaConvictionBarsPassiveSuffrage .serious false 9 = true ∧
    dumaConvictionBarsPassiveSuffrage .serious false 10 = false ∧
    dumaConvictionBarsPassiveSuffrage .especiallySerious false 14 = true ∧
    dumaConvictionBarsPassiveSuffrage .especiallySerious false 15 = false ∧
    dumaConvictionBarsPassiveSuffrage .listedExtremistOffence false 4 = true ∧
    dumaConvictionBarsPassiveSuffrage .listedExtremistOffence false 5 = false := by
  decide

inductive DumaProhibitedOrganisationRole where
  | founderOrLeadership
  | memberOrEmployee
  deriving BEq, DecidableEq, Repr

def dumaOrganisationRoleLookbackYears
    (role : DumaProhibitedOrganisationRole) : Nat :=
  match role with
  | .founderOrLeadership => dumaExtremistLeadershipLookbackYears
  | .memberOrEmployee => dumaExtremistParticipantLookbackYears

def dumaOrganisationRoleRestrictionAfterCourtBanYears
    (role : DumaProhibitedOrganisationRole) : Nat :=
  match role with
  | .founderOrLeadership => dumaPostLiquidationLeadershipRestrictionYears
  | .memberOrEmployee => dumaPostLiquidationParticipantRestrictionYears

def dumaProhibitedOrganisationParticipationWithinLookback
    (role : DumaProhibitedOrganisationRole)
    (yearsBeforeFinalCourtBan : Nat) : Bool :=
  decide (yearsBeforeFinalCourtBan ≤ dumaOrganisationRoleLookbackYears role)

def dumaProhibitedOrganisationStillBarsElection
    (role : DumaProhibitedOrganisationRole)
    (yearsBeforeFinalCourtBan : Nat)
    (yearsSinceFinalCourtBan : Nat)
    (courtEstablishedRelevantParticipation : Bool) : Bool :=
  courtEstablishedRelevantParticipation &&
    dumaProhibitedOrganisationParticipationWithinLookback
      role yearsBeforeFinalCourtBan &&
    decide (yearsSinceFinalCourtBan <
      dumaOrganisationRoleRestrictionAfterCourtBanYears role)

theorem duma_article4_organisation_lookback_and_post_ban_periods :
    dumaOrganisationRoleLookbackYears .founderOrLeadership = 3 ∧
    dumaOrganisationRoleLookbackYears .memberOrEmployee = 1 ∧
    dumaOrganisationRoleRestrictionAfterCourtBanYears .founderOrLeadership = 5 ∧
    dumaOrganisationRoleRestrictionAfterCourtBanYears .memberOrEmployee = 3 ∧
    dumaProhibitedOrganisationStillBarsElection .founderOrLeadership 3 4 true = true ∧
    dumaProhibitedOrganisationStillBarsElection .founderOrLeadership 2 5 true = false ∧
    dumaProhibitedOrganisationStillBarsElection .memberOrEmployee 1 2 true = true ∧
    dumaProhibitedOrganisationStillBarsElection .memberOrEmployee 2 2 true = false := by
  decide

/-! A candidate must clear the foreign financial-instrument and
foreign-agent requirements by the date the registration documents are
submitted. They are modelled separately to avoid silently treating one as
satisfaction of the other. -/

def dumaCandidateForeignAssetsRequirementAssessment
    (foreignAccountsClosed : Option Bool)
    (foreignCashAndValuesCustodyEnded : Option Bool)
    (foreignFinancialInstrumentsDisposed : Option Bool) : Assessment :=
  allRequired
    [foreignAccountsClosed, foreignCashAndValuesCustodyEnded,
     foreignFinancialInstrumentsDisposed]

def dumaCandidateForeignAgentStatusRequirementAssessment
    (wasForeignAgentWhenDocumentsSubmitted : Option Bool) : Assessment :=
  assessmentOf (negateFact wasForeignAgentWhenDocumentsSubmitted)

def dumaMultiDayActiveSuffrageAgeAnchor
    (lastPossibleVotingDay : Nat)
    (ageOnDay : Nat → Nat) : Bool :=
  decide (ageOnDay lastPossibleVotingDay ≥ dumaActiveSuffrageMinimumAge)

def dumaMultiDayPassiveSuffrageAgeAnchor
    (firstPossibleVotingDay : Nat)
    (ageOnDay : Nat → Nat) : Bool :=
  decide (ageOnDay firstPossibleVotingDay ≥ dumaPassiveSuffrageMinimumAge)

theorem duma_article4_foreign_asset_and_agent_requirements_are_separate :
    dumaCandidateForeignAssetsRequirementAssessment
      (some true) (some true) (some true) = .satisfied ∧
    dumaCandidateForeignAssetsRequirementAssessment
      (some true) (some false) (some true) = .violated ∧
    dumaCandidateForeignAgentStatusRequirementAssessment (some true) = .violated ∧
    dumaCandidateForeignAgentStatusRequirementAssessment (some false) = .satisfied := by
  decide

theorem duma_article4_multiday_age_anchor_uses_last_and_first_days :
    dumaMultiDayActiveSuffrageAgeAnchor 12 (fun day => if day = 12 then 18 else 17) = true ∧
    dumaMultiDayPassiveSuffrageAgeAnchor 10 (fun day => if day = 10 then 21 else 20) = true ∧
    dumaMultiDayPassiveSuffrageAgeAnchor 10 (fun day => if day = 10 then 20 else 21) = false := by
  decide

/-! Articles 5 and 8 — the source-layer modules are generated from the
canonical JSON registers. Keep statutory date arithmetic in this subject
semantics layer so generated files remain byte-for-byte reproducible. -/

def dumaArticle5AppointmentWindowUnderArticle11_1
    (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent daysBeforeVoting 90 &&
    RFElectionLaw.Duma.Deadlines.notEarlierThanCalendarDaysBeforeEvent daysBeforeVoting 110

def dumaArticle5AppointmentPublicationUnderArticle11_1
    (daysAfterDecision : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent daysAfterDecision 5

def dumaArticle5CecPublicationUnderArticle11_1
    (daysAfterDeadline : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent daysAfterDeadline 7

def dumaArticle8CecOnlinePublicationUnderArticle11_1
    (daysAfterAdoption : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent daysAfterAdoption 5

/-- Article 80.1(1): the CEC's decision to hold multi-day voting must be
adopted within ten days after official publication of the appointment decision. -/
def dumaArticle80_1MultiDayVotingDecisionOnTime
    (daysAfterAppointmentPublication : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterAppointmentPublication dumaArticle80_1CikDecisionDeadlineDays

theorem duma_article80_1_multi_day_voting_decision_deadline :
    dumaArticle80_1MultiDayVotingDecisionOnTime 0 = false ∧
    dumaArticle80_1MultiDayVotingDecisionOnTime 1 = true ∧
    dumaArticle80_1MultiDayVotingDecisionOnTime 10 = true ∧
    dumaArticle80_1MultiDayVotingDecisionOnTime 11 = true ∧
    dumaArticle80_1MultiDayVotingDecisionOnTime 12 = false := by
  decide

theorem duma_article5_appointment_and_publication_boundaries :
    dumaArticle5AppointmentWindowUnderArticle11_1 91 = true ∧
    dumaArticle5AppointmentWindowUnderArticle11_1 111 = true ∧
    dumaArticle5AppointmentWindowUnderArticle11_1 90 = false ∧
    dumaArticle5AppointmentWindowUnderArticle11_1 112 = false ∧
    dumaArticle5AppointmentPublicationUnderArticle11_1 0 = false ∧
    dumaArticle5AppointmentPublicationUnderArticle11_1 1 = true ∧
    dumaArticle5AppointmentPublicationUnderArticle11_1 5 = true ∧
    dumaArticle5AppointmentPublicationUnderArticle11_1 6 = true ∧
    dumaArticle5AppointmentPublicationUnderArticle11_1 7 = false ∧
    dumaArticle5CecPublicationUnderArticle11_1 0 = false ∧
    dumaArticle5CecPublicationUnderArticle11_1 1 = true ∧
    dumaArticle5CecPublicationUnderArticle11_1 7 = true ∧
    dumaArticle5CecPublicationUnderArticle11_1 8 = true ∧
    dumaArticle5CecPublicationUnderArticle11_1 9 = false := by
  decide

theorem duma_article8_cec_online_publication_boundaries :
    dumaArticle8CecOnlinePublicationUnderArticle11_1 0 = false ∧
    dumaArticle8CecOnlinePublicationUnderArticle11_1 1 = true ∧
    dumaArticle8CecOnlinePublicationUnderArticle11_1 5 = true ∧
    dumaArticle8CecOnlinePublicationUnderArticle11_1 6 = true ∧
    dumaArticle8CecOnlinePublicationUnderArticle11_1 7 = false := by
  decide

/-! Article 12 — distribution and formation of the 225 single-member
districts. The quota arithmetic, the minimum-one-district rule and the
largest-remainder priority are explicit; the whole scheme is checked
separately for total count, subject coverage, deviation and contiguity. -/

/-- Exact primary quota arithmetic.

The representation norm is the rational number
`totalRegisteredVoters / 225`. The quotient for a subject is therefore
`subjectVoters * 225 / totalRegisteredVoters`; the numerator remainder
is compared over the common denominator `totalRegisteredVoters`.
No preliminary floor of the representation norm is permitted. -/

def dumaArticle12SubjectPreliminaryDistrictCount
    (totalRegisteredVoters subjectVoters : Nat) : Option Nat :=
  if totalRegisteredVoters = 0 then none
  else some (subjectVoters * dumaArticle12SingleMemberDistrictCount /
    totalRegisteredVoters)

def dumaArticle12SubjectRemainder
    (totalRegisteredVoters subjectVoters : Nat) : Option Nat :=
  if totalRegisteredVoters = 0 then none
  else some (subjectVoters * dumaArticle12SingleMemberDistrictCount %
    totalRegisteredVoters)

def dumaArticle12SubjectReceivesMinimumOneDistrict
    (totalRegisteredVoters subjectVoters : Nat) : Bool :=
  decide (totalRegisteredVoters > 0 ∧
    subjectVoters * dumaArticle12SingleMemberDistrictCount <
      totalRegisteredVoters)

/-- Part 5's remainder round is restricted to subjects whose exact primary
quotient is strictly greater than one. -/
def dumaArticle12SubjectEligibleForPrimaryRemainderAllocation
    (totalRegisteredVoters subjectVoters : Nat) : Bool :=
  decide (totalRegisteredVoters > 0 ∧
    subjectVoters * dumaArticle12SingleMemberDistrictCount >
      totalRegisteredVoters)

/-- Remainders from one apportionment round share a denominator, so their
numerators can be compared directly. Equality is reported separately below. -/
def dumaArticle12LargestRemainderHasPriority
    (subjectRemainderNumerator competingRemainderNumerator : Nat) : Bool :=
  decide (subjectRemainderNumerator > competingRemainderNumerator)

inductive DumaArticle12RemainderOrder where
  | lower
  | equal
  | higher
  deriving BEq, DecidableEq, Repr

def dumaArticle12CompareRemainders
    (subjectRemainderNumerator competingRemainderNumerator : Nat) :
    DumaArticle12RemainderOrder :=
  if subjectRemainderNumerator < competingRemainderNumerator then
    .lower
  else if subjectRemainderNumerator = competingRemainderNumerator then
    .equal
  else
    .higher

/-- Exact deviation test: district voters are compared with the rational
regional mean (subject electorate / district count) without rounding it. -/
def dumaArticle12DeviationWithinPercent
    (districtVoters totalSubjectVoters districtsInSubject permittedPercent : Nat) : Bool :=
  if totalSubjectVoters = 0 || districtsInSubject = 0 then false
  else
    let scaledDistrictVoters := districtVoters * districtsInSubject
    let deviationNumerator :=
      if scaledDistrictVoters ≥ totalSubjectVoters then
        scaledDistrictVoters - totalSubjectVoters
      else
        totalSubjectVoters - scaledDistrictVoters
    decide (deviationNumerator * 100 ≤ totalSubjectVoters * permittedPercent)

def dumaArticle12DistrictDeviationAllowed
    (districtVoters totalSubjectVoters districtsInSubject : Nat)
    (remoteOrHardToReachArea : Bool) : Bool :=
  dumaArticle12DeviationWithinPercent districtVoters totalSubjectVoters
    districtsInSubject
    (if remoteOrHardToReachArea then
      dumaArticle12RemoteDeviationLimitPercent
    else
      dumaArticle12OrdinaryDeviationLimitPercent)

structure DumaArticle12DistrictCase where
  totalDistrictCount : Nat
  everySubjectHasAtLeastOneDistrict : Bool
  districtBelongsToOneSubjectOnly : Bool
  districtIsContiguousOrAnIsolatedEnclave : Bool
  electorateDeviationAllowed : Bool
  deriving Repr

def dumaArticle12DistrictFormationAssessment
    (facts : DumaArticle12DistrictCase) : Assessment :=
  allRequired
    [some (decide (facts.totalDistrictCount = dumaArticle12SingleMemberDistrictCount)),
     some facts.everySubjectHasAtLeastOneDistrict,
     some facts.districtBelongsToOneSubjectOnly,
     some facts.districtIsContiguousOrAnIsolatedEnclave,
     some facts.electorateDeviationAllowed]

def dumaArticle12SchemeSubmissionOnTime (daysBeforeOldSchemeExpires : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeOldSchemeExpires dumaArticle12SchemeSubmissionLeadDays

def dumaArticle12SchemeTermIsFiveYears (schemeTermYears : Nat) : Bool :=
  decide (schemeTermYears = dumaArticle12DistrictSchemeTermYears)

/-! Part 6 fallback apportionment.

If assigning the floor quotient to every subject and then granting one
minimum district to each below-norm subject would exceed 225, part 6 first
sets aside one district for each below-norm subject. The remaining electorate
is divided by the remaining district count, and the other subjects are
re-apportioned against this secondary norm. -/

inductive DumaArticle12AllocationPath where
  | primary
  | secondary
  deriving BEq, DecidableEq, Repr

private def dumaArticle12BelowNormSubjectCount
    (totalRegisteredVoters : Nat) : List Nat → Nat
  | [] => 0
  | subjectVoters :: rest =>
      (if subjectVoters * dumaArticle12SingleMemberDistrictCount <
          totalRegisteredVoters then 1 else 0) +
        dumaArticle12BelowNormSubjectCount totalRegisteredVoters rest

private def dumaArticle12AboveOrAtNormElectorate
    (totalRegisteredVoters : Nat) : List Nat → Nat
  | [] => 0
  | subjectVoters :: rest =>
      (if subjectVoters * dumaArticle12SingleMemberDistrictCount ≥
          totalRegisteredVoters then subjectVoters else 0) +
        dumaArticle12AboveOrAtNormElectorate totalRegisteredVoters rest

private def dumaArticle12InitialAllocationCountForSubjects
    (totalRegisteredVoters : Nat) : List Nat → Nat
  | [] => 0
  | subjectVoters :: rest =>
      (if subjectVoters * dumaArticle12SingleMemberDistrictCount <
          totalRegisteredVoters then
        1
      else
        subjectVoters * dumaArticle12SingleMemberDistrictCount /
          totalRegisteredVoters) +
        dumaArticle12InitialAllocationCountForSubjects totalRegisteredVoters rest

/-- The input list represents every constituent entity exactly once. Its
electorate sum must equal the national electorate used in the quota. -/
def dumaArticle12ElectoratesMatchNationalTotal
    (totalRegisteredVoters : Nat) (subjectElectorates : List Nat) : Bool :=
  decide (subjectElectorates.sum = totalRegisteredVoters)

def dumaArticle12InitialAllocationCount
    (totalRegisteredVoters : Nat) (subjectElectorates : List Nat) : Option Nat :=
  if totalRegisteredVoters = 0 ||
      !dumaArticle12ElectoratesMatchNationalTotal totalRegisteredVoters subjectElectorates then
    none
  else some
    (dumaArticle12InitialAllocationCountForSubjects totalRegisteredVoters
      subjectElectorates)

def dumaArticle12AllocationPathForSubjects
    (totalRegisteredVoters : Nat) (subjectElectorates : List Nat) :
    Option DumaArticle12AllocationPath :=
  match dumaArticle12InitialAllocationCount totalRegisteredVoters subjectElectorates with
  | none => none
  | some allocated =>
      some (if allocated > dumaArticle12SingleMemberDistrictCount then
        .secondary else .primary)

def dumaArticle12SecondaryAllocationContext
    (totalRegisteredVoters : Nat) (subjectElectorates : List Nat) :
    Option (Nat × Nat) :=
  if totalRegisteredVoters = 0 ||
      !dumaArticle12ElectoratesMatchNationalTotal totalRegisteredVoters subjectElectorates then
    none
  else
    let belowNormCount :=
      dumaArticle12BelowNormSubjectCount totalRegisteredVoters subjectElectorates
    let remainingDistricts := dumaArticle12SingleMemberDistrictCount - belowNormCount
    let remainingElectorate :=
      dumaArticle12AboveOrAtNormElectorate totalRegisteredVoters subjectElectorates
    if remainingDistricts = 0 || remainingElectorate = 0 then none
    else some (remainingElectorate, remainingDistricts)

/-- Exact secondary quotient (whole part, remainder numerator) for a
subject that is not one of the minimum-one-district subjects. -/
def dumaArticle12SecondaryQuotaForSubject
    (totalRegisteredVoters : Nat)
    (subjectElectorates : List Nat)
    (subjectVoters : Nat) : Option (Nat × Nat) :=
  if totalRegisteredVoters = 0 ||
      !dumaArticle12ElectoratesMatchNationalTotal totalRegisteredVoters subjectElectorates ||
      !subjectElectorates.contains subjectVoters ||
      subjectVoters * dumaArticle12SingleMemberDistrictCount <
        totalRegisteredVoters then
    none
  else
    match dumaArticle12AllocationPathForSubjects
        totalRegisteredVoters subjectElectorates with
    | some .secondary =>
        match dumaArticle12SecondaryAllocationContext
            totalRegisteredVoters subjectElectorates with
        | none => none
        | some (remainingElectorate, remainingDistricts) =>
            some (
              subjectVoters * remainingDistricts / remainingElectorate,
              subjectVoters * remainingDistricts % remainingElectorate
            )
    | some .primary | none => none

theorem duma_article12_exact_primary_quota_and_minimum_district :
    dumaArticle12SubjectPreliminaryDistrictCount 225000 2500 = some 2 ∧
    dumaArticle12SubjectRemainder 225000 2500 = some 112500 ∧
    dumaArticle12SubjectPreliminaryDistrictCount 225000 900 = some 0 ∧
    dumaArticle12SubjectReceivesMinimumOneDistrict 225000 900 = true ∧
    dumaArticle12SubjectPreliminaryDistrictCount 226 1 = some 0 ∧
    dumaArticle12SubjectRemainder 226 1 = some 225 ∧
    dumaArticle12SubjectReceivesMinimumOneDistrict 226 1 = true ∧
    dumaArticle12SubjectPreliminaryDistrictCount 226 2 = some 1 ∧
    dumaArticle12SubjectRemainder 226 2 = some 224 ∧
    dumaArticle12SubjectReceivesMinimumOneDistrict 226 2 = false ∧
    dumaArticle12SubjectEligibleForPrimaryRemainderAllocation 226 1 = false ∧
    dumaArticle12SubjectEligibleForPrimaryRemainderAllocation 226 2 = true ∧
    dumaArticle12SubjectEligibleForPrimaryRemainderAllocation 225 1 = false ∧
    dumaArticle12SubjectEligibleForPrimaryRemainderAllocation 225 2 = true ∧
    dumaArticle12LargestRemainderHasPriority 225 224 = true ∧
    dumaArticle12LargestRemainderHasPriority 224 224 = false ∧
    dumaArticle12LargestRemainderHasPriority 223 224 = false ∧
    dumaArticle12CompareRemainders 225 224 = .higher ∧
    dumaArticle12CompareRemainders 224 224 = .equal := by
  decide

theorem duma_article12_exact_deviation_limits :
    dumaArticle12DistrictDeviationAllowed 110 500 5 false = true ∧
    dumaArticle12DistrictDeviationAllowed 111 500 5 false = false ∧
    dumaArticle12DistrictDeviationAllowed 115 500 5 true = true ∧
    dumaArticle12DistrictDeviationAllowed 116 500 5 true = false ∧
    dumaArticle12DistrictDeviationAllowed 90 500 5 false = true ∧
    dumaArticle12DistrictDeviationAllowed 89 500 5 false = false ∧
    dumaArticle12DistrictDeviationAllowed 110 0 5 false = false ∧
    dumaArticle12DistrictDeviationAllowed 110 500 0 false = false := by
  decide

theorem duma_article12_secondary_allocation_is_applied_when_minimums_exceed_225 :
    let subjectElectorates := List.replicate 80 1 ++ List.replicate 9 111102
    dumaArticle12ElectoratesMatchNationalTotal 999998 subjectElectorates = true ∧
    dumaArticle12InitialAllocationCount 999998 subjectElectorates = some 296 ∧
    dumaArticle12AllocationPathForSubjects 999998 subjectElectorates =
      some .secondary ∧
    dumaArticle12SecondaryAllocationContext 999998 subjectElectorates =
      some (999918, 145) ∧
    dumaArticle12SecondaryQuotaForSubject 999998 subjectElectorates 111102 =
      some (16, 111102) ∧
    dumaArticle12ElectoratesMatchNationalTotal 999999 subjectElectorates = false ∧
    dumaArticle12InitialAllocationCount 999999 subjectElectorates = none ∧
    dumaArticle12AllocationPathForSubjects 999999 subjectElectorates = none ∧
    dumaArticle12SecondaryAllocationContext 999999 subjectElectorates = none ∧
    dumaArticle12SecondaryQuotaForSubject 999999 subjectElectorates 111102 = none ∧
    dumaArticle12CompareRemainders 111102 111102 = .equal := by
  decide

theorem duma_article12_district_structure_and_scheme_deadline :
    dumaArticle12DistrictFormationAssessment
      { totalDistrictCount := 225,
        everySubjectHasAtLeastOneDistrict := true,
        districtBelongsToOneSubjectOnly := true,
        districtIsContiguousOrAnIsolatedEnclave := true,
        electorateDeviationAllowed := true } = .satisfied ∧
    dumaArticle12DistrictFormationAssessment
      { totalDistrictCount := 224,
        everySubjectHasAtLeastOneDistrict := true,
        districtBelongsToOneSubjectOnly := true,
        districtIsContiguousOrAnIsolatedEnclave := true,
        electorateDeviationAllowed := true } = .violated ∧
    dumaArticle12SchemeSubmissionOnTime 81 = true ∧
    dumaArticle12SchemeSubmissionOnTime 80 = false ∧
    dumaArticle12SchemeTermIsFiveYears 5 = true ∧
    dumaArticle12SchemeTermIsFiveYears 4 = false := by
  decide

/-! Article 14 — precinct-formation deadlines. The ordinary and exceptional
routes are distinct, as are foreign precinct formation and notification. -/

/-- Ordinary deadlines refer to the voting day and, under Article 80.1(2),
are measured from the last voting day. -/
def dumaArticle14OrdinarySiteFormationOnTime (daysBeforeLastVotingDay : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeLastVotingDay dumaArticle14OrdinarySiteFormationLeadDays

/-- The exceptional three-day route expressly refers to the first voting day. -/
def dumaArticle14ExceptionalSiteFormationOnTime (daysBeforeFirstVotingDay : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeFirstVotingDay dumaArticle14ExceptionalSiteFormationLeadDays

def dumaArticle14OverseasSiteFormationOnTime (daysBeforeLastVotingDay : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeLastVotingDay dumaArticle14OverseasSiteFormationLeadDays

/-- Exceptional overseas precinct formation is due five days before the
first voting day, not the last voting day. -/
def dumaArticle14ExceptionalOverseasSiteFormationOnTime
    (daysBeforeFirstVotingDay : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeFirstVotingDay 5

def dumaArticle14OverseasNotificationOnTime (daysBeforeLastVotingDay : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeLastVotingDay dumaArticle14OverseasNotificationLeadDays

/-- The exceptional overseas-precinct notification is due three days
before the first voting day. -/
def dumaArticle14ExceptionalOverseasNotificationOnTime
    (daysBeforeFirstVotingDay : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeFirstVotingDay 3

/-- Absolute-date variants select the statutory endpoint for multi-day voting. -/
def dumaArticle14OrdinarySiteFormationForVotingPeriod
    (period : RFElectionLaw.Duma.Deadlines.DumaVotingPeriod)
    (actionDay : Nat) : Option Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanNDaysBeforeLastVotingDay
    period actionDay dumaArticle14OrdinarySiteFormationLeadDays

def dumaArticle14ExceptionalSiteFormationForVotingPeriod
    (period : RFElectionLaw.Duma.Deadlines.DumaVotingPeriod)
    (actionDay : Nat) : Option Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanNDaysBeforeFirstVotingDay
    period actionDay dumaArticle14ExceptionalSiteFormationLeadDays

def dumaArticle14ExceptionalOverseasSiteFormationForVotingPeriod
    (period : RFElectionLaw.Duma.Deadlines.DumaVotingPeriod)
    (actionDay : Nat) : Option Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanNDaysBeforeFirstVotingDay
    period actionDay 5

def dumaArticle14ExceptionalOverseasNotificationForVotingPeriod
    (period : RFElectionLaw.Duma.Deadlines.DumaVotingPeriod)
    (actionDay : Nat) : Option Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanNDaysBeforeFirstVotingDay
    period actionDay 3

def dumaArticle14SiteListClarificationOnTime (daysAfterRequest : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterRequest dumaArticle14SiteListClarificationDeadlineDays

def dumaArticle14FallbackFormationOnTime (daysAfterTrigger : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterTrigger dumaArticle14FallbackSiteFormationDeadlineDays

theorem duma_article14_precinct_deadlines_are_exact :
    dumaArticle14OrdinarySiteFormationOnTime 31 = true ∧
    dumaArticle14OrdinarySiteFormationOnTime 30 = false ∧
    dumaArticle14ExceptionalSiteFormationOnTime 4 = true ∧
    dumaArticle14ExceptionalSiteFormationOnTime 3 = false ∧
    dumaArticle14OverseasSiteFormationOnTime 51 = true ∧
    dumaArticle14OverseasSiteFormationOnTime 50 = false ∧
    dumaArticle14OverseasNotificationOnTime 41 = true ∧
    dumaArticle14OverseasNotificationOnTime 40 = false ∧
    dumaArticle14ExceptionalOverseasSiteFormationOnTime 6 = true ∧
    dumaArticle14ExceptionalOverseasSiteFormationOnTime 5 = false ∧
    dumaArticle14ExceptionalOverseasNotificationOnTime 4 = true ∧
    dumaArticle14ExceptionalOverseasNotificationOnTime 3 = false ∧
    dumaArticle14SiteListClarificationOnTime 0 = false ∧
    dumaArticle14SiteListClarificationOnTime 1 = true ∧
    dumaArticle14SiteListClarificationOnTime 11 = true ∧
    dumaArticle14SiteListClarificationOnTime 12 = false ∧
    dumaArticle14FallbackFormationOnTime 0 = false ∧
    dumaArticle14FallbackFormationOnTime 1 = true ∧
    dumaArticle14FallbackFormationOnTime 13 = true ∧
    dumaArticle14FallbackFormationOnTime 14 = false ∧
    let period : RFElectionLaw.Duma.Deadlines.DumaVotingPeriod :=
      { firstVotingDay := 100, lastVotingDay := 102 }
    dumaArticle14OrdinarySiteFormationForVotingPeriod period 71 = some true ∧
    dumaArticle14OrdinarySiteFormationForVotingPeriod period 72 = some false ∧
    dumaArticle14ExceptionalSiteFormationForVotingPeriod period 96 = some true ∧
    dumaArticle14ExceptionalSiteFormationForVotingPeriod period 97 = some false ∧
    dumaArticle14ExceptionalOverseasSiteFormationForVotingPeriod period 94 = some true ∧
    dumaArticle14ExceptionalOverseasSiteFormationForVotingPeriod period 95 = some false ∧
    dumaArticle14ExceptionalOverseasNotificationForVotingPeriod period 96 = some true ∧
    dumaArticle14ExceptionalOverseasNotificationForVotingPeriod period 97 = some false := by
  decide

/-! Article 16 — voter-list preparation, data hand-off and formalisation.
The standard/early-voting preparation periods and the data submission and
transfer deadlines are assessed independently. -/

def dumaArticle16VoterListPreparationOnTime
    (daysBeforeVoting : Nat) (earlyVoting : Bool) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting
    (if earlyVoting then
      dumaArticle16EarlyVotingVoterListPreparationLeadDays
    else
      dumaArticle16RegularVoterListPreparationLeadDays)

def dumaArticle16VoterInformationSubmissionOnTime (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle16VoterInformationSubmissionLeadDays

def dumaArticle16VoterListTransferOnTime (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle16VoterListTransferLeadDays

def dumaArticle16EarlyVotingListTransferOnTime (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle16EarlyVotingVoterListPreparationLeadDays

def dumaArticle16FinalReviewAtPermittedHour (hourOnPreviousDay : Nat) : Bool :=
  decide (hourOnPreviousDay ≤ dumaArticle16FinalReviewHourBeforeVotingDay)

structure DumaArticle16ListFormatCase where
  copiesPrepared : Nat
  paperCopyExists : Bool
  machineReadableCopyExists : Bool
  handwrittenFormatUsed : Bool
  exceptionalCircumstancesExist : Bool
  deriving Repr

def dumaArticle16ListFormatAssessment
    (facts : DumaArticle16ListFormatCase) : Assessment :=
  allRequired
    [some (decide (facts.copiesPrepared = 2)),
     some facts.paperCopyExists,
     some facts.machineReadableCopyExists,
     some (!facts.handwrittenFormatUsed || facts.exceptionalCircumstancesExist)]

theorem duma_article16_preparation_and_transfer_deadlines :
    dumaArticle16VoterListPreparationOnTime 12 false = true ∧
    dumaArticle16VoterListPreparationOnTime 11 false = false ∧
    dumaArticle16VoterListPreparationOnTime 22 true = true ∧
    dumaArticle16VoterListPreparationOnTime 21 true = false ∧
    dumaArticle16VoterInformationSubmissionOnTime 31 = true ∧
    dumaArticle16VoterInformationSubmissionOnTime 30 = false ∧
    dumaArticle16VoterListTransferOnTime 11 = true ∧
    dumaArticle16VoterListTransferOnTime 10 = false ∧
    dumaArticle16EarlyVotingListTransferOnTime 22 = true ∧
    dumaArticle16EarlyVotingListTransferOnTime 21 = false := by
  decide

theorem duma_article16_list_format_and_review_time :
    dumaArticle16ListFormatAssessment
      { copiesPrepared := 2, paperCopyExists := true,
        machineReadableCopyExists := true, handwrittenFormatUsed := false,
        exceptionalCircumstancesExist := false } = .satisfied ∧
    dumaArticle16ListFormatAssessment
      { copiesPrepared := 1, paperCopyExists := true,
        machineReadableCopyExists := false, handwrittenFormatUsed := false,
        exceptionalCircumstancesExist := false } = .violated ∧
    dumaArticle16ListFormatAssessment
      { copiesPrepared := 2, paperCopyExists := true,
        machineReadableCopyExists := true, handwrittenFormatUsed := true,
        exceptionalCircumstancesExist := false } = .violated ∧
    dumaArticle16FinalReviewAtPermittedHour 18 = true ∧
    dumaArticle16FinalReviewAtPermittedHour 19 = false := by
  decide

/-! Article 18 — list inspection and error correction. The ordinary
24-hour and voting-day two-hour limits are distinct; complaints are decided
within three days except when the voting-day proximity rule requires an
immediate decision. -/

def dumaArticle18ListPresentedOnTime
    (daysBeforeVoting : Nat) (earlyVoting : Bool) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting
    (if earlyVoting then
      dumaArticle18EarlyVotingInspectionLeadDays
    else
      dumaArticle18RegularInspectionLeadDays)

def dumaArticle18CorrectionWithinDeadline
    (votingDay : Bool)
    (elapsedHours : Nat)
    (votingHasEnded : Bool) : Bool :=
  !votingHasEnded &&
    decide (elapsedHours ≤
      (if votingDay then
        dumaArticle18VotingDayReviewDeadlineHours
      else
        dumaArticle18ReviewDeadlineHours))

def dumaArticle18ComplaintDecisionWithinDeadline
    (daysUntilVoting : Nat)
    (votingDay : Bool)
    (daysAfterComplaint : Nat)
    (decisionMadeImmediately : Bool) : Bool :=
  /- Article 11.1(2): "за три дня до дня голосования" is the day
  after which three calendar days remain, i.e. offset four from the voting
  anchor. Article 80.1(2) makes that anchor the last voting day for deadlines
  that do not expressly name the first day. -/
  if votingDay || daysUntilVoting ≤ 4 then
    decisionMadeImmediately
  else
    RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
      daysAfterComplaint dumaArticle18ComplaintDecisionDays

def dumaArticle18SuccessfulAppealRequiresImmediateListCorrection
    (appealSatisfied : Bool)
    (listCorrectedImmediately : Bool) : Bool :=
  !appealSatisfied || listCorrectedImmediately

theorem duma_article18_list_inspection_and_correction_deadlines :
    dumaArticle18ListPresentedOnTime 11 false = true ∧
    dumaArticle18ListPresentedOnTime 10 false = false ∧
    dumaArticle18ListPresentedOnTime 22 true = true ∧
    dumaArticle18ListPresentedOnTime 21 true = false ∧
    dumaArticle18CorrectionWithinDeadline false 24 false = true ∧
    dumaArticle18CorrectionWithinDeadline false 25 false = false ∧
    dumaArticle18CorrectionWithinDeadline true 2 false = true ∧
    dumaArticle18CorrectionWithinDeadline true 3 false = false ∧
    dumaArticle18CorrectionWithinDeadline true 1 true = false := by
  decide

theorem duma_article18_complaint_routes_differ_near_voting_day :
    dumaArticle18ComplaintDecisionWithinDeadline 5 false 0 false = false ∧
    dumaArticle18ComplaintDecisionWithinDeadline 5 false 1 false = true ∧
    dumaArticle18ComplaintDecisionWithinDeadline 5 false 3 false = true ∧
    dumaArticle18ComplaintDecisionWithinDeadline 5 false 4 false = true ∧
    dumaArticle18ComplaintDecisionWithinDeadline 4 false 0 true = true ∧
    dumaArticle18ComplaintDecisionWithinDeadline 4 false 1 false = false ∧
    dumaArticle18ComplaintDecisionWithinDeadline 3 false 0 true = true ∧
    dumaArticle18ComplaintDecisionWithinDeadline 3 false 1 false = false ∧
    dumaArticle18SuccessfulAppealRequiresImmediateListCorrection true true = true ∧
    dumaArticle18SuccessfulAppealRequiresImmediateListCorrection true false = false := by
  decide

/-! Article 21 — district-commission formation and party representation.
Where a single-member district is the only one in a subject, the subject
commission performs the district-commission powers. Otherwise the CEC may
transfer powers when the statutory non-formation decision exists. -/

inductive DumaArticle21CommissionAuthority where
  | districtCommission
  | subjectElectionCommission
  | territorialElectionCommission
  | centralElectionCommission
  deriving BEq, DecidableEq, Repr

def dumaArticle21CommissionAuthority
    (singleMemberDistrictsInSubject : Nat)
    (centralCommissionWaivedDistrictCommission : Bool)
    (subjectCommissionProposedTerritorialSubstitute : Bool) :
    DumaArticle21CommissionAuthority :=
  if singleMemberDistrictsInSubject = 1 then
    .subjectElectionCommission
  else if centralCommissionWaivedDistrictCommission then
    if subjectCommissionProposedTerritorialSubstitute then
      .territorialElectionCommission
    else
      .subjectElectionCommission
  else
    .districtCommission

def dumaArticle21CommissionMembershipAllowed (membersWithDecisiveVote : Nat) : Bool :=
  decide (membersWithDecisiveVote ≥ dumaArticle21CommissionMemberMinimum ∧
    membersWithDecisiveVote ≤ dumaArticle21CommissionMemberMaximum)

def dumaArticle21CommissionFormationOnTime (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle21CommissionFormationLeadDays

def dumaArticle21QualifiedPartyRepresentationAllowed
    (membersAppointedFromQualifiedParties totalMembers : Nat) : Bool :=
  decide (totalMembers > 0 ∧ membersAppointedFromQualifiedParties * 2 ≥ totalMembers)

def dumaArticle21CandidateProposalPublicationOnTime
    (daysBeforeAppointmentDeadline : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeAppointmentDeadline dumaArticle21CandidateProposalPublicationLeadDays

def dumaArticle21CandidateProposalPeriodOnTime (daysAfterPublication : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterPublication dumaArticle21CandidateProposalPeriodDays

def dumaArticle21EarlyElectionDecisionPublicationOnTime (daysAfterDecision : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterDecision dumaArticle21EarlyElectionDecisionPublicationDays

def dumaArticle21EarlyElectionCandidateProposalPublicationOnTime
    (daysAfterOfficialDecisionPublication : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterOfficialDecisionPublication
    dumaArticle21EarlyElectionCandidateProposalPublicationDays

structure DumaArticle21CommissionFormationCase where
  membershipCount : Nat
  daysBeforeVoting : Nat
  qualifiedPartyMembers : Nat
  deriving Repr

def dumaArticle21CommissionFormationAssessment
    (facts : DumaArticle21CommissionFormationCase) : Assessment :=
  allRequired
    [some (dumaArticle21CommissionMembershipAllowed facts.membershipCount),
     some (dumaArticle21CommissionFormationOnTime facts.daysBeforeVoting),
     some (dumaArticle21QualifiedPartyRepresentationAllowed
       facts.qualifiedPartyMembers facts.membershipCount)]

theorem duma_article21_commission_size_and_party_quota :
    dumaArticle21CommissionMembershipAllowed 8 = true ∧
    dumaArticle21CommissionMembershipAllowed 14 = true ∧
    dumaArticle21CommissionMembershipAllowed 7 = false ∧
    dumaArticle21CommissionMembershipAllowed 15 = false ∧
    dumaArticle21QualifiedPartyRepresentationAllowed 4 8 = true ∧
    dumaArticle21QualifiedPartyRepresentationAllowed 3 8 = false ∧
    dumaArticle21QualifiedPartyRepresentationAllowed 5 9 = true := by
  decide

theorem duma_article21_commission_formation_and_publication_windows :
    dumaArticle21CommissionFormationOnTime 81 = true ∧
    dumaArticle21CommissionFormationOnTime 80 = false ∧
    dumaArticle21CandidateProposalPublicationOnTime 26 = true ∧
    dumaArticle21CandidateProposalPublicationOnTime 25 = false ∧
    dumaArticle21CandidateProposalPeriodOnTime 0 = false ∧
    dumaArticle21CandidateProposalPeriodOnTime 1 = true ∧
    dumaArticle21CandidateProposalPeriodOnTime 11 = true ∧
    dumaArticle21CandidateProposalPeriodOnTime 12 = false ∧
    dumaArticle21EarlyElectionDecisionPublicationOnTime 0 = false ∧
    dumaArticle21EarlyElectionDecisionPublicationOnTime 1 = true ∧
    dumaArticle21EarlyElectionDecisionPublicationOnTime 6 = true ∧
    dumaArticle21EarlyElectionDecisionPublicationOnTime 7 = false ∧
    dumaArticle21EarlyElectionCandidateProposalPublicationOnTime 0 = false ∧
    dumaArticle21EarlyElectionCandidateProposalPublicationOnTime 1 = true ∧
    dumaArticle21EarlyElectionCandidateProposalPublicationOnTime 7 = true ∧
    dumaArticle21EarlyElectionCandidateProposalPublicationOnTime 8 = false := by
  decide

theorem duma_article21_commission_authority_fallbacks :
    dumaArticle21CommissionAuthority 1 false false =
      .subjectElectionCommission ∧
    dumaArticle21CommissionAuthority 4 false false =
      .districtCommission ∧
    dumaArticle21CommissionAuthority 4 true false =
      .subjectElectionCommission ∧
    dumaArticle21CommissionAuthority 4 true true =
      .territorialElectionCommission := by
  decide

end RFElectionLaw.DumaSemantics
