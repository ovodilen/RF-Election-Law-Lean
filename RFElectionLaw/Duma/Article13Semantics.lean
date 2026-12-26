import RFElectionLaw.Semantics.Core
import RFElectionLaw.Semantics.Soundness
import RFElectionLaw.Duma.Article13

/-!
# Executable semantics of Article 13 of Federal Law No. 20-FZ

The input supplies elector status and the residence boundary as facts. This
module does not infer either fact, nor any wider voting-right eligibility rule.
The two clauses in Article 13 are represented separately: territorial inclusion
for electors residing in the Russian Federation and statutory deeming for
electors residing outside it.
-/

namespace RFElectionLaw.Duma.Article13Semantics

open RFElectionLaw.Semantics

inductive Residence where
  | insideRussianFederation
  | outsideRussianFederation
  deriving BEq, DecidableEq, Repr

structure ElectoralCase where
  isElector : Bool
  residence : Residence
  deriving BEq, DecidableEq, Repr

inductive ElectoralDistrict where
  | federal
  | singleMember (number : Nat)
  deriving BEq, DecidableEq, Repr

inductive AssignmentBasis where
  | territorialInclusion
  | statutoryDeeming
  deriving BEq, DecidableEq, Repr

structure Assignment where
  district : ElectoralDistrict
  basis : AssignmentBasis
  deriving BEq, DecidableEq, Repr

/-- The first sentence: the whole territory of the Russian Federation is in
the federal electoral district. -/
def territorialRule : Rule ElectoralCase Assignment where
  provisionId := "article-13/body"
  quote := dumaArticle13NormBody.quote
  covers := fun case =>
    case.isElector && case.residence == .insideRussianFederation
  yields := fun _ =>
    { district := .federal, basis := .territorialInclusion }

/-- The second sentence: an elector residing abroad is deemed attached to the
federal electoral district. Residence abroad is not treated as territory
inside the Russian Federation; it is a separate statutory basis. -/
def extraterritorialRule : Rule ElectoralCase Assignment where
  provisionId := "article-13/body"
  quote := dumaArticle13NormBody.quote
  covers := fun case =>
    case.isElector && case.residence == .outsideRussianFederation
  yields := fun _ =>
    { district := .federal, basis := .statutoryDeeming }

/-- The article applies only to cases already identified as electors. -/
def article13Law : Law ElectoralCase Assignment where
  domain := fun case => case.isElector
  rules := [territorialRule, extraterritorialRule]
  clashes := fun left right => decide (left.district ≠ right.district)

/-- Every elector in the article's domain is covered by one of its two
mutually exclusive residence rules. -/
theorem article13_complete : Law.Complete article13Law := by
  intro case hDomain
  cases case with
  | mk isElector residence =>
      cases isElector with
      | false =>
          simp [article13Law] at hDomain
      | true =>
          cases residence with
          | insideRussianFederation =>
              exact ⟨territorialRule, by simp [article13Law], by rfl⟩
          | outsideRussianFederation =>
              exact ⟨extraterritorialRule, by simp [article13Law], by rfl⟩

/-- An elector residing inside the Russian Federation is included on the
territorial basis. -/
theorem resident_elector_is_in_federal_district
    (case : ElectoralCase)
    (hElector : case.isElector = true)
    (hResidence : case.residence = .insideRussianFederation) :
    (article13Law.evaluate case).outcomes =
      [{ district := .federal, basis := .territorialInclusion }] := by
  cases case with
  | mk isElector residence =>
      cases isElector with
      | false => simp at hElector
      | true =>
          cases residence with
          | insideRussianFederation => rfl
          | outsideRussianFederation => simp at hResidence

/-- An elector residing abroad is assigned to the federal district by the
statutory deeming rule, not by territorial inclusion. -/
theorem overseas_elector_is_deemed_assigned_to_federal_district
    (case : ElectoralCase)
    (hElector : case.isElector = true)
    (hResidence : case.residence = .outsideRussianFederation) :
    (article13Law.evaluate case).outcomes =
      [{ district := .federal, basis := .statutoryDeeming }] := by
  cases case with
  | mk isElector residence =>
      cases isElector with
      | false => simp at hElector
      | true =>
          cases residence with
          | insideRussianFederation => simp at hResidence
          | outsideRussianFederation => rfl

/-- A person not identified as an elector is outside this article-specific
model; the article does not establish that person's elector status. -/
theorem non_elector_is_outside_article13_domain
    (case : ElectoralCase)
    (hNotElector : case.isElector = false) :
    (article13Law.evaluate case).inDomain = false := by
  simp [Law.evaluate, article13Law, hNotElector]

end RFElectionLaw.Duma.Article13Semantics
