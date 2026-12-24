import RFElectionLaw.Article63
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 63 of Federal Law No. 67-FZ.

The model covers ballot entitlement and production, anti-counterfeit paper,
ballot form/content and candidate/list/referendum entries, language, printing
and commission transfer acts, delivery quantities and deadlines, safeguards
for observers, signatures/stamps, post-print corrections, exceptional
precinct printing, unused-ballot cancellation and electronic ballots.

Temporal inputs are explicit:
* the 15 May 2024 amendment condition (appointment after 15 May 2024);
* the 2 May 2026 amendment condition for the amended Article 63 transfer
  rules (appointment after 2 May 2026).

Text cross-check: ConsultantPlus, Federal Law No. 67-FZ, edition dated
26 July 2026, Article 63:
https://www.consultant.ru/document/cons_doc_LAW_37119/0f580d48db85266b8d762d3c6124ba0d7157907d/

The consolidated repository source remains a user-supplied HTTP copy without
TLS authentication. Printing orders, quantities, ballot samples, transfer
acts, voter lists, candidate facts and commission decisions are external
evidence. Unknown facts remain unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article63Semantics

open RFElectionLaw.Article19Semantics

def article63SemanticProvisionIds : List String :=
  [
    "article-63/paragraph-1",
    "article-63/paragraph-2",
    "article-63/paragraph-2.1",
    "article-63/paragraph-3",
    "article-63/paragraph-3.1",
    "article-63/paragraph-4",
    "article-63/paragraph-5",
    "article-63/paragraph-5.a",
    "article-63/paragraph-5.b",
    "article-63/paragraph-5.v",
    "article-63/paragraph-5.g",
    "article-63/paragraph-5.d",
    "article-63/paragraph-5.e",
    "article-63/paragraph-5.zh",
    "article-63/paragraph-5.z",
    "article-63/paragraph-5.legacy-1",
    "article-63/paragraph-5.legacy-2",
    "article-63/paragraph-5.1",
    "article-63/paragraph-5.2",
    "article-63/paragraph-5.3",
    "article-63/paragraph-6",
    "article-63/paragraph-6.1",
    "article-63/paragraph-7",
    "article-63/paragraph-7.1",
    "article-63/paragraph-8",
    "article-63/paragraph-8.1",
    "article-63/paragraph-9",
    "article-63/paragraph-10",
    "article-63/paragraph-11",
    "article-63/paragraph-12",
    "article-63/paragraph-13",
    "article-63/paragraph-14",
    "article-63/paragraph-15",
    "article-63/paragraph-16",
    "article-63/paragraph-17",
    "article-63/paragraph-18",
    "article-63/paragraph-19",
    "article-63/paragraph-20",
    "article-63/paragraph-21"
  ]

theorem article63_semantic_inventory_matches_structural_coverage :
    article63SemanticProvisionIds = RFElectionLaw.article63Coverage.expectedProvisionIds := by
  decide

theorem article63_structural_coverage_is_valid :
    RFElectionLaw.article63Coverage.valid = true := by
  decide

