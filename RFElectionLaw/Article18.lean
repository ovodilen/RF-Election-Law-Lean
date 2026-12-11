import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 18 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; unencrypted HTTP, not TLS-authenticated. This module does not advance official-text coverage.
The inventory retains every separately numbered subparagraph and every repealed item present in the supplied edition.
-/

def article18NormP1 : Norm := {
  kind := .procedure,
  who := "organizing election or referendum body",
  what := "form single-member and/or multi-member districts or determine the single electoral district or referendum district",
  conditions := ["the relevant election or referendum is being prepared"],
  exceptions := [],
  deadline := "",
  quote := "одномандатные и (или) многомандатные избирательные округа"
}

def article18NormP2 : Norm := {
  kind := .duty,
  who := "organizing election commission and representative body",
  what := "prepare and approve the district scheme for the statutory term using registered-elector counts and required territorial and mandate data",
  conditions := ["scheme identifies boundaries, administrative units or municipalities, district numbers, elector counts and mandates"],
  exceptions := [],
  deadline := "scheme submitted at least 80 days before expiry; approval no later than 20 days before expiry",
  quote := "образуются сроком на десять лет"
}

def article18NormP3 : Norm := {
  kind := .power,
  who := "organizing election commission",
  what := "approve the new district scheme if the representative body did not approve it by the paragraph 2 deadline",
  conditions := ["paragraph 2 approval deadline expired without an approved scheme"],
  exceptions := [],
  deadline := "within one month after the paragraph 2 deadline",
  quote := "не позднее чем через один месяц"
}

def article18NormP3_1 : Norm := {
  kind := .power,
  who := "body designated by the first-convocation election act; organizing commission as fallback",
  what := "approve the scheme for first-convocation regional or municipal representative-body elections",
  conditions := ["the election is for a first-convocation body","the designated body failed to approve the scheme within its period"],
  exceptions := [],
  deadline := "fallback within 5 days after official publication of the election-appointment decision",
  quote := "не позднее чем через пять дней"
}

def article18NormP4 : Norm := {
  kind := .duty,
  who := "organizing election commission",
  what := "form single-member and multi-member districts subject to the requirements in subparagraphs a-c",
  conditions := ["district formation complies with population equality, indigenous-territory and contiguity requirements"],
  exceptions := [],
  deadline := "",
  quote := "с соблюдением следующих требований"
}

def article18NormP4_a : Norm := {
  kind := .duty,
  who := "organizing election commission",
  what := "respect the applicable deviation limits for single-member and multi-member districts",
  conditions := ["single-member deviation normally <=10%; remote areas <=30%","multi-member deviation per mandate normally <=10%; remote areas <=15%","special statutory exceptions may apply"],
  exceptions := [],
  deadline := "at district formation",
  quote := "не более чем на 10 процентов"
}

def article18NormP4_b : Norm := {
  kind := .exception,
  who := "organizing election commission",
  what := "apply the special deviation ceiling for compact indigenous-population territories designated by subject law",
  conditions := ["territory is designated by subject law as compact indigenous-population territory"],
  exceptions := [],
  deadline := "maximum deviation 40%",
  quote := "не должно составлять более 40 процентов"
}

def article18NormP4_c : Norm := {
  kind := .prohibition,
  who := "organizing election commission",
  what := "do not form a district from non-adjoining territories, except enclave territories",
  conditions := ["district must form one contiguous territory"],
  exceptions := ["enclave territories are excepted"],
  deadline := "",
  quote := "не допускается образование избирательного округа из территорий, не граничащих между собой"
}

def article18NormP5 : Norm := {
  kind := .duty,
  who := "organizing election commission",
  what := "take account of the subject's administrative-territorial organization and municipal territories",
  conditions := ["requirements of paragraph 4 are also observed"],
  exceptions := [],
  deadline := "when forming districts",
  quote := "учитываются административно-территориальное устройство"
}

def article18RepealedP6 : String := "Пункт утратил силу"

def article18NormP7 : Norm := {
  kind := .duty,
  who := "competent representative body or organizing election commission",
  what := "publish or promulgate the district scheme, including its graphic image",
  conditions := ["the district scheme has been approved"],
  exceptions := [],
  deadline := "within 5 days after approval",
  quote := "не позднее чем через пять дней после ее утверждения"
}

def article18NormP7_1 : Norm := {
  kind := .power,
  who := "representative body; organizing election commission as fallback",
  what := "approve a replacement district scheme when legal or municipal-boundary changes make the existing scheme unusable",
  conditions := ["constitutional or statutory changes alter the number of deputies or electoral system, or municipal boundaries change","if the representative body fails to act, the organizing commission approves the scheme"],
  exceptions := [],
  deadline := "30 days from changes taking effect; commission fallback within a further 10 days",
  quote := "не позднее чем через 30 дней"
}

