import RFElectionLaw.Article56
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 56 of Federal Law 67-FZ.

The model separates content restrictions, restricted information resources,
voter inducement, lotteries, commercial advertising, charitable activity,
television airtime limits, the right of reply, commission powers and
law-enforcement duties. The 2023 amendment transition is an explicit date
condition; a legal evaluator must first establish the appointment date.

Text cross-check: ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/fbf9c70f2c2a9ff63c33bad55406dddaddc80d9b/

The consolidated repository source remains a user-supplied HTTP copy without
TLS authentication. Evidence about publications, payments, campaign acts,
broadcast logs and authority responses is external. Unknown facts remain
unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article56Semantics

open RFElectionLaw.Article19Semantics

def article56SemanticProvisionIds : List String :=
  [
    "article-56/paragraph-1",
    "article-56/paragraph-1.1",
    "article-56/paragraph-1.2",
    "article-56/paragraph-2",
    "article-56/paragraph-3",
    "article-56/paragraph-4",
    "article-56/paragraph-5",
    "article-56/paragraph-5.1",
    "article-56/paragraph-5.2",
    "article-56/paragraph-5.2.a",
    "article-56/paragraph-5.2.b",
    "article-56/paragraph-5.2.v",
    "article-56/paragraph-5.2.g",
    "article-56/paragraph-6",
    "article-56/paragraph-7",
    "article-56/paragraph-8",
    "article-56/paragraph-9"
  ]

theorem article56_semantic_inventory_matches_structural_coverage :
    article56SemanticProvisionIds = RFElectionLaw.article56Coverage.expectedProvisionIds := by
  decide

theorem article56_structural_coverage_is_valid :
    RFElectionLaw.article56Coverage.valid = true := by
  decide

def article56AmendedEditionApplies (electionAppointmentAfter29May2023 : Bool) : Bool :=
  electionAppointmentAfter29May2023

/-! Paragraph 1: the content assessment distinguishes extremist content,
protected-group hostility, and prohibited Nazi symbolism. Advocacy for
social justice is not treated as incitement of social hatred; this exception
does not excuse the independent extremism or symbolism prohibitions. -/

def article56SocialHatredRequirement
    (socialJusticeAdvocacy : Option Bool)
    (incitesProtectedGroupHatredOrSupremacy : Option Bool) : Option Bool :=
  match socialJusticeAdvocacy, incitesProtectedGroupHatredOrSupremacy with
  | some true, _ => some true
  | some false, some true => some false
  | some false, some false => some true
  | some false, none => none
  | none, some false => some true
  | none, some true => none
  | none, none => none

def article56CampaignContentAssessment
    (isCoveredCampaignCommunication : Option Bool)
    (containsExtremismOrIncitement : Option Bool)
    (socialJusticeAdvocacy : Option Bool)
    (incitesProtectedGroupHatredOrSupremacy : Option Bool)
    (usesNaziOrConfusableSymbolism : Option Bool) : Assessment :=
  match isCoveredCampaignCommunication with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ negateFact containsExtremismOrIncitement
        , article56SocialHatredRequirement socialJusticeAdvocacy
            incitesProtectedGroupHatredOrSupremacy
        , negateFact usesNaziOrConfusableSymbolism
        ]
  | none => .unresolved

theorem article56_content_prohibitions_are_independent :
    article56CampaignContentAssessment (some true) (some false) (some false)
      (some false) (some false) = .satisfied ∧
    article56CampaignContentAssessment (some true) (some true) (some true)
      (some true) (some false) = .violated ∧
    article56CampaignContentAssessment (some true) (some false) (some true)
      (some true) (some false) = .satisfied ∧
    article56CampaignContentAssessment (some true) none (some false)
      (some false) (some false) = .unresolved := by
  decide

/-! Paragraphs 1.1 and 1.2: media-freedom/IP restrictions and the ban on
campaigning through information resources whose access was restricted by
the competent federal authority are separate predicates. -/

def article56MediaAndIntellectualPropertyAssessment
    (isCampaignCommunication : Option Bool)
    (abusesMassMediaFreedom : Option Bool)
    (violatesIntellectualPropertyLaw : Option Bool) : Assessment :=
  match isCampaignCommunication with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ negateFact abusesMassMediaFreedom
        , negateFact violatesIntellectualPropertyLaw
        ]
  | none => .unresolved

