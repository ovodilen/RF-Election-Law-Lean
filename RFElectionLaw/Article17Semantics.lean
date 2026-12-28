import RFElectionLaw.Article17

/-!
# Article 17: executable semantics of voter and referendum-participant lists

Text cross-check (current edition shown by the provider as 26 July 2026):
- ConsultantPlus, Article 17:
  https://www.consultant.ru/document/cons_doc_LAW_37119/1ec07ae488cc52f723de033cfb526070706083f0/
- GARANT, Article 17:
  https://constitution.garant.ru/act/right/184566/chapter/a7b26eafd8fd23d18ca4410ac5359e0e/

The sources agree on the active text. In particular, paragraph 6 reflects
Federal Law No. 130-FZ of 2 May 2026 and applies to legal relations connected
with elections/referenda appointed after that date. Paragraph 17.1 is repealed;
paragraph 17.2 is active.

The semantic functions below model legal consequences over explicit input
facts. They do not infer citizenship, active suffrage, residence, legal
authorization, data truth, document authenticity, or the correctness of an
Article 64/65/66 route from natural-language evidence. Unknown facts remain
unresolved. This module does not promote data/coverage.json: the archived
base-act file in the repository is a user-supplied HTTP copy, not a TLS-
authenticated source archive.
-/

namespace RFElectionLaw.Article17Semantics

/-- A legal assessment distinguishes a proved breach from missing evidence
and from a rule that does not apply to the case. -/
inductive Assessment where
  | satisfied
  | violated
  | unresolved
  | notApplicable
  deriving BEq, DecidableEq, Repr

def assessmentOf : Option Bool → Assessment
  | some true => .satisfied
  | some false => .violated
  | none => .unresolved

/-- Kleene-style conjunction: a known false defeats unknown inputs. -/
def andFact (left right : Option Bool) : Option Bool :=
  match left, right with
  | some false, _ => some false
  | _, some false => some false
  | some true, some true => some true
  | _, _ => none

def andFacts : List (Option Bool) → Option Bool
  | [] => some true
  | some false :: _ => some false
  | some true :: rest => andFacts rest
  | none :: rest =>
      match andFacts rest with
      | some false => some false
      | _ => none

def orFact (left right : Option Bool) : Option Bool :=
  match left, right with
  | some true, _ => some true
  | _, some true => some true
  | some false, some false => some false
  | _, _ => none

def negateFact : Option Bool → Option Bool
  | some true => some false
  | some false => some true
  | none => none

def assessmentAsFact : Assessment → Option Bool
  | .satisfied => some true
  | .violated => some false
  | .unresolved => none
  | .notApplicable => some true

def allRequired (facts : List (Option Bool)) : Assessment :=
  assessmentOf (andFacts facts)

def anyGround (facts : List (Option Bool)) : Assessment :=
  match facts with
  | [] => .violated
  | _ =>
      match facts.foldl orFact (some false) with
      | some true => .satisfied
      | some false => .violated
      | none => .unresolved

/-- A duty is assessed only when its legal trigger is established. -/
def conditionalDuty (trigger performance : Option Bool) : Assessment :=
  match trigger with
  | some false => .notApplicable
  | some true => assessmentOf performance
  | none => .unresolved

/-- Apply a trigger to an already-computed assessment without coercing an
assessment back into a Boolean fact. -/
def conditionalAssessment (trigger : Option Bool) (result : Assessment) : Assessment :=
  match trigger with
  | some false => .notApplicable
  | some true => result
  | none => .unresolved

/-- A permission is checked only when exercised. A known non-exercise is not
a breach. An unknown action status remains unresolved: even when the trigger
is known absent, the missing fact may conceal an unauthorized action. -/
def permissionAssessment
    (trigger actionTaken conditionsMet : Option Bool) : Assessment :=
  match actionTaken with
  | some false => .notApplicable
  | some true =>
      match trigger with
      | some true => assessmentOf conditionsMet
      | some false => .violated
      | none => .unresolved
  | none => .unresolved

theorem article17_permission_unknown_action_without_trigger_stays_unresolved :
    permissionAssessment (some false) none none = .unresolved := by
  rfl

theorem article17_permission_known_nonexercise_is_not_applicable :
    permissionAssessment (some false) (some false) none = .notApplicable := by
  rfl

def atLeastDaysBefore (days : Option Nat) (minimum : Nat) : Option Bool :=
  days.map (fun value => decide (minimum ≤ value))

def atMostDaysBefore (days : Option Nat) (maximum : Nat) : Option Bool :=
  days.map (fun value => decide (value ≤ maximum))

/-! ## Stable provision identity and legal force -/

inductive Article17Provision where
  | p1 | p2 | p3 | p4 | p5 | p6 | p7 | p71 | p8 | p9 | p10 | p11
  | p12 | p13 | p14 | p15 | p151 | p152 | p16 | p17 | p171 | p172
  | p18 | p19
  deriving BEq, DecidableEq, Repr

def provisionId : Article17Provision → String
  | .p1 => "article-17/paragraph-1"
  | .p2 => "article-17/paragraph-2"
  | .p3 => "article-17/paragraph-3"
  | .p4 => "article-17/paragraph-4"
  | .p5 => "article-17/paragraph-5"
  | .p6 => "article-17/paragraph-6"
  | .p7 => "article-17/paragraph-7"
  | .p71 => "article-17/paragraph-7.1"
  | .p8 => "article-17/paragraph-8"
  | .p9 => "article-17/paragraph-9"
  | .p10 => "article-17/paragraph-10"
  | .p11 => "article-17/paragraph-11"
  | .p12 => "article-17/paragraph-12"
  | .p13 => "article-17/paragraph-13"
  | .p14 => "article-17/paragraph-14"
  | .p15 => "article-17/paragraph-15"
  | .p151 => "article-17/paragraph-15.1"
  | .p152 => "article-17/paragraph-15.2"
  | .p16 => "article-17/paragraph-16"
  | .p17 => "article-17/paragraph-17"
  | .p171 => "article-17/paragraph-17.1"
  | .p172 => "article-17/paragraph-17.2"
  | .p18 => "article-17/paragraph-18"
  | .p19 => "article-17/paragraph-19"

def provisionInventory : List Article17Provision :=
  [.p1, .p2, .p3, .p4, .p5, .p6, .p7, .p71, .p8, .p9, .p10, .p11,
   .p12, .p13, .p14, .p15, .p151, .p152, .p16, .p17, .p171, .p172,
   .p18, .p19]

def semanticProvisionIds : List String := provisionInventory.map provisionId

def activeSemanticProvisionIds : List String :=
  (provisionInventory.filter (fun p => p != .p171)).map provisionId

def provisionStatus : Article17Provision → LegalNorm.ProvisionStatus
  | .p171 => .repealed
  | _ => .active

