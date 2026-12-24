import RFElectionLaw.Article44
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 44 of Federal Law 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/21ca4ccc4946950661f9cbbf99e61a743c96f5a2/

Article 44 defines the components and purpose of information support; it
does not impose a duty on every individual actor to perform all three
components. This module models the classification of an information-support
system, not a per-actor checklist.

The archived source is a user-supplied HTTP copy without TLS authentication.
External information, publication and audience facts are not authenticated
by Lean. This module does not update data/coverage.json.
-/

namespace RFElectionLaw.Article44Semantics

open RFElectionLaw.Article19Semantics

def article44SemanticProvisionIds : List String :=
  ["article-44/paragraph-1"]

theorem article44_semantic_inventory_matches_structural_coverage :
    article44SemanticProvisionIds = RFElectionLaw.article44Coverage.expectedProvisionIds := by
  decide

theorem article44_structural_coverage_is_valid :
    RFElectionLaw.article44Coverage.valid = true := by
  decide

/-! Paragraph 1: the statutory concept combines voter/participant
information, election campaigning and referendum campaigning. The
information-support concept has the purpose of supporting informed
will-expression and publicity/transparency. These are components of the
concept, not cumulative obligations on every publisher. -/

inductive Article44InformationSupportComponent where
  | voterAndReferendumParticipantInformation
  | electionCampaigning
  | referendumCampaigning
  deriving BEq, DecidableEq, Repr

def article44ComponentBelongsToInformationSupport :
    Article44InformationSupportComponent → Bool
  | .voterAndReferendumParticipantInformation => true
  | .electionCampaigning => true
  | .referendumCampaigning => true

structure Article44InformationSupportConcept where
  includesVoterInformation : Option Bool
  includesElectionCampaigning : Option Bool
  includesReferendumCampaigning : Option Bool
  purposeSupportsConsciousWillExpression : Option Bool
  purposeSupportsPublicity : Option Bool
  deriving Repr

def article44InformationSupportConceptAssessment
    (facts : Article44InformationSupportConcept) : Assessment :=
  allRequired
    [ facts.includesVoterInformation
    , facts.includesElectionCampaigning
    , facts.includesReferendumCampaigning
    , facts.purposeSupportsConsciousWillExpression
    , facts.purposeSupportsPublicity
    ]

theorem article44_paragraph_1_defines_three_components_and_two_purposes :
    article44ComponentBelongsToInformationSupport
      .voterAndReferendumParticipantInformation = true ∧
    article44ComponentBelongsToInformationSupport .electionCampaigning = true ∧
    article44ComponentBelongsToInformationSupport .referendumCampaigning = true ∧
    article44InformationSupportConceptAssessment
      { includesVoterInformation := some true
        includesElectionCampaigning := some true
        includesReferendumCampaigning := some true
        purposeSupportsConsciousWillExpression := some true
        purposeSupportsPublicity := some true } = .satisfied ∧
    article44InformationSupportConceptAssessment
      { includesVoterInformation := some true
        includesElectionCampaigning := some false
        includesReferendumCampaigning := some true
        purposeSupportsConsciousWillExpression := some true
        purposeSupportsPublicity := some true } = .violated ∧
    article44InformationSupportConceptAssessment
      { includesVoterInformation := some true
        includesElectionCampaigning := none
        includesReferendumCampaigning := some true
        purposeSupportsConsciousWillExpression := some true
        purposeSupportsPublicity := some true } = .unresolved := by
  decide

end RFElectionLaw.Article44Semantics
