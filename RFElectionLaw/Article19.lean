import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 19 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; unencrypted HTTP, not TLS-authenticated. This module does not advance official-text coverage.
The inventory retains every separately numbered subparagraph and every repealed item present in the supplied edition.
-/

def article19NormP1 : Norm := {
  kind := .procedure,
  who := "competent election or referendum commission",
  what := "form polling precincts for voting and counting, generally using common precincts for elections and appointed referenda",
  conditions := ["precincts serve voting and vote counting","precincts are common for elections and a regional/local referendum when appointed"],
  exceptions := [],
  deadline := "",
  quote := "образуются избирательные участки"
}

def article19NormP2 : Norm := {
  kind := .duty,
  who := "local administration head or authorized federal-city territorial executive head",
  what := "form precincts under the prescribed procedure and agreement, normally not exceeding 3,000 electors per precinct",
  conditions := ["formation is based on registered-elector data under Article 16(10)","subject law may authorize the federal-city territorial executive head","local convenience must be maximized","boundaries must be corrected if they cross district boundaries"],
  exceptions := ["Article 19(2.4) permits a special above-3,000 arrangement"],
  deadline := "normally no more than 3,000 electors",
  quote := "не более чем три тысячи избирателей"
}

def article19NormP2_1 : Norm := {
  kind := .permission,
  who := "competent authority",
  what := "refine the list and boundaries of polling precincts only in the listed statutory cases",
  conditions := ["one or more grounds in subparagraphs a-e is present"],
  exceptions := [],
  deadline := "",
  quote := "в следующих случаях:"
}

def article19NormP2_1_a : Norm := {
  kind := .power,
  who := "competent authority",
  what := "refine precinct list or boundaries following municipal-boundary changes, transformation or abolition",
  conditions := ["municipal boundary or status has changed"],
  exceptions := [],
  deadline := "",
  quote := "изменение границ, преобразование, упразднение муниципальных образований"
}

def article19NormP2_1_b : Norm := {
  kind := .power,
  who := "competent authority",
  what := "refine precincts when registered electorate falls to 100 or fewer or exceeds 3,000",
  conditions := ["registered-elector count reaches either statutory threshold"],
  exceptions := [],
  deadline := "",
  quote := "уменьшение (до 100 и менее) либо превышение (более 3000)"
}

def article19NormP2_1_c : Norm := {
  kind := .power,
  who := "competent authority",
  what := "refine precincts to reduce the electorate to 1,500",
  conditions := ["the purpose is reducing the precinct electorate"],
  exceptions := [],
  deadline := "",
  quote := "до полутора тысяч"
}

def article19NormP2_1_d : Norm := {
  kind := .power,
  who := "competent authority",
  what := "refine precincts to increase the electorate, including the Article 19(2.4) case",
  conditions := ["the purpose is increasing the electorate"],
  exceptions := [],
  deadline := "",
  quote := "в целях увеличения численности избирателей"
}

def article19NormP2_1_e : Norm := {
  kind := .power,
  who := "competent authority",
  what := "refine precincts to improve convenience in light of new housing or replacement voting premises",
  conditions := ["new apartment or residential buildings enter service, or voting premises need replacement"],
  exceptions := [],
  deadline := "",
  quote := "в целях обеспечения наибольшего удобства"
}

def article19NormP2_2 : Norm := {
  kind := .duty,
  who := "competent authority",
  what := "adopt precinct refinement decisions outside the election or referendum campaign, except for the statutory exceptional window",
  conditions := ["an exceptional case is supported where the decision is within the final statutory window"],
  exceptions := [],
  deadline := "normally outside campaign; exceptionally no later than 70 days before voting",
  quote := "вне периода избирательной кампании"
}

def article19NormP2_3 : Norm := {
  kind := .prohibition,
  who := "competent authority",
  what := "obtain sequential subject-commission and CEC approvals for qualifying increases; do not make the decision during a federal election campaign",
  conditions := ["the decision under subparagraph 2.1(c), (d) or (e) increases precinct numbers within the specified municipal territory","subject commission approval precedes CEC approval"],
  exceptions := ["decision is prohibited during federal public-authority election campaign"],
  deadline := "",
  quote := "по согласованию с избирательной комиссией соответствующего субъекта"
}