def provisionForce : Article17Provision → Option LegalNorm.NormKind
  | .p1 => some .procedure
  | .p2 => some .duty
  | .p3 => some .duty
  | .p4 => some .procedure
  | .p5 => some .prohibition
  | .p6 => some .duty
  | .p7 => some .procedure
  | .p71 => some .responsibility
  | .p8 => some .permission
  | .p9 => some .duty
  | .p10 => some .prohibition
  | .p11 => some .duty
  | .p12 => some .duty
  | .p13 => some .duty
  | .p14 => some .duty
  | .p15 => some .duty
  | .p151 => some .procedure
  | .p152 => some .permission
  | .p16 => some .right
  | .p17 => some .permission
  | .p171 => none
  | .p172 => some .procedure
  | .p18 => some .prohibition
  | .p19 => some .permission

/-- A short verbatim anchor from each separately numbered provision. -/
def provisionQuoteAnchor : Article17Provision → String
  | .p1 => "составляются списки избирателей"
  | .p2 => "обладающие на день голосования активным избирательным правом"
  | .p3 => "достигшие на день голосования возраста 18 лет"
  | .p4 => "места его жительства на территории этого участка"
  | .p5 => "не включаются в списки избирателей"
  | .p6 => "командир воинской части формирует и уточняет"
  | .p7 => "отдельно по каждому избирательному участку"
  | .p71 => "за достоверность и полноту этих сведений"
  | .p8 => "по письменным обращениям"
  | .p9 => "при его явке в день голосования"
  | .p10 => "только на одном избирательном участке"
  | .p11 => "составляется в двух экземплярах"
  | .p12 => "подписывают председатель и секретарь комиссии"
  | .p13 => "не позднее чем за 10 дней до дня голосования"
  | .p14 => "Участковая комиссия уточняет список"
  | .p15 => "для ознакомления избирателей"
  | .p151 => "в сроки, установленные законом"
  | .p152 => "может составляться, уточняться и использоваться в электронном виде"
  | .p16 => "В течение 24 часов"
  | .p17 => "по личному письменному заявлению"
  | .p171 => "Утратил силу"
  | .p172 => "в порядке, установленном Центральной избирательной комиссией"
  | .p18 => "после окончания голосования и начала подсчета голосов"
  | .p19 => "после официального опубликования результатов"

theorem article17_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article17Coverage.expectedProvisionIds := by
  decide

theorem article17_active_semantics_exclude_repealed_paragraph :
    activeSemanticProvisionIds =
      (RFElectionLaw.article17Coverage.provisions.filter
        (fun p => decide (p.status = LegalNorm.ProvisionStatus.active))).map
          LegalNorm.Provision.id := by
  decide

theorem article17_every_provision_has_force_or_is_repealed :
    ∀ p, provisionForce p = none ↔ provisionStatus p = .repealed := by
  intro p
  cases p <;> simp [provisionForce, provisionStatus]

theorem article17_every_provision_has_a_source_anchor :
    ∀ p, (provisionQuoteAnchor p).isEmpty = false := by
  intro p
  cases p <;> decide

/-! ## Paragraphs 1–5: foundation and eligibility -/

/-- Paragraph 1: the commission must compile the list from the state
registration system and the information supplied under paragraph 6. -/
structure Paragraph1Case where
  commissionCompiledList : Option Bool
  informationDerivedFromStateRegister : Option Bool
  paragraph6InformationUsed : Option Bool
  deriving Repr

def article17Paragraph1Assessment (c : Paragraph1Case) : Assessment :=
  allRequired
    [c.commissionCompiledList, c.informationDerivedFromStateRegister,
     c.paragraph6InformationUsed]

/-- Paragraph 2: Russian citizens with active suffrage on voting day must be
included. Other eligibility restrictions are represented by the supplied
active-right fact, not inferred here. -/
structure Paragraph2Case where
  isRussianCitizen : Option Bool
  activeRightOnVotingDay : Option Bool
  includedInPrecinctList : Option Bool
  deriving Repr

def article17Paragraph2Eligibility (c : Paragraph2Case) : Option Bool :=
  andFact c.isRussianCitizen c.activeRightOnVotingDay

def article17Paragraph2Assessment (c : Paragraph2Case) : Assessment :=
  conditionalDuty (article17Paragraph2Eligibility c) c.includedInPrecinctList

/-- Paragraph 3 is a narrow alternative for foreign citizens. It is not a
general right in all elections or referenda. -/
structure Paragraph3Case where
  isForeignCitizen : Option Bool
  localGovernmentElectionOrLocalReferendum : Option Bool
  internationalTreatyGrantsLocalRight : Option Bool
  ageAtLeast18OnVotingDay : Option Bool
  excludedByArticle4Paragraph3 : Option Bool
  permanentlyResidesInMunicipality : Option Bool
  includedInList : Option Bool
  deriving Repr

def article17Paragraph3Eligibility (c : Paragraph3Case) : Option Bool :=
  andFacts
    [ c.isForeignCitizen
    , c.localGovernmentElectionOrLocalReferendum
    , c.internationalTreatyGrantsLocalRight
    , c.ageAtLeast18OnVotingDay
    , negateFact c.excludedByArticle4Paragraph3
    , c.permanentlyResidesInMunicipality
    ]

def article17Paragraph3Assessment (c : Paragraph3Case) : Assessment :=
  conditionalDuty (article17Paragraph3Eligibility c) c.includedInList

/-- Paragraph 4 distinguishes the normal residence route, a stay ground
expressly authorized by law, and the special "at one's location" route under
Article 64(16). The territorial location must be established by an authorized
actor in every route. -/
inductive InclusionBasis where
  | residence
  | legallyAuthorizedStay
  | article64Paragraph16Location
  | noLegalBasis
  deriving BEq, DecidableEq, Repr

structure Paragraph4Case where
  basis : InclusionBasis
  hasActiveRight : Option Bool
  locationWithinPrecinct : Option Bool
  locationEstablishedByAuthorizedActor : Option Bool
  stayGroundAuthorizedByLaw : Option Bool
  article64Paragraph16Complied : Option Bool
  inclusionMade : Option Bool
  deriving Repr

def article17Paragraph4Basis (c : Paragraph4Case) : Option Bool :=
  match c.basis with
  | .residence =>
      andFacts
        [c.hasActiveRight, c.locationWithinPrecinct,
         c.locationEstablishedByAuthorizedActor]
  | .legallyAuthorizedStay =>
      andFacts
        [c.hasActiveRight, c.locationWithinPrecinct,
         c.stayGroundAuthorizedByLaw,
         c.locationEstablishedByAuthorizedActor]
  | .article64Paragraph16Location =>
      andFacts
        [c.hasActiveRight, c.locationWithinPrecinct,
         c.locationEstablishedByAuthorizedActor,
         c.article64Paragraph16Complied]
  | .noLegalBasis => some false

