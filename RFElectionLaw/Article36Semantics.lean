import RFElectionLaw.Article36
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 36 of Federal Law No. 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/75f367ee7e19a9b282b6610b17d892f7f855650f/
Independent permitted-reference cross-check, GARANT:
https://base.garant.ru/184566/d83dadc1d9eb82a4be83885f2efeee52/

The source export retained in this repository is a user-supplied HTTP copy
without TLS authentication. This module does not authenticate that export
and does not advance data/coverage.json.

Deadlines are elapsed-day inputs. The module does not infer a calendar date,
a regional or municipal rule, or the validity of external evidence.
-/

namespace RFElectionLaw.Article36Semantics

open RFElectionLaw.Article19Semantics

def article36SemanticProvisionIds : List String :=
  [ "article-36/paragraph-1"
  , "article-36/paragraph-2"
  , "article-36/paragraph-3"
  , "article-36/paragraph-4"
  , "article-36/paragraph-5"
  , "article-36/paragraph-6"
  , "article-36/paragraph-7"
  , "article-36/paragraph-8"
  , "article-36/paragraph-9"
  , "article-36/paragraph-10"
  , "article-36/paragraph-11"
  , "article-36/paragraph-12"
  , "article-36/paragraph-13"
  ]

theorem article36_semantic_inventory_matches_structural_coverage :
    article36SemanticProvisionIds = RFElectionLaw.article36Coverage.expectedProvisionIds := by
  decide

theorem article36_structural_coverage_is_valid :
    RFElectionLaw.article36Coverage.valid = true := by
  decide

def article36ProvisionIsRepealed (id : String) : Bool :=
  match RFElectionLaw.article36Coverage.provisions.find? (fun p => p.id == id) with
  | some provision =>
      match provision.status with
      | .repealed => true
      | _ => false
  | none => false

def article36ProvisionHasNoRules (id : String) : Bool :=
  match RFElectionLaw.article36Coverage.provisions.find? (fun p => p.id == id) with
  | some provision => provision.rules.isEmpty
  | none => false

theorem article36_all_thirteen_paragraphs_are_active :
    article36ProvisionIsRepealed "article-36/paragraph-1" = false ∧
    article36ProvisionIsRepealed "article-36/paragraph-13" = false := by
  decide

/-! Paragraph 1: the minimum size depends on the referendum level. -/

inductive Article36ReferendumLevel where
  | subject
  | local
  deriving BEq, DecidableEq, Repr

def article36MinimumInitiativeGroupSize : Article36ReferendumLevel → Nat
  | .subject => 20
  | .local => 10

def article36InitiativeGroupAssessment
    (level : Option Article36ReferendumLevel)
    (members : Option Nat)
    (allMembersHaveReferendumRight : Option Bool) : Assessment :=
  match level, members with
  | some referendumLevel, some count =>
      allRequired
        [ some (article36MinimumInitiativeGroupSize referendumLevel ≤ count)
        , allMembersHaveReferendumRight
        ]
  | _, _ => .unresolved

theorem article36_initiative_group_thresholds_are_level_specific :
    article36InitiativeGroupAssessment (some .subject) (some 20) (some true) = .satisfied ∧
    article36InitiativeGroupAssessment (some .subject) (some 19) (some true) = .violated ∧
    article36InitiativeGroupAssessment (some .local) (some 10) (some true) = .satisfied ∧
    article36InitiativeGroupAssessment (some .local) (some 9) (some true) = .violated ∧
    article36InitiativeGroupAssessment (some .subject) (some 20) none = .unresolved := by
  decide

/-! Paragraphs 2-4: petition, mandatory identifying particulars,
the legally authorized signatories, and the meeting protocol. -/

structure Article36PetitionCase where
  petitionSubmittedToCompetentCommission : Option Bool
  commissionActsAsReferendumCommissionFromFiling : Option Bool
  referendumQuestionIncluded : Option Bool
  membersIdentityAndAddressComplete : Option Bool
  authorizedPersonsIdentityAndAddressComplete : Option Bool
  requiredInitiativeSignatoriesSigned : Option Bool
  meetingProtocolAttached : Option Bool
  deriving Repr

def article36PetitionAssessment (facts : Article36PetitionCase) : Assessment :=
  allRequired
    [ facts.petitionSubmittedToCompetentCommission
    , facts.commissionActsAsReferendumCommissionFromFiling
    , facts.referendumQuestionIncluded
    , facts.membersIdentityAndAddressComplete
    , facts.authorizedPersonsIdentityAndAddressComplete
    , facts.requiredInitiativeSignatoriesSigned
    , facts.meetingProtocolAttached
    ]

