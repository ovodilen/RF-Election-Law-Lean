import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 17 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; unencrypted HTTP, not TLS-authenticated. This module does not advance official-text coverage.
The inventory retains every separately numbered subparagraph and every repealed item present in the supplied edition.
-/

def article17NormP1 : Norm := {
  kind := .procedure,
  who := "election commissions",
  what := "compile voter lists from the state registration system",
  conditions := ["data originate from the state registration system","information is supplied under paragraph 6"],
  exceptions := [],
  deadline := "",
  quote := "на основании сведений, полученных с использованием государственной системы регистрации"
}

def article17NormP2 : Norm := {
  kind := .right,
  who := "election commission",
  what := "include Russian citizens holding active electoral or referendum rights on voting day",
  conditions := ["citizen of the Russian Federation","active right exists on voting day"],
  exceptions := [],
  deadline := "",
  quote := "обладающие на день голосования активным избирательным правом"
}

def article17NormP3 : Norm := {
  kind := .permission,
  who := "election commission",
  what := "include qualifying foreign citizens in local-election and local-referendum lists",
  conditions := ["international treaty grants local voting right","event is a local election or local referendum","person is at least 18 on voting day","person is not within Article 4(3) exclusions","person permanently resides in the municipality"],
  exceptions := [],
  deadline := "",
  quote := "достигшие на день голосования возраста 18 лет"
}

def article17NormP4 : Norm := {
  kind := .procedure,
  who := "election commission",
  what := "use residence at the precinct or a legally permitted stay-based ground for inclusion",
  conditions := ["active electoral or referendum right exists","residence is within the precinct or a law-authorized stay ground applies","location is established by a registration authority or another legally authorized actor"],
  exceptions := ["at-location inclusion is governed by Article 64(16)"],
  deadline := "",
  quote := "места его жительства на территории этого участка"
}

def article17NormP5 : Norm := {
  kind := .prohibition,
  who := "election commission",
  what := "exclude the specified conscripts from local lists and local voter denominators",
  conditions := ["conscript serves in a unit located in the municipality","pre-conscription residence was outside the municipality","event is a local election or local referendum"],
  exceptions := [],
  deadline := "",
  quote := "не включаются в списки избирателей"
}

def article17NormP6 : Norm := {
  kind := .duty,
  who := "unit commanders and temporary-stay organization heads",
  what := "form, update or submit the specified voter information for the lists",
  conditions := ["unit personnel, family members or other qualifying residents are concerned","temporary-stay information is supplied by the organization head","authorized information is sent to the competent commissions"],
  exceptions := [],
  deadline := "immediately after the voting day is appointed or the commissions are formed",
  quote := "формирует и уточняет"
}

def article17NormP7 : Norm := {
  kind := .procedure,
  who := "relevant election commission",
  what := "compile a separate list for each precinct using prescribed information, including GAS Vybory",
  conditions := ["information is supplied in the prescribed form by an authorized actor"],
  exceptions := [],
  deadline := "",
  quote := "отдельно по каждому избирательному участку"
}

def article17NormP7_1 : Norm := {
  kind := .duty,
  who := "persons supplying voter information",
  what := "bear responsibility for accuracy, completeness and timely submission",
  conditions := ["information is supplied for compiling voter or referendum-participant lists"],
  exceptions := [],
  deadline := "timely submission",
  quote := "несут ответственность за достоверность и полноту этих сведений"
}

def article17NormP8 : Norm := {
  kind := .permission,
  who := "overseas precinct commissions",
  what := "compile lists before voting on written applications and on voting day on oral applications by qualifying persons appearing at the commission",
  conditions := ["federal public-authority elections or a Russian Federation referendum","overseas precinct commission is formed outside Russia","applicant permanently resides abroad or is on a long-term foreign business trip","application uses the required form"],
  exceptions := [],
  deadline := "written application before voting; oral application on voting day",
  quote := "по письменным обращениям"
}

def article17NormP9 : Norm := {
  kind := .duty,
  who := "overseas precinct commission",
  what := "include a qualifying Russian citizen who appears in person on voting day and could not vote early",
  conditions := ["citizen has active electoral or referendum right","event is a federal election or Russian Federation referendum","citizen is outside Russia on voting day","early voting was not possible"],
  exceptions := [],
  deadline := "on voting day upon personal appearance",
  quote := "включается соответствующей участковой комиссией в список избирателей"
}

def article17NormP10 : Norm := {
  kind := .prohibition,
  who := "election commissions",
  what := "include a Russian citizen in only one precinct list for the same election or referendum",
  conditions := ["duplicate inclusion is checked for the same election or referendum"],
  exceptions := ["detected duplicate must be corrected before lists are transferred to precinct commissions"],
  deadline := "",
  quote := "только на одном избирательном участке"
}