def article17Paragraph4Assessment (c : Paragraph4Case) : Assessment :=
  permissionAssessment (article17Paragraph4Basis c) c.inclusionMade
    (article17Paragraph4Basis c)

/-- Paragraph 5 excludes a specified group of conscripts from local-election
and local-referendum lists and from the corresponding voter denominator. -/
structure Paragraph5Case where
  isConscript : Option Bool
  unitLocatedInMunicipality : Option Bool
  residenceWasInMunicipalityBeforeConscription : Option Bool
  eventIsLocalElectionOrReferendum : Option Bool
  includedInList : Option Bool
  countedInVoterNumber : Option Bool
  deriving Repr

def article17Paragraph5Trigger (c : Paragraph5Case) : Option Bool :=
  andFacts
    [ c.isConscript
    , c.unitLocatedInMunicipality
    , negateFact c.residenceWasInMunicipalityBeforeConscription
    , c.eventIsLocalElectionOrReferendum
    ]

def article17Paragraph5Assessment (c : Paragraph5Case) : Assessment :=
  conditionalDuty (article17Paragraph5Trigger c)
    (andFacts [negateFact c.includedInList, negateFact c.countedInVoterNumber])

/-! ## Paragraphs 6–10: information, list preparation and uniqueness -/

/-- Paragraph 6 includes three information channels: the general state
registration system, unit commanders for the named military population, and
heads of temporary-stay organizations for persons staying there. -/
structure Paragraph6Case where
  informationFormedUsingStateRegister : Option Bool
  qualifyingMilitaryInformation : Option Bool
  commanderFormsAndUpdatesMilitaryInformation : Option Bool
  qualifyingTemporaryStayInformation : Option Bool
  organizationHeadSubmitsTemporaryStayInformation : Option Bool
  sentByAuthorizedBodyOrOfficer : Option Bool
  territorialCommissionExists : Option Bool
  lawRequiresPrecinctCommissionDestination : Option Bool
  routedToTerritorialCommission : Option Bool
  routedToDistrictCommission : Option Bool
  routedToPrecinctCommission : Option Bool
  deliveredImmediatelyAfterAppointmentOrFormation : Option Bool
  deriving Repr

def article17Paragraph6DestinationRoute (c : Paragraph6Case) : Option Bool :=
  match c.lawRequiresPrecinctCommissionDestination with
  | some true => c.routedToPrecinctCommission
  | some false =>
      match c.territorialCommissionExists with
      | some true => c.routedToTerritorialCommission
      | some false => c.routedToDistrictCommission
      | none => none
  | none => none

def article17Paragraph6Assessment (c : Paragraph6Case) : Assessment :=
  allRequired
    [ c.informationFormedUsingStateRegister
    , if c.qualifyingMilitaryInformation = some true
      then c.commanderFormsAndUpdatesMilitaryInformation else
        if c.qualifyingMilitaryInformation = some false then some true else none
    , if c.qualifyingTemporaryStayInformation = some true
      then c.organizationHeadSubmitsTemporaryStayInformation else
        if c.qualifyingTemporaryStayInformation = some false then some true else none
    , c.sentByAuthorizedBodyOrOfficer
    , article17Paragraph6DestinationRoute c
    , c.deliveredImmediatelyAfterAppointmentOrFormation
    ]

/-- Paragraph 6's amended wording applies to relationships connected with
elections/referenda appointed after 2 May 2026. The prior version is not
silently treated as the current version for earlier appointments. -/
structure Paragraph6TransitionFacts where
  appointedAfter2May2026 : Option Bool
  deriving Repr

def article17Paragraph6CurrentWordingApplies
    (facts : Paragraph6TransitionFacts) : Option Bool :=
  facts.appointedAfter2May2026

/-- Paragraph 7: one list per precinct, compiled by the relevant commission,
from information supplied in the prescribed form by an authorized actor.
"including using GAS Vybory" is represented as an available method, not as
a universal mandatory condition. -/
structure Paragraph7Case where
  compiledByRelevantCommission : Option Bool
  separateListForEachPrecinct : Option Bool
  informationSuppliedInPrescribedForm : Option Bool
  informationSuppliedByAuthorizedActor : Option Bool
  usedGasVybory : Option Bool
  deriving Repr

def article17Paragraph7Assessment (c : Paragraph7Case) : Assessment :=
  allRequired
    [ c.compiledByRelevantCommission
    , c.separateListForEachPrecinct
    , c.informationSuppliedInPrescribedForm
    , c.informationSuppliedByAuthorizedActor
    ]

theorem article17_p7_gas_vybory_is_not_a_condition_for_every_list :
    article17Paragraph7Assessment
      { compiledByRelevantCommission := some true
        separateListForEachPrecinct := some true
        informationSuppliedInPrescribedForm := some true
        informationSuppliedByAuthorizedActor := some true
        usedGasVybory := some false } = .satisfied := by
  rfl

/-- Paragraph 7.1 makes the information supplier responsible for its
accuracy, completeness and timely submission. -/
structure Paragraph7_1Case where
  suppliedVoterInformation : Option Bool
  informationAccurate : Option Bool
  informationComplete : Option Bool
  submittedOnTime : Option Bool
  deriving Repr

def article17Paragraph7_1Assessment (c : Paragraph7_1Case) : Assessment :=
  conditionalDuty c.suppliedVoterInformation
    (andFacts [c.informationAccurate, c.informationComplete, c.submittedOnTime])

/-- Paragraph 8 is a permission for overseas precinct commissions at federal
elections and the Russian Federation referendum. The application form depends
on whether the application is made before or on voting day. -/
inductive Paragraph8ApplicationKind where
  | written
  | oral
  deriving BEq, DecidableEq, Repr

structure Paragraph8Case where
  isRussianCitizen : Option Bool
  hasActiveRight : Option Bool
  eventIsFederalElectionOrFederalReferendum : Option Bool
  commissionFormedAtOverseasPrecinct : Option Bool
  applicantPermanentlyResidesAbroadOrOnLongTrip : Option Bool
  applicationMadeOnVotingDay : Option Bool
  applicationKind : Option Paragraph8ApplicationKind
  applicantAppearedBeforeCommission : Option Bool
  commissionCompiledList : Option Bool
  deriving Repr

def article17Paragraph8Conditions (c : Paragraph8Case) : Option Bool :=
  andFacts
    [ c.isRussianCitizen
    , c.hasActiveRight
    , c.eventIsFederalElectionOrFederalReferendum
    , c.commissionFormedAtOverseasPrecinct
    , c.applicantPermanentlyResidesAbroadOrOnLongTrip
    , match c.applicationMadeOnVotingDay, c.applicationKind with
      | some false, some .written => some true
      | some true, some .oral => c.applicantAppearedBeforeCommission
      | some false, some .oral => some false
      | some true, some .written => some false
      | _, _ => none
    ]