/-- A conditional requirement is discharged only when its trigger is known
not to apply; missing trigger evidence remains unresolved. -/
def article63ConditionalRequirement
    (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

def article63Version99Applies (appointmentAfter15May2024 : Bool) : Bool :=
  appointmentAfter15May2024

def article63Version130Applies (appointmentAfter2May2026 : Bool) : Bool :=
  appointmentAfter2May2026

/-! Paragraph 1: the voter or referendum participant receives a ballot
for participation in the relevant voting. -/

def article63BallotEntitlementAssessment
    (personIsVoterOrReferendumParticipant : Option Bool)
    (ballotProvidedForVoting : Option Bool)
    (exactlyOneBallotProvided : Option Bool) : Assessment :=
  match personIsVoterOrReferendumParticipant with
  | some false => .notApplicable
  | some true => allRequired [ballotProvidedForVoting, exactlyOneBallotProvided]
  | none => .unresolved

theorem article63_one_ballot_per_eligible_person_is_checked :
    article63BallotEntitlementAssessment (some true) (some true) (some true) = .satisfied ∧
    article63BallotEntitlementAssessment (some true) (some true) (some false) = .violated ∧
    article63BallotEntitlementAssessment (some false) none none = .notApplicable := by
  decide

/-! Paragraph 2: ballots are printed only on a commission order, are not
individually numbered, and the print run may exceed the registered-voter
count by no more than 1.5 percent. Cross multiplication avoids rounding. -/

def article63ManufacturedQuantityWithinOnePointFivePercent
    (manufactured registeredVoters : Nat) : Bool :=
  decide (manufactured * 200 ≤ registeredVoters * 203)

structure Article63ManufacturingCase where
  commissionPrintingOrderExists : Option Bool
  ballotsIndividuallyNumbered : Option Bool
  manufacturedBallotCount : Nat
  registeredVoterCount : Nat
  deriving Repr

def article63ManufacturingAssessment
    (facts : Article63ManufacturingCase) : Assessment :=
  allRequired
    [ facts.commissionPrintingOrderExists
    , negateFact facts.ballotsIndividuallyNumbered
    , some (article63ManufacturedQuantityWithinOnePointFivePercent
        facts.manufacturedBallotCount facts.registeredVoterCount)
    ]

theorem article63_manufacturing_ceiling_is_exact :
    article63ManufacturedQuantityWithinOnePointFivePercent 1015 1000 = true ∧
    article63ManufacturedQuantityWithinOnePointFivePercent 1016 1000 = false ∧
    article63ManufacturingAssessment
      { commissionPrintingOrderExists := some true
        ballotsIndividuallyNumbered := some false
        manufacturedBallotCount := 1015
        registeredVoterCount := 1000 } = .satisfied ∧
    article63ManufacturingAssessment
      { commissionPrintingOrderExists := some true
        ballotsIndividuallyNumbered := some true
        manufacturedBallotCount := 1000
        registeredVoterCount := 1000 } = .violated := by
  decide

/-! Paragraph 2.1: on a commission decision, tactile templates (including
Braille) are manufactured for voters with visual impairments and polling
stations are designated by the competent organising commission. This is
a commission power, not an unconditional requirement to manufacture a
template at every station. -/

structure Article63AccessibleTemplateCase where
  commissionDecidedToMakeTemplates : Option Bool
  templatesManufactured : Option Bool
  templatesAllowIndependentBallotCompletion : Option Bool
  brailleOrOtherSuitableTactileFormatUsed : Option Bool
  stationsDesignatedByOrganisingCommission : Option Bool
  deriving Repr

def article63AccessibleTemplateAssessment
    (facts : Article63AccessibleTemplateCase) : Assessment :=
  match facts.commissionDecidedToMakeTemplates with
  | some false => .satisfied
  | some true =>
      allRequired
        [ facts.templatesManufactured
        , facts.templatesAllowIndependentBallotCompletion
        , facts.brailleOrOtherSuitableTactileFormatUsed
        , facts.stationsDesignatedByOrganisingCommission
        ]
  | none => .unresolved

/-! Paragraph 3: federal and regional state-government elections use
anti-counterfeit paper or a special mark. If a special mark is used, its
manufacture/use and inter-commission transfer procedure must be approved
at least 60 days before voting. -/

def article63SpecialMarkProcedureDeadlineMet (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ 60)

def article63AntiCounterfeitPaperRequirement
    (federalOrRegionalStateElection : Option Bool)
    (antiCounterfeitPaperUsed : Option Bool)
    (specialMarkUsed : Option Bool)
    (specialMarkProcedureApproved : Option Bool) : Option Bool :=
  match federalOrRegionalStateElection with
  | some false => some true
  | some true =>
      andFact
        (orFact antiCounterfeitPaperUsed specialMarkUsed)
        (article63ConditionalRequirement specialMarkUsed specialMarkProcedureApproved)
  | none => none

structure Article63Paragraph3Case where
  federalOrRegionalStateElection : Option Bool
  antiCounterfeitPaperUsed : Option Bool
  specialMarkUsed : Option Bool
  specialMarkProcedureApprovedDaysBeforeVoting : Option Nat
  deriving Repr

def article63Paragraph3Assessment
    (facts : Article63Paragraph3Case) : Assessment :=
  assessmentOf
    (article63AntiCounterfeitPaperRequirement
      facts.federalOrRegionalStateElection
      facts.antiCounterfeitPaperUsed
      facts.specialMarkUsed
      (facts.specialMarkProcedureApprovedDaysBeforeVoting.map
        article63SpecialMarkProcedureDeadlineMet))

theorem article63_special_mark_procedure_deadline_is_sixty_days :
    article63SpecialMarkProcedureDeadlineMet 60 = true ∧
    article63SpecialMarkProcedureDeadlineMet 59 = false ∧
    article63Paragraph3Assessment
      { federalOrRegionalStateElection := some true
        antiCounterfeitPaperUsed := some false
        specialMarkUsed := some true
        specialMarkProcedureApprovedDaysBeforeVoting := some 60 } = .satisfied ∧
    article63Paragraph3Assessment
      { federalOrRegionalStateElection := some true
        antiCounterfeitPaperUsed := some false
        specialMarkUsed := some true
        specialMarkProcedureApprovedDaysBeforeVoting := some 59 } = .violated := by
  decide

/-! Paragraph 3.1: municipal elections use the prescribed anti-counterfeit
paper, except for elections to a municipal representative body held in
districts with at most 5,000 electors. -/

structure Article63MunicipalSecurityPaperCase where
  municipalElection : Option Bool
  representativeBodyElectionByDistricts : Option Bool
  electorsInRelevantDistrict : Option Nat
  prescribedSecurityPaperUsed : Option Bool
  deriving Repr

def article63MunicipalSecurityPaperAssessment
    (facts : Article63MunicipalSecurityPaperCase) : Assessment :=
  match facts.municipalElection, facts.representativeBodyElectionByDistricts,
        facts.electorsInRelevantDistrict with
  | some false, _, _ => .notApplicable
  | some true, some true, some electors =>
      if electors ≤ 5000 then .notApplicable
      else assessmentOf facts.prescribedSecurityPaperUsed
  | some true, some false, _ => assessmentOf facts.prescribedSecurityPaperUsed
  | _, _, _ => .unresolved

theorem article63_municipal_security_paper_exception_is_limited_to_five_thousand :
    article63MunicipalSecurityPaperAssessment
      { municipalElection := some true
        representativeBodyElectionByDistricts := some true
        electorsInRelevantDistrict := some 5000
        prescribedSecurityPaperUsed := some false } = .notApplicable ∧
    article63MunicipalSecurityPaperAssessment
      { municipalElection := some true
        representativeBodyElectionByDistricts := some true
        electorsInRelevantDistrict := some 5001
        prescribedSecurityPaperUsed := some false } = .violated ∧
    article63MunicipalSecurityPaperAssessment
      { municipalElection := some true
        representativeBodyElectionByDistricts := some false
        electorsInRelevantDistrict := some 5000
        prescribedSecurityPaperUsed := some true } = .satisfied := by
  decide

/-! Paragraph 4: form, text, print run and production-control procedure
are approved no later than 20 days before voting. Text ordinarily occupies
one side. Repeat-vote ballots are approved together with the repeat-vote
decision. Where transparent boxes are used, the form must preserve secrecy,
unless the organising commission has decided to use envelopes. -/

def article63BallotApprovalDeadlineMet (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ 20)

structure Article63BallotFormCase where
  repeatedVoting : Option Bool
  daysBeforeVotingWhenApproved : Option Nat
  approvedTogetherWithRepeatVotingDecision : Option Bool
  formTextAndPrintRunApproved : Option Bool
  productionControlProcedureApproved : Option Bool
  ballotTextPrintedOnOneSide : Option Bool
  bookletFormatUsed : Option Bool
  federalLawAllowsBookletFormat : Option Bool
  transparentBallotBoxesUsed : Option Bool
  formProtectsSecretOfVoting : Option Bool
  envelopesApprovedForSecrecy : Option Bool
  deriving Repr

def article63BallotFormAssessment
    (facts : Article63BallotFormCase) : Assessment :=
  allRequired
    [ article63ConditionalRequirement facts.repeatedVoting
        facts.approvedTogetherWithRepeatVotingDecision
    , if facts.repeatedVoting == some true then some true
      else facts.daysBeforeVotingWhenApproved.map article63BallotApprovalDeadlineMet
    , facts.formTextAndPrintRunApproved
    , facts.productionControlProcedureApproved
    , article63ConditionalRequirement facts.bookletFormatUsed
        facts.federalLawAllowsBookletFormat
    , if facts.bookletFormatUsed == some true then some true
      else facts.ballotTextPrintedOnOneSide
    , article63ConditionalRequirement facts.transparentBallotBoxesUsed
        (orFact facts.formProtectsSecretOfVoting facts.envelopesApprovedForSecrecy)
    ]

theorem article63_ballot_approval_deadline_is_twenty_days :
    article63BallotApprovalDeadlineMet 20 = true ∧
    article63BallotApprovalDeadlineMet 19 = false ∧
    article63BallotFormAssessment
      { repeatedVoting := some false
        daysBeforeVotingWhenApproved := some 20
        approvedTogetherWithRepeatVotingDecision := none
        formTextAndPrintRunApproved := some true
        productionControlProcedureApproved := some true
        ballotTextPrintedOnOneSide := some true
        bookletFormatUsed := some false
        federalLawAllowsBookletFormat := none
        transparentBallotBoxesUsed := some true
        formProtectsSecretOfVoting := some false
        envelopesApprovedForSecrecy := some true } = .satisfied ∧
    article63BallotFormAssessment
      { repeatedVoting := some false
        daysBeforeVotingWhenApproved := some 19
        approvedTogetherWithRepeatVotingDecision := none
        formTextAndPrintRunApproved := some true
        productionControlProcedureApproved := some true
        ballotTextPrintedOnOneSide := some true
        bookletFormatUsed := some false
        federalLawAllowsBookletFormat := none
        transparentBallotBoxesUsed := some false
        formProtectsSecretOfVoting := none
        envelopesApprovedForSecrecy := none } = .violated := by
  decide

/-! Paragraphs 5 and 5(a)–(zh): candidate names appear alphabetically and
the entry contains the statutory data. Conditional disclosures include
former names, non-permanent deputy status, nominating association and
self-nomination. The Article 63 structural inventory retains repealed
subparagraphs z and historical fragments, which have no active rule here. -/

structure Article63CandidateEntryCase where
  candidateIsOnBallot : Option Bool
  candidatesListedAlphabetically : Option Bool
  fullNamePresent : Option Bool
  fullNamesCoincideWithAnotherCandidate : Option Bool
  olderCandidateListedFirstWhenNamesCoincide : Option Bool
  changedNameDuringCampaignOrPriorYear : Option Bool
  formerNamePresentWhenRequired : Option Bool
  birthYearPresent : Option Bool
  residenceLocalityPresent : Option Bool
  workplacePositionOrOccupationPresent : Option Bool
  isNonPermanentDeputy : Option Bool
  deputyRepresentativeBodyNamed : Option Bool
  nominatedByElectoralAssociation : Option Bool
  associationNominationLabelAndNamePresent : Option Bool
  selfNominated : Option Bool
  selfNominationLabelPresent : Option Bool
  deriving Repr

def article63CandidateEntryAssessment
    (facts : Article63CandidateEntryCase) : Assessment :=
  match facts.candidateIsOnBallot with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.candidatesListedAlphabetically
        , facts.fullNamePresent
        , article63ConditionalRequirement facts.fullNamesCoincideWithAnotherCandidate
            facts.olderCandidateListedFirstWhenNamesCoincide
        , article63ConditionalRequirement facts.changedNameDuringCampaignOrPriorYear
            facts.formerNamePresentWhenRequired
        , facts.birthYearPresent
        , facts.residenceLocalityPresent
        , facts.workplacePositionOrOccupationPresent
        , article63ConditionalRequirement facts.isNonPermanentDeputy
            facts.deputyRepresentativeBodyNamed
        , article63ConditionalRequirement facts.nominatedByElectoralAssociation
            facts.associationNominationLabelAndNamePresent
        , article63ConditionalRequirement facts.selfNominated
            facts.selfNominationLabelPresent
        ]
  | none => .unresolved