def article56RestrictedResourceAssessment
    (actorIsCoveredByParagraph12 : Option Bool)
    (campaigningOccurs : Option Bool)
    (resourceAccessRestrictedByCompetentAuthority : Option Bool) : Assessment :=
  match actorIsCoveredByParagraph12, campaigningOccurs,
        resourceAccessRestrictedByCompetentAuthority with
  | some false, _, _ => .notApplicable
  | _, some false, _ => .notApplicable
  | some true, some true, some true => .violated
  | some true, some true, some false => .satisfied
  | _, _, _ => .unresolved

theorem article56_restricted_resource_ban_is_triggered_only_by_restricted_resource :
    article56RestrictedResourceAssessment (some true) (some true) (some true) = .violated ∧
    article56RestrictedResourceAssessment (some true) (some true) (some false) = .satisfied ∧
    article56RestrictedResourceAssessment (some true) (some false) none = .notApplicable ∧
    article56RestrictedResourceAssessment (some true) (some true) none = .unresolved := by
  decide

/-! Paragraph 2: organisational campaign work may be compensated, but
payment may not depend on voting results. Specially manufactured campaign
materials may be distributed free only within the statutory 2-percent
per-unit price ceiling. -/

def article56OrganizationalWorkPaymentAllowed
    (isPermittedOrganizationalWork : Option Bool)
    (rewardDependsOnVotingResult : Option Bool) : Option Bool :=
  match isPermittedOrganizationalWork, rewardDependsOnVotingResult with
  | some true, some false => some true
  | some true, some true => some false
  | some false, _ => some false
  | _, _ => none

def article56CampaignMaterialUnitPriceWithinTwoPercentMinimum
    (unitPriceKopecks minimumSubsistenceKopecks : Nat) : Bool :=
  decide (unitPriceKopecks * 100 ≤ minimumSubsistenceKopecks * 2)

def article56FreeCampaignMaterialExceptionApplies
    (speciallyManufacturedForThisCampaign : Option Bool)
    (unitPriceWithinStatutoryCeiling : Option Bool) : Option Bool :=
  andFact speciallyManufacturedForThisCampaign unitPriceWithinStatutoryCeiling

def article56BriberyAssessment
    (isCampaignInducement : Option Bool)
    (impermissibleMoneyOrGiftTransfer : Option Bool)
    (rewardForOrganizationalWorkDependsOnResult : Option Bool)
    (impermissibleDiscountOrGoodsDistribution : Option Bool)
    (freeOrDiscountedServiceWithoutLegalDecision : Option Bool)
    (promiseOfMaterialBenefit : Option Bool) : Assessment :=
  match isCampaignInducement with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ negateFact impermissibleMoneyOrGiftTransfer
        , negateFact rewardForOrganizationalWorkDependsOnResult
        , negateFact impermissibleDiscountOrGoodsDistribution
        , negateFact freeOrDiscountedServiceWithoutLegalDecision
        , negateFact promiseOfMaterialBenefit
        ]
  | none => .unresolved

theorem article56_bribery_exceptions_do_not_legalize_result_based_reward :
    article56OrganizationalWorkPaymentAllowed (some true) (some false) = some true ∧
    article56OrganizationalWorkPaymentAllowed (some true) (some true) = some false ∧
    article56FreeCampaignMaterialExceptionApplies (some true) (some true) = some true ∧
    article56FreeCampaignMaterialExceptionApplies (some true) (some false) = some false ∧
    article56CampaignMaterialUnitPriceWithinTwoPercentMinimum 200 10000 = true ∧
    article56CampaignMaterialUnitPriceWithinTwoPercentMinimum 201 10000 = false := by
  decide

theorem article56_bribery_assessment_preserves_unknown_evidence :
    article56BriberyAssessment (some true) (some false) (some false)
      (some false) (some false) (some false) = .satisfied ∧
    article56BriberyAssessment (some true) none (some false)
      (some false) (some false) (some false) = .unresolved ∧
    article56BriberyAssessment (some false) none none none none none = .notApplicable := by
  decide

/-! Paragraph 3: lotteries and risk-based games are prohibited only where
their prize or participation is election-result-dependent or otherwise
connected with the election/referendum campaign. -/

def article56LotteryAssessment
    (campaignActive : Option Bool)
    (lotteryOrRiskBasedGameHeld : Option Bool)
    (prizeOrParticipationDependsOnResult : Option Bool)
    (otherwiseConnectedWithCampaign : Option Bool) : Assessment :=
  match campaignActive, lotteryOrRiskBasedGameHeld with
  | some false, _ => .notApplicable
  | _, some false => .satisfied
  | some true, some true =>
      match orFact prizeOrParticipationDependsOnResult otherwiseConnectedWithCampaign with
      | some true => .violated
      | some false => .satisfied
      | none => .unresolved
  | _, _ => .unresolved