def article17Paragraph8Assessment (c : Paragraph8Case) : Assessment :=
  permissionAssessment (article17Paragraph8Conditions c)
    c.commissionCompiledList (article17Paragraph8Conditions c)

theorem article17_p8_foreign_citizen_cannot_use_overseas_list_permission :
    article17Paragraph8Assessment
      { isRussianCitizen := some false
        hasActiveRight := some true
        eventIsFederalElectionOrFederalReferendum := some true
        commissionFormedAtOverseasPrecinct := some true
        applicantPermanentlyResidesAbroadOrOnLongTrip := some true
        applicationMadeOnVotingDay := some false
        applicationKind := some .written
        applicantAppearedBeforeCommission := none
        commissionCompiledList := some true } = .violated := by
  rfl

theorem article17_p8_applicant_without_active_right_cannot_use_permission :
    article17Paragraph8Assessment
      { isRussianCitizen := some true
        hasActiveRight := some false
        eventIsFederalElectionOrFederalReferendum := some true
        commissionFormedAtOverseasPrecinct := some true
        applicantPermanentlyResidesAbroadOrOnLongTrip := some true
        applicationMadeOnVotingDay := some false
        applicationKind := some .written
        applicantAppearedBeforeCommission := none
        commissionCompiledList := some true } = .violated := by
  rfl

theorem article17_p8_unknown_citizenship_stays_unresolved :
    article17Paragraph8Assessment
      { isRussianCitizen := none
        hasActiveRight := some true
        eventIsFederalElectionOrFederalReferendum := some true
        commissionFormedAtOverseasPrecinct := some true
        applicantPermanentlyResidesAbroadOrOnLongTrip := some true
        applicationMadeOnVotingDay := some false
        applicationKind := some .written
        applicantAppearedBeforeCommission := none
        commissionCompiledList := some true } = .unresolved := by
  rfl

theorem article17_p8_unknown_active_right_stays_unresolved :
    article17Paragraph8Assessment
      { isRussianCitizen := some true
        hasActiveRight := none
        eventIsFederalElectionOrFederalReferendum := some true
        commissionFormedAtOverseasPrecinct := some true
        applicantPermanentlyResidesAbroadOrOnLongTrip := some true
        applicationMadeOnVotingDay := some false
        applicationKind := some .written
        applicantAppearedBeforeCommission := none
        commissionCompiledList := some true } = .unresolved := by
  rfl

theorem article17_p8_written_application_before_voting_permits_list :
    article17Paragraph8Assessment
      { isRussianCitizen := some true
        hasActiveRight := some true
        eventIsFederalElectionOrFederalReferendum := some true
        commissionFormedAtOverseasPrecinct := some true
        applicantPermanentlyResidesAbroadOrOnLongTrip := some true
        applicationMadeOnVotingDay := some false
        applicationKind := some .written
        applicantAppearedBeforeCommission := none
        commissionCompiledList := some true } = .satisfied := by
  rfl

theorem article17_p8_oral_application_on_voting_day_requires_appearance :
    article17Paragraph8Assessment
      { isRussianCitizen := some true
        hasActiveRight := some true
        eventIsFederalElectionOrFederalReferendum := some true
        commissionFormedAtOverseasPrecinct := some true
        applicantPermanentlyResidesAbroadOrOnLongTrip := some true
        applicationMadeOnVotingDay := some true
        applicationKind := some .oral
        applicantAppearedBeforeCommission := some false
        commissionCompiledList := some true } = .violated := by
  rfl

theorem article17_p8_oral_application_on_voting_day_after_appearance_permits_list :
    article17Paragraph8Assessment
      { isRussianCitizen := some true
        hasActiveRight := some true
        eventIsFederalElectionOrFederalReferendum := some true
        commissionFormedAtOverseasPrecinct := some true
        applicantPermanentlyResidesAbroadOrOnLongTrip := some true
        applicationMadeOnVotingDay := some true
        applicationKind := some .oral
        applicantAppearedBeforeCommission := some true
        commissionCompiledList := some true } = .satisfied := by
  rfl

/-- Paragraph 9 is a mandatory inclusion route for an eligible Russian citizen
abroad on voting day in a federal election or federal referendum, if early
voting was not possible and the citizen appears at the overseas precinct. -/
structure Paragraph9Case where
  isRussianCitizen : Option Bool
  hasActiveRight : Option Bool
  eventIsFederalElectionOrReferendum : Option Bool
  outsideRussianTerritoryOnVotingDay : Option Bool
  couldNotVoteEarly : Option Bool
  appearedAtOverseasPrecinctOnVotingDay : Option Bool
  includedByCommission : Option Bool
  deriving Repr

def article17Paragraph9Trigger (c : Paragraph9Case) : Option Bool :=
  andFacts
    [ c.isRussianCitizen, c.hasActiveRight,
      c.eventIsFederalElectionOrReferendum,
      c.outsideRussianTerritoryOnVotingDay, c.couldNotVoteEarly,
      c.appearedAtOverseasPrecinctOnVotingDay ]

def article17Paragraph9Assessment (c : Paragraph9Case) : Assessment :=
  conditionalDuty (article17Paragraph9Trigger c) c.includedByCommission

/-- Paragraph 10: no more than one precinct list for the same election or
referendum. A detected duplicate must be corrected before transfer of lists
to precinct commissions. -/
structure Paragraph10Case where
  sameElectionOrReferendum : Option Bool
  listCountAtTransfer : Option Nat
  duplicateDetectedByTerritorialOrDistrictCommission : Option Bool
  duplicateCorrectedBeforeTransfer : Option Bool
  deriving Repr

/-- At the time lists are transferred to precinct commissions, the person
must appear on no more than one list for the same election or referendum. -/
def article17Paragraph10Assessment (c : Paragraph10Case) : Assessment :=
  match c.sameElectionOrReferendum, c.listCountAtTransfer with
  | some false, _ => .notApplicable
  | none, _ => .unresolved
  | some true, none => .unresolved
  | some true, some count =>
      assessmentOf (some (decide (count ≤ 1)))

/-- Once a duplicate has been detected by the territorial or district
commission, the error must be corrected before the lists are handed over. -/
def article17Paragraph10DuplicateCorrectionAssessment
    (c : Paragraph10Case) : Assessment :=
  conditionalDuty
    (andFact c.sameElectionOrReferendum
      c.duplicateDetectedByTerritorialOrDistrictCommission)
    c.duplicateCorrectedBeforeTransfer

theorem article17_p10_exactly_one_precinct_is_permitted :
    article17Paragraph10Assessment
      { sameElectionOrReferendum := some true
        listCountAtTransfer := some 1
        duplicateDetectedByTerritorialOrDistrictCommission := none
        duplicateCorrectedBeforeTransfer := none } = .satisfied := by
  rfl

