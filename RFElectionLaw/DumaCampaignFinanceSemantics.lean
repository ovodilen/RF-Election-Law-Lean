import RFElectionLaw.Duma
import RFElectionLaw.Article19Semantics
import RFElectionLaw.Duma.DeadlineSemantics
import RFElectionLaw.Article58Semantics

/-!
Executable campaign, media and election-finance semantics for State Duma
elections under Federal Law No. 20-FZ, Articles 62, 64–71.

The module keeps the statutory distinctions between campaign eligibility,
permission to use a person's statements/images/voice, foreign-agent labels,
free and paid media resources, material distribution, public-budget flows,
and the separate party, regional-party and candidate election-fund regimes.

All percentage comparisons use integer cross multiplication. Monetary
amounts are represented in the same smallest unit (e.g. kopecks), avoiding
floating-point rounding. Regional fund prorating is represented in rubles,
not whole millions, so fractional-million amounts are preserved exactly.
External facts such as a person's status, a media contract, a commission
decision or the current subsistence minimum remain explicit inputs.
-/

namespace RFElectionLaw.DumaCampaignFinanceSemantics

open RFElectionLaw.Duma
open RFElectionLaw.Article19Semantics

def dumaCampaignFinanceProvisionIds : List String :=
  dumaArticle62Coverage.expectedProvisionIds ++
  dumaArticle64Coverage.expectedProvisionIds ++
  dumaArticle65Coverage.expectedProvisionIds ++
  dumaArticle66Coverage.expectedProvisionIds ++
  dumaArticle68Coverage.expectedProvisionIds ++
  dumaArticle69Coverage.expectedProvisionIds ++
  dumaArticle70Coverage.expectedProvisionIds ++
  dumaArticle71Coverage.expectedProvisionIds

theorem duma_campaign_finance_provision_count_is_exact :
    dumaCampaignFinanceProvisionIds.length = 141 := by
  decide

theorem duma_campaign_finance_article_coverages_are_valid :
    dumaArticle62Coverage.valid = true ∧
    dumaArticle64Coverage.valid = true ∧
    dumaArticle65Coverage.valid = true ∧
    dumaArticle66Coverage.valid = true ∧
    dumaArticle68Coverage.valid = true ∧
    dumaArticle69Coverage.valid = true ∧
    dumaArticle70Coverage.valid = true ∧
    dumaArticle71Coverage.valid = true := by
  decide

/-! Article 62 — campaign actors and material content. A person younger
than eighteen may not be involved in campaign activity or depicted/quoted
in campaign materials. An ordinary person's statement requires written
consent unless a statutory exception applies. -/

def dumaArticle62AgitationActorAgeAllowed (ageOnVotingDay : Nat) : Bool :=
  decide (ageOnVotingDay ≥ dumaArticle62MinimumAgitationStatementAge)

inductive DumaArticle62StatementSource where
  | candidateIncludedInPartyLists
  | personWithWrittenConsent
  | publiclyPublishedStatementWithSourceCitation
  | quotationFromAnotherLawfulCampaignMaterial
  | personWithoutStatutoryAgitationRight
  deriving BEq, DecidableEq, Repr

def dumaArticle62StatementUseAssessment
    (source : DumaArticle62StatementSource)
    (ageOnVotingDay : Nat)
    (writtenConsent : Option Bool) : Assessment :=
  if !dumaArticle62AgitationActorAgeAllowed ageOnVotingDay then
    .violated
  else
    match source with
    | .candidateIncludedInPartyLists
    | .publiclyPublishedStatementWithSourceCitation
    | .quotationFromAnotherLawfulCampaignMaterial => .satisfied
    | .personWithWrittenConsent => assessmentOf writtenConsent
    | .personWithoutStatutoryAgitationRight => .violated

/-! Federal Law No. 130-FZ (2 May 2026) prohibits AI-generated or otherwise
synthetic human images/voices, including fictional/deceased persons, unless
the actual use satisfies one of the express Article 62(9.1) cases. A party's
nominee and a candidate may use their own image/voice; another person must
be a Russian citizen aged 18 or older, consent in writing and have none of
the statutory disqualifications listed in Article 62(9.1)(3). -/

structure DumaArticle62ImageVoiceCase where
  depictsPartyNomineeOrCandidateHimself : Bool
  otherPersonIsRussianCitizen : Bool
  otherPersonAgeOnVotingDay : Nat
  otherPersonWrittenConsent : Option Bool
  otherPersonHasNoStatutoryDisqualification : Option Bool
  deriving Repr

def dumaArticle62ImageVoiceUseAssessment
    (facts : DumaArticle62ImageVoiceCase) : Assessment :=
  if facts.depictsPartyNomineeOrCandidateHimself then
    .satisfied
  else if facts.otherPersonIsRussianCitizen &&
      dumaArticle62AgitationActorAgeAllowed facts.otherPersonAgeOnVotingDay then
    allRequired
      [facts.otherPersonWrittenConsent,
       facts.otherPersonHasNoStatutoryDisqualification]
  else
    .violated

/-! The 15-percent disclosure occupies the statutory proportion of the
whole material. The rule applies both to a foreign-agent candidate/party
nomination disclosure and to a statement by a foreign agent; an affiliate's
image/voice requires an affiliation label but is not assigned the 15-percent
share unless the separate foreign-agent trigger applies. -/

def dumaArticle62ForeignAgentDisclosureShareAllowed
    (disclosureAreaOrDuration materialAreaOrDuration : Nat) : Bool :=
  decide (materialAreaOrDuration > 0 ∧
    disclosureAreaOrDuration * 100 ≥
      materialAreaOrDuration * dumaArticle62ForeignAgentNoticeSharePercent)

def dumaArticle62AffiliatedPersonImageVoiceAssessment
    (personIsAffiliatedWithForeignAgent : Bool)
    (affiliationLabelPresent : Option Bool) : Assessment :=
  if personIsAffiliatedWithForeignAgent then
    assessmentOf affiliationLabelPresent
  else
    .notApplicable

