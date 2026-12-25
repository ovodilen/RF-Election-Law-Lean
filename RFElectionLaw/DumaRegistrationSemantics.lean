import RFElectionLaw.Duma
import RFElectionLaw.Article19Semantics
import RFElectionLaw.Duma.DeadlineSemantics

/-!
Executable semantics for nomination, commission access, observation,
signature verification and registration in State Duma elections under
Federal Law No. 20-FZ.

The module covers the structural inventories of Articles 27, 32, 33, 38,
41, 42, 48, 49 and 50. It distinguishes the federal-list and single-member
candidate verification routes while sharing their common percentage
threshold arithmetic. Unknown external evidence remains unresolved.
-/

namespace RFElectionLaw.DumaRegistrationSemantics

open RFElectionLaw.Duma
open RFElectionLaw.Article19Semantics

def dumaRegistrationProvisionIds : List String :=
  dumaArticle27Coverage.expectedProvisionIds ++
  dumaArticle32Coverage.expectedProvisionIds ++
  dumaArticle33Coverage.expectedProvisionIds ++
  dumaArticle38Coverage.expectedProvisionIds ++
  dumaArticle41Coverage.expectedProvisionIds ++
  dumaArticle42Coverage.expectedProvisionIds ++
  dumaArticle48Coverage.expectedProvisionIds ++
  dumaArticle49Coverage.expectedProvisionIds ++
  dumaArticle50Coverage.expectedProvisionIds

/-! Count recomputed directly from the nine source ArticleCoverage inventories. -/

theorem duma_registration_provision_count_is_exact :
    dumaRegistrationProvisionIds.length = 149 := by
  decide

theorem duma_registration_article_coverages_are_valid :
    dumaArticle27Coverage.valid = true ∧
    dumaArticle32Coverage.valid = true ∧
    dumaArticle33Coverage.valid = true ∧
    dumaArticle38Coverage.valid = true ∧
    dumaArticle41Coverage.valid = true ∧
    dumaArticle42Coverage.valid = true ∧
    dumaArticle48Coverage.valid = true ∧
    dumaArticle49Coverage.valid = true ∧
    dumaArticle50Coverage.valid = true := by
  decide

/-! Article 27 — retain the complete statutory CEC power inventory. The
structural list has 31 entries, while 30 are active; the repealed entry is
traceable but is not assigned a current power. -/

def dumaCECEnumeratedPowerCount : Nat := dumaArticle27EnumeratedPowers
def dumaCECActiveEnumeratedPowerCount : Nat := dumaArticle27ActiveEnumeratedPowers

theorem duma_article27_current_power_inventory :
    dumaCECEnumeratedPowerCount = 31 ∧
    dumaCECActiveEnumeratedPowerCount = 30 ∧
    dumaCECActiveEnumeratedPowerCount + 1 = dumaCECEnumeratedPowerCount := by
  decide

/-! Article 32 — media access at the special stages of determining results
requires both the two-month editorial employment relationship and statutory
accreditation. Ordinary access to commission meetings is a separate route. -/

def dumaArticle32MediaPresenceAtCountingAndResultsAssessment
    (monthsEmployedByMediaEditorialOfficeBeforeAppointmentPublication : Nat)
    (accreditedUnderArticle35 : Option Bool) : Assessment :=
  if monthsEmployedByMediaEditorialOfficeBeforeAppointmentPublication <
      dumaArticle32MediaEmploymentLeadMonths then
    .violated
  else
    assessmentOf accreditedUnderArticle35

def dumaArticle32CommissionMeetingAccessAssessment
    (personBelongsToStatutorilyAdmittedCategory : Option Bool)
    (freeAccessProvided : Option Bool)
    (commissionMeetingTimeAndPlaceCommunicated : Option Bool) : Assessment :=
  allRequired
    [personBelongsToStatutorilyAdmittedCategory,
     freeAccessProvided, commissionMeetingTimeAndPlaceCommunicated]