theorem article17_p10_two_precinct_lists_at_transfer_are_a_breach :
    article17Paragraph10Assessment
      { sameElectionOrReferendum := some true
        listCountAtTransfer := some 2
        duplicateDetectedByTerritorialOrDistrictCommission := some true
        duplicateCorrectedBeforeTransfer := some true } = .violated := by
  rfl

theorem article17_p10_detected_duplicate_must_be_corrected_before_transfer :
    article17Paragraph10DuplicateCorrectionAssessment
      { sameElectionOrReferendum := some true
        listCountAtTransfer := some 2
        duplicateDetectedByTerritorialOrDistrictCommission := some true
        duplicateCorrectedBeforeTransfer := some false } = .violated := by
  rfl

theorem article17_p10_other_campaign_does_not_trigger_duplicate_correction :
    article17Paragraph10DuplicateCorrectionAssessment
      { sameElectionOrReferendum := some false
        listCountAtTransfer := some 2
        duplicateDetectedByTerritorialOrDistrictCommission := some true
        duplicateCorrectedBeforeTransfer := some false } = .notApplicable := by
  rfl

/-! ## Paragraphs 11–15.2: document structure, custody and publication -/

/-- Paragraph 11: the two-copy list and its required identity and ballot
accounting fields. Additional day/month of birth applies at age 18. -/
structure Paragraph11Case where
  copiesPrepared : Option Nat
  permittedOrderingUsed : Option Bool
  surnamePresent : Option Bool
  givenNamePresent : Option Bool
  patronymicPresent : Option Bool
  yearOfBirthPresent : Option Bool
  dayAndMonthOfBirthPresentForAge18 : Option Bool
  addressPresent : Option Bool
  ageExactly18 : Option Bool
  signatureSlotForEachBallot : Option Bool
  passportOrReplacementDocumentSeriesAndNumberSlot : Option Bool
  totalsPerElectionAndReferendumType : Option Bool
  ballotIssuingCommissionMemberSignatureSlot : Option Bool
  deriving Repr

def article17Paragraph11Assessment (c : Paragraph11Case) : Assessment :=
  allRequired
    [ c.copiesPrepared.map (fun n => decide (n = 2))
    , c.permittedOrderingUsed
    , c.surnamePresent
    , c.givenNamePresent
    , c.patronymicPresent
    , c.yearOfBirthPresent
    , if c.ageExactly18 = some true then c.dayAndMonthOfBirthPresentForAge18
      else if c.ageExactly18 = some false then some true else none
    , c.addressPresent
    , c.signatureSlotForEachBallot
    , c.passportOrReplacementDocumentSeriesAndNumberSlot
    , c.totalsPerElectionAndReferendumType
    , c.ballotIssuingCommissionMemberSignatureSlot
    ]

theorem article17_p11_patronymic_is_an_enumerated_list_field :
    article17Paragraph11Assessment
      { copiesPrepared := some 2
        permittedOrderingUsed := some true
        surnamePresent := some true
        givenNamePresent := some true
        patronymicPresent := some false
        yearOfBirthPresent := some true
        dayAndMonthOfBirthPresentForAge18 := some false
        addressPresent := some true
        ageExactly18 := some false
        signatureSlotForEachBallot := some true
        passportOrReplacementDocumentSeriesAndNumberSlot := some true
        totalsPerElectionAndReferendumType := some true
        ballotIssuingCommissionMemberSignatureSlot := some true } = .violated := by
  decide

/-- Paragraph 12: signature rules differ for a special precinct located in a
military unit or a remote/hard-to-reach locality. -/
structure Paragraph12Case where
  specialPrecinct : Option Bool
  firstCopySignedByCompilingCommissionChairAndSecretary : Option Bool
  firstCopySignedByPrecinctCommissionChairAndSecretary : Option Bool
  relevantCommissionSealApplied : Option Bool
  secondCopyProcedureAndDeadlinesSetByOrganizingCommission : Option Bool
  deriving Repr

def article17Paragraph12Assessment (c : Paragraph12Case) : Assessment :=
  allRequired
    [ if c.specialPrecinct = some true then
        c.firstCopySignedByPrecinctCommissionChairAndSecretary
      else if c.specialPrecinct = some false then
        c.firstCopySignedByCompilingCommissionChairAndSecretary
      else none
    , c.relevantCommissionSealApplied
    , c.secondCopyProcedureAndDeadlinesSetByOrganizingCommission
    ]

/-- Paragraph 13: handover by an act no later than ten days before voting.
If the list is split into books, they must be bound and certified by the
preceding day. -/
structure Paragraph13Case where
  firstCopyTransferredByAct : Option Bool
  daysBeforeVotingAtTransfer : Option Nat
  splitIntoSeparateBooks : Option Bool
  booksBound : Option Bool
  daysBeforeVotingAtBookBinding : Option Nat
  booksSealedByPrecinctCommission : Option Bool
  booksSignedByPrecinctChair : Option Bool
  deriving Repr

def article17Paragraph13Assessment (c : Paragraph13Case) : Assessment :=
  allRequired
    [ c.firstCopyTransferredByAct
    , atLeastDaysBefore c.daysBeforeVotingAtTransfer 10
    , if c.splitIntoSeparateBooks = some true then
        andFacts
          [ c.booksBound
          , atLeastDaysBefore c.daysBeforeVotingAtBookBinding 1
          , c.booksSealedByPrecinctCommission
          , c.booksSignedByPrecinctChair
          ]
      else if c.splitIntoSeparateBooks = some false then some true else none
    ]

theorem article17_p13_ten_day_boundary_is_inclusive :
    article17Paragraph13Assessment
      { firstCopyTransferredByAct := some true
        daysBeforeVotingAtTransfer := some 10
        splitIntoSeparateBooks := some false
        booksBound := none
        daysBeforeVotingAtBookBinding := none
        booksSealedByPrecinctCommission := none
        booksSignedByPrecinctChair := none } = .satisfied ∧
    article17Paragraph13Assessment
      { firstCopyTransferredByAct := some true
        daysBeforeVotingAtTransfer := some 9
        splitIntoSeparateBooks := some false
        booksBound := none
        daysBeforeVotingAtBookBinding := none
        booksSealedByPrecinctCommission := none
        booksSignedByPrecinctChair := none } = .violated := by
  decide

/-- Paragraph 14: the precinct commission verifies and clarifies the list
through the prescribed inter-agency process, then signs and seals it by the
day before voting. -/
structure Paragraph14Case where
  listVerifiedAndUpdated : Option Bool
  interactionProcedureFollowed : Option Bool
  signedByPrecinctChairAndSecretary : Option Bool
  sealedByPrecinctCommission : Option Bool
  daysBeforeVotingAtFinalization : Option Nat
  deriving Repr

