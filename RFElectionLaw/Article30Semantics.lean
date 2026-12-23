import RFElectionLaw.Article30
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 30 of Federal Law No. 67-FZ.

Current-text reference: ConsultantPlus, edition dated 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/823a1b0a46314286135ca4559b73121a927fd163/

Constitutional interpretation: Constitutional Court Resolution of 25 December
2025 No. 50-P:
https://www.consultant.ru/document/cons_doc_LAW_522664/

The repository's base 67-FZ export remains a user-supplied HTTP copy without
TLS authentication. This module does not authenticate that export or advance
data/coverage.json.
-/

namespace RFElectionLaw.Article30Semantics

open RFElectionLaw.Article19Semantics

/-- All 45 structural addresses, including the two repealed subparagraphs. -/
def article30SemanticProvisionIds : List String :=
  [ "article-30/paragraph-1"
  , "article-30/paragraph-1.1"
  , "article-30/paragraph-1.2"
  , "article-30/paragraph-2"
  , "article-30/paragraph-2.1"
  , "article-30/paragraph-3"
  , "article-30/paragraph-4"
  , "article-30/paragraph-5"
  , "article-30/paragraph-6"
  , "article-30/paragraph-7"
  , "article-30/paragraph-7.1"
  , "article-30/paragraph-8"
  , "article-30/paragraph-9"
  , "article-30/paragraph-9.a"
  , "article-30/paragraph-9.b"
  , "article-30/paragraph-9.b1"
  , "article-30/paragraph-9.v"
  , "article-30/paragraph-9.g"
  , "article-30/paragraph-9.d"
  , "article-30/paragraph-9.e"
  , "article-30/paragraph-9.zh"
  , "article-30/paragraph-9.z"
  , "article-30/paragraph-9.i"
  , "article-30/paragraph-9.k"
  , "article-30/paragraph-10"
  , "article-30/paragraph-10.a"
  , "article-30/paragraph-10.b"
  , "article-30/paragraph-10.v"
  , "article-30/paragraph-10.g"
  , "article-30/paragraph-10.d"
  , "article-30/paragraph-10.e"
  , "article-30/paragraph-10.zh"
  , "article-30/paragraph-10.z"
  , "article-30/paragraph-11"
  , "article-30/paragraph-11.a"
  , "article-30/paragraph-11.b"
  , "article-30/paragraph-11.v"
  , "article-30/paragraph-11.g"
  , "article-30/paragraph-11.1"
  , "article-30/paragraph-11.2"
  , "article-30/paragraph-11.3"
  , "article-30/paragraph-12"
  , "article-30/paragraph-13"
  , "article-30/paragraph-14"
  , "article-30/paragraph-15"
  ]

theorem article30_semantic_inventory_matches_structural_coverage :
    article30SemanticProvisionIds = RFElectionLaw.article30Coverage.expectedProvisionIds := by
  decide

theorem article30_structural_coverage_is_valid :
    RFElectionLaw.article30Coverage.valid = true := by
  decide

def article30ProvisionIsRepealed (id : String) : Bool :=
  match RFElectionLaw.article30Coverage.provisions.find? (fun p => p.id == id) with
  | some provision =>
      match provision.status with
      | .repealed => true
      | _ => false
  | none => false

def article30ProvisionHasNoRules (id : String) : Bool :=
  match RFElectionLaw.article30Coverage.provisions.find? (fun p => p.id == id) with
  | some provision => provision.rules.isEmpty
  | none => false

theorem article30_repealed_subparagraphs_have_no_current_rules :
    article30ProvisionIsRepealed "article-30/paragraph-11.a" = true ∧
    article30ProvisionHasNoRules "article-30/paragraph-11.a" = true ∧
    article30ProvisionIsRepealed "article-30/paragraph-11.g" = true ∧
    article30ProvisionHasNoRules "article-30/paragraph-11.g" = true := by
  decide

/-! Transitional dates are strict: "appointed after" does not include the
appointment date itself. The 130-FZ wording applies to elections and
referenda appointed after 2 May 2026. -/

structure Article30CivilDate where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

def article30DateAfter (date cutoff : Article30CivilDate) : Bool :=
  if date.year = cutoff.year then
    if date.month = cutoff.month then
      decide (date.day > cutoff.day)
    else
      decide (date.month > cutoff.month)
  else
    decide (date.year > cutoff.year)

def article30_130FZAppliesToAppointment (appointmentDate : Article30CivilDate) : Bool :=
  article30DateAfter appointmentDate { year := 2026, month := 5, day := 2 }

theorem article30_130fz_cutoff_is_strict :
    article30_130FZAppliesToAppointment { year := 2026, month := 5, day := 2 } = false ∧
    article30_130FZAppliesToAppointment { year := 2026, month := 5, day := 3 } = true := by
  decide

/-! Paragraph 4: a person must be a Russian citizen with the active electoral
right relevant to the contest, and must not fall within a statutory
disqualification. A decisive-vote member is excepted only while the
member's powers are suspended under Article 29(7). -/

inductive Article30Contest where
  | federalElection
  | regionalElection
  | municipalElection
  | federalReferendum
  | regionalReferendum
  | localReferendum
  deriving DecidableEq, Repr

structure Article30ObserverEligibilityFacts where
  russianCitizen : Option Bool
  federalActiveElectoralRight : Option Bool
  subjectActiveElectoralRight : Option Bool
  subjectRightToParticipateInReferendum : Option Bool
  electedPublicOfficial : Option Bool
  senator : Option Bool
  deputy : Option Bool
  headOfSubject : Option Bool
  headOfLocalAdministration : Option Bool
  directSubordinateOfListedOfficial : Option Bool
  judge : Option Bool
  prosecutor : Option Bool
  decisiveVoteCommissionMember : Option Bool
  powersSuspendedUnderArticle29Paragraph7 : Option Bool
  foreignAgentRegisterEntry : Option Bool
  extremistOrTerroristRegisterEntry : Option Bool
  deriving Repr