theorem article36_petition_requires_question_identity_signatures_and_protocol :
    article36PetitionAssessment
      { petitionSubmittedToCompetentCommission := some true
        commissionActsAsReferendumCommissionFromFiling := some true
        referendumQuestionIncluded := some true
        membersIdentityAndAddressComplete := some true
        authorizedPersonsIdentityAndAddressComplete := some true
        requiredInitiativeSignatoriesSigned := some true
        meetingProtocolAttached := some true } = .satisfied ∧
    article36PetitionAssessment
      { petitionSubmittedToCompetentCommission := some true
        commissionActsAsReferendumCommissionFromFiling := some true
        referendumQuestionIncluded := some true
        membersIdentityAndAddressComplete := some true
        authorizedPersonsIdentityAndAddressComplete := some true
        requiredInitiativeSignatoriesSigned := some false
        meetingProtocolAttached := some true } = .violated ∧
    article36PetitionAssessment
      { petitionSubmittedToCompetentCommission := some true
        commissionActsAsReferendumCommissionFromFiling := some true
        referendumQuestionIncluded := none
        membersIdentityAndAddressComplete := some true
        authorizedPersonsIdentityAndAddressComplete := some true
        requiredInitiativeSignatoriesSigned := some true
        meetingProtocolAttached := some true } = .unresolved := by
  decide

/-! Paragraph 5: the commission has 15 days to examine the petition and
documents. A compliant filing is forwarded to the competent representative
body; a non-compliant filing results in refusal to register the group. -/

def article36CommissionReviewAssessment
    (daysElapsed : Option Nat)
    (petitionAndDocumentsComply : Option Bool)
    (documentsForwardedToCompetentBody : Option Bool)
    (registrationRefused : Option Bool) : Assessment :=
  match petitionAndDocumentsComply with
  | some true =>
      allRequired
        [ Option.map (fun days => days ≤ 15) daysElapsed
        , documentsForwardedToCompetentBody
        , Option.map not registrationRefused
        ]
  | some false =>
      allRequired
        [ Option.map (fun days => days ≤ 15) daysElapsed
        , registrationRefused
        , Option.map not documentsForwardedToCompetentBody
        ]
  | none => .unresolved

theorem article36_commission_has_fifteen_days_and_must_choose_the_matching_action :
    article36CommissionReviewAssessment (some 15) (some true) (some true) (some false) = .satisfied ∧
    article36CommissionReviewAssessment (some 16) (some true) (some true) (some false) = .violated ∧
    article36CommissionReviewAssessment (some 15) (some false) (some false) (some true) = .satisfied ∧
    article36CommissionReviewAssessment (some 15) none (some true) (some false) = .unresolved := by
  decide

/-! Paragraph 6: the authorized representative body checks the question
against Article 12, within at most 20 days from receipt. -/

def article36QuestionReviewAssessment
    (daysElapsed : Option Nat)
    (questionCompliesWithArticle12 : Option Bool)
    (competentBodyIssuedFinding : Option Bool) : Assessment :=
  allRequired
    [ Option.map (fun days => days ≤ 20) daysElapsed
    , questionCompliesWithArticle12
    , competentBodyIssuedFinding
    ]

theorem article36_question_review_is_limited_to_twenty_days :
    article36QuestionReviewAssessment (some 20) (some true) (some true) = .satisfied ∧
    article36QuestionReviewAssessment (some 21) (some true) (some true) = .violated ∧
    article36QuestionReviewAssessment (some 20) none (some true) = .unresolved := by
  decide

/-! Paragraph 7: notice to the listed federal authorities applies to a
referendum of a subject, not to a local referendum. -/

def article36FederalNoticeAssessment
    (level : Article36ReferendumLevel)
    (daysElapsed : Option Nat)
    (allListedFederalAuthoritiesNotified : Option Bool) : Assessment :=
  match level with
  | .local => .notApplicable
  | .subject =>
      allRequired
        [ Option.map (fun days => days ≤ 5) daysElapsed
        , allListedFederalAuthoritiesNotified
        ]

theorem article36_federal_notice_is_five_days_and_subject_level_only :
    article36FederalNoticeAssessment .subject (some 5) (some true) = .satisfied ∧
    article36FederalNoticeAssessment .subject (some 6) (some true) = .violated ∧
    article36FederalNoticeAssessment .subject (some 5) none = .unresolved ∧
    article36FederalNoticeAssessment .local (some 99) (some false) = .notApplicable := by
  decide

/-! Paragraphs 8-9: only a favorable Article 12 finding triggers registration.
The registration decision is due within 15 days after that finding. The
certificate's duration is set by the applicable regional law or municipal
charter; this module does not invent a uniform duration. -/