def article17Paragraph14Assessment (c : Paragraph14Case) : Assessment :=
  allRequired
    [ c.listVerifiedAndUpdated
    , c.interactionProcedureFollowed
    , c.signedByPrecinctChairAndSecretary
    , c.sealedByPrecinctCommission
    , atLeastDaysBefore c.daysBeforeVotingAtFinalization 1
    ]

/-- Paragraph 15: the list is made available for inspection and additional
clarification ten days before voting. -/
structure Paragraph15Case where
  madeAvailableForInspection : Option Bool
  madeAvailableForAdditionalClarification : Option Bool
  daysBeforeVoting : Option Nat
  deriving Repr

def article17Paragraph15Assessment (c : Paragraph15Case) : Assessment :=
  allRequired
    [ c.madeAvailableForInspection
    , c.madeAvailableForAdditionalClarification
    , atLeastDaysBefore c.daysBeforeVoting 10
    ]

/-- Paragraph 15.1 changes the applicable preparation/transfer/inspection
timing only when early voting under Article 65(1) is held. -/
structure Paragraph15_1Case where
  earlyVotingUnderArticle65Paragraph1 : Option Bool
  timingEstablishedByApplicableLaw : Option Bool
  preparationFollowsSpecialTiming : Option Bool
  transferFollowsSpecialTiming : Option Bool
  inspectionFollowsSpecialTiming : Option Bool
  deriving Repr

def article17Paragraph15_1Assessment (c : Paragraph15_1Case) : Assessment :=
  conditionalDuty c.earlyVotingUnderArticle65Paragraph1
    (andFacts
      [ c.timingEstablishedByApplicableLaw
      , c.preparationFollowsSpecialTiming
      , c.transferFollowsSpecialTiming
      , c.inspectionFollowsSpecialTiming
      ])

/-- Paragraph 15.2 permits electronic lists under different rule-makers
depending on the election level. A copy after the final voting day is
mandatory when the electronic list route is used. -/
inductive Article17EventLevel where
  | federalStateElection
  | federalReferendum
  | otherElectionOrReferendum
  deriving BEq, DecidableEq, Repr

inductive Article17ElectronicCopyForm where
  | paper
  | electronic
  deriving BEq, DecidableEq, Repr

structure Paragraph15_2Case where
  electronicListUsed : Option Bool
  eventLevel : Article17EventLevel
  procedureSetByCentralElectionCommission : Option Bool
  procedureSetBySubjectElectionCommission : Option Bool
  compliesWithCentralElectionCommissionRequirements : Option Bool
  copyMadeImmediatelyAfterFinalVotingTime : Option Bool
  copyForm : Option Article17ElectronicCopyForm
  paperCopySignedByChairAndSecretary : Option Bool
  paperCopySealedByPrecinctCommission : Option Bool
  electronicCopySignedByElectronicSignaturesOfChairAndSecretary : Option Bool
  storedUnderElectionDocumentationRules : Option Bool
  deriving Repr

def article17Paragraph15_2Assessment (c : Paragraph15_2Case) : Assessment :=
  match c.electronicListUsed with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      allRequired
        [ (match c.eventLevel with
          | .federalStateElection | .federalReferendum =>
              c.procedureSetByCentralElectionCommission
          | .otherElectionOrReferendum =>
              c.procedureSetBySubjectElectionCommission)
        , c.compliesWithCentralElectionCommissionRequirements
        , c.copyMadeImmediatelyAfterFinalVotingTime
        , (match c.copyForm with
          | some .paper =>
              andFacts
                [ c.paperCopySignedByChairAndSecretary
                , c.paperCopySealedByPrecinctCommission
                ]
          | some .electronic =>
              c.electronicCopySignedByElectronicSignaturesOfChairAndSecretary
          | none => none)
        , c.storedUnderElectionDocumentationRules
        ]

/-! ## Paragraph 16: applications, appeals and removal from a finalized list -/

/-- The request is reviewed within 24 hours ordinarily; on voting day it must
be reviewed within two hours and before voting ends. -/
inductive CorrectionDisposition where
  | corrected
  | rejected
  deriving BEq, DecidableEq, Repr

structure Paragraph16CorrectionCase where
  applicantHasActiveRight : Option Bool
  applicationSubmittedToPrecinctCommission : Option Bool
  votingDay : Option Bool
  elapsedMinutes : Option Nat
  votingStillOpen : Option Bool
  submittedInformationChecked : Option Bool
  submittedDocumentsChecked : Option Bool
  disposition : Option CorrectionDisposition
  errorCorrected : Option Bool
  rejectionReasonsSpecified : Option Bool
  certifiedRejectionCopyDelivered : Option Bool
  deriving Repr

def article17Paragraph16Deadline (c : Paragraph16CorrectionCase) : Option Bool :=
  match c.votingDay, c.elapsedMinutes with
  | some false, some minutes => some (decide (minutes ≤ 1440))
  | some true, some minutes =>
      andFact (some (decide (minutes ≤ 120))) c.votingStillOpen
  | _, _ => none

def article17Paragraph16DispositionComplies
    (c : Paragraph16CorrectionCase) : Option Bool :=
  match c.disposition with
  | some .corrected =>
      andFact c.applicantHasActiveRight c.errorCorrected
  | some .rejected =>
      andFacts [c.rejectionReasonsSpecified, c.certifiedRejectionCopyDelivered]
  | none => none

/-- Filing an application is a citizen's right, not a duty of every elector.
The commission's review duty is triggered only when an application is actually
submitted. A person without active suffrage may be rejected with reasons; the
commission must not add that person to the list. -/
def article17Paragraph16CorrectionAssessment
    (c : Paragraph16CorrectionCase) : Assessment :=
  conditionalAssessment c.applicationSubmittedToPrecinctCommission
    (allRequired
      [ article17Paragraph16Deadline c
      , c.submittedInformationChecked
      , c.submittedDocumentsChecked
      , article17Paragraph16DispositionComplies c
      ])

theorem article17_p16_no_application_does_not_trigger_review_duty :
    article17Paragraph16CorrectionAssessment
      { applicantHasActiveRight := none
        applicationSubmittedToPrecinctCommission := some false
        votingDay := none
        elapsedMinutes := none
        votingStillOpen := none
        submittedInformationChecked := none
        submittedDocumentsChecked := none
        disposition := none
        errorCorrected := none
        rejectionReasonsSpecified := none
        certifiedRejectionCopyDelivered := none } = .notApplicable := by
  rfl

theorem article17_p16_ineligible_applicant_may_be_rejected_with_reasons :
    article17Paragraph16CorrectionAssessment
      { applicantHasActiveRight := some false
        applicationSubmittedToPrecinctCommission := some true
        votingDay := some false
        elapsedMinutes := some 60
        votingStillOpen := some true
        submittedInformationChecked := some true
        submittedDocumentsChecked := some true
        disposition := some .rejected
        errorCorrected := none
        rejectionReasonsSpecified := some true
        certifiedRejectionCopyDelivered := some true } = .satisfied := by
  rfl