def article30RelevantActiveRights (contest : Article30Contest)
    (facts : Article30ObserverEligibilityFacts) : List (Option Bool) :=
  match contest with
  | .federalElection => [facts.federalActiveElectoralRight]
  | .federalReferendum => []
  | .regionalElection | .municipalElection | .regionalReferendum | .localReferendum =>
      [facts.subjectActiveElectoralRight, facts.subjectRightToParticipateInReferendum]

def article30ObserverDisqualificationAssessment
    (facts : Article30ObserverEligibilityFacts) : Assessment :=
  allRequired
    [ negateFact facts.electedPublicOfficial
    , negateFact facts.senator
    , negateFact facts.deputy
    , negateFact facts.headOfSubject
    , negateFact facts.headOfLocalAdministration
    , negateFact facts.directSubordinateOfListedOfficial
    , negateFact facts.judge
    , negateFact facts.prosecutor
    , orFact (negateFact facts.decisiveVoteCommissionMember)
        facts.powersSuspendedUnderArticle29Paragraph7
    , negateFact facts.foreignAgentRegisterEntry
    , negateFact facts.extremistOrTerroristRegisterEntry
    ]

def article30ObserverEligibilityAssessment (contest : Article30Contest)
    (facts : Article30ObserverEligibilityFacts) : Assessment :=
  let disqualification := article30ObserverDisqualificationAssessment facts
  match contest with
  | .federalReferendum =>
      allRequired [facts.russianCitizen, assessmentAsRequiredFact disqualification]
  | _ =>
      allRequired
        ([facts.russianCitizen] ++ article30RelevantActiveRights contest facts ++
          [assessmentAsRequiredFact disqualification])

theorem article30_suspended_decisive_member_is_not_disqualified_by_that_status :
    article30ObserverDisqualificationAssessment
      { russianCitizen := some true
        federalActiveElectoralRight := some false
        subjectActiveElectoralRight := some false
        subjectRightToParticipateInReferendum := some false
        electedPublicOfficial := some false
        senator := some false
        deputy := some false
        headOfSubject := some false
        headOfLocalAdministration := some false
        directSubordinateOfListedOfficial := some false
        judge := some false
        prosecutor := some false
        decisiveVoteCommissionMember := some true
        powersSuspendedUnderArticle29Paragraph7 := some true
        foreignAgentRegisterEntry := some false
        extremistOrTerroristRegisterEntry := some false } = .satisfied := by
  rfl

theorem article30_unknown_disqualification_fact_stays_unresolved :
    article30ObserverDisqualificationAssessment
      { russianCitizen := some true
        federalActiveElectoralRight := some false
        subjectActiveElectoralRight := some false
        subjectRightToParticipateInReferendum := some false
        electedPublicOfficial := some false
        senator := some false
        deputy := some false
        headOfSubject := some false
        headOfLocalAdministration := some false
        directSubordinateOfListedOfficial := some false
        judge := some false
        prosecutor := some false
        decisiveVoteCommissionMember := none
        powersSuspendedUnderArticle29Paragraph7 := none
        foreignAgentRegisterEntry := some false
        extremistOrTerroristRegisterEntry := some false } = .unresolved := by
  rfl

/-! Paragraph 4 also limits who may appoint an observer. The facts record
whether the nominating entity has the status and territorial connection
required by the relevant statutory category. -/

inductive Article30AppointerKind where
  | registeredCandidate
  | electionAssociation
  | publicControlSubject
  | referendumInitiativeGroup
  | referendumPublicAssociation
  | candidateProxy
  | otherPublicAssociation
  | other
  deriving DecidableEq, Repr

structure Article30AppointerFacts where
  contest : Article30Contest
  appointer : Article30AppointerKind
  registeredCandidateStatus : Option Bool
  associationNominatedRegisteredCandidateOrList : Option Bool
  otherPublicAssociationAuthorizedByApplicableLaw : Option Bool
  electionIsForStateOrLocalPublicAuthority : Option Bool
  publicControlEntityIsStatutorilyEligibleAndTerritoriallyConnected : Option Bool
  referendumInitiativeGroupIsAuthorized : Option Bool
  referendumAssociationIsRegisteredAtSameOrHigherLevel : Option Bool
  candidateProxyIsAuthorizedByFederalLaw : Option Bool
  deriving Repr

def article30AppointerAssessment (facts : Article30AppointerFacts) : Assessment :=
  match facts.appointer, facts.contest with
  | .registeredCandidate, .federalElection | .registeredCandidate, .regionalElection
  | .registeredCandidate, .municipalElection =>
      assessmentOf facts.registeredCandidateStatus
  | .electionAssociation, .federalElection | .electionAssociation, .regionalElection
  | .electionAssociation, .municipalElection =>
      assessmentOf facts.associationNominatedRegisteredCandidateOrList
  | .otherPublicAssociation, .federalElection
  | .otherPublicAssociation, .regionalElection
  | .otherPublicAssociation, .municipalElection =>
      assessmentOf facts.otherPublicAssociationAuthorizedByApplicableLaw
  | .publicControlSubject, .federalElection | .publicControlSubject, .regionalElection
  | .publicControlSubject, .municipalElection =>
      allRequired
        [ facts.electionIsForStateOrLocalPublicAuthority
        , facts.publicControlEntityIsStatutorilyEligibleAndTerritoriallyConnected
        ]
  | .referendumInitiativeGroup, .federalReferendum
  | .referendumInitiativeGroup, .regionalReferendum
  | .referendumInitiativeGroup, .localReferendum =>
      assessmentOf facts.referendumInitiativeGroupIsAuthorized
  | .referendumPublicAssociation, .federalReferendum
  | .referendumPublicAssociation, .regionalReferendum
  | .referendumPublicAssociation, .localReferendum =>
      assessmentOf facts.referendumAssociationIsRegisteredAtSameOrHigherLevel
  | .candidateProxy, .federalElection | .candidateProxy, .regionalElection
  | .candidateProxy, .municipalElection =>
      assessmentOf facts.candidateProxyIsAuthorizedByFederalLaw
  | _, _ => .violated



