import RFElectionLaw.Article55
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 55 of Federal Law 67-FZ.

The legal text gives a referendum participant a right to receive a draft
law or other normative act from the territorial commission at least
30 days before voting. It separately assigns manufacture/distribution and
funding to the initiative group unless another law provides otherwise.

Text cross-check (secondary reference): ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/a3a1642e203ca533012066d4819e0d7cac7b5ce3/

The provision is represented by a technical structural address
article-55/paragraph-1; the source text itself is not numbered.
The base source archive is a user-supplied HTTP copy without TLS
authentication. Commission records, delivery and payment facts remain
external inputs. Unknown facts remain unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article55Semantics

open RFElectionLaw.Article19Semantics

def article55SemanticProvisionIds : List String :=
  ["article-55/paragraph-1"]

theorem article55_semantic_inventory_matches_structural_coverage :
    article55SemanticProvisionIds = RFElectionLaw.article55Coverage.expectedProvisionIds := by
  decide

theorem article55_structural_coverage_is_valid :
    RFElectionLaw.article55Coverage.valid = true := by
  decide

def article55TextAccessDeadlineMet (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ 30)

/-! Right to receive the text is triggered only if a draft law or other
normative act has actually been submitted to the referendum. The time
condition concerns when the text is available through the territorial
commission, not merely when it was printed or posted elsewhere. -/

structure Article55TextAccessCase where
  draftNormativeActSubmittedToReferendum : Option Bool
  textAvailableAtTerritorialCommission : Option Bool
  daysBeforeVotingWhenAvailable : Option Nat
  deriving Repr

def article55TextAccessAssessment (facts : Article55TextAccessCase) : Assessment :=
  match facts.draftNormativeActSubmittedToReferendum with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.textAvailableAtTerritorialCommission
        , facts.daysBeforeVotingWhenAvailable.map article55TextAccessDeadlineMet
        ]
  | none => .unresolved

theorem article55_text_access_requires_commission_availability_by_day_thirty :
    article55TextAccessAssessment
      { draftNormativeActSubmittedToReferendum := some true
        textAvailableAtTerritorialCommission := some true
        daysBeforeVotingWhenAvailable := some 30 } = .satisfied ∧
    article55TextAccessAssessment
      { draftNormativeActSubmittedToReferendum := some true
        textAvailableAtTerritorialCommission := some true
        daysBeforeVotingWhenAvailable := some 29 } = .violated ∧
    article55TextAccessAssessment
      { draftNormativeActSubmittedToReferendum := some true
        textAvailableAtTerritorialCommission := none
        daysBeforeVotingWhenAvailable := some 30 } = .unresolved ∧
    article55TextAccessAssessment
      { draftNormativeActSubmittedToReferendum := some false
        textAvailableAtTerritorialCommission := none
        daysBeforeVotingWhenAvailable := none } = .notApplicable := by
  decide

/-! The default duty to manufacture and distribute the text belongs to
the initiative group. A separate statutory rule can displace that default;
the model does not assume which alternative rule applies. -/

structure Article55ProductionCase where
  draftNormativeActSubmittedToReferendum : Option Bool
  anotherLawProvidesOtherwise : Option Bool
  initiativeGroupManufacturedAndDistributedText : Option Bool
  deriving Repr

def article55ProductionDutyAssessment (facts : Article55ProductionCase) : Assessment :=
  match facts.draftNormativeActSubmittedToReferendum,
        facts.anotherLawProvidesOtherwise with
  | some false, _ => .notApplicable
  | some true, some true => .notApplicable
  | some true, some false =>
      assessmentOf facts.initiativeGroupManufacturedAndDistributedText
  | _, _ => .unresolved

theorem article55_production_duty_is_default_and_conditional :
    article55ProductionDutyAssessment
      { draftNormativeActSubmittedToReferendum := some true
        anotherLawProvidesOtherwise := some false
        initiativeGroupManufacturedAndDistributedText := some true } = .satisfied ∧
    article55ProductionDutyAssessment
      { draftNormativeActSubmittedToReferendum := some true
        anotherLawProvidesOtherwise := some false
        initiativeGroupManufacturedAndDistributedText := some false } = .violated ∧
    article55ProductionDutyAssessment
      { draftNormativeActSubmittedToReferendum := some true
        anotherLawProvidesOtherwise := some true
        initiativeGroupManufacturedAndDistributedText := none } = .notApplicable ∧
    article55ProductionDutyAssessment
      { draftNormativeActSubmittedToReferendum := some true
        anotherLawProvidesOtherwise := none
        initiativeGroupManufacturedAndDistributedText := some true } = .unresolved := by
  decide

/-! The default funding source is the corresponding referendum fund.
A statutory exception is an applicability condition, not evidence that
the initiative group may spend unrelated funds without legal authority. -/

structure Article55FundingCase where
  draftNormativeActSubmittedToReferendum : Option Bool
  anotherLawProvidesOtherwise : Option Bool
  manufacturingPaidFromCorrespondingReferendumFund : Option Bool
  deriving Repr

def article55FundingAssessment (facts : Article55FundingCase) : Assessment :=
  match facts.draftNormativeActSubmittedToReferendum,
        facts.anotherLawProvidesOtherwise with
  | some false, _ => .notApplicable
  | some true, some true => .notApplicable
  | some true, some false =>
      assessmentOf facts.manufacturingPaidFromCorrespondingReferendumFund
  | _, _ => .unresolved

theorem article55_funding_defaults_to_corresponding_referendum_fund :
    article55FundingAssessment
      { draftNormativeActSubmittedToReferendum := some true
        anotherLawProvidesOtherwise := some false
        manufacturingPaidFromCorrespondingReferendumFund := some true } = .satisfied ∧
    article55FundingAssessment
      { draftNormativeActSubmittedToReferendum := some true
        anotherLawProvidesOtherwise := some false
        manufacturingPaidFromCorrespondingReferendumFund := some false } = .violated ∧
    article55FundingAssessment
      { draftNormativeActSubmittedToReferendum := some true
        anotherLawProvidesOtherwise := some true
        manufacturingPaidFromCorrespondingReferendumFund := none } = .notApplicable ∧
    article55FundingAssessment
      { draftNormativeActSubmittedToReferendum := some true
        anotherLawProvidesOtherwise := none
        manufacturingPaidFromCorrespondingReferendumFund := some true } = .unresolved := by
  decide

end RFElectionLaw.Article55Semantics