theorem article17_p16_ineligible_applicant_must_not_be_added :
    article17Paragraph16CorrectionAssessment
      { applicantHasActiveRight := some false
        applicationSubmittedToPrecinctCommission := some true
        votingDay := some false
        elapsedMinutes := some 60
        votingStillOpen := some true
        submittedInformationChecked := some true
        submittedDocumentsChecked := some true
        disposition := some .corrected
        errorCorrected := some true
        rejectionReasonsSpecified := none
        certifiedRejectionCopyDelivered := none } = .violated := by
  rfl

theorem article17_p16_voting_day_two_hour_boundary_is_inclusive :
    article17Paragraph16Deadline
      { applicantHasActiveRight := some true
        applicationSubmittedToPrecinctCommission := some true
        votingDay := some true
        elapsedMinutes := some 120
        votingStillOpen := some true
        submittedInformationChecked := some true
        submittedDocumentsChecked := some true
        disposition := some .corrected
        errorCorrected := some true
        rejectionReasonsSpecified := none
        certifiedRejectionCopyDelivered := none } = some true ∧
    article17Paragraph16Deadline
      { applicantHasActiveRight := some true
        applicationSubmittedToPrecinctCommission := some true
        votingDay := some true
        elapsedMinutes := some 121
        votingStillOpen := some true
        submittedInformationChecked := some true
        submittedDocumentsChecked := some true
        disposition := some .corrected
        errorCorrected := some true
        rejectionReasonsSpecified := none
        certifiedRejectionCopyDelivered := none } = some false := by
  decide

/-- An appeal must be decided within three days; in the final three days
before voting and on voting day it must be decided immediately. -/
structure Paragraph16AppealCase where
  appealFiled : Option Bool
  daysBeforeVotingAtAppeal : Option Nat
  decidedImmediately : Option Bool
  elapsedDaysUntilDecision : Option Nat
  deriving Repr

def article17Paragraph16AppealDeadline (c : Paragraph16AppealCase) : Option Bool :=
  match c.daysBeforeVotingAtAppeal with
  | none => none
  | some days =>
      if days ≤ 3 then c.decidedImmediately
      else atMostDaysBefore c.elapsedDaysUntilDecision 3

def article17Paragraph16AppealAssessment (c : Paragraph16AppealCase) : Assessment :=
  conditionalDuty c.appealFiled (article17Paragraph16AppealDeadline c)

/-- Removal after the first copy has been signed and sealed requires official
documents and a traceable reason/date in both the list and GAS Vybory. -/
structure Paragraph16RemovalCase where
  listAlreadySignedAndSealed : Option Bool
  removalMade : Option Bool
  basedOnOfficialDocuments : Option Bool
  dateAndReasonRecordedInList : Option Bool
  dateAndReasonRecordedInGasVybory : Option Bool
  entrySignedByPrecinctChair : Option Bool
  signatureDateRecorded : Option Bool
  deriving Repr

def article17Paragraph16RemovalAssessment (c : Paragraph16RemovalCase) : Assessment :=
  conditionalDuty
    (andFact c.listAlreadySignedAndSealed c.removalMade)
    (andFacts
      [ c.basedOnOfficialDocuments
      , c.dateAndReasonRecordedInList
      , c.dateAndReasonRecordedInGasVybory
      , c.entrySignedByPrecinctChair
      , c.signatureDateRecorded
      ])

/-- Any Russian citizen may notify the precinct commission of a change to
the Article 16(5) information of a person in that precinct list. This is a
right, not an obligation on every citizen. -/
structure Paragraph16NoticeCase where
  notifierIsRussianCitizen : Option Bool
  reportsArticle16Paragraph5DataChange : Option Bool
  noticeSubmitted : Option Bool
  deriving Repr

def article17Paragraph16NoticeAssessment (c : Paragraph16NoticeCase) : Assessment :=
  permissionAssessment
    (andFact c.notifierIsRussianCitizen c.reportsArticle16Paragraph5DataChange)
    c.noticeSubmitted (some true)

/-! ## Paragraph 17: alternative inclusion at a temporary-stay precinct -/

inductive Paragraph17ElectorCategory where
  | temporaryStay
  | continuousCycleWorkWithNonReducibleShift
  | conscriptOutsideUnit
  | rotationalWork
  | hospital
  | detentionOfSuspectOrAccused
  | noResidenceRegistration
  deriving BEq, DecidableEq, Repr

structure Paragraph17FirstBranchCase where
  article64Paragraph16LocationRouteAvailable : Option Bool
  category : Paragraph17ElectorCategory
  personalWrittenApplication : Option Bool
  daysBeforeVotingAtApplication : Option Nat
  commissionDecidedToInclude : Option Bool
  includedAtTemporaryStayPrecinct : Option Bool
  deriving Repr

def paragraph17FirstBranchCategory (category : Paragraph17ElectorCategory) : Bool :=
  match category with
  | .temporaryStay | .continuousCycleWorkWithNonReducibleShift
  | .conscriptOutsideUnit | .rotationalWork => true
  | .hospital | .detentionOfSuspectOrAccused | .noResidenceRegistration => false

def article17Paragraph17FirstBranchConditions
    (c : Paragraph17FirstBranchCase) : Option Bool :=
  andFacts
    [ negateFact c.article64Paragraph16LocationRouteAvailable
    , some (paragraph17FirstBranchCategory c.category)
    , c.personalWrittenApplication
    , atLeastDaysBefore c.daysBeforeVotingAtApplication 3
    ]

def article17Paragraph17FirstBranchAssessment
    (c : Paragraph17FirstBranchCase) : Assessment :=
  permissionAssessment
    (article17Paragraph17FirstBranchConditions c)
    c.includedAtTemporaryStayPrecinct
    (andFact (article17Paragraph17FirstBranchConditions c)
      c.commissionDecidedToInclude)

theorem article17_p17_first_branch_inclusion_requires_commission_decision :
    article17Paragraph17FirstBranchAssessment
      { article64Paragraph16LocationRouteAvailable := some false
        category := .temporaryStay
        personalWrittenApplication := some true
        daysBeforeVotingAtApplication := some 3
        commissionDecidedToInclude := some false
        includedAtTemporaryStayPrecinct := some true } = .violated := by
  rfl

structure Paragraph17SecondBranchCase where
  article64Paragraph16LocationRouteAvailable : Option Bool
  category : Paragraph17ElectorCategory
  couldNotApplyForLocationInclusion : Option Bool
  personalWrittenApplication : Option Bool
  applicationSubmittedBy14LocalTimeOnPreviousDay : Option Bool
  commissionDecidedToInclude : Option Bool
  includedAtTemporaryStayPrecinct : Option Bool
  deriving Repr