theorem article30_subject_contests_require_both_electoral_and_referendum_rights :
    article30ObserverEligibilityAssessment .regionalElection
      { russianCitizen := some true
        federalActiveElectoralRight := some false
        subjectActiveElectoralRight := some true
        subjectRightToParticipateInReferendum := some false
        electedPublicOfficial := some false
        senator := some false
        deputy := some false
        headOfSubject := some false
        headOfLocalAdministration := some false
        directSubordinateOfListedOfficial := some false
        judge := some false
        prosecutor := some false
        decisiveVoteCommissionMember := some false
        powersSuspendedUnderArticle29Paragraph7 := none
        foreignAgentRegisterEntry := some false
        extremistOrTerroristRegisterEntry := some false } = .violated := by
  rfl

theorem article30_federal_referendum_has_no_extra_article30_active_right_test :
    article30ObserverEligibilityAssessment .federalReferendum
      { russianCitizen := some true
        federalActiveElectoralRight := some false
        subjectActiveElectoralRight := some false
        subjectRightToParticipateInReferendum := some false
        electedPublicOfficial := some false
        senator := some false
        deputy := some false
        headOfSubject := some false
        headOfLocalAdministration := some false
        directSubordinateOfListedOfficial := some false
        judge := some false
        prosecutor := some false
        decisiveVoteCommissionMember := some false
        powersSuspendedUnderArticle29Paragraph7 := none
        foreignAgentRegisterEntry := some false
        extremistOrTerroristRegisterEntry := some false } = .satisfied := by
  rfl

theorem article30_other_public_association_requires_law_authorization :
    article30AppointerAssessment
      { contest := .regionalElection
        appointer := .otherPublicAssociation
        registeredCandidateStatus := some false
        associationNominatedRegisteredCandidateOrList := some false
        otherPublicAssociationAuthorizedByApplicableLaw := some true
        electionIsForStateOrLocalPublicAuthority := some false
        publicControlEntityIsStatutorilyEligibleAndTerritoriallyConnected := some false
        referendumInitiativeGroupIsAuthorized := some false
        referendumAssociationIsRegisteredAtSameOrHigherLevel := some false
        candidateProxyIsAuthorizedByFederalLaw := some false } = .satisfied := by
  rfl

theorem article30_referendum_initiative_group_is_not_an_election_appointer :
    article30AppointerAssessment
      { contest := .regionalElection
        appointer := .referendumInitiativeGroup
        registeredCandidateStatus := some false
        associationNominatedRegisteredCandidateOrList := some false
        otherPublicAssociationAuthorizedByApplicableLaw := some false
        electionIsForStateOrLocalPublicAuthority := some false
        publicControlEntityIsStatutorilyEligibleAndTerritoriallyConnected := some false
        referendumInitiativeGroupIsAuthorized := some true
        referendumAssociationIsRegisteredAtSameOrHigherLevel := some false
        candidateProxyIsAuthorizedByFederalLaw := some false } = .violated := by
  rfl

/-! Per paragraph 4, no more than three observers may be appointed by one
authorized appointing actor to each listed commission on each voting day.
Counts therefore have to be checked day by day, not only in aggregate. -/

inductive Article30ObserverCommissionKind where
  | precinct
  | territorial
  | district
  | subjectCommission
  | districtPowersTransferredToSubjectCommission
  deriving DecidableEq, Repr

def article30DailyObserverCountsAllowed (dailyCounts : List Nat) (votingDays : Nat)
    (federalLawException : Bool := false) : Bool :=
  federalLawException ||
    (votingDays > 0 && dailyCounts.length == votingDays &&
      dailyCounts.all (fun count => count ≤ 3))

def article30ObserverDailyLimitAssessment (commissionKind : Article30ObserverCommissionKind)
    (dailyCounts : List Nat) (votingDays : Nat)
    (federalLawException : Bool := false) : Assessment :=
  match commissionKind with
  | .precinct | .territorial | .district =>
      assessmentOf (some (article30DailyObserverCountsAllowed
        dailyCounts votingDays federalLawException))
  | .subjectCommission | .districtPowersTransferredToSubjectCommission => .notApplicable

def article30OneCommissionOnly (commissionCount : Nat)
    (federalLawException : Bool := false) : Bool :=
  commissionCount ≤ 1 || federalLawException

theorem article30_observer_limit_is_three_per_day :
    article30DailyObserverCountsAllowed [3] 1 = true ∧
    article30DailyObserverCountsAllowed [4] 1 = false := by
  decide

theorem article30_multi_day_observer_limit_is_checked_per_day :
    article30DailyObserverCountsAllowed [3, 3] 2 = true ∧
    article30DailyObserverCountsAllowed [4, 2] 2 = false := by
  decide

theorem article30_daily_limit_requires_one_count_per_voting_day :
    article30DailyObserverCountsAllowed [3] 2 = false := by
  decide

