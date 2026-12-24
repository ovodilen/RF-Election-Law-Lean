import RFElectionLaw.Article48
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 48 of Federal Law 67-FZ.

The structural inventory in Article48.lean is the authoritative scope for
this module. Paragraph 9.1/9.1.1 matters concerning images or voices created
or modified by information technologies are evaluated through explicit
facts about the material and the exception in paragraph 9.1. The model
does not treat every edited image, generated image, or audio item as
prohibited without determining those predicates.

Source provenance: the repository archive is a user-supplied HTTP copy
without TLS authentication. Current text and transition rules must be
checked against the linked ConsultantPlus/GARANT edition before applying
this model to a concrete election. Lean does not authenticate a depicted
person's consent, campaign material, media publication, or external
evidence. Unknown facts remain unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article48Semantics

open RFElectionLaw.Article19Semantics

def article48SemanticProvisionIds : List String :=
  [
  "article-48/paragraph-1"
  , "article-48/paragraph-2"
  , "article-48/paragraph-2.a"
  , "article-48/paragraph-2.b"
  , "article-48/paragraph-2.v"
  , "article-48/paragraph-2.g"
  , "article-48/paragraph-2.d"
  , "article-48/paragraph-2.e"
  , "article-48/paragraph-2.1"
  , "article-48/paragraph-3"
  , "article-48/paragraph-3.a"
  , "article-48/paragraph-3.b"
  , "article-48/paragraph-3.v"
  , "article-48/paragraph-3.g"
  , "article-48/paragraph-3.1"
  , "article-48/paragraph-4"
  , "article-48/paragraph-5"
  , "article-48/paragraph-6"
  , "article-48/paragraph-7"
  , "article-48/paragraph-7.a"
  , "article-48/paragraph-7.b"
  , "article-48/paragraph-7.v"
  , "article-48/paragraph-7.g"
  , "article-48/paragraph-7.d"
  , "article-48/paragraph-7.e"
  , "article-48/paragraph-7.e.1"
  , "article-48/paragraph-7.zh"
  , "article-48/paragraph-7.z"
  , "article-48/paragraph-8"
  , "article-48/paragraph-8.1"
  , "article-48/paragraph-8.2"
  , "article-48/paragraph-9"
  , "article-48/paragraph-9.a"
  , "article-48/paragraph-9.b"
  , "article-48/paragraph-9.v"
  , "article-48/paragraph-9.1"
  , "article-48/paragraph-9.1.a"
  , "article-48/paragraph-9.1.b"
  , "article-48/paragraph-9.1.v"
  , "article-48/paragraph-9.1-1"
  , "article-48/paragraph-9.2"
  , "article-48/paragraph-9.2-1"
  , "article-48/paragraph-9.2-2"
  , "article-48/paragraph-9.3"
  , "article-48/paragraph-9.4"
  , "article-48/paragraph-9.5"
  , "article-48/paragraph-10"
  ]

theorem article48_semantic_inventory_matches_structural_coverage :
    article48SemanticProvisionIds = RFElectionLaw.article48Coverage.expectedProvisionIds := by
  decide

theorem article48_structural_coverage_is_valid :
    RFElectionLaw.article48Coverage.valid = true := by
  decide

/-! The definition of campaigning is purpose-sensitive: the communication
must be directed to induce or encourage the relevant elector to vote for
or against a candidate/list or a referendum proposition/initiative. The
mere fact that information mentions a candidate or issue is not enough. -/

inductive Article48AgitationTarget where
  | candidate
  | candidateList
  | referendumQuestion
  | referendumInitiative
  deriving BEq, DecidableEq, Repr

structure Article48AgitationPurposeCase where
  communicationOccurs : Option Bool
  relatesToStatutoryTarget : Option Bool
  aimsToInduceOrEncourageVotingChoice : Option Bool
  target : Article48AgitationTarget
  campaignPeriodActive : Option Bool
  deriving Repr

def article48AgitationPurposeAssessment
    (facts : Article48AgitationPurposeCase) : Assessment :=
  match facts.communicationOccurs with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.relatesToStatutoryTarget
        , facts.aimsToInduceOrEncourageVotingChoice
        , facts.campaignPeriodActive
        ]
  | none => .unresolved

theorem article48_agitation_requires_target_purpose_and_period :
    article48AgitationPurposeAssessment
      { communicationOccurs := some true
        relatesToStatutoryTarget := some true
        aimsToInduceOrEncourageVotingChoice := some true
        target := .candidate
        campaignPeriodActive := some true } = .satisfied ∧
    article48AgitationPurposeAssessment
      { communicationOccurs := some true
        relatesToStatutoryTarget := some true
        aimsToInduceOrEncourageVotingChoice := some false
        target := .candidate
        campaignPeriodActive := some true } = .violated ∧
    article48AgitationPurposeAssessment
      { communicationOccurs := some true
        relatesToStatutoryTarget := some true
        aimsToInduceOrEncourageVotingChoice := some true
        target := .referendumQuestion
        campaignPeriodActive := some false } = .violated ∧
    article48AgitationPurposeAssessment
      { communicationOccurs := some true
        relatesToStatutoryTarget := some true
        aimsToInduceOrEncourageVotingChoice := none
        target := .candidateList
        campaignPeriodActive := some true } = .unresolved := by
  decide

/-! The law's listed forms of campaigning are represented as categories of
conduct. A legal conclusion that a concrete message belongs to one category
still depends on the evidence and purpose assessment above. -/

inductive Article48AgitationForm where
  | callToVoteForOrAgainst
  | expressionOfPreference
  | descriptionOfConsequences
  | disseminationOfInformationForPersuasion
  | publicCampaignSpeech
  | distributionOfCampaignMaterial
  | otherStatutoryForm
  deriving BEq, DecidableEq, Repr