def paragraph17SecondBranchCategory (category : Paragraph17ElectorCategory) : Bool :=
  match category with
  | .hospital | .detentionOfSuspectOrAccused
  | .conscriptOutsideUnit | .rotationalWork => true
  | .temporaryStay | .continuousCycleWorkWithNonReducibleShift
  | .noResidenceRegistration => false

def article17Paragraph17SecondBranchConditions
    (c : Paragraph17SecondBranchCase) : Option Bool :=
  andFacts
    [ c.article64Paragraph16LocationRouteAvailable
    , some (paragraph17SecondBranchCategory c.category)
    , c.couldNotApplyForLocationInclusion
    , c.personalWrittenApplication
    , c.applicationSubmittedBy14LocalTimeOnPreviousDay
    ]

def article17Paragraph17SecondBranchAssessment
    (c : Paragraph17SecondBranchCase) : Assessment :=
  permissionAssessment
    (article17Paragraph17SecondBranchConditions c)
    c.includedAtTemporaryStayPrecinct
    (andFact (article17Paragraph17SecondBranchConditions c)
      c.commissionDecidedToInclude)

theorem article17_p17_second_branch_inclusion_requires_commission_decision :
    article17Paragraph17SecondBranchAssessment
      { article64Paragraph16LocationRouteAvailable := some true
        category := .hospital
        couldNotApplyForLocationInclusion := some true
        personalWrittenApplication := some true
        applicationSubmittedBy14LocalTimeOnPreviousDay := some true
        commissionDecidedToInclude := some false
        includedAtTemporaryStayPrecinct := some true } = .violated := by
  rfl

/-- When a person is included at a temporary-stay precinct, information is
sent to the home precinct and the temporary inclusion is marked there. GAS
Vybory is an expressly named transmission channel, but the wording "including"
does not make it the only possible channel. -/
structure Paragraph17TransferCase where
  includedAtTemporaryStayPrecinct : Option Bool
  informationSentToHomePrecinct : Option Bool
  homeListMarkedWithTemporaryPrecinctNumber : Option Bool
  gasVyboryUsedForTransmission : Option Bool
  deriving Repr

def article17Paragraph17TransferAssessment (c : Paragraph17TransferCase) : Assessment :=
  conditionalDuty c.includedAtTemporaryStayPrecinct
    (andFacts
      [ c.informationSentToHomePrecinct
      , c.homeListMarkedWithTemporaryPrecinctNumber
      ])

theorem article17_p17_gas_vybory_is_a_permitted_channel_not_an_exclusive_condition :
    article17Paragraph17TransferAssessment
      { includedAtTemporaryStayPrecinct := some true
        informationSentToHomePrecinct := some true
        homeListMarkedWithTemporaryPrecinctNumber := some true
        gasVyboryUsedForTransmission := some false } = .satisfied := by
  rfl

/-- The last sentence of paragraph 17 is conditional on a law authorizing
inclusion of persons without registration at their place of residence. -/
structure Paragraph17NoRegistrationCase where
  lawProvidesThisRoute : Option Bool
  precinctFormedOrDesignatedByHigherCommission : Option Bool
  personalWrittenApplication : Option Bool
  submittedNoLaterThanVotingDay : Option Bool
  commissionDecidedToInclude : Option Bool
  includedInDesignatedPrecinct : Option Bool
  deriving Repr

def article17Paragraph17NoRegistrationAssessment
    (c : Paragraph17NoRegistrationCase) : Assessment :=
  permissionAssessment
    (andFacts
      [ c.lawProvidesThisRoute
      , c.precinctFormedOrDesignatedByHigherCommission
      , c.personalWrittenApplication
      , c.submittedNoLaterThanVotingDay
      , c.commissionDecidedToInclude
      ])
    c.includedInDesignatedPrecinct
    (andFacts
      [ c.lawProvidesThisRoute
      , c.precinctFormedOrDesignatedByHigherCommission
      , c.personalWrittenApplication
      , c.submittedNoLaterThanVotingDay
      , c.commissionDecidedToInclude
      ])

/-- Paragraph 17.1 is repealed and has no current executable legal effect. -/
def article17Paragraph17_1Assessment : Assessment := .notApplicable

/-- Paragraph 17.2 delegates the special voting-list procedure for the
cross-referenced Article 64(17), Article 66(19) and/or Article 65(17) cases
to the Central Election Commission. -/
structure Paragraph17_2Case where
  specialVotingUnderArticle64Paragraph17 : Option Bool
  specialVotingUnderArticle66Paragraph19 : Option Bool
  earlyVotingUnderArticle65Paragraph17 : Option Bool
  listProcedureFollowsCentralElectionCommissionOrder : Option Bool
  deriving Repr

def article17Paragraph17_2Trigger (c : Paragraph17_2Case) : Option Bool :=
  orFact
    (orFact c.specialVotingUnderArticle64Paragraph17
      c.specialVotingUnderArticle66Paragraph19)
    c.earlyVotingUnderArticle65Paragraph17

def article17Paragraph17_2Assessment (c : Paragraph17_2Case) : Assessment :=
  conditionalDuty (article17Paragraph17_2Trigger c)
    c.listProcedureFollowsCentralElectionCommissionOrder

/-! ## Paragraphs 18–19: closing the list and later register use -/

/-- Paragraph 18 prohibits any list changes once voting has ended and vote
counting has begun. Before both events are established, this specific
prohibition is not yet triggered. -/
structure Paragraph18Case where
  votingEnded : Option Bool
  countingStarted : Option Bool
  listChangeMade : Option Bool
  deriving Repr

def article17Paragraph18LockTriggered (c : Paragraph18Case) : Option Bool :=
  andFact c.votingEnded c.countingStarted

def article17Paragraph18Assessment (c : Paragraph18Case) : Assessment :=
  conditionalDuty (article17Paragraph18LockTriggered c)
    (negateFact c.listChangeMade)

theorem article17_p18_prohibits_change_after_both_events :
    article17Paragraph18Assessment
      { votingEnded := some true
        countingStarted := some true
        listChangeMade := some true } = .violated := by
  rfl

theorem article17_p18_does_not_trigger_before_counting_begins :
    article17Paragraph18Assessment
      { votingEnded := some true
        countingStarted := some false
        listChangeMade := some true } = .notApplicable := by
  rfl

/-- Paragraph 19 permits post-publication use of list data to clarify the
voter register. It does not impose an obligation to perform an update. -/
structure Paragraph19Case where
  officialResultsPublished : Option Bool
  listInformationUsedToClarifyRegister : Option Bool
  deriving Repr

def article17Paragraph19Assessment (c : Paragraph19Case) : Assessment :=
  permissionAssessment c.officialResultsPublished
    c.listInformationUsedToClarifyRegister (some true)

end RFElectionLaw.Article17Semantics