/-! Paragraph 5.1: for a directly nominated candidate who voluntarily
stated party/association affiliation in the consent-to-run statement,
the ballot shows the association name and the candidate's status in it. -/

def article63DirectCandidateAffiliationAssessment
    (directlyNominatedCandidate : Option Bool)
    (affiliationStatedInConsentStatement : Option Bool)
    (associationNameAndCandidateStatusShown : Option Bool) : Assessment :=
  match directlyNominatedCandidate with
  | some false => .notApplicable
  | some true =>
      assessmentOf
        (article63ConditionalRequirement affiliationStatedInConsentStatement
          associationNameAndCandidateStatusShown)
  | none => .unresolved

/-! Paragraph 5.3: where more than ten registered candidates are on the
ballot, the organising commission may, with CEC agreement, move some or
all work/position, non-permanent deputy and 5.1 affiliation details to a
special information sheet placed in a booth and/or on the information stand. -/

def article63CandidateInfoSheetPermitted
    (registeredCandidateCount : Nat)
    (commissionDecidedToMoveInformation : Option Bool)
    (cecAgreementObtained : Option Bool)
    (specialInformationMaterialPrepared : Option Bool)
    (materialPlacedInBoothOrOnStand : Option Bool) : Assessment :=
  if registeredCandidateCount ≤ 10 then .notApplicable
  else
    match commissionDecidedToMoveInformation with
    | some false => .satisfied
    | some true =>
        allRequired
          [ cecAgreementObtained
          , specialInformationMaterialPrepared
          , materialPlacedInBoothOrOnStand
          ]
    | none => .unresolved