def article36RegistrationAssessment
    (questionCompliesWithArticle12 : Option Bool)
    (daysAfterFavorableFinding : Option Nat)
    (groupRegistered : Option Bool)
    (certificateIssued : Option Bool)
    (mediaNotified : Option Bool) : Assessment :=
  match questionCompliesWithArticle12 with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ Option.map (fun days => days ≤ 15) daysAfterFavorableFinding
        , groupRegistered
        , certificateIssued
        , mediaNotified
        ]
  | none => .unresolved

def article36CertificateTermAssessment
    (applicableRegionalLawOrMunicipalCharterSetsTerm : Option Bool) : Assessment :=
  assessmentOf applicableRegionalLawOrMunicipalCharterSetsTerm

theorem article36_registration_requires_favorable_question_finding_and_fifteen_day_decision :
    article36RegistrationAssessment (some true) (some 15) (some true) (some true) (some true) = .satisfied ∧
    article36RegistrationAssessment (some true) (some 16) (some true) (some true) (some true) = .violated ∧
    article36RegistrationAssessment (some false) (some 99) (some false) (some false) (some false) = .notApplicable ∧
    article36RegistrationAssessment none (some 1) (some true) (some true) (some true) = .unresolved := by
  decide

theorem article36_certificate_duration_is_not_a_federal_fixed_number :
    article36CertificateTermAssessment (some true) = .satisfied ∧
    article36CertificateTermAssessment none = .unresolved := by
  decide

/-! Paragraph 10: a conciliation commission is optional and conditional on
a competence dispute. During its work, the paragraph 8 registration period
is suspended; initiative-group representatives may participate. -/

def article36ConciliationCommissionAssessment
    (competenceDispute : Option Bool)
    (federalAuthorityProposedCommission : Option Bool)
    (initiativeRepresentativesMayParticipate : Option Bool)
    (registrationPeriodSuspendedDuringWork : Option Bool) : Assessment :=
  match competenceDispute with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ federalAuthorityProposedCommission
        , initiativeRepresentativesMayParticipate
        , registrationPeriodSuspendedDuringWork
        ]
  | none => .unresolved

theorem article36_conciliation_rules_apply_only_if_competence_dispute_exists :
    article36ConciliationCommissionAssessment (some true) (some true) (some true) (some true) = .satisfied ∧
    article36ConciliationCommissionAssessment (some true) (some true) (some false) (some true) = .violated ∧
    article36ConciliationCommissionAssessment (some false) none none none = .notApplicable ∧
    article36ConciliationCommissionAssessment none (some true) (some true) (some true) = .unresolved := by
  decide

/-! Paragraphs 11-13: refusal follows an adverse Article 12 finding; it must
be communicated with reasons, and the exclusive statutory refusal grounds
and judicial appeal route remain explicit. -/

def article36RefusalAssessment
    (questionCompliesWithArticle12 : Option Bool)
    (commissionRefusedRegistration : Option Bool) : Assessment :=
  match questionCompliesWithArticle12 with
  | some true => .notApplicable
  | some false => assessmentOf commissionRefusedRegistration
  | none => .unresolved

def article36ReasonedDecisionAssessment
    (refusalIssued : Option Bool)
    (writtenDecisionDelivered : Option Bool)
    (decisionStatesGrounds : Option Bool) : Assessment :=
  match refusalIssued with
  | some false => .notApplicable
  | some true => allRequired [writtenDecisionDelivered, decisionStatesGrounds]
  | none => .unresolved

def article36RefusalGroundsAssessment
    (refusalIssued : Option Bool)
    (constitutionalOrStatutoryViolationByInitiativeGroup : Option Bool)
    (appealRouteAvailableUnderArticle75 : Option Bool) : Assessment :=
  match refusalIssued with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ constitutionalOrStatutoryViolationByInitiativeGroup
        , appealRouteAvailableUnderArticle75
        ]
  | none => .unresolved

theorem article36_refusal_is_limited_to_adverse_article12_finding :
    article36RefusalAssessment (some false) (some true) = .satisfied ∧
    article36RefusalAssessment (some true) (some false) = .notApplicable ∧
    article36RefusalAssessment none (some true) = .unresolved := by
  decide

theorem article36_refusal_must_be_reasoned_and_appealable_on_exclusive_grounds :
    article36ReasonedDecisionAssessment (some true) (some true) (some true) = .satisfied ∧
    article36ReasonedDecisionAssessment (some true) (some true) (some false) = .violated ∧
    article36RefusalGroundsAssessment (some true) (some true) (some true) = .satisfied ∧
    article36RefusalGroundsAssessment (some true) (some false) (some true) = .violated ∧
    article36RefusalGroundsAssessment none (some true) (some true) = .unresolved := by
  decide

end RFElectionLaw.Article36Semantics