def article17NormP11 : Norm := {
  kind := .duty,
  who := "commission compiling the list",
  what := "prepare two copies and include the statutory identity, address, ballot-signature and summary fields",
  conditions := ["entries may be ordered alphabetically or by locality, street, house and apartment","date of birth includes day and month for persons aged 18"],
  exceptions := [],
  deadline := "",
  quote := "составляется в двух экземплярах"
}

def article17NormP12 : Norm := {
  kind := .duty,
  who := "commission compiling the list",
  what := "obtain the prescribed signatures and seals on the first copy; organizing commission sets second-copy procedures",
  conditions := ["special precincts in military units or remote areas use the precinct commission chair and secretary","first copy is sealed by the relevant commission"],
  exceptions := [],
  deadline := "second-copy procedure and deadlines are set by the organizing commission",
  quote := "подписывают председатель и секретарь комиссии"
}

def article17NormP13 : Norm := {
  kind := .duty,
  who := "territorial or district commission",
  what := "transfer the first copy to the precinct commission under an act",
  conditions := ["list is for the particular precinct","separate books, if made, are bound and certified"],
  exceptions := [],
  deadline := "at least 10 days before voting; books bound no later than the preceding day",
  quote := "не позднее чем за 10 дней до дня голосования"
}

def article17NormP14 : Norm := {
  kind := .duty,
  who := "precinct commission",
  what := "verify and update the list, then sign and seal the finalized version",
  conditions := ["interaction follows the prescribed procedure with local authorities and registration organizations"],
  exceptions := [],
  deadline := "no later than the day before voting",
  quote := "не позднее дня, предшествующего дню голосования"
}

def article17NormP15 : Norm := {
  kind := .duty,
  who := "precinct commission",
  what := "make the list available for inspection and additional correction",
  conditions := ["list is made available to electors and referendum participants"],
  exceptions := [],
  deadline := "10 days before voting",
  quote := "за 10 дней до дня голосования"
}

def article17NormP15_1 : Norm := {
  kind := .procedure,
  who := "precinct commission",
  what := "apply special list preparation, transfer and inspection dates when early voting is held under Article 65(1)",
  conditions := ["early voting is conducted under Article 65(1)"],
  exceptions := [],
  deadline := "as set by law to enable early voting",
  quote := "в сроки, установленные законом"
}

def article17NormP15_2 : Norm := {
  kind := .permission,
  who := "election commissions",
  what := "compile, update and use the list electronically under the applicable CEC or regional commission procedure",
  conditions := ["federal elections and Russian Federation referendum: CEC procedure","other elections and referenda: subject election commission procedure consistent with CEC requirements","a certified paper or digitally signed electronic copy is made after the last voting day"],
  exceptions := [],
  deadline := "copy made immediately after voting time ends on the final voting day",
  quote := "может составляться, уточняться и использоваться в электронном виде"
}

def article17NormP16 : Norm := {
  kind := .right,
  who := "Russian citizen and precinct commission",
  what := "allow an application for inclusion or correction and decide it after checking the evidence",
  conditions := ["citizen has active electoral or referendum right","commission checks application and submitted documents","rejection gives reasons and a certified copy","appeal lies to a higher commission or court"],
  exceptions := [],
  deadline := "24 hours normally; within 2 hours on voting day and before voting closes; appeal within 3 days or immediately in the final 3 days/on voting day",
  quote := "В течение 24 часов"
}

def article17NormP17 : Norm := {
  kind := .permission,
  who := "precinct commission",
  what := "include qualifying temporary-stay voters on personal written application where the Article 64(16) route is unavailable or could not be used",
  conditions := ["applicable statutory category and the relevant Article 64(16) branch are established","information is sent to the home precinct and the temporary inclusion is marked","law may provide an option for persons without residence registration"],
  exceptions := [],
  deadline := "at least 3 days before voting in the first branch; by 14:00 local time on the preceding day in the second branch",
  quote := "по личному письменному заявлению"
}

def article17RepealedP17_1 : String := "Утратил силу"

def article17NormP17_2 : Norm := {
  kind := .procedure,
  who := "precinct commission",
  what := "compile lists for the specified forms of voting under the CEC procedure",
  conditions := ["voting under Article 64(17), Article 66(19), or early voting under Article 65(17)"],
  exceptions := [],
  deadline := "under the CEC procedure",
  quote := "в порядке, установленном Центральной избирательной комиссией"
}

def article17NormP18 : Norm := {
  kind := .prohibition,
  who := "election commissions",
  what := "make no changes to lists after voting has ended and counting has begun",
  conditions := [],
  exceptions := [],
  deadline := "from the end of voting and start of counting",
  quote := "запрещается."
}

def article17NormP19 : Norm := {
  kind := .permission,
  who := "election commission",
  what := "use list information to update the voter and referendum-participant register after official publication of results",
  conditions := ["official results have been published"],
  exceptions := [],
  deadline := "after official publication of results",
  quote := "может использоваться для уточнения сведений"
}

/-! Executable checks for list eligibility, correction deadlines and list integrity. -/