/-! Paragraph 6: list ballots show association names in equal type and by
lot, the first three candidates (or all one/two candidates in a short list),
and a one-colour emblem if supplied. -/

structure Article63CandidateListEntryCase where
  listIsOnBallot : Option Bool
  namesPlacedByLottery : Option Bool
  associationNamesUseEqualFont : Option Bool
  associationNamePresent : Option Bool
  topThreeOrAllShortListCandidateNamesPresent : Option Bool
  emblemSubmittedToCommission : Option Bool
  submittedEmblemShownInOneColour : Option Bool
  deriving Repr

def article63CandidateListEntryAssessment
    (facts : Article63CandidateListEntryCase) : Assessment :=
  match facts.listIsOnBallot with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.namesPlacedByLottery
        , facts.associationNamesUseEqualFont
        , facts.associationNamePresent
        , facts.topThreeOrAllShortListCandidateNamesPresent
        , article63ConditionalRequirement facts.emblemSubmittedToCommission
            facts.submittedEmblemShownInOneColour
        ]
  | none => .unresolved

/-! Paragraph 6.1: if more than ten lists are on the ballot, the organising
commission may move candidate names to a special information item, with CEC
agreement and placement in a booth and/or on the information stand. -/

def article63ListInfoSheetPermitted
    (registeredListCount : Nat)
    (commissionDecidedToMoveCandidateNames : Option Bool)
    (cecAgreementObtained : Option Bool)
    (specialInformationMaterialPrepared : Option Bool)
    (materialPlacedInBoothOrOnStand : Option Bool) : Assessment :=
  if registeredListCount ≤ 10 then .notApplicable
  else
    match commissionDecidedToMoveCandidateNames with
    | some false => .satisfied
    | some true =>
        allRequired
          [ cecAgreementObtained
          , specialInformationMaterialPrepared
          , materialPlacedInBoothOrOnStand
          ]
    | none => .unresolved

/-! Paragraph 7: where a registered candidate on the ballot has or had a
conviction, the ballot carries the legally required conviction information. -/

def article63ConvictionDisclosureAssessment
    (candidateOnBallot : Option Bool)
    (candidateHadOrHasConviction : Option Bool)
    (convictionInformationShown : Option Bool) : Assessment :=
  match candidateOnBallot with
  | some false => .notApplicable
  | some true =>
      assessmentOf
        (article63ConditionalRequirement candidateHadOrHasConviction
          convictionInformationShown)
  | none => .unresolved

/-! Paragraph 7.1: the ballot identifies a foreign-agent-affiliated
candidate. If that candidate appears in a list but is not individually
shown in the ballot under paragraph 6, the list entry carries the marker. -/