theorem article30_daily_limit_excludes_subject_commission_and_transferred_district_powers :
    article30ObserverDailyLimitAssessment .subjectCommission [4] 1 = .notApplicable ∧
    article30ObserverDailyLimitAssessment .districtPowersTransferredToSubjectCommission [4] 1 =
      .notApplicable := by
  decide

theorem article30_same_person_may_not_be_assigned_to_two_commissions :
    article30OneCommissionOnly 1 = true ∧ article30OneCommissionOnly 2 = false := by
  decide

theorem article30_federal_law_may_supply_a_commission_assignment_exception :
    article30OneCommissionOnly 2 true = true ∧
    article30DailyObserverCountsAllowed [8] 1 true = true := by
  decide

/-! Paragraphs 2 and 2.1: election-related commission decisions are
published or otherwise brought to voters' attention and transmitted to other
media as required by law. Candidate passport details are withheld; the
candidate's full residence address is replaced by the statutory locality. -/

structure Article30DecisionDisclosureCase where
  decisionDirectlyRelatedToElectionOrReferendum : Bool
  decisionPublishedOrOtherwiseCommunicated : Option Bool
  transmittedToOtherMediaAsLawRequires : Option Bool
  containsCandidatePersonalData : Bool
  candidatePassportSeriesOrNumberPublished : Option Bool
  candidatePassportIssueDatePublished : Option Bool
  candidatePassportIssuingAuthorityPublished : Option Bool
  candidateResidenceLocalitySubstitutedForFullAddress : Option Bool
  deriving Repr

def article30Paragraph2DisclosureAssessment
    (facts : Article30DecisionDisclosureCase) : Assessment :=
  if !facts.decisionDirectlyRelatedToElectionOrReferendum then
    .notApplicable
  else
    allRequired
      [ facts.decisionPublishedOrOtherwiseCommunicated
      , facts.transmittedToOtherMediaAsLawRequires
      , if facts.containsCandidatePersonalData then
          assessmentAsRequiredFact
            (allRequired
              [ negateFact facts.candidatePassportSeriesOrNumberPublished
              , negateFact facts.candidatePassportIssueDatePublished
              , negateFact facts.candidatePassportIssuingAuthorityPublished
              , facts.candidateResidenceLocalitySubstitutedForFullAddress
              ])
        else
          some true
      ]

structure Article30OfficialWebsiteCase where
  isCentralOrSubjectElectionCommissionOfficialWebsite : Bool
  placedOnUnifiedPortal : Option Bool
  deriving Repr

def article30Paragraph2_1WebsiteAssessment
    (facts : Article30OfficialWebsiteCase) : Assessment :=
  if !facts.isCentralOrSubjectElectionCommissionOfficialWebsite then
    .notApplicable
  else
    assessmentOf facts.placedOnUnifiedPortal

/-! Paragraph 6: observers and international observers may attend other
commissions while they conduct early voting, determine results, prepare the
relevant protocols or perform a recount. -/

def article30Paragraph6PresenceAssessment
    (isOtherCommission relevantCommissionAction isObserverOrInternationalObserver : Bool)
    (presenceAllowed : Option Bool) : Assessment :=
  if !isOtherCommission || !relevantCommissionAction || !isObserverOrInternationalObserver then
    .notApplicable
  else
    assessmentOf presenceAllowed

/-! Paragraphs 1, 3 and 5: access is a commission duty, not a discretionary
permit. Paragraph 3 is limited to the statutory observation window at a
precinct commission. -/

structure Article30Paragraph1AccessCase where
  personQualifiesUnderParagraph1 : Option Bool
  commissionProvidedNoticeAndFreeAccess : Option Bool
  additionalPermissionWasDemanded : Option Bool
  deriving Repr

def article30Paragraph1AccessAssessment
    (facts : Article30Paragraph1AccessCase) : Assessment :=
  match facts.personQualifiesUnderParagraph1 with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      allRequired
        [ facts.commissionProvidedNoticeAndFreeAccess
        , negateFact facts.additionalPermissionWasDemanded
        ]

def article30Paragraph3ObservationWindow (precinctCommissionWorkStarted
    votingDayOrEarlyVotingDay higherCommissionReceivedProtocol recount : Bool) : Bool :=
  precinctCommissionWorkStarted &&
    (recount || (votingDayOrEarlyVotingDay && !higherCommissionReceivedProtocol))

def article30Paragraph3PresenceAssessment (isPrecinctCommission inObservationWindow : Bool)
    (presenceAllowed : Option Bool) : Assessment :=
  if !isPrecinctCommission || !inObservationWindow then
    .notApplicable
  else
    assessmentOf presenceAllowed

def article30Paragraph5SpecialPrecinctAccessAssessment
    (isSpecialPrecinct : Bool) (specifiedPersonsHaveAccess : Option Bool) : Assessment :=
  if isSpecialPrecinct then assessmentOf specifiedPersonsHaveAccess else .notApplicable


theorem article30_p2_protects_candidate_passport_and_residence_details :
    article30Paragraph2DisclosureAssessment
      { decisionDirectlyRelatedToElectionOrReferendum := true
        decisionPublishedOrOtherwiseCommunicated := some true
        transmittedToOtherMediaAsLawRequires := some true
        containsCandidatePersonalData := true
        candidatePassportSeriesOrNumberPublished := some false
        candidatePassportIssueDatePublished := some false
        candidatePassportIssuingAuthorityPublished := some false
        candidateResidenceLocalitySubstitutedForFullAddress := some true } = .satisfied ∧
    article30Paragraph2DisclosureAssessment
      { decisionDirectlyRelatedToElectionOrReferendum := true
        decisionPublishedOrOtherwiseCommunicated := some true
        transmittedToOtherMediaAsLawRequires := some true
        containsCandidatePersonalData := true
        candidatePassportSeriesOrNumberPublished := some true
        candidatePassportIssueDatePublished := some false
        candidatePassportIssuingAuthorityPublished := some false
        candidateResidenceLocalitySubstitutedForFullAddress := some true } = .violated := by
  decide

