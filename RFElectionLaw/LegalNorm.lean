/-! Shared typed rule layer inspired by the provision-level Norm/Coverage architecture of lean-us-law. -/

namespace RFElectionLaw
namespace LegalNorm

inductive NormKind where
  | duty | prohibition | permission | power | right | procedure | exception
  | responsibility | effect | delegation | other
  deriving DecidableEq, Repr

structure Norm where
  kind : NormKind
  who : String
  what : String
  conditions : List String := []
  exceptions : List String := []
  deadline : String := ""
  quote : String
  deriving Repr

inductive ProvisionStatus where
  | active | repealed | excluded
  deriving DecidableEq, Repr

structure Provision where
  id : String
  status : ProvisionStatus
  rules : List Norm
  deriving Repr

structure ArticleCoverage where
  articleNumber : Nat
  articleLabel : String := ""
  expectedProvisionIds : List String
  provisions : List Provision
  deriving Repr

def ArticleCoverage.complete (coverage : ArticleCoverage) : Bool :=
  coverage.expectedProvisionIds == coverage.provisions.map Provision.id

def Norm.valid (rule : Norm) : Bool :=
  !rule.what.isEmpty && !rule.quote.isEmpty

def Provision.valid (provision : Provision) : Bool :=
  match provision.status with
  | .active => !provision.rules.isEmpty && provision.rules.all Norm.valid
  | .repealed => provision.rules.isEmpty
  | .excluded => provision.rules.isEmpty

def ArticleCoverage.valid (coverage : ArticleCoverage) : Bool :=
  coverage.complete && decide coverage.expectedProvisionIds.Nodup && coverage.provisions.all Provision.valid

end LegalNorm
end RFElectionLaw