def article63ForeignAgentBallotMarkingAssessment
    (candidateOrListOnBallot : Option Bool)
    (candidateAffiliatedWithForeignAgent : Option Bool)
    (candidateShownIndividually : Option Bool)
    (individualCandidateAffiliationMarkPresent : Option Bool)
    (listContainsAffiliatedCandidateNotIndividuallyShown : Option Bool)
    (listLevelAffiliationMarkPresent : Option Bool) : Assessment :=
  match candidateOrListOnBallot with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ article63ConditionalRequirement candidateAffiliatedWithForeignAgent
            (article63ConditionalRequirement candidateShownIndividually
              individualCandidateAffiliationMarkPresent)
        , article63ConditionalRequirement
            listContainsAffiliatedCandidateNotIndividuallyShown
            listLevelAffiliationMarkPresent
        ]
  | none => .unresolved

/-! Paragraph 8: empty response squares accompany the candidate/list
entries. The local-government "against all" line is included unless a
regional law provides that it is omitted. -/

structure Article63ResponseSquaresCase where
  candidateOrAssociationEntriesOnBallot : Option Bool
  emptySquareBesideEachEntry : Option Bool
  municipalElection : Option Bool
  regionalLawOmitsAgainstAllLine : Option Bool
  againstAllLineAndSquarePresent : Option Bool
  deriving Repr

def article63ResponseSquaresAssessment
    (facts : Article63ResponseSquaresCase) : Assessment :=
  allRequired
    [ article63ConditionalRequirement facts.candidateOrAssociationEntriesOnBallot
        facts.emptySquareBesideEachEntry
    , article63ConditionalRequirement facts.municipalElection
        (article63ConditionalRequirement
          (negateFact facts.regionalLawOmitsAgainstAllLine)
          facts.againstAllLineAndSquarePresent)
    ]

/-! Paragraph 8.1: where the statutory single-candidate procedure applies,
the ballot has "For" and "Against" options, each with a response square. -/

def article63SingleCandidateBallotAssessment
    (singleCandidateVoteUnderArticle38Paragraph35 : Option Bool)
    (forAndAgainstOptionsShown : Option Bool)
    (separateEmptySquaresShown : Option Bool) : Assessment :=
  match singleCandidateVoteUnderArticle38Paragraph35 with
  | some false => .notApplicable
  | some true => allRequired [forAndAgainstOptionsShown, separateEmptySquaresShown]
  | none => .unresolved

/-! Paragraph 9: a referendum ballot reproduces the question and its
permitted response options; a draft normative act is reproduced in full
or identified by its official title. -/

structure Article63ReferendumBallotCase where
  referendumHeld : Option Bool
  referendumQuestionTextPresent : Option Bool
  yesNoOrForAgainstOptionsPresent : Option Bool
  emptySquaresBesideOptions : Option Bool
  normativeActDraftSubmitted : Option Bool
  fullDraftTextOrOfficialTitlePresent : Option Bool
  deriving Repr

def article63ReferendumBallotAssessment
    (facts : Article63ReferendumBallotCase) : Assessment :=
  match facts.referendumHeld with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.referendumQuestionTextPresent
        , facts.yesNoOrForAgainstOptionsPresent
        , facts.emptySquaresBesideOptions
        , article63ConditionalRequirement facts.normativeActDraftSubmitted
            facts.fullDraftTextOrOfficialTitlePresent
        ]
  | none => .unresolved

/-! Paragraph 10: Russian is mandatory in every ballot. A second language
or additional languages may be used on a commission decision; where more
than one language is used, each ballot still contains Russian text. -/

structure Article63BallotLanguageCase where
  russianTextPresent : Option Bool
  otherLanguageUsed : Option Bool
  commissionDecidedToUseOtherLanguage : Option Bool
  russianTextPresentInEveryMultilingualBallot : Option Bool
  deriving Repr

def article63BallotLanguageAssessment
    (facts : Article63BallotLanguageCase) : Assessment :=
  allRequired
    [ facts.russianTextPresent
    , article63ConditionalRequirement facts.otherLanguageUsed
        facts.commissionDecidedToUseOtherLanguage
    , article63ConditionalRequirement facts.otherLanguageUsed
        facts.russianTextPresentInEveryMultilingualBallot
    ]

/-! Paragraph 11: the printing organisation transfers the ordered quantity
to decisive-vote commission members under a dated/timed/counting act and
destroys surplus ballots under a separate act. The purchasing commission
sets transfer/destruction place and time at least two days beforehand. -/

def article63PrintingTransferDecisionDeadlineMet (daysBeforeReceipt : Nat) : Bool :=
  decide (daysBeforeReceipt ≥ 2)

/-- The statute grants the listed persons a right to sign the transfer and
surplus-destruction acts; it does not require each of them to exercise it. -/
def article63PersonMaySignPrintingTransferAct
    (personIsCommissionMember : Bool)
    (personIsIndividualCandidateOnBallotOrRepresentative : Bool)
    (personRepresentsAssociationNamedOnBallot : Bool)
    (personRepresentsReferendumGroup : Bool) : Bool :=
  personIsCommissionMember ||
  personIsIndividualCandidateOnBallotOrRepresentative ||
  personRepresentsAssociationNamedOnBallot ||
  personRepresentsReferendumGroup

theorem article63_printing_transfer_act_signing_is_a_right :
    article63PersonMaySignPrintingTransferAct true false false false = true ∧
    article63PersonMaySignPrintingTransferAct false true false false = true ∧
    article63PersonMaySignPrintingTransferAct false false false false = false := by
  decide