theorem article30_p2_1_requires_unified_portal_placement :
    article30Paragraph2_1WebsiteAssessment
      { isCentralOrSubjectElectionCommissionOfficialWebsite := true
        placedOnUnifiedPortal := some true } = .satisfied ∧
    article30Paragraph2_1WebsiteAssessment
      { isCentralOrSubjectElectionCommissionOfficialWebsite := true
        placedOnUnifiedPortal := some false } = .violated := by
  decide

theorem article30_p6_protects_presence_at_other_commissions :
    article30Paragraph6PresenceAssessment true true true (some true) = .satisfied ∧
    article30Paragraph6PresenceAssessment true true true (some false) = .violated := by
  decide

theorem article30_p3_window_closes_after_protocol_unless_recount :
    article30Paragraph3ObservationWindow true true true false = false ∧
    article30Paragraph3ObservationWindow true false true true = true := by
  decide

theorem article30_p1_does_not_require_a_discretionary_permission :
    article30Paragraph1AccessAssessment
      { personQualifiesUnderParagraph1 := some true
        commissionProvidedNoticeAndFreeAccess := some true
        additionalPermissionWasDemanded := some false } = .satisfied := by
  rfl

/-! Paragraph 7: an observer's written direction contains the prescribed
identity and assignment fields and is presented with a passport or
substitute. The statute does not allow additional barriers to admission. -/

structure Article30ObserverDirectionCase where
  presentedOnDayBeforeOrVotingDay : Option Bool
  fullNamePresent : Option Bool
  residenceAddressPresent : Option Bool
  pollingStationNumberPresent : Option Bool
  receivingCommissionNamed : Option Bool
  absenceOfParagraph4RestrictionsRecorded : Option Bool
  passportOrSubstitutePresented : Option Bool
  noAdditionalInformationDemanded : Option Bool
  appointerIsCandidateOrProxyOrReferendumInitiativeGroup : Bool
  sealWasDemandedFromAppointer : Option Bool
  deriving Repr

def article30ObserverDirectionAssessment
    (facts : Article30ObserverDirectionCase) : Assessment :=
  allRequired
    [ facts.presentedOnDayBeforeOrVotingDay
    , facts.fullNamePresent
    , facts.residenceAddressPresent
    , facts.pollingStationNumberPresent
    , facts.receivingCommissionNamed
    , facts.absenceOfParagraph4RestrictionsRecorded
    , facts.passportOrSubstitutePresented
    , facts.noAdditionalInformationDemanded
    , if facts.appointerIsCandidateOrProxyOrReferendumInitiativeGroup then
        negateFact facts.sealWasDemandedFromAppointer
      else
        some true
    ]

/-! Paragraph 7.1: current wording requires paper and machine-readable lists,
the CEC form and procedure, the statutory identity/assignment fields, the
correct receiving commission and submission at least three days before the
first voting day. -/

structure Article30ObserverListCase where
  electionOrReferendumAppointmentDate : Article30CivilDate
  daysBeforeFirstVotingDay : Nat
  paperCopySubmitted : Option Bool
  machineReadableCopySubmitted : Option Bool
  cecFormAndProcedureUsed : Option Bool
  fullNamePresent : Option Bool
  dateOfBirthPresent : Option Bool
  passportSeriesNumberAndIssueDatePresent : Option Bool
  residenceAddressPresent : Option Bool
  pollingStationNumberPresent : Option Bool
  receivingCommissionNamed : Option Bool
  listSentToCorrectCommission : Option Bool
  deriving Repr

def article30ObserverListUses130FZWording (facts : Article30ObserverListCase) : Bool :=
  article30_130FZAppliesToAppointment facts.electionOrReferendumAppointmentDate

def article30ObserverListAssessment (facts : Article30ObserverListCase) : Assessment :=
  allRequired
    [ some (3 ≤ facts.daysBeforeFirstVotingDay)
    , facts.paperCopySubmitted
    , facts.machineReadableCopySubmitted
    , facts.cecFormAndProcedureUsed
    , facts.fullNamePresent
    , facts.dateOfBirthPresent
    , facts.passportSeriesNumberAndIssueDatePresent
    , facts.residenceAddressPresent
    , facts.pollingStationNumberPresent
    , facts.receivingCommissionNamed
    , facts.listSentToCorrectCommission
    ]

/-! Paragraph 8: the direction is presented the day before or on a voting day.
For precinct, territorial and district commissions, list inclusion is also
required unless a federal statute supplies an exception. -/

structure Article30DirectionPresentationCase where
  presentedOnDayBeforeOrVotingDay : Option Bool
  identityDocumentPresented : Option Bool
  commissionRequiresParagraph7_1List : Bool
  includedInParagraph7_1List : Option Bool
  federalLawExceptionToListRequirement : Option Bool
  noAdditionalRestrictionsImposed : Option Bool
  deriving Repr

def article30DirectionPresentationAssessment
    (facts : Article30DirectionPresentationCase) : Assessment :=
  allRequired
    [ facts.presentedOnDayBeforeOrVotingDay
    , facts.identityDocumentPresented
    , if facts.commissionRequiresParagraph7_1List then
        orFact facts.includedInParagraph7_1List facts.federalLawExceptionToListRequirement
      else
        some true
    , facts.noAdditionalRestrictionsImposed
    ]