def dumaArticle32FilmingPreservesVotingSecrecyAssessment
    (filmingAuthorised : Option Bool)
    (voterChoiceCannotBeObservedOrControlled : Option Bool)
    (confidentialPersonalDataNotDisclosed : Option Bool) : Assessment :=
  match filmingAuthorised with
  | some false => .violated
  | some true =>
      allRequired [voterChoiceCannotBeObservedOrControlled,
        confidentialPersonalDataNotDisclosed]
  | none => .unresolved

theorem duma_article32_media_employment_and_accreditation_are_cumulative :
    dumaArticle32MediaPresenceAtCountingAndResultsAssessment 2 (some true) =
      .satisfied ∧
    dumaArticle32MediaPresenceAtCountingAndResultsAssessment 1 (some true) =
      .violated ∧
    dumaArticle32MediaPresenceAtCountingAndResultsAssessment 2 (some false) =
      .violated ∧
    dumaArticle32MediaPresenceAtCountingAndResultsAssessment 2 none =
      .unresolved := by
  decide

theorem duma_article32_filming_must_preserve_secrecy_and_data_confidentiality :
    dumaArticle32FilmingPreservesVotingSecrecyAssessment
      (some true) (some true) (some true) = .satisfied ∧
    dumaArticle32FilmingPreservesVotingSecrecyAssessment
      (some true) (some false) (some true) = .violated ∧
    dumaArticle32FilmingPreservesVotingSecrecyAssessment
      (some true) (some true) none = .unresolved := by
  decide

/-! Article 33 — an observer must have active suffrage and must not belong
to a prohibited public-office or statutory exclusion category. The written
appointment direction and the three-day submission limit are separate
requirements. -/

structure DumaArticle33ObserverEligibilityFacts where
  russianCitizen : Option Bool
  hasActiveSuffrage : Option Bool
  holdsProhibitedPublicOfficeOrCommissionRole : Option Bool
  foreignAgentStatus : Option Bool
  listedAsPersonInvolvedInExtremistOrTerroristOrganisation : Option Bool
  deriving Repr

def dumaArticle33ObserverEligibilityAssessment
    (facts : DumaArticle33ObserverEligibilityFacts) : Assessment :=
  allRequired
    [facts.russianCitizen, facts.hasActiveSuffrage,
     negateFact facts.holdsProhibitedPublicOfficeOrCommissionRole,
     negateFact facts.foreignAgentStatus,
     negateFact facts.listedAsPersonInvolvedInExtremistOrTerroristOrganisation]

def dumaArticle33ObserverDirectionAssessment
    (observerFullNamePresent : Option Bool)
    (observerResidenceAddressPresent : Option Bool)
    (pollingStationAndCommissionIdentified : Option Bool)
    (absenceOfStatutoryRestrictionsCertified : Option Bool)
    (identityDocumentPresented : Option Bool) : Assessment :=
  allRequired
    [observerFullNamePresent, observerResidenceAddressPresent,
     pollingStationAndCommissionIdentified,
     absenceOfStatutoryRestrictionsCertified, identityDocumentPresented]