theorem article56_lottery_requires_campaign_connection :
    article56LotteryAssessment (some true) (some true) (some true) (some false) = .violated ∧
    article56LotteryAssessment (some true) (some true) (some false) (some false) = .satisfied ∧
    article56LotteryAssessment (some true) (some true) none (some false) = .unresolved := by
  decide

/-! Paragraph 4: protected commercial advertising during the campaign must
be paid from the corresponding fund and may not be disseminated on voting
day or the preceding day. An election-related notice must also identify
the fund paying for it. -/

structure Article56CommercialAdvertisingCase where
  campaignActive : Option Bool
  protectedNameImageOrAssociationSymbolUsed : Option Bool
  electionRelatedAnnouncement : Option Bool
  paidFromCorrespondingCampaignFund : Option Bool
  fundIdentifiedInAnnouncement : Option Bool
  votingDayOrPrecedingDay : Option Bool
  deriving Repr

def article56CommercialAdvertisingAssessment
    (facts : Article56CommercialAdvertisingCase) : Assessment :=
  match facts.campaignActive, facts.protectedNameImageOrAssociationSymbolUsed with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ facts.paidFromCorrespondingCampaignFund
        , negateFact facts.votingDayOrPrecedingDay
        , article56ConditionalFact facts.electionRelatedAnnouncement
            facts.fundIdentifiedInAnnouncement
        ]
  | _, _ => .unresolved
where
  article56ConditionalFact (trigger requirement : Option Bool) : Option Bool :=
    match trigger with
    | some false => some true
    | some true => requirement
    | none => none

theorem article56_commercial_advertising_fund_and_blackout_are_separate :
    article56CommercialAdvertisingAssessment
      { campaignActive := some true
        protectedNameImageOrAssociationSymbolUsed := some true
        electionRelatedAnnouncement := some false
        paidFromCorrespondingCampaignFund := some true
        fundIdentifiedInAnnouncement := none
        votingDayOrPrecedingDay := some false } = .satisfied ∧
    article56CommercialAdvertisingAssessment
      { campaignActive := some true
        protectedNameImageOrAssociationSymbolUsed := some true
        electionRelatedAnnouncement := some false
        paidFromCorrespondingCampaignFund := some true
        fundIdentifiedInAnnouncement := none
        votingDayOrPrecedingDay := some true } = .violated ∧
    article56CommercialAdvertisingAssessment
      { campaignActive := some true
        protectedNameImageOrAssociationSymbolUsed := some true
        electionRelatedAnnouncement := some true
        paidFromCorrespondingCampaignFund := some true
        fundIdentifiedInAnnouncement := some false
        votingDayOrPrecedingDay := some false } = .violated := by
  decide

/-! Paragraph 5: covered campaign actors may not conduct charity during
the campaign; third parties may not do so on their request, instruction or
behalf, nor combine charity and campaigning. -/

def article56CharityAssessment
    (campaignActive : Option Bool)
    (actorIsCovered : Option Bool)
    (charitableActivityOccurs : Option Bool)
    (activityAtRequestOrOnBehalfOfCoveredActor : Option Bool)
    (charityCombinedWithCampaigning : Option Bool) : Assessment :=
  match campaignActive, charitableActivityOccurs with
  | some false, _ => .notApplicable
  | _, some false => .satisfied
  | some true, some true =>
      allRequired
        [ negateFact (andFact actorIsCovered charitableActivityOccurs)
        , negateFact activityAtRequestOrOnBehalfOfCoveredActor
        , negateFact charityCombinedWithCampaigning
        ]
  | _, _ => .unresolved

theorem article56_charitable_activity_is_campaign_conditional :
    article56CharityAssessment (some true) (some true) (some true)
      (some false) (some false) = .violated ∧
    article56CharityAssessment (some true) (some false) (some true)
      (some false) (some false) = .satisfied ∧
    article56CharityAssessment (some false) none none none none = .notApplicable := by
  decide

/-! Paragraphs 5.1 and 5.2: campaign materials cannot contain commercial
advertising; supplied television airtime cannot be used for any of the four
listed negative campaigning purposes. -/