theorem article30_p8_federal_exception_can_satisfy_list_condition :
    article30DirectionPresentationAssessment
      { presentedOnDayBeforeOrVotingDay := some true
        identityDocumentPresented := some true
        commissionRequiresParagraph7_1List := true
        includedInParagraph7_1List := some false
        federalLawExceptionToListRequirement := some true
        noAdditionalRestrictionsImposed := some true } = .satisfied := by
  rfl

/-! Paragraph 9: rights are held by the observer; the record evaluates whether
the commission preserved access to each statutory mode of observation. An
observer is not required to exercise every right; the right to address the chair with proposals and remarks is separately represented. -/

structure Article30ConditionalRightCase where
  rightApplies : Option Bool
  rightWasDenied : Option Bool
  deriving Repr

def article30ConditionalRightAssessment
    (facts : Article30ConditionalRightCase) : Assessment :=
  match facts.rightApplies with
  | some false => .notApplicable
  | none => .unresolved
  | some true => assessmentOf (negateFact facts.rightWasDenied)

structure Article30ObserverRightsCase where
  voterListAndOutOfPremisesRegisterAccess : Article30ConditionalRightCase
  votingRoomPresence : Article30ConditionalRightCase
  ballotIssuanceObservation : Article30ConditionalRightCase
  outOfPremisesVotingPresence : Article30ConditionalRightCase
  countingAndProtocolObservation : Article30ConditionalRightCase
  protocolAndCertifiedCopyAccess : Article30ConditionalRightCase
  chairCommunicationRight : Article30ConditionalRightCase
  badge : Article30ConditionalRightCase
  complaint : Article30ConditionalRightCase
  recountPresence : Article30ConditionalRightCase
  photoVideo : Article30ConditionalRightCase
  deriving Repr

def article30ObserverRightsAssessment
    (facts : Article30ObserverRightsCase) : Assessment :=
  allRequired
    [ assessmentAsRequiredFact (article30ConditionalRightAssessment facts.voterListAndOutOfPremisesRegisterAccess)
    , assessmentAsRequiredFact (article30ConditionalRightAssessment facts.votingRoomPresence)
    , assessmentAsRequiredFact (article30ConditionalRightAssessment facts.ballotIssuanceObservation)
    , assessmentAsRequiredFact (article30ConditionalRightAssessment facts.outOfPremisesVotingPresence)
    , assessmentAsRequiredFact (article30ConditionalRightAssessment facts.countingAndProtocolObservation)
    , assessmentAsRequiredFact (article30ConditionalRightAssessment facts.protocolAndCertifiedCopyAccess)
    , assessmentAsRequiredFact (article30ConditionalRightAssessment facts.chairCommunicationRight)
    , assessmentAsRequiredFact (article30ConditionalRightAssessment facts.badge)
    , assessmentAsRequiredFact (article30ConditionalRightAssessment facts.complaint)
    , assessmentAsRequiredFact (article30ConditionalRightAssessment facts.recountPresence)
    , assessmentAsRequiredFact (article30ConditionalRightAssessment facts.photoVideo)
    ]

structure Article30ObserverRecordingCase where
  observerHasPhotoVideoRight : Option Bool
  recordingFromPlaceDeterminedByChair : Option Bool
  priorNoticeToChairDeputyOrSecretary : Option Bool
  votingSecrecyPreserved : Option Bool
  controlOverVoterChoiceImpossible : Option Bool
  confidentialPersonalDataProtected : Option Bool
  deriving Repr

def article30ObserverRecordingAssessment (facts : Article30ObserverRecordingCase) :
    Assessment :=
  allRequired
    [ facts.observerHasPhotoVideoRight
    , facts.recordingFromPlaceDeterminedByChair
    , facts.priorNoticeToChairDeputyOrSecretary
    , facts.votingSecrecyPreserved
    , facts.controlOverVoterChoiceImpossible
    , facts.confidentialPersonalDataProtected
    ]

/-! Paragraph 10: the eight statutory prohibitions are modeled as prohibitions
on conduct, not as a loss of the observer's rights to be present. -/

structure Article30ObserverConductCase where
  issuedBallotToVoter : Option Bool
  signedForVoter : Option Bool
  filledBallotForVoter : Option Bool
  breachedVotingSecrecy : Option Bool
  directlyCountedBallots : Option Bool
  obstructedCommission : Option Bool
  campaigned : Option Bool
  participatedInCommissionDecision : Option Bool
  deriving Repr

def article30ObserverConductAssessment (facts : Article30ObserverConductCase) : Assessment :=
  allRequired
    [ negateFact facts.issuedBallotToVoter
    , negateFact facts.signedForVoter
    , negateFact facts.filledBallotForVoter
    , negateFact facts.breachedVotingSecrecy
    , negateFact facts.directlyCountedBallots
    , negateFact facts.obstructedCommission
    , negateFact facts.campaigned
    , negateFact facts.participatedInCommissionDecision
    ]

def article30MediaParagraph1_1MeetingAccessAssessment
    (isMediaRepresentative isParagraph1_2Proceeding : Bool)
    (meetingAndDocumentAccessPreserved : Option Bool) : Assessment :=
  if !isMediaRepresentative || isParagraph1_2Proceeding then
    .notApplicable
  else
    assessmentOf meetingAndDocumentAccessPreserved

/-! Paragraph 11: media representatives may inspect the specified
commission protocols and receive copies, and may attend and report on
campaign events. The two rights are evaluated separately because their
factual triggers differ. -/