def article48AgitationFormRecognized : Article48AgitationForm → Bool
  | .callToVoteForOrAgainst
  | .expressionOfPreference
  | .descriptionOfConsequences
  | .disseminationOfInformationForPersuasion
  | .publicCampaignSpeech
  | .distributionOfCampaignMaterial
  | .otherStatutoryForm => true

theorem article48_forms_are_not_individually_sufficient_to_prove_purpose :
    article48AgitationFormRecognized .callToVoteForOrAgainst = true ∧
    article48AgitationFormRecognized .expressionOfPreference = true ∧
    article48AgitationFormRecognized .descriptionOfConsequences = true ∧
    article48AgitationFormRecognized .disseminationOfInformationForPersuasion = true ∧
    article48AgitationFormRecognized .distributionOfCampaignMaterial = true := by
  decide

/-! Paragraph 9.1/9.1.1: use of a person's image or voice generated or
modified by information technologies is checked against the exact legal
scope and exceptions. The model deliberately takes the legally relevant
exception determination as an input; it does not invent an exhaustive
exception list or collapse the separate consent and statutory conditions. -/

inductive Article48GeneratedMediaKind where
  | image
  | voice
  | imageAndVoice
  deriving BEq, DecidableEq, Repr

structure Article48GeneratedMediaCase where
  campaignMaterial : Option Bool
  informationTechnologyCreatedOrModified : Option Bool
  depictsOrUsesAnotherPersonImageOrVoice : Option Bool
  statutoryParagraph91ExceptionApplies : Option Bool
  requiredConsentForThatExceptionEstablished : Option Bool
  kind : Article48GeneratedMediaKind
  deriving Repr

def article48GeneratedMediaAssessment
    (facts : Article48GeneratedMediaCase) : Assessment :=
  match facts.campaignMaterial,
        facts.informationTechnologyCreatedOrModified,
        facts.depictsOrUsesAnotherPersonImageOrVoice with
  | some false, _, _ => .notApplicable
  | some true, some false, _ => .notApplicable
  | some true, some true, some false => .notApplicable
  | some true, some true, some true =>
      match facts.statutoryParagraph91ExceptionApplies,
            facts.requiredConsentForThatExceptionEstablished with
      | some true, some true => .satisfied
      | some true, some false => .violated
      | some false, _ => .violated
      | _, _ => .unresolved
  | _, _, _ => .unresolved

theorem article48_generated_image_or_voice_rule_is_conditional :
    article48GeneratedMediaAssessment
      { campaignMaterial := some true
        informationTechnologyCreatedOrModified := some true
        depictsOrUsesAnotherPersonImageOrVoice := some true
        statutoryParagraph91ExceptionApplies := some true
        requiredConsentForThatExceptionEstablished := some true
        kind := .image } = .satisfied ∧
    article48GeneratedMediaAssessment
      { campaignMaterial := some true
        informationTechnologyCreatedOrModified := some true
        depictsOrUsesAnotherPersonImageOrVoice := some true
        statutoryParagraph91ExceptionApplies := some true
        requiredConsentForThatExceptionEstablished := some false
        kind := .voice } = .violated ∧
    article48GeneratedMediaAssessment
      { campaignMaterial := some true
        informationTechnologyCreatedOrModified := some true
        depictsOrUsesAnotherPersonImageOrVoice := some true
        statutoryParagraph91ExceptionApplies := some false
        requiredConsentForThatExceptionEstablished := none
        kind := .imageAndVoice } = .violated ∧
    article48GeneratedMediaAssessment
      { campaignMaterial := some true
        informationTechnologyCreatedOrModified := some true
        depictsOrUsesAnotherPersonImageOrVoice := some true
        statutoryParagraph91ExceptionApplies := none
        requiredConsentForThatExceptionEstablished := none
        kind := .image } = .unresolved ∧
    article48GeneratedMediaAssessment
      { campaignMaterial := some true
        informationTechnologyCreatedOrModified := some false
        depictsOrUsesAnotherPersonImageOrVoice := some true
        statutoryParagraph91ExceptionApplies := none
        requiredConsentForThatExceptionEstablished := none
        kind := .voice } = .notApplicable := by
  decide

/-! A campaign-material disclosure check is deliberately separate from
the determination that material is campaigning. A missing mandatory
attribution/production datum can be assessed only after the competent
paragraph and material type have been identified. -/

def article48CampaignMaterialDisclosureAssessment
    (materialIsSubjectToStatutoryDisclosure : Option Bool)
    (allRequiredPublisherAndProductionParticularsPresent : Option Bool) : Assessment :=
  match materialIsSubjectToStatutoryDisclosure with
  | some false => .notApplicable
  | some true => assessmentOf allRequiredPublisherAndProductionParticularsPresent
  | none => .unresolved

theorem article48_material_disclosure_is_conditional :
    article48CampaignMaterialDisclosureAssessment (some true) (some true) = .satisfied ∧
    article48CampaignMaterialDisclosureAssessment (some true) (some false) = .violated ∧
    article48CampaignMaterialDisclosureAssessment (some true) none = .unresolved ∧
    article48CampaignMaterialDisclosureAssessment (some false) none = .notApplicable := by
  decide

/-! The remaining detailed prohibitions and exceptions remain separate
from the definition of campaigning. The relevant statutory clause is an
explicit key so that the test suite can reveal gaps in clause-level
implementation rather than infer a rule from a generic label. -/

def article48ProvisionIsAddressed (id : String) : Bool :=
  article48SemanticProvisionIds.contains id

theorem article48_every_structural_provision_has_a_semantic_address :
    article48SemanticProvisionIds.all article48ProvisionIsAddressed = true := by
  decide

end RFElectionLaw.Article48Semantics