def article18NormP7_2 : Norm := {
  kind := .duty,
  who := "representative body; organizing election commission as fallback",
  what := "correct the district scheme when representation deviations exceed statutory thresholds before regular elections",
  conditions := ["assessment date is 1 July of the year preceding regular elections","ordinary deviation exceeds 20%; remote or indigenous territory exceeds 40%","only noncompliant districts are ordinarily changed; if more than 50% of district boundaries require change, approve a new scheme"],
  exceptions := [],
  deadline := "at least 9 months before voting; commission fallback within 30 days after the missed deadline",
  quote := "не позднее чем за девять месяцев до дня голосования"
}

def article18NormP8 : Norm := {
  kind := .prohibition,
  who := "organizing election commission",
  what := "do not allocate more than five deputy mandates to a multi-member district, subject to statutory municipal exceptions",
  conditions := ["multi-member district has an allotted number of deputy mandates"],
  exceptions := ["restriction does not apply to rural-settlement elections and the specified other municipal election district formed within an electoral precinct"],
  deadline := "maximum 5 mandates unless exception applies",
  quote := "не может превышать пять"
}

/-! Executable checks for district representation and contiguity thresholds. -/

def article18SingleMemberDeviationAllowed (remoteArea : Bool) (deviationPercent : Nat) : Bool :=
  if remoteArea then decide (deviationPercent ≤ 30) else decide (deviationPercent ≤ 10)

def article18MultiMemberDeviationAllowed (remoteArea : Bool) (deviationPercent : Nat) : Bool :=
  if remoteArea then decide (deviationPercent ≤ 15) else decide (deviationPercent ≤ 10)

def article18IndigenousDeviationAllowed (deviationPercent : Nat) : Bool := decide (deviationPercent ≤ 40)

def article18DistrictContiguousOrEnclave (contiguous enclave : Bool) : Bool := contiguous || enclave

def article18MultiMemberSeatCountAllowed (mandates : Nat) (municipalException : Bool) : Bool :=
  municipalException || decide (mandates ≤ 5)

theorem article18_normal_single_member_deviation_is_at_most_ten_percent
    (deviationPercent : Nat) (hTooLarge : 10 < deviationPercent) :
    article18SingleMemberDeviationAllowed false deviationPercent = false := by
  simp [article18SingleMemberDeviationAllowed, Nat.not_le_of_gt hTooLarge]

theorem article18_indigenous_deviation_is_at_most_forty_percent
    (deviationPercent : Nat) (hTooLarge : 40 < deviationPercent) :
    article18IndigenousDeviationAllowed deviationPercent = false := by
  simp [article18IndigenousDeviationAllowed, Nat.not_le_of_gt hTooLarge]

theorem article18_rejects_noncontiguous_non_enclave_district :
    article18DistrictContiguousOrEnclave false false = false := by rfl

theorem article18_multi_member_district_has_at_most_five_mandates_without_exception
    (mandates : Nat) (hTooMany : 5 < mandates) :
    article18MultiMemberSeatCountAllowed mandates false = false := by
  simp [article18MultiMemberSeatCountAllowed, Nat.not_le_of_gt hTooMany]

def article18Coverage : ArticleCoverage := {
  articleNumber := 18,
  expectedProvisionIds := ["article-18/paragraph-1","article-18/paragraph-2","article-18/paragraph-3","article-18/paragraph-3.1","article-18/paragraph-4","article-18/paragraph-4.a","article-18/paragraph-4.b","article-18/paragraph-4.c","article-18/paragraph-5","article-18/paragraph-6","article-18/paragraph-7","article-18/paragraph-7.1","article-18/paragraph-7.2","article-18/paragraph-8"],
  provisions := [
    { id := "article-18/paragraph-1", status := .active, rules := [article18NormP1] },
    { id := "article-18/paragraph-2", status := .active, rules := [article18NormP2] },
    { id := "article-18/paragraph-3", status := .active, rules := [article18NormP3] },
    { id := "article-18/paragraph-3.1", status := .active, rules := [article18NormP3_1] },
    { id := "article-18/paragraph-4", status := .active, rules := [article18NormP4] },
    { id := "article-18/paragraph-4.a", status := .active, rules := [article18NormP4_a] },
    { id := "article-18/paragraph-4.b", status := .active, rules := [article18NormP4_b] },
    { id := "article-18/paragraph-4.c", status := .active, rules := [article18NormP4_c] },
    { id := "article-18/paragraph-5", status := .active, rules := [article18NormP5] },
    { id := "article-18/paragraph-6", status := .repealed, rules := [] },
    { id := "article-18/paragraph-7", status := .active, rules := [article18NormP7] },
    { id := "article-18/paragraph-7.1", status := .active, rules := [article18NormP7_1] },
    { id := "article-18/paragraph-7.2", status := .active, rules := [article18NormP7_2] },
    { id := "article-18/paragraph-8", status := .active, rules := [article18NormP8] }
  ]
}

theorem article18Coverage_complete : article18Coverage.complete = true := by decide

theorem article18Coverage_valid : article18Coverage.valid = true := by decide

end RFElectionLaw