def article19NormP2_4 : Norm := {
  kind := .permission,
  who := "competent authority",
  what := "create or refine precincts above 3,000 electors in the specified large or federal-city territories with sequential approvals",
  conditions := ["federal city, subject administrative center, or urban district with more than 500,000 electors","subject commission approval followed by CEC approval","maximum convenience is ensured"],
  exceptions := [],
  deadline := "sequential approval before forming or refining an above-3,000 precinct",
  quote := "превышающим три тысячи"
}

def article19NormP3 : Norm := {
  kind := .power,
  who := "Russian diplomatic or consular institution head",
  what := "form overseas precincts for Russian citizens outside the Russian Federation",
  conditions := ["precinct serves Russian citizens outside Russia","the statutory deadline applies"],
  exceptions := ["the ordinary 3,000-elector ceiling may be waived abroad"],
  deadline := "within the period set by federal law",
  quote := "руководители дипломатических представительств или консульских учреждений"
}

def article19NormP4 : Norm := {
  kind := .prohibition,
  who := "competent authority",
  what := "do not allow polling-precinct boundaries to cross electoral-district boundaries",
  conditions := [],
  exceptions := [],
  deadline := "",
  quote := "не должны пересекать границы избирательных округов"
}

def article19NormP5 : Norm := {
  kind := .permission,
  who := "competent election commission",
  what := "form special precincts at temporary-stay locations, remote areas, ships at sea or polar stations",
  conditions := ["location is a statutory temporary-stay, remote, maritime or polar category","precinct is assigned to a district under the location or ship-registration rule, subject to regional-law exception","higher commission may form qualifying remote precincts with relevant consent","subject commission may form detention-site precincts for the listed voting procedures"],
  exceptions := [],
  deadline := "normally at least 30 days before voting; exceptionally with higher-commission agreement at least 3 days before voting",
  quote := "не позднее чем за 30 дней до дня голосования"
}

def article19NormP5_1 : Norm := {
  kind := .power,
  who := "subject election commission",
  what := "form precincts outside the subject for its regional election and create territorial commissions to direct those precinct commissions",
  conditions := ["subject election commission organizes the regional election","voters outside the subject have active rights there","CEC establishes special procedural details"],
  exceptions := [],
  deadline := "as prescribed by CEC for formation, lists, protocols, counting and results",
  quote := "за пределами территории субъекта Российской Федерации"
}

def article19NormP6 : Norm := {
  kind := .duty,
  who := "military personnel and military-unit commanders",
  what := "military personnel vote at ordinary precincts; commanders may form precincts within units only in statutory cases",
  conditions := ["military-unit precinct is formed only in cases and under the procedure and timing established by law"],
  exceptions := [],
  deadline := "statutory cases, procedure and deadlines",
  quote := "голосуют на общих избирательных участках"
}

def article19NormP7 : Norm := {
  kind := .duty,
  who := "local administration head or other legally named authority",
  what := "publish precinct lists, boundaries or settlement coverage, numbers, commission locations and voting premises",
  conditions := ["publication identifies all information required by the paragraph","special cases under paragraphs 3 and 5 follow the procedure set by law"],
  exceptions := [],
  deadline := "no later than 40 days before voting",
  quote := "не позднее чем за 40 дней до дня голосования"
}

/-! Executable checks for precinct population, timing and territorial integrity. -/

def article19OrdinaryPrecinctLimit (electorCount : Nat) (specialAboveLimit : Bool) : Bool :=
  specialAboveLimit || decide (electorCount ≤ 3000)

def article19RefinementTimingAllowed (outsideCampaign exceptional : Bool) (daysBeforeVoting : Nat) : Bool :=
  outsideCampaign || (exceptional && decide (70 ≤ daysBeforeVoting))

def article19PrecinctBoundaryAllowed (crossesElectoralDistrict : Bool) : Bool := !crossesElectoralDistrict

def article19SpecialPrecinctDeadlineAllowed (exceptional : Bool) (daysBeforeVoting : Nat) : Bool :=
  if exceptional then decide (3 ≤ daysBeforeVoting) else decide (30 ≤ daysBeforeVoting)