def article17ForeignCitizenMayBeListed (treatyLocalRight localEvent ageAtLeast18 excludedByArticle4_3 permanentlyResidesInMunicipality : Bool) : Bool :=
  treatyLocalRight && localEvent && ageAtLeast18 && !excludedByArticle4_3 && permanentlyResidesInMunicipality

theorem article17ForeignCitizen_requires_treaty_age_and_residence
    (treatyLocalRight localEvent ageAtLeast18 excludedByArticle4_3 permanentlyResidesInMunicipality : Bool)
    (hExcluded : excludedByArticle4_3 = true) :
    article17ForeignCitizenMayBeListed treatyLocalRight localEvent ageAtLeast18 excludedByArticle4_3 permanentlyResidesInMunicipality = false := by
  simp [article17ForeignCitizenMayBeListed, hExcluded]

def article17OnlyOnePrecinctList (listCount : Nat) : Bool := listCount == 1

def article17CorrectionResponseWithinTime (isVotingDay : Bool) (elapsedHours : Nat) : Bool :=
  if isVotingDay then decide (elapsedHours ≤ 2) else decide (elapsedHours ≤ 24)

theorem article17VotingDayCorrection_has_two_hour_limit
    (elapsedHours : Nat) (hLate : 2 < elapsedHours) :
    article17CorrectionResponseWithinTime true elapsedHours = false := by
  simp [article17CorrectionResponseWithinTime, Nat.not_le_of_gt hLate]

def article17ChangesAllowedAfterVoting (votingEnded countingStarted : Bool) : Bool :=
  !(votingEnded && countingStarted)

theorem article17_no_changes_after_voting_and_counting_begin
    (hVotingEnded : votingEnded = true) (hCountingStarted : countingStarted = true) :
    article17ChangesAllowedAfterVoting votingEnded countingStarted = false := by
  simp [article17ChangesAllowedAfterVoting, hVotingEnded, hCountingStarted]

def article17Coverage : ArticleCoverage := {
  articleNumber := 17,
  expectedProvisionIds := ["article-17/paragraph-1","article-17/paragraph-2","article-17/paragraph-3","article-17/paragraph-4","article-17/paragraph-5","article-17/paragraph-6","article-17/paragraph-7","article-17/paragraph-7.1","article-17/paragraph-8","article-17/paragraph-9","article-17/paragraph-10","article-17/paragraph-11","article-17/paragraph-12","article-17/paragraph-13","article-17/paragraph-14","article-17/paragraph-15","article-17/paragraph-15.1","article-17/paragraph-15.2","article-17/paragraph-16","article-17/paragraph-17","article-17/paragraph-17.1","article-17/paragraph-17.2","article-17/paragraph-18","article-17/paragraph-19"],
  provisions := [
    { id := "article-17/paragraph-1", status := .active, rules := [article17NormP1] },
    { id := "article-17/paragraph-2", status := .active, rules := [article17NormP2] },
    { id := "article-17/paragraph-3", status := .active, rules := [article17NormP3] },
    { id := "article-17/paragraph-4", status := .active, rules := [article17NormP4] },
    { id := "article-17/paragraph-5", status := .active, rules := [article17NormP5] },
    { id := "article-17/paragraph-6", status := .active, rules := [article17NormP6] },
    { id := "article-17/paragraph-7", status := .active, rules := [article17NormP7] },
    { id := "article-17/paragraph-7.1", status := .active, rules := [article17NormP7_1] },
    { id := "article-17/paragraph-8", status := .active, rules := [article17NormP8] },
    { id := "article-17/paragraph-9", status := .active, rules := [article17NormP9] },
    { id := "article-17/paragraph-10", status := .active, rules := [article17NormP10] },
    { id := "article-17/paragraph-11", status := .active, rules := [article17NormP11] },
    { id := "article-17/paragraph-12", status := .active, rules := [article17NormP12] },
    { id := "article-17/paragraph-13", status := .active, rules := [article17NormP13] },
    { id := "article-17/paragraph-14", status := .active, rules := [article17NormP14] },
    { id := "article-17/paragraph-15", status := .active, rules := [article17NormP15] },
    { id := "article-17/paragraph-15.1", status := .active, rules := [article17NormP15_1] },
    { id := "article-17/paragraph-15.2", status := .active, rules := [article17NormP15_2] },
    { id := "article-17/paragraph-16", status := .active, rules := [article17NormP16] },
    { id := "article-17/paragraph-17", status := .active, rules := [article17NormP17] },
    { id := "article-17/paragraph-17.1", status := .repealed, rules := [] },
    { id := "article-17/paragraph-17.2", status := .active, rules := [article17NormP17_2] },
    { id := "article-17/paragraph-18", status := .active, rules := [article17NormP18] },
    { id := "article-17/paragraph-19", status := .active, rules := [article17NormP19] }
  ]
}

theorem article17Coverage_complete : article17Coverage.complete = true := by decide

theorem article17Coverage_valid : article17Coverage.valid = true := by decide

end RFElectionLaw