def dumaArticle33ObserverListSubmissionOnTime (daysBeforeFirstVotingDay : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeFirstVotingDay dumaArticle33ObserverListSubmissionLeadDays

def dumaArticle33ObserverAppointmentCountAllowed
    (observersAppointedBySameSubjectForCommissionAndVotingDay : Nat) : Bool :=
  decide (observersAppointedBySameSubjectForCommissionAndVotingDay ≤
    dumaArticle33ObserversPerAppointingSubjectCommissionPerVotingDayMaximum)

theorem duma_article33_observer_requirements :
    dumaArticle33ObserverEligibilityAssessment
      { russianCitizen := some true, hasActiveSuffrage := some true,
        holdsProhibitedPublicOfficeOrCommissionRole := some false,
        foreignAgentStatus := some false,
        listedAsPersonInvolvedInExtremistOrTerroristOrganisation := some false } =
        .satisfied ∧
    dumaArticle33ObserverEligibilityAssessment
      { russianCitizen := some true, hasActiveSuffrage := some true,
        holdsProhibitedPublicOfficeOrCommissionRole := some false,
        foreignAgentStatus := some true,
        listedAsPersonInvolvedInExtremistOrTerroristOrganisation := some false } =
        .violated ∧
    dumaArticle33ObserverListSubmissionOnTime 4 = true ∧
    dumaArticle33ObserverListSubmissionOnTime 3 = false ∧
    dumaArticle33ObserverAppointmentCountAllowed 3 = true ∧
    dumaArticle33ObserverAppointmentCountAllowed 4 = false := by
  decide

/-! Article 38 — the aggregate authorised-representative cap and the
financial representative's ordinary term are separate constraints. -/

def dumaArticle38PartyRepresentativeCountAllowed (representativeCount : Nat) : Bool :=
  decide (representativeCount ≤ dumaArticle38PartyRepresentativesMaximum)

def dumaArticle38FinancialRepresentativeTermAllowed (termDays : Nat) : Bool :=
  decide (termDays ≤ dumaArticle38FinancialRepresentativeOrdinaryTermDays)

theorem duma_article38_representative_limits :
    dumaArticle38PartyRepresentativeCountAllowed 500 = true ∧
    dumaArticle38PartyRepresentativeCountAllowed 501 = false ∧
    dumaArticle38FinancialRepresentativeTermAllowed 90 = true ∧
    dumaArticle38FinancialRepresentativeTermAllowed 91 = false := by
  decide

/-! Article 41 — self-nomination in one single-member district, within the
25-day period and by 18:00 local time. Where the candidate has attempted
incompatible nominations, the earlier notification prevails unless it is
withdrawn within 24 hours after the later notification. -/

def dumaArticle41SelfNominationWindowComplies
    (daysAfterOfficialAppointmentPublication : Nat)
    (hourLocalTimeOnFinalDay : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
      daysAfterOfficialAppointmentPublication dumaArticle41NominationPeriodDays &&
    (daysAfterOfficialAppointmentPublication <
        dumaArticle41NominationPeriodDays + 1 ||
      hourLocalTimeOnFinalDay ≤ dumaArticle41NominationDeadlineLocalHour)

def dumaArticle41SelfNominationRouteAssessment
    (hasPassiveSuffrage : Option Bool)
    (selfNominationDistrictCount : Nat)
    (alsoNominatedByPoliticalParty : Bool)
    (withinNominationWindow : Bool) : Assessment :=
  allRequired
    [hasPassiveSuffrage,
     some (decide (selfNominationDistrictCount = 1)),
     some (!alsoNominatedByPoliticalParty),
     some withinNominationWindow]

def dumaArticle41EarlierNotificationRemainsValid
    (earlierNoticeExists : Bool)
    (laterConflictingNoticeExists : Bool)
    (earlierNoticeWithdrawnWithinTwentyFourHoursAfterLaterNotice : Bool) : Bool :=
  earlierNoticeExists && laterConflictingNoticeExists &&
    !earlierNoticeWithdrawnWithinTwentyFourHoursAfterLaterNotice

theorem duma_article41_nomination_and_withdrawal_boundaries :
    dumaArticle41SelfNominationWindowComplies 0 18 = false ∧
    dumaArticle41SelfNominationWindowComplies 25 23 = true ∧
    dumaArticle41SelfNominationWindowComplies 26 18 = true ∧
    dumaArticle41SelfNominationWindowComplies 26 19 = false ∧
    dumaArticle41SelfNominationWindowComplies 27 12 = false ∧
    dumaArticle41SelfNominationRouteAssessment
      (some true) 1 false true = .satisfied ∧
    dumaArticle41SelfNominationRouteAssessment
      (some true) 2 false true = .violated ∧
    dumaArticle41SelfNominationRouteAssessment
      (some true) 1 true true = .violated ∧
    dumaArticle41EarlierNotificationRemainsValid true true false = true ∧
    dumaArticle41EarlierNotificationRemainsValid true true true = false := by
  decide

/-! Article 42 — federal and single-member candidate lists are delivered
in paper and machine-readable forms within 25 days, by 18:00 Moscow time.
A separate seven-day period applies to the CEC's review. -/

def dumaArticle42ListSubmissionWindowComplies
    (daysAfterOfficialAppointmentPublication : Nat)
    (moscowHourOnFinalDay : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
      daysAfterOfficialAppointmentPublication dumaArticle42ListSubmissionPeriodDays &&
    (daysAfterOfficialAppointmentPublication <
        dumaArticle42ListSubmissionPeriodDays + 1 ||
      moscowHourOnFinalDay ≤ dumaArticle42ListSubmissionDeadlineMoscowHour)

def dumaArticle42ListSubmissionFormatAssessment
    (paperCopyPresented : Option Bool)
    (machineReadableCopyPresented : Option Bool)
    (requiredCandidateIdentityFieldsComplete : Option Bool) : Assessment :=
  allRequired
    [paperCopyPresented, machineReadableCopyPresented,
     requiredCandidateIdentityFieldsComplete]

def dumaArticle42CECReviewDecisionOnTime (daysAfterReceipt : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterReceipt dumaArticle42CikReviewPeriodDays

theorem duma_article42_list_submission_and_review_deadlines :
    dumaArticle42ListSubmissionWindowComplies 0 18 = false ∧
    dumaArticle42ListSubmissionWindowComplies 25 23 = true ∧
    dumaArticle42ListSubmissionWindowComplies 26 18 = true ∧
    dumaArticle42ListSubmissionWindowComplies 26 19 = false ∧
    dumaArticle42ListSubmissionWindowComplies 27 10 = false ∧
    dumaArticle42ListSubmissionFormatAssessment
      (some true) (some true) (some true) = .satisfied ∧
    dumaArticle42ListSubmissionFormatAssessment
      (some true) (some false) (some true) = .violated ∧
    dumaArticle42CECReviewDecisionOnTime 0 = false ∧
    dumaArticle42CECReviewDecisionOnTime 1 = true ∧
    dumaArticle42CECReviewDecisionOnTime 7 = true ∧
    dumaArticle42CECReviewDecisionOnTime 8 = true ∧
    dumaArticle42CECReviewDecisionOnTime 9 = false := by
  decide

/-! Articles 48–49 — signature verification. The initial random sample is
at least 20 percent of the number required for registration. If invalid or
unreliable signatures reach five percent of that sample, an additional
15-percent sample is required. Registration fails if the final checked
sample reaches the same five-percent invalidity trigger or if the remaining
valid signatures are insufficient. Cross-multiplication avoids rounding
errors at exact threshold boundaries. -/

def dumaSignaturePercentageCeiling (baseCount percent : Nat) : Nat :=
  (baseCount * percent + 99) / 100

def dumaSignatureInitialSampleSufficient
    (requiredSignatures initialSampleChecked : Nat) : Bool :=
  decide (requiredSignatures > 0 ∧
    initialSampleChecked ≥
      dumaSignaturePercentageCeiling requiredSignatures
        dumaArticle48InitialSignatureCheckMinimumPercent)

def dumaSignatureInvalidityTriggerReached
    (invalidOrUnreliableSignatures checkedSignatures : Nat) : Bool :=
  decide (checkedSignatures > 0 ∧
    invalidOrUnreliableSignatures * 100 ≥
      checkedSignatures * dumaArticle48InvalidSignatureTriggerPercent)

def dumaSignatureAdditionalSampleSufficient
    (requiredSignatures additionalSampleChecked : Nat) : Bool :=
  decide (additionalSampleChecked ≥
    dumaSignaturePercentageCeiling requiredSignatures
      dumaArticle48AdditionalSignatureCheckPercent)

structure DumaSignatureVerificationCase where
  requiredSignatures : Nat
  initialSampleChecked : Nat
  initialSampleInvalid : Nat
  additionalSampleChecked : Nat
  finalSampleChecked : Nat
  finalSampleInvalid : Nat
  totalSignaturesPresented : Nat
  deriving Repr

def dumaSignatureVerificationAssessment
    (facts : DumaSignatureVerificationCase) : Assessment :=
  if !dumaSignatureInitialSampleSufficient
      facts.requiredSignatures facts.initialSampleChecked then
    .violated
  else if dumaSignatureInvalidityTriggerReached
      facts.initialSampleInvalid facts.initialSampleChecked then
    if !dumaSignatureAdditionalSampleSufficient
        facts.requiredSignatures facts.additionalSampleChecked then
      .violated
    else if dumaSignatureInvalidityTriggerReached
        facts.finalSampleInvalid facts.finalSampleChecked then
      .violated
    else if facts.totalSignaturesPresented - facts.finalSampleInvalid ≥
        facts.requiredSignatures then
      .satisfied
    else
      .violated
  else if facts.totalSignaturesPresented - facts.initialSampleInvalid ≥
      facts.requiredSignatures then
    .satisfied
  else
    .violated

theorem duma_signature_percentage_ceiling_is_exact :
    dumaSignaturePercentageCeiling 100 20 = 20 ∧
    dumaSignaturePercentageCeiling 101 20 = 21 ∧
    dumaSignaturePercentageCeiling 100 15 = 15 ∧
    dumaSignaturePercentageCeiling 101 15 = 16 := by
  decide

theorem duma_signature_invalidity_trigger_is_inclusive_at_five_percent :
    dumaSignatureInvalidityTriggerReached 5 100 = true ∧
    dumaSignatureInvalidityTriggerReached 4 100 = false ∧
    dumaSignatureInvalidityTriggerReached 0 0 = false := by
  decide

theorem duma_signature_verification_requires_additional_sample_after_trigger :
    dumaSignatureVerificationAssessment
      { requiredSignatures := 100, initialSampleChecked := 20,
        initialSampleInvalid := 1, additionalSampleChecked := 15,
        finalSampleChecked := 35, finalSampleInvalid := 1,
        totalSignaturesPresented := 110 } = .satisfied ∧
    dumaSignatureVerificationAssessment
      { requiredSignatures := 100, initialSampleChecked := 20,
        initialSampleInvalid := 1, additionalSampleChecked := 14,
        finalSampleChecked := 34, finalSampleInvalid := 1,
        totalSignaturesPresented := 110 } = .violated ∧
    dumaSignatureVerificationAssessment
      { requiredSignatures := 100, initialSampleChecked := 20,
        initialSampleInvalid := 1, additionalSampleChecked := 15,
        finalSampleChecked := 35, finalSampleInvalid := 2,
        totalSignaturesPresented := 110 } = .violated := by
  decide

/-! Article 50 — registration, refusal notice, media transfer, publication,
appeal and the two-list postponement trigger. -/

def dumaArticle50CECRegistrationDecisionOnTime (daysAfterDocumentReceipt : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterDocumentReceipt dumaArticle50CikRegistrationDecisionPeriodDays

def dumaArticle50RefusalCopyOnTime (hoursAfterDecision : Nat) : Bool :=
  decide (hoursAfterDecision ≤ dumaArticle50RefusalCopyDeliveryPeriodDays * 24)

def dumaArticle50RegisteredListsMediaTransferOnTime (hoursAfterRegistration : Nat) : Bool :=
  decide (hoursAfterRegistration ≤ dumaArticle50ListTransferDeadlineHours)

def dumaArticle50RegisteredCandidateInformationPostingOnTime
    (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle50InformationPostingLeadDays

/-- Part 11 is a status test on the date exactly 35 days before voting,
not a "no later than 35 days" deadline. -/
def dumaArticle50TwoListPostponementTriggerReached
    (daysBeforeVoting : Nat)
    (registeredFederalListCount : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.exactlyCalendarDaysBeforeEvent
      daysBeforeVoting dumaArticle50TwoListTriggerLeadDays &&
    decide (registeredFederalListCount < 2)
def dumaArticle50PostponementAssessment
    (triggerReached : Bool)
    (cecDecisionPostponesVoting : Option Bool)
    (postponementMonths : Nat) : Assessment :=
  if !triggerReached then
    .notApplicable
  else
    allRequired
      [cecDecisionPostponesVoting,
       some (decide (postponementMonths ≤
        dumaArticle50PossiblePostponementMaximumMonths))]

def dumaArticle50RegistrationAppealOnTime (daysAfterCECDecision : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterCECDecision 10

def dumaArticle50NewConvictionDisclosureOnTime
    (daysAfterConviction : Nat)
    (moscowHourOnNextDay : Nat) : Bool :=
  decide (daysAfterConviction = 1 ∧ moscowHourOnNextDay ≤ 18)

theorem duma_article50_registration_and_notice_deadlines :
    dumaArticle50CECRegistrationDecisionOnTime 0 = false ∧
    dumaArticle50CECRegistrationDecisionOnTime 1 = true ∧
    dumaArticle50CECRegistrationDecisionOnTime 10 = true ∧
    dumaArticle50CECRegistrationDecisionOnTime 11 = true ∧
    dumaArticle50CECRegistrationDecisionOnTime 12 = false ∧
    dumaArticle50RefusalCopyOnTime 24 = true ∧
    dumaArticle50RefusalCopyOnTime 25 = false ∧
    dumaArticle50RegisteredListsMediaTransferOnTime 48 = true ∧
    dumaArticle50RegisteredListsMediaTransferOnTime 49 = false ∧
    dumaArticle50RegisteredCandidateInformationPostingOnTime 16 = true ∧
    dumaArticle50RegisteredCandidateInformationPostingOnTime 15 = false ∧
    dumaArticle50RegistrationAppealOnTime 0 = false ∧
    dumaArticle50RegistrationAppealOnTime 1 = true ∧
    dumaArticle50RegistrationAppealOnTime 10 = true ∧
    dumaArticle50RegistrationAppealOnTime 11 = true ∧
    dumaArticle50RegistrationAppealOnTime 12 = false := by
  decide

theorem duma_article50_two_list_trigger_and_postponement_limit :
    dumaArticle50TwoListPostponementTriggerReached 36 1 = true ∧
    dumaArticle50TwoListPostponementTriggerReached 36 2 = false ∧
    dumaArticle50TwoListPostponementTriggerReached 35 1 = false ∧
    dumaArticle50TwoListPostponementTriggerReached 37 1 = false ∧
    dumaArticle50PostponementAssessment true (some true) 2 = .satisfied ∧
    dumaArticle50PostponementAssessment true (some true) 3 = .violated ∧
    dumaArticle50PostponementAssessment true none 1 = .unresolved ∧
    dumaArticle50PostponementAssessment false none 0 = .notApplicable := by
  decide

theorem duma_article50_late_conviction_disclosure_deadline :
    dumaArticle50NewConvictionDisclosureOnTime 0 18 = false ∧
    dumaArticle50NewConvictionDisclosureOnTime 1 18 = true ∧
    dumaArticle50NewConvictionDisclosureOnTime 1 19 = false ∧
    dumaArticle50NewConvictionDisclosureOnTime 2 12 = false := by
  decide

end RFElectionLaw.DumaRegistrationSemantics