structure Article63PrintingOrganisationTransferCase where
  transferToDecisiveVoteCommissionMembers : Option Bool
  transferActExists : Option Bool
  transferActDateTimeAndQuantityPresent : Option Bool
  quantityMatchesContract : Option Bool
  surplusBallotsExist : Option Bool
  surplusBallotsDestroyedByPrinter : Option Bool
  surplusDestructionActExists : Option Bool
  placeAndTimeDecisionMade : Option Bool
  daysBeforeReceiptWhenDecisionMade : Option Nat
  deriving Repr

def article63PrintingOrganisationTransferAssessment
    (facts : Article63PrintingOrganisationTransferCase) : Assessment :=
  allRequired
    [ facts.transferToDecisiveVoteCommissionMembers
    , facts.transferActExists
    , facts.transferActDateTimeAndQuantityPresent
    , facts.quantityMatchesContract
    , article63ConditionalRequirement facts.surplusBallotsExist
        (andFact facts.surplusBallotsDestroyedByPrinter facts.surplusDestructionActExists)
    , facts.placeAndTimeDecisionMade
    , facts.daysBeforeReceiptWhenDecisionMade.map
        article63PrintingTransferDecisionDeadlineMet
    ]

theorem article63_printing_transfer_decision_has_two_day_deadline :
    article63PrintingTransferDecisionDeadlineMet 2 = true ∧
    article63PrintingTransferDecisionDeadlineMet 1 = false := by
  decide

/-! Paragraph 12: the purchasing commission distributes ballots down the
commission hierarchy under the organising commission's schedule, based on
its distribution decision, with a two-copy act stating date, time and count. -/

structure Article63InterCommissionTransferCase where
  distributionDecisionExists : Option Bool
  followsOrganisingCommissionSchedule : Option Bool
  ballotsTransferredToImmediateLowerCommissions : Option Bool
  actPreparedInTwoCopies : Option Bool
  actDateTimeAndQuantityPresent : Option Bool
  deriving Repr

def article63InterCommissionTransferAssessment
    (facts : Article63InterCommissionTransferCase) : Assessment :=
  allRequired
    [ facts.distributionDecisionExists
    , facts.followsOrganisingCommissionSchedule
    , facts.ballotsTransferredToImmediateLowerCommissions
    , facts.actPreparedInTwoCopies
    , facts.actDateTimeAndQuantityPresent
    ]

/-! Paragraph 13: delivery to precinct commissions occurs no later than
the day before the first voting day. The normal upper tolerance is 0.5
percent but never less than two ballots; delivery must also be at least
70 percent of the current voter-list count. DEG quantities are fixed by
the organising commission. Specific commission-approved increases are
modelled as a separate exception, not silently folded into the ordinary cap. -/

def article63PrecinctTransferDeadlineMet (daysBeforeFirstVotingDay : Nat) : Bool :=
  decide (daysBeforeFirstVotingDay ≥ 1)

def article63PrecinctTransferUpperLimitMet
    (transferred registeredVoters : Nat) : Bool :=
  if transferred ≤ registeredVoters then true
  else
    let excess := transferred - registeredVoters
    decide (excess ≤ 2 ∨ excess * 200 ≤ registeredVoters)

def article63PrecinctTransferLowerLimitMet
    (transferred voterListCountAtTransfer : Nat) : Bool :=
  decide (transferred * 100 ≥ voterListCountAtTransfer * 70)

def article63PrecinctTransferSpecialIncreaseApplies
    (manyLocationBasedOrShiftWorkerVotersExpected : Option Bool)
    (precinctHasFewerThan500ElectorsAndUsesBallotProcessingComplex : Option Bool)
    (commissionApprovedIncrease : Option Bool) : Option Bool :=
  match orFact manyLocationBasedOrShiftWorkerVotersExpected
      precinctHasFewerThan500ElectorsAndUsesBallotProcessingComplex with
  | some false => some false
  | some true => commissionApprovedIncrease
  | none => none

structure Article63PrecinctTransferCase where
  daysBeforeFirstVotingDay : Option Nat
  remoteElectronicVoting : Option Bool
  quantityDeterminedByOrganisingCommissionForDeg : Option Bool
  transferredBallots : Nat
  registeredVoterCount : Nat
  voterListCountAtTransfer : Nat
  manyLocationBasedOrShiftWorkerVotersExpected : Option Bool
  precinctHasFewerThan500ElectorsAndUsesBallotProcessingComplex : Option Bool
  commissionApprovedIncrease : Option Bool
  individualCountPerformed : Option Bool
  defectiveBallotsIdentified : Option Bool
  defectiveBallotsDestroyed : Option Bool
  defectiveBallotDestructionActExists : Option Bool
  deriving Repr

def article63PrecinctTransferQuantityAssessment
    (facts : Article63PrecinctTransferCase) : Assessment :=
  match facts.remoteElectronicVoting with
  | some true =>
      assessmentOf facts.quantityDeterminedByOrganisingCommissionForDeg
  | some false =>
      match article63PrecinctTransferSpecialIncreaseApplies
          facts.manyLocationBasedOrShiftWorkerVotersExpected
          facts.precinctHasFewerThan500ElectorsAndUsesBallotProcessingComplex
          facts.commissionApprovedIncrease with
      | some true =>
          assessmentOf
            (some (article63PrecinctTransferLowerLimitMet facts.transferredBallots
              facts.voterListCountAtTransfer))
      | some false =>
          allRequired
            [ some (article63PrecinctTransferUpperLimitMet facts.transferredBallots
                facts.registeredVoterCount)
            , some (article63PrecinctTransferLowerLimitMet facts.transferredBallots
                facts.voterListCountAtTransfer)
            ]
      | none => .unresolved
  | none => .unresolved