def article30MediaProtocolRightAssessment (isMediaRepresentative : Bool)
    (protocolAccessPreserved : Option Bool) (copyRightPreserved : Option Bool) :
    Assessment :=
  if !isMediaRepresentative then
    .notApplicable
  else
    allRequired [protocolAccessPreserved, copyRightPreserved]

def article30MediaCampaignEventRightAssessment (isMediaRepresentative campaignEventExists : Bool)
    (presenceAndCoverageAllowed : Option Bool) : Assessment :=
  if !isMediaRepresentative || !campaignEventExists then
    .notApplicable
  else
    assessmentOf presenceAndCoverageAllowed

/-! Paragraphs 1.2, 11.1 and 11.2: special press access depends on an
employment contract concluded at least two months before official publication
of the election/referendum appointment decision and CEC accreditation. -/

structure Article30MediaSpecialAccessCase where
  proceedingIsResultDeterminationOrCount : Bool
  employmentContractMonthsBeforeOfficialPublication : Nat
  accreditedUnderParagraph11_2 : Option Bool
  deriving Repr

def article30MediaSpecialAccessAssessment
    (facts : Article30MediaSpecialAccessCase) : Assessment :=
  if !facts.proceedingIsResultDeterminationOrCount then
    .notApplicable
  else
    allRequired
      [ some (2 ≤ facts.employmentContractMonthsBeforeOfficialPublication)
      , facts.accreditedUnderParagraph11_2
      ]

def article30MediaAccreditationApplicationAssessment (daysBeforeFirstVotingDay : Nat)
    (applicationSubmitted : Option Bool) : Assessment :=
  allRequired [some (7 ≤ daysBeforeFirstVotingDay), applicationSubmitted]

structure Article30MediaPollingRoomCase where
  personFallsUnderParagraph1_2 : Option Bool
  activityOnVotingOrEarlyVotingDay : Option Bool
  accreditedUnderParagraph11_2 : Option Bool
  photoVideoNoticeGivenToCommissionOfficer : Option Bool
  deriving Repr

def article30MediaPollingRoomAssessment
    (facts : Article30MediaPollingRoomCase) : Assessment :=
  match facts.personFallsUnderParagraph1_2 with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      allRequired
        [ facts.activityOnVotingOrEarlyVotingDay
        , facts.accreditedUnderParagraph11_2
        , facts.photoVideoNoticeGivenToCommissionOfficer
        ]

def article30MediaDeemedNotified (statutoryPublicationRequirementsMet : Option Bool) :
    Assessment :=
  assessmentOf statutoryPublicationRequirementsMet

theorem article30_media_contract_threshold_is_two_months :
    article30MediaSpecialAccessAssessment
      { proceedingIsResultDeterminationOrCount := true
        employmentContractMonthsBeforeOfficialPublication := 2
        accreditedUnderParagraph11_2 := some true } = .satisfied ∧
    article30MediaSpecialAccessAssessment
      { proceedingIsResultDeterminationOrCount := true
        employmentContractMonthsBeforeOfficialPublication := 1
        accreditedUnderParagraph11_2 := some true } = .violated := by
  decide

theorem article30_media_accreditation_deadline_is_seven_days :
    article30MediaAccreditationApplicationAssessment 7 (some true) = .satisfied ∧
    article30MediaAccreditationApplicationAssessment 6 (some true) = .violated := by
  decide

/-! Paragraph 12: only the chair, deputy chair or secretary certifies the
copy, using the statutory mark, signature, surname/initials, date, time and
commission seal. -/

inductive Article30CertificationOfficer where
  | chair
  | deputyChair
  | secretary
  | other
  deriving BEq, DecidableEq, Repr

inductive Article30CertificationMark where
  | verno
  | copyVerna
  | other
  deriving BEq, DecidableEq, Repr

structure Article30CopyCertificationCase where
  officer : Article30CertificationOfficer
  mark : Article30CertificationMark
  signaturePresent : Option Bool
  surnameAndInitialsPresent : Option Bool
  certificationDatePresent : Option Bool
  certificationTimePresent : Option Bool
  commissionSealPresent : Option Bool
  deriving Repr

def article30CopyCertificationAssessment
    (facts : Article30CopyCertificationCase) : Assessment :=
  allRequired
    [ some (facts.officer != .other)
    , some (facts.mark != .other)
    , facts.signaturePresent
    , facts.surnameAndInitialsPresent
    , facts.certificationDatePresent
    , facts.certificationTimePresent
    , facts.commissionSealPresent
    ]

/-! Paragraph 13: entry permission, CEC accreditation and an invitation by a
state body authorized by federal law are distinct cumulative conditions. -/

structure Article30InternationalObserverCase where
  entryPermitGranted : Option Bool
  centralElectionCommissionAccreditation : Option Bool
  invitationByFederallyAuthorizedStateBody : Option Bool
  deriving Repr

def article30InternationalObserverAssessment
    (facts : Article30InternationalObserverCase) : Assessment :=
  allRequired
    [ facts.entryPermitGranted
    , facts.centralElectionCommissionAccreditation
    , facts.invitationByFederallyAuthorizedStateBody
    ]

/-! Paragraphs 14 and 15: the general safeguards for photo/video are
independent from the military-unit restriction. -/

structure Article30PhotoVideoSafeguardsCase where
  personHasStatutoryRightToRecord : Option Bool
  votingSecrecyPreserved : Option Bool
  controlOverVoterChoiceImpossible : Option Bool
  confidentialPersonalDataProtected : Option Bool
  deriving Repr