def article56CommercialAdvertisingInCampaignMaterialAssessment
    (isCampaignMaterial : Option Bool)
    (containsCommercialAdvertising : Option Bool) : Assessment :=
  match isCampaignMaterial with
  | some false => .notApplicable
  | some true => assessmentOf (negateFact containsCommercialAdvertising)
  | none => .unresolved

def article56TelevisionAirtimeAssessment
    (isRegisteredCandidateOrAssociation : Option Bool)
    (usesProvidedCampaignAirtime : Option Bool)
    (callsToVoteAgainstCandidateOrList : Option Bool)
    (describesNegativeConsequencesOfElection : Option Bool)
    (predominantlyNegativeInformationWithComments : Option Bool)
    (createsNegativeAttitudeTowardCandidateOrAssociation : Option Bool) : Assessment :=
  match isRegisteredCandidateOrAssociation, usesProvidedCampaignAirtime with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ negateFact callsToVoteAgainstCandidateOrList
        , negateFact describesNegativeConsequencesOfElection
        , negateFact predominantlyNegativeInformationWithComments
        , negateFact createsNegativeAttitudeTowardCandidateOrAssociation
        ]
  | _, _ => .unresolved

theorem article56_television_airtime_four_prohibitions_are_independent :
    article56TelevisionAirtimeAssessment (some true) (some true)
      (some false) (some false) (some false) (some false) = .satisfied ∧
    article56TelevisionAirtimeAssessment (some true) (some true)
      (some true) (some false) (some false) (some false) = .violated ∧
    article56TelevisionAirtimeAssessment (some true) (some false)
      none none none none = .notApplicable := by
  decide

/-! Paragraph 6: where media publish material capable of harming a
candidate's or association's protected reputation, the subject must have a
free right of reply before the end of the campaign period. Broadcast replies
use the same time of day and no less airtime than the original, with a
two-minute minimum. Print replies use the same font and page position and
are not shorter. The statutory exception for candidate/association
campaign materials in allocated airtime or print space is modelled. -/

inductive Article56MediaChannel where
  | broadcast
  | printPublication
  deriving BEq, DecidableEq, Repr

structure Article56RightOfReplyCase where
  damagingMediaPublicationOccurred : Option Bool
  publicationFallsWithinAgitationPeriod : Option Bool
  publicationIsStatutorilyExceptedCampaignMaterial : Option Bool
  rightOfReplyProvidedFreeOfCharge : Option Bool
  opportunityProvidedBeforeEndOfAgitationPeriod : Option Bool
  channel : Article56MediaChannel
  broadcastAtSameTimeOfDay : Option Bool
  replyBroadcastMinutes : Option Nat
  originalBroadcastMinutes : Nat
  printUsesSameFont : Option Bool
  printUsesSamePagePosition : Option Bool
  printLengthAtLeastOriginal : Option Bool
  deriving Repr

def article56BroadcastReplyDurationSufficient
    (replyMinutes originalMinutes : Nat) : Bool :=
  decide (replyMinutes ≥ originalMinutes ∧ replyMinutes ≥ 2)

def article56RightOfReplyAssessment
    (facts : Article56RightOfReplyCase) : Assessment :=
  match facts.damagingMediaPublicationOccurred,
        facts.publicationFallsWithinAgitationPeriod,
        facts.publicationIsStatutorilyExceptedCampaignMaterial with
  | some false, _, _ => .notApplicable
  | _, some false, _ => .notApplicable
  | some true, some true, some true => .notApplicable
  | some true, some true, some false =>
      allRequired
        [ facts.rightOfReplyProvidedFreeOfCharge
        , facts.opportunityProvidedBeforeEndOfAgitationPeriod
        , match facts.channel with
          | .broadcast =>
              allRequired
                [ facts.broadcastAtSameTimeOfDay
                , facts.replyBroadcastMinutes.map
                    (fun minutes => article56BroadcastReplyDurationSufficient
                      minutes facts.originalBroadcastMinutes)
                ]
          | .printPublication =>
              allRequired
                [ facts.printUsesSameFont
                , facts.printUsesSamePagePosition
                , facts.printLengthAtLeastOriginal
                ]
        ]
  | _, _, _ => .unresolved