def article63PrecinctTransferAssessment
    (facts : Article63PrecinctTransferCase) : Assessment :=
  allRequired
    [ facts.daysBeforeFirstVotingDay.map article63PrecinctTransferDeadlineMet
    , assessmentAsRequiredFact (article63PrecinctTransferQuantityAssessment facts)
    , facts.individualCountPerformed
    , article63ConditionalRequirement facts.defectiveBallotsIdentified
        (andFact facts.defectiveBallotsDestroyed facts.defectiveBallotDestructionActExists)
    ]

theorem article63_precinct_transfer_quantity_boundaries_are_exact :
    article63PrecinctTransferDeadlineMet 1 = true ∧
    article63PrecinctTransferDeadlineMet 0 = false ∧
    article63PrecinctTransferUpperLimitMet 1002 1000 = true ∧
    article63PrecinctTransferUpperLimitMet 1003 1000 = false ∧
    article63PrecinctTransferUpperLimitMet 1005 1000 = true ∧
    article63PrecinctTransferUpperLimitMet 1006 1000 = false ∧
    article63PrecinctTransferLowerLimitMet 840 1200 = true ∧
    article63PrecinctTransferLowerLimitMet 839 1200 = false := by
  decide

/-! Paragraph 14: the commission notifies the statutory participants about
place and time of transfer; each eligible candidate/representative,
association representative and referendum group representative must have
an opportunity to attend and sign transfer/rejection/destruction acts. -/

structure Article63TransferAttendanceCase where
  transferOrRejectionOrDestructionOccurs : Option Bool
  allStatutoryParticipantsNotified : Option Bool
  opportunityForRequiredRepresentativeOfEachActorProvided : Option Bool
  actSigningOpportunityProvided : Option Bool
  deriving Repr

def article63TransferAttendanceAssessment
    (facts : Article63TransferAttendanceCase) : Assessment :=
  match facts.transferOrRejectionOrDestructionOccurs with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.allStatutoryParticipantsNotified
        , facts.opportunityForRequiredRepresentativeOfEachActorProvided
        , facts.actSigningOpportunityProvided
        ]
  | none => .unresolved

/-! Paragraph 15: chairpersons of the commissions transferring, receiving
and storing ballots bear responsibility for the relevant custody chain. -/

def article63ChairpersonCustodyResponsibilityAssessment
    (chairpersonDesignated : Option Bool)
    (transferReceiptAndStorageResponsibilitiesAssigned : Option Bool) : Assessment :=
  allRequired
    [ chairpersonDesignated
    , transferReceiptAndStorageResponsibilitiesAssigned
    ]

/-! Paragraph 16: every ballot received by a precinct commission is signed
in the upper-right front corner by two precinct commission members and
authenticated with the precinct commission seal. -/

def article63PrecinctBallotAuthenticationAssessment
    (allReceivedBallotsSignedByTwoCommissionMembers : Option Bool)
    (signaturesInUpperRightFrontCorner : Option Bool)
    (precinctCommissionSealApplied : Option Bool) : Assessment :=
  allRequired
    [ allReceivedBallotsSignedByTwoCommissionMembers
    , signaturesInUpperRightFrontCorner
    , precinctCommissionSealApplied
    ]

/-! Paragraph 17: after withdrawal or cancellation after printing, the
lower commissions cross out the affected candidate/list on instruction of
the registering commission. Other permitted corrections, including the
single-candidate "For/Against" form, require that commission's decision. -/

structure Article63PostPrintCorrectionCase where
  withdrawalOrRegistrationCancellationAfterPrinting : Option Bool
  registeringCommissionInstructionGiven : Option Bool
  withdrawnOrCancelledCandidateOrListCrossedOut : Option Bool
  otherCorrectionNeeded : Option Bool
  registeringCommissionDecisionForOtherCorrection : Option Bool
  correctionMadeManuallyOrByTechnicalMeans : Option Bool
  deriving Repr

def article63PostPrintCorrectionAssessment
    (facts : Article63PostPrintCorrectionCase) : Assessment :=
  allRequired
    [ article63ConditionalRequirement
        facts.withdrawalOrRegistrationCancellationAfterPrinting
        (andFact facts.registeringCommissionInstructionGiven
          facts.withdrawnOrCancelledCandidateOrListCrossedOut)
    , article63ConditionalRequirement facts.otherCorrectionNeeded
        (andFact facts.registeringCommissionDecisionForOtherCorrection
          facts.correctionMadeManuallyOrByTechnicalMeans)
    ]

/-! Paragraph 18: where registration or a replacement decision is made
less than ten days before voting after the ballots have been printed, the
registering commission may decide to add the candidate/list to the ballots.
This is a power, not an unconditional duty to amend every printed ballot. -/