def dumaArticle62ForeignAgentMaterialAssessment
    (materialContainsForeignAgentCandidateOrStatement : Bool)
    (disclosureAreaOrDuration materialAreaOrDuration : Nat)
    (labelClearlyVisibleOrAudible : Option Bool) : Assessment :=
  if !materialContainsForeignAgentCandidateOrStatement then
    .notApplicable
  else
    allRequired
      [labelClearlyVisibleOrAudible,
       some (dumaArticle62ForeignAgentDisclosureShareAllowed
         disclosureAreaOrDuration materialAreaOrDuration)]

def dumaArticle62PartyProgrammePublicationOnTime
    (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle62PartyProgrammePublicationLeadDays

theorem duma_article62_actor_age_and_personal_statement_rules :
    dumaArticle62AgitationActorAgeAllowed 18 = true ∧
    dumaArticle62AgitationActorAgeAllowed 17 = false ∧
    dumaArticle62StatementUseAssessment .candidateIncludedInPartyLists 18 none =
      .satisfied ∧
    dumaArticle62StatementUseAssessment .personWithWrittenConsent 18 (some true) =
      .satisfied ∧
    dumaArticle62StatementUseAssessment .personWithWrittenConsent 18 (some false) =
      .violated ∧
    dumaArticle62StatementUseAssessment .personWithoutStatutoryAgitationRight 18
      (some true) = .violated := by
  decide

theorem duma_article62_synthetic_image_voice_requires_article_9_1_case :
    dumaArticle62ImageVoiceUseAssessment
      { depictsPartyNomineeOrCandidateHimself := true,
        otherPersonIsRussianCitizen := false, otherPersonAgeOnVotingDay := 0,
        otherPersonWrittenConsent := none,
        otherPersonHasNoStatutoryDisqualification := none,
         } =
        .satisfied ∧
    dumaArticle62ImageVoiceUseAssessment
      { depictsPartyNomineeOrCandidateHimself := false,
        otherPersonIsRussianCitizen := true, otherPersonAgeOnVotingDay := 18,
        otherPersonWrittenConsent := some true,
        otherPersonHasNoStatutoryDisqualification := some true,
         } =
        .satisfied ∧
    dumaArticle62ImageVoiceUseAssessment
      { depictsPartyNomineeOrCandidateHimself := false,
        otherPersonIsRussianCitizen := true, otherPersonAgeOnVotingDay := 18,
        otherPersonWrittenConsent := some false,
        otherPersonHasNoStatutoryDisqualification := some true,
         } =
        .violated ∧
    dumaArticle62ImageVoiceUseAssessment
      { depictsPartyNomineeOrCandidateHimself := false,
        otherPersonIsRussianCitizen := false, otherPersonAgeOnVotingDay := 25,
        otherPersonWrittenConsent := some true,
        otherPersonHasNoStatutoryDisqualification := some true,
         } =
        .violated := by
  decide

theorem duma_article62_foreign_agent_disclosure_is_inclusive_at_fifteen_percent :
    dumaArticle62ForeignAgentDisclosureShareAllowed 15 100 = true ∧
    dumaArticle62ForeignAgentDisclosureShareAllowed 14 100 = false ∧
    dumaArticle62ForeignAgentDisclosureShareAllowed 150 1000 = true ∧
    dumaArticle62ForeignAgentDisclosureShareAllowed 0 0 = false ∧
    dumaArticle62PartyProgrammePublicationOnTime 21 = true ∧
    dumaArticle62PartyProgrammePublicationOnTime 20 = false := by
  decide

/-! Article 64 — paid use of airtime, print space or network-publication
services requires a written contract before the service is supplied.
Campaign price terms and media accounting records have separate deadlines. -/

def dumaArticle64MediaContractAssessment
    (contractIsWritten : Option Bool)
    (contractConcludedBeforeService : Option Bool)
    (serviceAndPriceIdentified : Option Bool) : Assessment :=
  allRequired
    [contractIsWritten, contractConcludedBeforeService, serviceAndPriceIdentified]

/-- Article 64(14): media price terms are published within 30 days after
the official publication of the election-appointment decision. -/
def dumaArticle64PriceTermsPublicationOnTime
    (calendarDaysAfterAppointmentPublication : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    calendarDaysAfterAppointmentPublication dumaArticle64PriceTermsPublicationDeadlineDays

def dumaArticle64MediaAccountingRetentionOnTime
    (yearsRetained : Nat) : Bool :=
  decide (yearsRetained ≥ dumaArticle64MediaAccountingRecordRetentionYears)

/-- Article 64(15): media accounting data are submitted within ten days
after voting day (calendar-day count under Article 11.1(4)). -/
def dumaArticle64MediaAccountingSubmissionOnTime
    (daysAfterVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent daysAfterVoting 10

def dumaArticle64AgitationCopySubmissionAssessment
    (copySubmittedAfterDeliveryToMedia : Option Bool)
    (copySubmittedBeforeDissemination : Option Bool)
    (candidateImageOrVoiceInformationAttached : Option Bool)
    (candidateImageOrVoiceUsed : Bool) : Assessment :=
  allRequired
    [copySubmittedAfterDeliveryToMedia, copySubmittedBeforeDissemination,
     if candidateImageOrVoiceUsed then candidateImageOrVoiceInformationAttached
     else some true]

theorem duma_article64_contract_and_media_records :
    dumaArticle64MediaContractAssessment (some true) (some true) (some true) =
      .satisfied ∧
    dumaArticle64MediaContractAssessment (some true) (some false) (some true) =
      .violated ∧
    dumaArticle64PriceTermsPublicationOnTime 0 = false ∧
    dumaArticle64PriceTermsPublicationOnTime 1 = true ∧
    dumaArticle64PriceTermsPublicationOnTime 30 = true ∧
    dumaArticle64PriceTermsPublicationOnTime 31 = true ∧
    dumaArticle64PriceTermsPublicationOnTime 32 = false ∧
    dumaArticle64MediaAccountingSubmissionOnTime 0 = false ∧
    dumaArticle64MediaAccountingSubmissionOnTime 1 = true ∧
    dumaArticle64MediaAccountingSubmissionOnTime 10 = true ∧
    dumaArticle64MediaAccountingSubmissionOnTime 11 = true ∧
    dumaArticle64MediaAccountingSubmissionOnTime 12 = false ∧
    dumaArticle64MediaAccountingRetentionOnTime 3 = true ∧
    dumaArticle64MediaAccountingRetentionOnTime 2 = false := by
  decide

theorem duma_article64_candidate_image_or_voice_copy_information :
    dumaArticle64AgitationCopySubmissionAssessment
      (some true) (some true) (some true) true = .satisfied ∧
    dumaArticle64AgitationCopySubmissionAssessment
      (some true) (some true) (some false) true = .violated ∧
    dumaArticle64AgitationCopySubmissionAssessment
      (some true) (some true) none false = .satisfied := by
  decide

/-! Article 65 — free and paid airtime. For regional broadcasters with
less than two hours of daily total broadcasting, one quarter of actual
broadcasting time is the special free-time minimum instead of the ordinary
30-minute minimum. -/

def dumaArticle65NationalFreeAirtimeMinimumMet
    (freeAirtimeMinutesPerWorkday : Nat) : Bool :=
  decide (freeAirtimeMinutesPerWorkday ≥
    dumaArticle65NationalBroadcasterFreeAirtimeMinutesPerWorkday)

def dumaArticle65RegionalFreeAirtimeMinimum
    (totalBroadcastMinutesPerDay : Nat) : Nat :=
  if totalBroadcastMinutesPerDay < 120 then
    (totalBroadcastMinutesPerDay + 3) / 4
  else
    dumaArticle65RegionalBroadcasterFreeAirtimeMinutesPerWorkday

def dumaArticle65RegionalFreeAirtimeMinimumMet
    (totalBroadcastMinutesPerDay freeAirtimeMinutesPerWorkday : Nat) : Bool :=
  decide (freeAirtimeMinutesPerWorkday ≥
    dumaArticle65RegionalFreeAirtimeMinimum totalBroadcastMinutesPerDay)

def dumaArticle65AdditionalElectionCandidateAirtimeMinimumMet
    (freeAirtimeMinutesPerWorkday : Nat) : Bool :=
  decide (freeAirtimeMinutesPerWorkday ≥
    dumaArticle65AdditionalElectionCandidateAirtimeMinutesPerWorkday)

def dumaArticle65RegionalAirtimeSplitAssessment
    (totalFreeMinutes partyMinutes candidateMinutes : Nat) : Assessment :=
  allRequired
    [some (decide (partyMinutes + candidateMinutes = totalFreeMinutes)),
     some (decide (partyMinutes * 2 = totalFreeMinutes)),
     some (decide (candidateMinutes * 2 = totalFreeMinutes))]

def dumaArticle65JointCampaignShareAssessment
    (totalFreeMinutes jointCampaignMinutes participantCount : Nat) : Assessment :=
  if totalFreeMinutes < participantCount * 5 then
    .notApplicable
  else
    allRequired
      [some (decide (jointCampaignMinutes * 2 ≥ totalFreeMinutes))]

def dumaArticle65PartyCandidateFreeAirtimeAggregateCapMet
    (totalFreeMinutes participantCount : Nat) : Bool :=
  decide (totalFreeMinutes ≤
    participantCount * dumaArticle65AirtimeCapMinutesPerPartyCandidate)

def dumaArticle65BroadcastRefusalOnTime (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle65AirtimeRefusalLeadDays

def dumaArticle65BroadcastLotteryOnTime (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle65BroadcastLotteryLeadDays

/-- Article 65(20): where broadcast is less than five days after the lottery,
a refusal must be delivered on the lottery day; otherwise it is due no later
than five days before broadcast. The two event offsets are explicit inputs. -/
def dumaArticle65BroadcastUseRefusalOnTime
    (daysBeforeBroadcast daysAfterLottery daysBetweenLotteryAndBroadcast : Nat) : Bool :=
  if daysBetweenLotteryAndBroadcast < 5 then
    decide (daysAfterLottery = 0)
  else
    RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
      daysBeforeBroadcast 5

/-- Article 65(24): the payment document is submitted no later than one day
before the airtime is supplied. -/
def dumaArticle65AirtimePaymentDocumentOnTime
    (daysBeforeAirtimeSupply : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeAirtimeSupply 1

def dumaArticle65PaidAirtimeReserveWithinBounds
    (nationalBroadcaster : Bool)
    (freeAirtimeMinutes paidAirtimeMinutes : Nat) : Bool :=
  decide (paidAirtimeMinutes ≥ freeAirtimeMinutes ∧
    paidAirtimeMinutes ≤
      freeAirtimeMinutes * (if nationalBroadcaster then 2 else 4))

def dumaArticle65BroadcastRecordRetentionOnTime (monthsRetained : Nat) : Bool :=
  decide (monthsRetained ≥ dumaArticle65BroadcastRecordRetentionMonths)

theorem duma_article65_free_airtime_minima_and_small_broadcaster_exception :
    dumaArticle65NationalFreeAirtimeMinimumMet 60 = true ∧
    dumaArticle65NationalFreeAirtimeMinimumMet 59 = false ∧
    dumaArticle65RegionalFreeAirtimeMinimum 180 = 30 ∧
    dumaArticle65RegionalFreeAirtimeMinimum 119 = 30 ∧
    dumaArticle65RegionalFreeAirtimeMinimum 118 = 30 ∧
    dumaArticle65RegionalFreeAirtimeMinimum 60 = 15 ∧
    dumaArticle65RegionalFreeAirtimeMinimumMet 60 15 = true ∧
    dumaArticle65RegionalFreeAirtimeMinimumMet 60 14 = false ∧
    dumaArticle65RegionalFreeAirtimeMinimumMet 120 30 = true ∧
    dumaArticle65RegionalFreeAirtimeMinimumMet 120 29 = false ∧
    dumaArticle65AdditionalElectionCandidateAirtimeMinimumMet 10 = true ∧
    dumaArticle65AdditionalElectionCandidateAirtimeMinimumMet 9 = false := by
  decide

theorem duma_article65_joint_events_refusal_and_reservation_limits :
    dumaArticle65RegionalAirtimeSplitAssessment 60 30 30 = .satisfied ∧
    dumaArticle65RegionalAirtimeSplitAssessment 60 31 29 = .violated ∧
    dumaArticle65JointCampaignShareAssessment 100 50 10 = .satisfied ∧
    dumaArticle65JointCampaignShareAssessment 100 49 10 = .violated ∧
    dumaArticle65JointCampaignShareAssessment 40 0 10 = .notApplicable ∧
    dumaArticle65BroadcastRefusalOnTime 36 = true ∧
    dumaArticle65BroadcastRefusalOnTime 35 = false ∧
    dumaArticle65BroadcastLotteryOnTime 31 = true ∧
    dumaArticle65BroadcastLotteryOnTime 30 = false ∧
    dumaArticle65BroadcastUseRefusalOnTime 4 0 4 = true ∧
    dumaArticle65BroadcastUseRefusalOnTime 3 1 4 = false ∧
    dumaArticle65BroadcastUseRefusalOnTime 6 0 5 = true ∧
    dumaArticle65BroadcastUseRefusalOnTime 5 0 5 = false ∧
    dumaArticle65AirtimePaymentDocumentOnTime 2 = true ∧
    dumaArticle65AirtimePaymentDocumentOnTime 1 = false ∧
    dumaArticle65PaidAirtimeReserveWithinBounds true 60 120 = true ∧
    dumaArticle65PaidAirtimeReserveWithinBounds true 60 121 = false ∧
    dumaArticle65PaidAirtimeReserveWithinBounds false 60 240 = true ∧
    dumaArticle65PaidAirtimeReserveWithinBounds false 60 241 = false ∧
    dumaArticle65BroadcastRecordRetentionOnTime 12 = true ∧
    dumaArticle65BroadcastRecordRetentionOnTime 11 = false := by
  decide

/-! Article 66 — free print space is measured as a share of the relevant
weekly print area. Publication and lottery lead-times are independent. -/

def dumaArticle66NationalFreePrintShareMet
    (freePrintArea totalPrintArea : Nat) : Bool :=
  decide (totalPrintArea > 0 ∧
    freePrintArea * 100 ≥ totalPrintArea *
      dumaArticle66NationalWeeklyFreePrintSpaceMinimumPercent)

def dumaArticle66RegionalCandidateFreePrintShareMet
    (candidateFreePrintArea totalPrintArea : Nat) : Bool :=
  decide (totalPrintArea > 0 ∧
    candidateFreePrintArea * 100 ≥ totalPrintArea *
      dumaArticle66RegionalCandidateWeeklyFreePrintSpaceMinimumPercent)

/-- Article 66(3): print-space volume information is published within
30 days after the official publication of the election-appointment decision. -/
def dumaArticle66PrintTermsPublicationOnTime
    (calendarDaysAfterAppointmentPublication : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    calendarDaysAfterAppointmentPublication dumaArticle66PrintSpaceTermsPublicationDeadlineDays

def dumaArticle66PrintLotteryOnTime (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle66PrintLotteryLeadDays

/-- Article 66(11): notice of refusal of allotted print space is due no
later than five days before the planned publication. -/
def dumaArticle66PrintSpaceRefusalOnTime (daysBeforePublication : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforePublication 5

/-- Article 66(14): the payment document is due no later than two days
before publication of the paid campaign material. -/
def dumaArticle66PrintPaymentDocumentOnTime (daysBeforePublication : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforePublication 2

theorem duma_article66_free_print_share_and_deadlines :
    dumaArticle66NationalFreePrintShareMet 10 100 = true ∧
    dumaArticle66NationalFreePrintShareMet 9 100 = false ∧
    dumaArticle66RegionalCandidateFreePrintShareMet 5 100 = true ∧
    dumaArticle66RegionalCandidateFreePrintShareMet 4 100 = false ∧
    dumaArticle66PrintTermsPublicationOnTime 0 = false ∧
    dumaArticle66PrintTermsPublicationOnTime 1 = true ∧
    dumaArticle66PrintTermsPublicationOnTime 30 = true ∧
    dumaArticle66PrintTermsPublicationOnTime 31 = true ∧
    dumaArticle66PrintTermsPublicationOnTime 32 = false ∧
    dumaArticle66PrintLotteryOnTime 31 = true ∧
    dumaArticle66PrintLotteryOnTime 30 = false ∧
    dumaArticle66PrintSpaceRefusalOnTime 6 = true ∧
    dumaArticle66PrintSpaceRefusalOnTime 5 = false ∧
    dumaArticle66PrintPaymentDocumentOnTime 3 = true ∧
    dumaArticle66PrintPaymentDocumentOnTime 2 = false := by
  decide

/-! Article 68 — commission copies and information about campaign materials;
50-metre exclusion from the voting premises. The relevant boolean facts are
not inferred from a map and have to be established by the fact layer. -/

def dumaArticle68MaterialDistributionDistanceAllowed (distanceFromVotingRoomMeters : Nat) : Bool :=
  decide (distanceFromVotingRoomMeters ≥
    dumaArticle68PollingRoomExcludedDistanceMeters)

def dumaArticle68MaterialCopySubmissionAssessment
    (requiredCopiesSubmitted : Option Bool)
    (submissionBeforeDistribution : Option Bool)
    (requiredCreatorAndSourceInformationProvided : Option Bool) : Assessment :=
  allRequired
    [requiredCopiesSubmitted, submissionBeforeDistribution,
     requiredCreatorAndSourceInformationProvided]

def dumaArticle68AgitationSiteAllocationOnTime (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle68AgitationSiteAllocationLeadDays

/-- Article 68(3): manufacturers and individual entrepreneurs publish
campaign-material production prices within 30 days after the official
publication of the appointment decision. -/
def dumaArticle68ProductionPriceTermsPublicationOnTime
    (daysAfterAppointmentPublication : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterAppointmentPublication 30

theorem duma_article68_distribution_distance_and_material_submission :
    dumaArticle68MaterialDistributionDistanceAllowed 50 = true ∧
    dumaArticle68MaterialDistributionDistanceAllowed 49 = false ∧
    dumaArticle68AgitationSiteAllocationOnTime 31 = true ∧
    dumaArticle68AgitationSiteAllocationOnTime 30 = false ∧
    dumaArticle68ProductionPriceTermsPublicationOnTime 0 = false ∧
    dumaArticle68ProductionPriceTermsPublicationOnTime 1 = true ∧
    dumaArticle68ProductionPriceTermsPublicationOnTime 30 = true ∧
    dumaArticle68ProductionPriceTermsPublicationOnTime 31 = true ∧
    dumaArticle68ProductionPriceTermsPublicationOnTime 32 = false ∧
    dumaArticle68MaterialCopySubmissionAssessment
      (some true) (some true) (some true) = .satisfied ∧
    dumaArticle68MaterialCopySubmissionAssessment
      (some true) (some false) (some true) = .violated := by
  decide

/-! Article 69 — the maximum cost of producing one agitation-material copy
is two percent of the subsistence minimum. Amounts use the same minor unit. -/

def dumaArticle69MaterialCopyCostAllowed
    (copyCostMinorUnits subsistenceMinimumMinorUnits : Nat) : Bool :=
  decide (subsistenceMinimumMinorUnits > 0 ∧
    copyCostMinorUnits * 100 ≤
      subsistenceMinimumMinorUnits *
        dumaArticle69AgitationMaterialMaximumCostPercentOfSubsistenceMinimum)

theorem duma_article69_material_copy_cost_ceiling_is_inclusive :
    dumaArticle69MaterialCopyCostAllowed 200 10000 = true ∧
    dumaArticle69MaterialCopyCostAllowed 201 10000 = false ∧
    dumaArticle69MaterialCopyCostAllowed 0 10000 = true ∧
    dumaArticle69MaterialCopyCostAllowed 1 0 = false := by
  decide

/-! Article 70 — public-budget transfer, distribution and return deadlines. -/

def dumaArticle70FederalFundsToCECOnTime (daysAfterAppointmentPublication : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterAppointmentPublication dumaArticle70FederalFundsTransferToCikDeadlineDays

def dumaArticle70CECDistributionOnTime (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle70CikFundsDistributionLeadDays

def dumaArticle70SubordinateCommissionDistributionOnTime
    (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent
    daysBeforeVoting dumaArticle70SubcommissionFundsDistributionLeadDays

def dumaArticle70UnusedFundsReturnOnTime (daysAfterReportPresentation : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterReportPresentation dumaArticle70UnusedFundsReturnDeadlineDays

theorem duma_article70_public_budget_deadlines :
    dumaArticle70FederalFundsToCECOnTime 0 = false ∧
    dumaArticle70FederalFundsToCECOnTime 1 = true ∧
    dumaArticle70FederalFundsToCECOnTime 10 = true ∧
    dumaArticle70FederalFundsToCECOnTime 11 = true ∧
    dumaArticle70FederalFundsToCECOnTime 12 = false ∧
    dumaArticle70CECDistributionOnTime 51 = true ∧
    dumaArticle70CECDistributionOnTime 50 = false ∧
    dumaArticle70SubordinateCommissionDistributionOnTime 31 = true ∧
    dumaArticle70SubordinateCommissionDistributionOnTime 30 = false ∧
    dumaArticle70UnusedFundsReturnOnTime 0 = false ∧
    dumaArticle70UnusedFundsReturnOnTime 1 = true ∧
    dumaArticle70UnusedFundsReturnOnTime 60 = true ∧
    dumaArticle70UnusedFundsReturnOnTime 61 = true ∧
    dumaArticle70UnusedFundsReturnOnTime 62 = false := by
  decide

/-! Article 71 — party, regional-party and candidate election funds. Limits
use exact integer cross-multiplication. Percentage denominators are the
maximum spending cap for the relevant fund, not another fund's cap. -/

def dumaPartyFundOwnContributionAllowed
    (ownContribution totalPartyFundCap : Nat) : Bool :=
  decide (ownContribution * 2 ≤ totalPartyFundCap)

def dumaPartyFundCitizenDonationAllowed
    (donation totalPartyFundCap : Nat) : Bool :=
  decide (donation * 10000 ≤ totalPartyFundCap * 7)

def dumaPartyFundLegalEntityDonationAllowed
    (donation totalPartyFundCap : Nat) : Bool :=
  decide (donation * 10000 ≤ totalPartyFundCap * 350)

def dumaRegionalFundOwnContributionAllowed
    (ownContribution regionalFundCap : Nat) : Bool :=
  decide (ownContribution * 2 ≤ regionalFundCap)

def dumaRegionalFundCitizenDonationAllowed
    (donation regionalFundCap : Nat) : Bool :=
  decide (donation * 100 ≤ regionalFundCap * 2)

def dumaRegionalFundLegalEntityDonationAllowed
    (donation regionalFundCap : Nat) : Bool :=
  decide (donation * 100 ≤ regionalFundCap * 20)

def dumaCandidatePartyContributionAllowed
    (partyContribution candidateFundCap : Nat) : Bool :=
  decide (partyContribution * 2 ≤ candidateFundCap)

def dumaCandidateOwnContributionAllowed
    (candidateOwnContribution candidateFundCap : Nat) : Bool :=
  decide (candidateOwnContribution * 2 ≤ candidateFundCap)

def dumaCandidateCitizenDonationAllowed
    (donation candidateFundCap : Nat) : Bool :=
  decide (donation * 100 ≤ candidateFundCap * 2)

def dumaCandidateLegalEntityDonationAllowed
    (donation candidateFundCap : Nat) : Bool :=
  decide (donation * 100 ≤ candidateFundCap * 20)

def dumaMinimumVoluntaryDonationMet
    (donationMinorUnits subsistenceMinimumMinorUnits : Nat) : Bool :=
  decide (donationMinorUnits * 100 ≥
    subsistenceMinimumMinorUnits *
      dumaArticle71MinimumDonationPercentOfSubsistenceMinimum)

def dumaPartyFundSpendingLimitMillionRubles : Nat :=
  dumaArticle71PoliticalPartyFundMaximumMillionRubles

def dumaCandidateFundSpendingLimitMillionRubles : Nat :=
  dumaArticle71CandidateFundMaximumMillionRubles

inductive DumaElectionFundType where
  | politicalParty
  | regionalBranch
  | candidate
  deriving BEq, DecidableEq, Repr

def dumaRegionalPartyFundSpendingLimitMillionRubles
    (registeredVotersInSubject : Nat) : Nat :=
  if registeredVotersInSubject ≤ 100000 then 15
  else if registeredVotersInSubject ≤ 500000 then 20
  else if registeredVotersInSubject ≤ 1000000 then 25
  else if registeredVotersInSubject ≤ 2000000 then 35
  else if registeredVotersInSubject ≤ 5000000 then 55
  else 100

/-- Spending caps in kopecks. Part 19 increases all three fund types by
exactly one half in the statutory additional-nomination cases. -/
def dumaElectionFundMaximumSpendingKopecks
    (fundType : DumaElectionFundType)
    (registeredVotersInSubject : Nat)
    (additionalNominationCase : Bool) : Nat :=
  let baseMillionRubles :=
    match fundType with
    | .politicalParty => dumaPartyFundSpendingLimitMillionRubles
    | .regionalBranch =>
        dumaRegionalPartyFundSpendingLimitMillionRubles registeredVotersInSubject
    | .candidate => dumaCandidateFundSpendingLimitMillionRubles
  let baseKopecks := baseMillionRubles * 100000000
  if additionalNominationCase then baseKopecks * 3 / 2 else baseKopecks

/-- Exact pro-rated regional-branch cap comparison. The rational district
share and optional 1.5 multiplier are compared by cross-multiplication;
no integer-rouble truncation can change the legal result. -/
def dumaRegionalPartyFundProratedSpendingWithinCap
    (registeredVotersInSubject totalSingleMemberDistricts
      districtsCoveredByRegionalGroup spendingKopecks : Nat)
    (additionalNominationCase : Bool) : Option Bool :=
  if totalSingleMemberDistricts = 0 ||
      districtsCoveredByRegionalGroup = 0 ||
      districtsCoveredByRegionalGroup > totalSingleMemberDistricts then
    none
  else
    let baseCapKopecks :=
      dumaRegionalPartyFundSpendingLimitMillionRubles
        registeredVotersInSubject * 100000000
    let multiplierNumerator := if additionalNominationCase then 3 else 2
    some (decide (spendingKopecks * totalSingleMemberDistricts * 2 ≤
      baseCapKopecks * districtsCoveredByRegionalGroup * multiplierNumerator))

inductive DumaElectionFundPurpose where
  | signatureCollection
  | campaignAgitationExceptExcludedNationalMedia
  | paidAirtimeOnAllRussianBroadcaster
  | paidPrintSpaceInAllRussianPeriodical
  | informationOrConsultingService
  | otherDirectCampaignExpense
  | unrelatedExpense
  deriving BEq, DecidableEq, Repr

/-- Part 13 governs party and candidate funds; part 14 gives regional
branches a narrower list and expressly excludes paid airtime and print
space in all-Russian media. -/
def dumaElectionFundPurposeAllowed
    (fundType : DumaElectionFundType)
    (purpose : DumaElectionFundPurpose) : Bool :=
  match fundType, purpose with
  | .politicalParty, .unrelatedExpense => false
  | .candidate, .unrelatedExpense => false
  | .regionalBranch, .campaignAgitationExceptExcludedNationalMedia => true
  | .regionalBranch, .informationOrConsultingService => true
  | .regionalBranch, .otherDirectCampaignExpense => true
  | .regionalBranch, _ => false
  | .politicalParty, _ => true
  | .candidate, _ => true

/-- Party property may be used without charge only when it was already in
the party's use on the official publication date and is not in an excluded
asset category. -/
inductive DumaPartyAssetCategory where
  | realEstate
  | movableProperty
  | securities
  | printedProducts
  | consumables
  deriving BEq, DecidableEq, Repr

def dumaPoliticalPartyPropertyMayBeUsedWithoutElectionFundPayment
    (asset : DumaPartyAssetCategory)
    (wasInPartyUseOnAppointmentPublicationDate : Bool) : Bool :=
  wasInPartyUseOnAppointmentPublicationDate &&
    (asset == .realEstate || asset == .movableProperty)

/-- Funds credited on or after the first voting day are not available for
campaign expenditure under part 18. -/
def dumaElectionFundMoneyAvailableForCampaignSpending
    (creditedToTheFundInTheStatutoryManner : Bool)
    (creditedBeforeFirstVotingDay : Bool) : Bool :=
  creditedToTheFundInTheStatutoryManner && creditedBeforeFirstVotingDay

/-- Article 71(10) and (11) refer the admissibility of fund donors to the
general donor restrictions in Federal Law No. 67-FZ, Article 58. -/
def dumaArticle71DonorEligibilityAssessment
    (facts : RFElectionLaw.Article58Semantics.Article58DonationEligibilityFacts) :
    Assessment :=
  RFElectionLaw.Article58Semantics.article58DonationEligibilityAssessment facts

/-- The 1.5 multiplier is available only in the three additional-nomination
situations enumerated by Article 71(19). -/
def dumaArticle71AdditionalNominationCase
    (fundType : DumaElectionFundType)
    (additionalFederalListUnderArticle50_11 : Bool)
    (additionalDistrictCandidateUnderArticle51_14 : Bool)
    (additionalDistrictCandidateUnderArticle56_7 : Bool) : Bool :=
  match fundType with
  | .politicalParty | .regionalBranch => additionalFederalListUnderArticle50_11
  | .candidate =>
      additionalDistrictCandidateUnderArticle51_14 ||
        additionalDistrictCandidateUnderArticle56_7

def dumaArticle71AdjustedFundMaximumSpendingKopecks
    (fundType : DumaElectionFundType)
    (registeredVotersInSubject : Nat)
    (additionalFederalListUnderArticle50_11 : Bool)
    (additionalDistrictCandidateUnderArticle51_14 : Bool)
    (additionalDistrictCandidateUnderArticle56_7 : Bool) : Nat :=
  dumaElectionFundMaximumSpendingKopecks fundType registeredVotersInSubject
    (dumaArticle71AdditionalNominationCase fundType
      additionalFederalListUnderArticle50_11
      additionalDistrictCandidateUnderArticle51_14
      additionalDistrictCandidateUnderArticle56_7)

def dumaArticle71RegionalGroupProratedSpendingAllowed
    (registeredVotersInSubject totalSingleMemberDistricts
      districtsCoveredByRegionalGroup spendingKopecks : Nat)
    (additionalFederalListUnderArticle50_11 : Bool)
    (additionalDistrictCandidateUnderArticle51_14 : Bool)
    (additionalDistrictCandidateUnderArticle56_7 : Bool) : Option Bool :=
  dumaRegionalPartyFundProratedSpendingWithinCap
    registeredVotersInSubject totalSingleMemberDistricts
    districtsCoveredByRegionalGroup spendingKopecks
    (dumaArticle71AdditionalNominationCase .regionalBranch
      additionalFederalListUnderArticle50_11
      additionalDistrictCandidateUnderArticle51_14
      additionalDistrictCandidateUnderArticle56_7)

def dumaPartyMustCreateOwnElectionFund
    (nominatedFederalList : Bool) : Bool :=
  nominatedFederalList

/-- A regional party branch may create a separate fund only when it is
registered in the relevant subject, the federal list contains a matching
regional group, and the party's competent governing body has authorised it. -/
def dumaRegionalBranchMayCreateOwnElectionFund
    (branchRegisteredInSubject : Bool)
    (matchingRegionalGroupInFederalList : Bool)
    (authorisedPartyDecisionExists : Bool) : Bool :=
  branchRegisteredInSubject &&
    matchingRegionalGroupInFederalList &&
    authorisedPartyDecisionExists

def dumaCandidateMustCreateOwnElectionFund
    (nominatedInSingleMemberDistrict : Bool)
    (includedInFederalList : Bool) : Bool :=
  nominatedInSingleMemberDistrict && !includedInFederalList

theorem duma_article71_party_and_candidate_fund_caps :
    dumaPartyFundSpendingLimitMillionRubles = 700 ∧
    dumaCandidateFundSpendingLimitMillionRubles = 40 ∧
    dumaElectionFundMaximumSpendingKopecks .politicalParty 0 false = 70000000000 ∧
    dumaElectionFundMaximumSpendingKopecks .politicalParty 0 true = 105000000000 ∧
    dumaElectionFundMaximumSpendingKopecks .candidate 0 false = 4000000000 ∧
    dumaElectionFundMaximumSpendingKopecks .candidate 0 true = 6000000000 ∧
    dumaPartyFundOwnContributionAllowed 50 100 = true ∧
    dumaPartyFundOwnContributionAllowed 51 100 = false ∧
    dumaPartyFundCitizenDonationAllowed 7 10000 = true ∧
    dumaPartyFundCitizenDonationAllowed 8 10000 = false ∧
    dumaPartyFundLegalEntityDonationAllowed 350 10000 = true ∧
    dumaPartyFundLegalEntityDonationAllowed 351 10000 = false := by
  decide

theorem duma_article71_regional_fund_caps_match_voter_brackets :
    dumaRegionalPartyFundSpendingLimitMillionRubles 100000 = 15 ∧
    dumaRegionalPartyFundSpendingLimitMillionRubles 100001 = 20 ∧
    dumaRegionalPartyFundSpendingLimitMillionRubles 500000 = 20 ∧
    dumaRegionalPartyFundSpendingLimitMillionRubles 500001 = 25 ∧
    dumaRegionalPartyFundSpendingLimitMillionRubles 1000000 = 25 ∧
    dumaRegionalPartyFundSpendingLimitMillionRubles 1000001 = 35 ∧
    dumaRegionalPartyFundSpendingLimitMillionRubles 2000000 = 35 ∧
    dumaRegionalPartyFundSpendingLimitMillionRubles 2000001 = 55 ∧
    dumaRegionalPartyFundSpendingLimitMillionRubles 5000000 = 55 ∧
    dumaRegionalPartyFundSpendingLimitMillionRubles 5000001 = 100 ∧
    dumaElectionFundMaximumSpendingKopecks .regionalBranch 100000 false = 1500000000 ∧
    dumaElectionFundMaximumSpendingKopecks .regionalBranch 100000 true = 2250000000 ∧
    dumaRegionalPartyFundProratedSpendingWithinCap 100000 10 5 750000000 false = some true ∧
    dumaRegionalPartyFundProratedSpendingWithinCap 100000 10 5 1125000000 true = some true ∧
    dumaRegionalPartyFundProratedSpendingWithinCap 100000 10 5 1125000001 true = some false ∧
    dumaRegionalPartyFundProratedSpendingWithinCap 100000 7 1 214285714 false = some true ∧
    dumaRegionalPartyFundProratedSpendingWithinCap 100000 7 1 214285715 false = some false ∧
    dumaRegionalPartyFundProratedSpendingWithinCap 100000 7 1 321428571 true = some true ∧
    dumaRegionalPartyFundProratedSpendingWithinCap 100000 7 1 321428572 true = some false ∧
    dumaRegionalPartyFundProratedSpendingWithinCap 100000 0 0 0 false = none := by
  decide

theorem duma_article71_regional_and_candidate_donor_caps :
    dumaRegionalFundOwnContributionAllowed 50 100 = true ∧
    dumaRegionalFundOwnContributionAllowed 51 100 = false ∧
    dumaRegionalFundCitizenDonationAllowed 2 100 = true ∧
    dumaRegionalFundCitizenDonationAllowed 3 100 = false ∧
    dumaRegionalFundLegalEntityDonationAllowed 20 100 = true ∧
    dumaRegionalFundLegalEntityDonationAllowed 21 100 = false ∧
    dumaCandidatePartyContributionAllowed 50 100 = true ∧
    dumaCandidatePartyContributionAllowed 51 100 = false ∧
    dumaCandidateOwnContributionAllowed 50 100 = true ∧
    dumaCandidateOwnContributionAllowed 51 100 = false ∧
    dumaCandidateCitizenDonationAllowed 2 100 = true ∧
    dumaCandidateCitizenDonationAllowed 3 100 = false ∧
    dumaCandidateLegalEntityDonationAllowed 20 100 = true ∧
    dumaCandidateLegalEntityDonationAllowed 21 100 = false := by
  decide

theorem duma_article71_fund_purpose_and_use_restrictions :
    dumaMinimumVoluntaryDonationMet 300 10000 = true ∧
    dumaMinimumVoluntaryDonationMet 299 10000 = false ∧
    dumaElectionFundPurposeAllowed .politicalParty .signatureCollection = true ∧
    dumaElectionFundPurposeAllowed .candidate .informationOrConsultingService = true ∧
    dumaElectionFundPurposeAllowed .regionalBranch .campaignAgitationExceptExcludedNationalMedia = true ∧
    dumaElectionFundPurposeAllowed .regionalBranch .otherDirectCampaignExpense = true ∧
    dumaElectionFundPurposeAllowed .regionalBranch .signatureCollection = false ∧
    dumaElectionFundPurposeAllowed .regionalBranch .informationOrConsultingService = true ∧
    dumaElectionFundPurposeAllowed .regionalBranch .paidAirtimeOnAllRussianBroadcaster = false ∧
    dumaElectionFundPurposeAllowed .regionalBranch .paidPrintSpaceInAllRussianPeriodical = false ∧
    dumaElectionFundPurposeAllowed .regionalBranch .unrelatedExpense = false ∧
    dumaElectionFundPurposeAllowed .candidate .paidAirtimeOnAllRussianBroadcaster = true ∧
    dumaPoliticalPartyPropertyMayBeUsedWithoutElectionFundPayment .realEstate true = true ∧
    dumaPoliticalPartyPropertyMayBeUsedWithoutElectionFundPayment .movableProperty true = true ∧
    dumaPoliticalPartyPropertyMayBeUsedWithoutElectionFundPayment .securities true = false ∧
    dumaPoliticalPartyPropertyMayBeUsedWithoutElectionFundPayment .printedProducts true = false ∧
    dumaPoliticalPartyPropertyMayBeUsedWithoutElectionFundPayment .consumables true = false ∧
    dumaPoliticalPartyPropertyMayBeUsedWithoutElectionFundPayment .realEstate false = false ∧
    dumaElectionFundMoneyAvailableForCampaignSpending true true = true ∧
    dumaElectionFundMoneyAvailableForCampaignSpending true false = false ∧
    dumaElectionFundMoneyAvailableForCampaignSpending false true = false ∧
    dumaArticle71AdditionalNominationCase .politicalParty true false false = true ∧
    dumaArticle71AdditionalNominationCase .regionalBranch true false false = true ∧
    dumaArticle71AdditionalNominationCase .candidate true false false = false ∧
    dumaArticle71AdditionalNominationCase .politicalParty false true false = false ∧
    dumaArticle71AdditionalNominationCase .candidate false true false = true ∧
    dumaArticle71AdditionalNominationCase .candidate false false true = true ∧
    dumaArticle71AdditionalNominationCase .candidate false false false = false ∧
    dumaArticle71AdjustedFundMaximumSpendingKopecks .politicalParty 0 true false false = 105000000000 ∧
    dumaArticle71AdjustedFundMaximumSpendingKopecks .candidate 0 false true false = 6000000000 ∧
    dumaArticle71AdjustedFundMaximumSpendingKopecks .regionalBranch 100000 false false true = 2250000000 ∧
    dumaArticle71RegionalGroupProratedSpendingAllowed
      100000 10 5 1125000000 false false true = some true ∧
    dumaArticle71RegionalGroupProratedSpendingAllowed
      100000 10 5 1125000001 false false true = some false ∧
    dumaPartyMustCreateOwnElectionFund true = true ∧
    dumaPartyMustCreateOwnElectionFund false = false ∧
    dumaRegionalBranchMayCreateOwnElectionFund true true true = true ∧
    dumaRegionalBranchMayCreateOwnElectionFund false true true = false ∧
    dumaRegionalBranchMayCreateOwnElectionFund true false true = false ∧
    dumaRegionalBranchMayCreateOwnElectionFund true true false = false ∧
    dumaCandidateMustCreateOwnElectionFund true false = true ∧
    dumaCandidateMustCreateOwnElectionFund false true = false := by
  decide

end RFElectionLaw.DumaCampaignFinanceSemantics