def article30PhotoVideoSafeguardsAssessment
    (facts : Article30PhotoVideoSafeguardsCase) : Assessment :=
  allRequired
    [ facts.personHasStatutoryRightToRecord
    , facts.votingSecrecyPreserved
    , facts.controlOverVoterChoiceImpossible
    , facts.confidentialPersonalDataProtected
    ]

structure Article30MilitaryPrecinctRecordingCase where
  pollingPlaceIsInMilitaryUnit : Bool
  accreditedMediaRepresentative : Option Bool
  commanderAgreementObtained : Option Bool
  deriving Repr

def article30MilitaryPrecinctRecordingAssessment
    (facts : Article30MilitaryPrecinctRecordingCase) : Assessment :=
  if !facts.pollingPlaceIsInMilitaryUnit then
    .notApplicable
  else
    allRequired
      [ facts.accreditedMediaRepresentative
      , facts.commanderAgreementObtained
      ]

/-! Constitutional Court Resolution No. 50-P of 25 December 2025 (25.12.2025) supplied a
temporary procedure for the narrow case where the same person appears in
lists as appointed to different precinct commissions. It did not invalidate
paragraph 4 as a whole. Unknown confirmations remain unresolved. -/

inductive Article30DuplicateNominationKind where
  | sameAppointer
  | differentAppointers
  deriving DecidableEq, Repr

structure Article30DuplicateObserverCase where
  samePersonNamedForDifferentPrecinctCommissions : Option Bool
  nominationKind : Option Article30DuplicateNominationKind
  writtenConsentForSpecificCommissionHeldByAppointer : Option Bool
  correctionProposedToSingleAppointer : Option Bool
  listsCorrectedBySingleAppointer : Option Bool
  forwardedOnlyToCommissionMatchingConsent : Option Bool
  notForwardedBeforeCorrection : Option Bool
  everyDifferentAppointerQueriedForWrittenConsent : Option Bool
  confirmedWrittenConsentsCount : Option Nat
  notForwardedWhenNoConsentConfirmed : Option Bool
  forwardedToCommissionMatchingSoleConsent : Option Bool
  refusedWhenMultipleConsentsConfirmed : Option Bool
  deriving Repr

def article30SameAppointerCorrectionAssessment
    (listsCorrected forwardedOnlyToMatchingCommission notForwardedBeforeCorrection : Option Bool) :
    Assessment :=
  match listsCorrected with
  | some true => assessmentOf forwardedOnlyToMatchingCommission
  | some false => assessmentOf notForwardedBeforeCorrection
  | none => .unresolved

def article30DifferentAppointersResolution (confirmedCount : Option Nat)
    (notForwardedWhenNone forwardedToSoleConsent refusedWhenMultiple : Option Bool) :
    Assessment :=
  match confirmedCount with
  | none => .unresolved
  | some 0 => assessmentOf notForwardedWhenNone
  | some 1 => assessmentOf forwardedToSoleConsent
  | some _ => assessmentOf refusedWhenMultiple

def article30DuplicateObserverAssessment (facts : Article30DuplicateObserverCase) :
    Assessment :=
  match facts.samePersonNamedForDifferentPrecinctCommissions with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      match facts.nominationKind with
      | none => .unresolved
      | some .sameAppointer =>
          allRequired
            [ facts.writtenConsentForSpecificCommissionHeldByAppointer
            , facts.correctionProposedToSingleAppointer
            , assessmentAsRequiredFact
                (article30SameAppointerCorrectionAssessment
                  facts.listsCorrectedBySingleAppointer
                  facts.forwardedOnlyToCommissionMatchingConsent
                  facts.notForwardedBeforeCorrection)
            ]
      | some .differentAppointers =>
          allRequired
            [ facts.writtenConsentForSpecificCommissionHeldByAppointer
            , facts.everyDifferentAppointerQueriedForWrittenConsent
            , assessmentAsRequiredFact
                (article30DifferentAppointersResolution
                  facts.confirmedWrittenConsentsCount
                  facts.notForwardedWhenNoConsentConfirmed
                  facts.forwardedToCommissionMatchingSoleConsent
                  facts.refusedWhenMultipleConsentsConfirmed)
            ]

theorem article30_constitutional_duplicate_case_is_not_generalized :
    article30DuplicateObserverAssessment
      { samePersonNamedForDifferentPrecinctCommissions := some false
        nominationKind := none
        writtenConsentForSpecificCommissionHeldByAppointer := none
        correctionProposedToSingleAppointer := none
        listsCorrectedBySingleAppointer := none
        forwardedOnlyToCommissionMatchingConsent := none
        notForwardedBeforeCorrection := none
        everyDifferentAppointerQueriedForWrittenConsent := none
        confirmedWrittenConsentsCount := none
        notForwardedWhenNoConsentConfirmed := none
        forwardedToCommissionMatchingSoleConsent := none
        refusedWhenMultipleConsentsConfirmed := none } = .notApplicable := by
  rfl

theorem article30_constitutional_order_requires_refusal_after_multiple_confirmations :
    article30DifferentAppointersResolution (some 2) (none) (none) (some true) = .satisfied := by
  rfl

theorem article30_constitutional_order_routes_single_confirmation :
    article30DifferentAppointersResolution (some 1) (none) (some true) (none) = .satisfied := by
  rfl

theorem article30_constitutional_order_does_not_route_without_consent :
    article30DifferentAppointersResolution (some 0) (some true) (none) (none) = .satisfied := by
  rfl

theorem article30_duplicate_case_unknown_consent_is_unresolved :
    article30DifferentAppointersResolution none (none) (none) (none) = .unresolved := by
  rfl

end RFElectionLaw.Article30Semantics