def article63LateRegistrationAmendmentPermitted
    (daysBeforeVotingWhenDecisionMade : Nat)
    (ballotsAlreadyPrinted : Option Bool)
    (statutoryLateRegistrationOrRunoffReplacement : Option Bool) : Assessment :=
  if daysBeforeVotingWhenDecisionMade ≥ 10 then .notApplicable
  else
    match ballotsAlreadyPrinted, statutoryLateRegistrationOrRunoffReplacement with
    | some true, some true => .satisfied
    | some false, _ => .notApplicable
    | _, some false => .notApplicable
    | _, _ => .unresolved

/-! Paragraph 19: in exceptional remote/difficult locations, ships at sea,
polar stations, outside the Russian Federation, and other listed cases,
the precinct commission may print ballots and documentation itself with
higher-commission agreement. Paragraph 3 anti-counterfeit paper may be
disapplied where the statute permits. -/

structure Article63ExceptionalPrecinctPrintingCase where
  statutoryExceptionalPrecinctOrVotingCase : Option Bool
  higherCommissionAgreementObtained : Option Bool
  necessaryPrintRunDetermined : Option Bool
  manufacturingTimeframeDetermined : Option Bool
  precinctCommissionPrintedBallotsItself : Option Bool
  article3SecurityPaperRuleDisapplied : Option Bool
  article3SecurityPaperRequirementsSatisfiedWhenApplicable : Option Bool
  deriving Repr

def article63ExceptionalPrecinctPrintingAssessment
    (facts : Article63ExceptionalPrecinctPrintingCase) : Assessment :=
  match facts.statutoryExceptionalPrecinctOrVotingCase,
        facts.precinctCommissionPrintedBallotsItself with
  | some false, some true => .violated
  | some false, some false => .notApplicable
  | some true, some false => .satisfied
  | some true, some true =>
      allRequired
        [ facts.higherCommissionAgreementObtained
        , facts.necessaryPrintRunDetermined
        , facts.manufacturingTimeframeDetermined
        , article63ConditionalRequirement
            (negateFact facts.article3SecurityPaperRuleDisapplied)
            facts.article3SecurityPaperRequirementsSatisfiedWhenApplicable
        ]
  | _, _ => .unresolved

/-! Paragraph 20: after voting ends on the last voting day, unused ballots
are counted and cancelled. A cancellation act is prepared by commissions
other than precinct commissions; persons specified by Article 30(3) may
attend; the ballots remain with the commission secretary's documents. -/

structure Article63UnusedBallotCancellationCase where
  lastVotingDayAndVotingEnded : Option Bool
  unusedBallotsCounted : Option Bool
  unusedBallotsCancelled : Option Bool
  commissionIsNotPrecinctCommission : Option Bool
  cancellationActPreparedWhenRequired : Option Bool
  opportunityForStatutoryObserversToAttend : Option Bool
  ballotsStoredWithCommissionSecretaryDocuments : Option Bool
  deriving Repr

def article63UnusedBallotCancellationAssessment
    (facts : Article63UnusedBallotCancellationCase) : Assessment :=
  match facts.lastVotingDayAndVotingEnded with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.unusedBallotsCounted
        , facts.unusedBallotsCancelled
        , article63ConditionalRequirement facts.commissionIsNotPrecinctCommission
            facts.cancellationActPreparedWhenRequired
        , facts.opportunityForStatutoryObserversToAttend
        , facts.ballotsStoredWithCommissionSecretaryDocuments
        ]
  | none => .unresolved

/-! Paragraph 21: electronic voting complexes use electronic ballots. Their
form and text are approved no later than 20 days before voting and comply
with paragraphs 5–10; at repeat voting, text is approved with the decision. -/

structure Article63ElectronicBallotCase where
  electronicVotingComplexUsed : Option Bool
  electronicBallotUsed : Option Bool
  repeatedVoting : Option Bool
  daysBeforeVotingWhenApproved : Option Nat
  approvedWithRepeatVotingDecision : Option Bool
  approvedFormAndTextMeetParagraphs5Through10 : Option Bool
  deriving Repr

def article63ElectronicBallotAssessment
    (facts : Article63ElectronicBallotCase) : Assessment :=
  match facts.electronicVotingComplexUsed with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.electronicBallotUsed
        , article63ConditionalRequirement facts.repeatedVoting
            facts.approvedWithRepeatVotingDecision
        , if facts.repeatedVoting == some true then some true
          else facts.daysBeforeVotingWhenApproved.map article63BallotApprovalDeadlineMet
        , facts.approvedFormAndTextMeetParagraphs5Through10
        ]
  | none => .unresolved

theorem article63_electronic_ballot_approval_observes_repeat_voting_and_twenty_days :
    article63ElectronicBallotAssessment
      { electronicVotingComplexUsed := some true
        electronicBallotUsed := some true
        repeatedVoting := some false
        daysBeforeVotingWhenApproved := some 20
        approvedWithRepeatVotingDecision := none
        approvedFormAndTextMeetParagraphs5Through10 := some true } = .satisfied ∧
    article63ElectronicBallotAssessment
      { electronicVotingComplexUsed := some true
        electronicBallotUsed := some true
        repeatedVoting := some false
        daysBeforeVotingWhenApproved := some 19
        approvedWithRepeatVotingDecision := none
        approvedFormAndTextMeetParagraphs5Through10 := some true } = .violated := by
  decide

end RFElectionLaw.Article63Semantics