theorem article56_right_of_reply_has_broadcast_minimum_and_exception :
    article56BroadcastReplyDurationSufficient 2 1 = true ∧
    article56BroadcastReplyDurationSufficient 1 1 = false ∧
    article56RightOfReplyAssessment
      { damagingMediaPublicationOccurred := some true
        publicationFallsWithinAgitationPeriod := some true
        publicationIsStatutorilyExceptedCampaignMaterial := some false
        rightOfReplyProvidedFreeOfCharge := some true
        opportunityProvidedBeforeEndOfAgitationPeriod := some true
        channel := .broadcast
        broadcastAtSameTimeOfDay := some true
        replyBroadcastMinutes := some 2
        originalBroadcastMinutes := 2
        printUsesSameFont := none
        printUsesSamePagePosition := none
        printLengthAtLeastOriginal := none } = .satisfied ∧
    article56RightOfReplyAssessment
      { damagingMediaPublicationOccurred := some true
        publicationFallsWithinAgitationPeriod := some true
        publicationIsStatutorilyExceptedCampaignMaterial := some false
        rightOfReplyProvidedFreeOfCharge := some true
        opportunityProvidedBeforeEndOfAgitationPeriod := some true
        channel := .printPublication
        broadcastAtSameTimeOfDay := none
        replyBroadcastMinutes := none
        originalBroadcastMinutes := 0
        printUsesSameFont := some true
        printUsesSamePagePosition := some true
        printLengthAtLeastOriginal := some false } = .violated ∧
    article56RightOfReplyAssessment
      { damagingMediaPublicationOccurred := some true
        publicationFallsWithinAgitationPeriod := some true
        publicationIsStatutorilyExceptedCampaignMaterial := some true
        rightOfReplyProvidedFreeOfCharge := none
        opportunityProvidedBeforeEndOfAgitationPeriod := none
        channel := .broadcast
        broadcastAtSameTimeOfDay := none
        replyBroadcastMinutes := none
        originalBroadcastMinutes := 0
        printUsesSameFont := none
        printUsesSamePagePosition := none
        printLengthAtLeastOriginal := none } = .notApplicable := by
  decide

/-! Paragraph 7: commissions control the statutory procedure and take
measures to remove established violations. -/

def article56CommissionControlAssessment
    (commissionHasControlCompetence : Option Bool)
    (campaignConductWithinJurisdiction : Option Bool)
    (complianceControlPerformed : Option Bool)
    (establishedViolationsAddressed : Option Bool) : Assessment :=
  match commissionHasControlCompetence, campaignConductWithinJurisdiction with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ complianceControlPerformed
        , establishedViolationsAddressed
        ]
  | _, _ => .unresolved

/-! Paragraph 8: a qualifying report of counterfeit or unlawful campaign
material, or a media organisation's breach, triggers a commission's duty
to apply to the competent authorities/court for suppression and seizure. -/

def article56CommissionReferralAssessment
    (qualifyingIllegalMaterialOrMediaViolationEstablished : Option Bool)
    (commissionAppliedToCompetentAuthorities : Option Bool)
    (requestSeeksSuppressionOrSeizure : Option Bool) : Assessment :=
  match qualifyingIllegalMaterialOrMediaViolationEstablished with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ commissionAppliedToCompetentAuthorities
        , requestSeeksSuppressionOrSeizure
        ]
  | none => .unresolved

/-! Paragraph 9: law-enforcement and other competent bodies must suppress
unlawful campaigning, prevent and seize counterfeit/illegal materials,
identify manufacturers and the payment source, and promptly inform the
commission. -/

def article56CompetentAuthorityResponseAssessment
    (unlawfulCampaignActivityEstablished : Option Bool)
    (suppressionMeasuresTaken : Option Bool)
    (preventionOrSeizureMeasuresTaken : Option Bool)
    (manufacturerIdentified : Option Bool)
    (paymentSourceIdentified : Option Bool)
    (commissionPromptlyInformed : Option Bool) : Assessment :=
  match unlawfulCampaignActivityEstablished with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ suppressionMeasuresTaken
        , preventionOrSeizureMeasuresTaken
        , manufacturerIdentified
        , paymentSourceIdentified
        , commissionPromptlyInformed
        ]
  | none => .unresolved

theorem article56_commission_and_authority_response_are_triggered_duties :
    article56CommissionReferralAssessment (some true) (some true) (some true) = .satisfied ∧
    article56CommissionReferralAssessment (some true) (some false) (some true) = .violated ∧
    article56CommissionReferralAssessment (some false) none none = .notApplicable ∧
    article56CompetentAuthorityResponseAssessment (some true) (some true) (some true)
      (some true) (some true) (some true) = .satisfied ∧
    article56CompetentAuthorityResponseAssessment (some true) (some true) (some true)
      (some true) none (some true) = .unresolved := by
  decide

end RFElectionLaw.Article56Semantics