def article19PublicationOnTime (daysBeforeVoting : Nat) : Bool := decide (40 ≤ daysBeforeVoting)

theorem article19_ordinary_precinct_has_at_most_three_thousand_electors
    (electorCount : Nat) (hTooMany : 3000 < electorCount) :
    article19OrdinaryPrecinctLimit electorCount false = false := by
  simp [article19OrdinaryPrecinctLimit, Nat.not_le_of_gt hTooMany]

theorem article19_exceptional_refinement_requires_seventy_day_lead
    (daysBeforeVoting : Nat) (hTooLate : daysBeforeVoting < 70) :
    article19RefinementTimingAllowed false true daysBeforeVoting = false := by
  simp [article19RefinementTimingAllowed, Nat.not_le_of_gt hTooLate]

theorem article19_precinct_must_not_cross_district_boundary : article19PrecinctBoundaryAllowed true = false := by rfl

theorem article19_normal_special_precinct_requires_thirty_day_lead
    (daysBeforeVoting : Nat) (hTooLate : daysBeforeVoting < 30) :
    article19SpecialPrecinctDeadlineAllowed false daysBeforeVoting = false := by
  simp [article19SpecialPrecinctDeadlineAllowed, Nat.not_le_of_gt hTooLate]

theorem article19_precinct_information_published_at_least_forty_days_before
    (daysBeforeVoting : Nat) (hTooLate : daysBeforeVoting < 40) :
    article19PublicationOnTime daysBeforeVoting = false := by
  simp [article19PublicationOnTime, Nat.not_le_of_gt hTooLate]

def article19Coverage : ArticleCoverage := {
  articleNumber := 19,
  expectedProvisionIds := ["article-19/paragraph-1","article-19/paragraph-2","article-19/paragraph-2.1","article-19/paragraph-2.1.a","article-19/paragraph-2.1.b","article-19/paragraph-2.1.c","article-19/paragraph-2.1.d","article-19/paragraph-2.1.e","article-19/paragraph-2.2","article-19/paragraph-2.3","article-19/paragraph-2.4","article-19/paragraph-3","article-19/paragraph-4","article-19/paragraph-5","article-19/paragraph-5.1","article-19/paragraph-6","article-19/paragraph-7"],
  provisions := [
    { id := "article-19/paragraph-1", status := .active, rules := [article19NormP1] },
    { id := "article-19/paragraph-2", status := .active, rules := [article19NormP2] },
    { id := "article-19/paragraph-2.1", status := .active, rules := [article19NormP2_1] },
    { id := "article-19/paragraph-2.1.a", status := .active, rules := [article19NormP2_1_a] },
    { id := "article-19/paragraph-2.1.b", status := .active, rules := [article19NormP2_1_b] },
    { id := "article-19/paragraph-2.1.c", status := .active, rules := [article19NormP2_1_c] },
    { id := "article-19/paragraph-2.1.d", status := .active, rules := [article19NormP2_1_d] },
    { id := "article-19/paragraph-2.1.e", status := .active, rules := [article19NormP2_1_e] },
    { id := "article-19/paragraph-2.2", status := .active, rules := [article19NormP2_2] },
    { id := "article-19/paragraph-2.3", status := .active, rules := [article19NormP2_3] },
    { id := "article-19/paragraph-2.4", status := .active, rules := [article19NormP2_4] },
    { id := "article-19/paragraph-3", status := .active, rules := [article19NormP3] },
    { id := "article-19/paragraph-4", status := .active, rules := [article19NormP4] },
    { id := "article-19/paragraph-5", status := .active, rules := [article19NormP5] },
    { id := "article-19/paragraph-5.1", status := .active, rules := [article19NormP5_1] },
    { id := "article-19/paragraph-6", status := .active, rules := [article19NormP6] },
    { id := "article-19/paragraph-7", status := .active, rules := [article19NormP7] }
  ]
}

theorem article19Coverage_complete : article19Coverage.complete = true := by decide

theorem article19Coverage_valid : article19Coverage.valid = true := by decide

end RFElectionLaw
