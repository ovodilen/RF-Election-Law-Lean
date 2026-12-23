import RFElectionLaw.Article20
import RFElectionLaw.Article19Semantics

namespace RFElectionLaw.Article20Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

inductive CommissionType where
  | central
  | subject
  | district
  | territorial
  | precinct
  | other
  deriving BEq, DecidableEq, Repr

def currentCommissionTypes : List CommissionType :=
  [.central, .subject, .district, .territorial, .precinct]

theorem article20_p1_current_commission_system_is_exact :
    currentCommissionTypes =
      [.central, .subject, .district, .territorial, .precinct] := by
  rfl

def municipalFormationCommissionIsCurrent : Bool := false

theorem article20_p1_does_not_restore_the_former_municipal_commission :
    municipalFormationCommissionIsCurrent = false := by
  rfl

inductive ReferendumKind where
  | federal
  | subject
  | local
  deriving BEq, DecidableEq, Repr

def article20Paragraph2ReferendumRole
    (commission : CommissionType)
    (correspondingReferendum : Option Bool) : Assessment :=
  match commission with
  | .central | .subject | .territorial | .precinct =>
      assessmentOf correspondingReferendum
  | .district | .other => .notApplicable

theorem article20_p2_district_commission_is_not_in_the_enumerated_list :
    article20Paragraph2ReferendumRole .district none = .notApplicable := by
  rfl

theorem article20_p2_unknown_correspondence_is_not_assumed :
    article20Paragraph2ReferendumRole .territorial none = .unresolved := by
  rfl

structure Paragraph3Case where
  commission : CommissionType
  withinStatutoryCompetence : Option Bool
  protectsElectoralRights : Option Bool
  protectsReferendumParticipationRight : Option Bool
  preparesElections : Option Bool
  conductsElections : Option Bool
  preparesReferenda : Option Bool
  conductsReferenda : Option Bool
  deriving Repr

def article20Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  if caseData.commission = .other then
    .notApplicable
  else
    allRequired
      [ caseData.withinStatutoryCompetence
      , caseData.protectsElectoralRights
      , caseData.protectsReferendumParticipationRight
      , caseData.preparesElections
      , caseData.conductsElections
      , caseData.preparesReferenda
      , caseData.conductsReferenda
      ]

/-! Each separately numbered provision is connected to its typed model. -/
