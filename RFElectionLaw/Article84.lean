import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional text-based formalization of Article 84 of Federal Law No. 67-FZ.
Title: Об участии в выборах политических общественных объединений.
Source SHA-256: 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; user-provided MHTML received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is a secondary cross-check only; no official amendment binary is archived in this batch.
Technical identifiers for unnumbered text are repository identifiers, not statutory numbering.
Norm declarations retain the extracted text of each active structural unit; actor hints and classification are provisional.
The module does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article84NormP1 : Norm := {
  kind := .permission,
  who := "Политические общественные объединения; избирательные комиссии",
  what := "На выборах соответствующего уровня, официальное опубликование (публикация) решения о назначении (проведении) которых состоялось (состоялась) до истечения двух лет со дня вступления в силу Федерального закона \"О политических партиях\", в качестве избирательных объединений наряду с указанными в пункте 25 статьи 2 настоящего Федерального закона вправе участвовать политические общественные объединения, которые созданы и зарегистрированы в соответствии с федеральными законами, законами субъектов Российской Федерации на уровне, соответствующем уровню выборов, или на более высоком уровне. Указанные политические общественные объединения либо вносимые в уставы общественных объединений в целях придания им статуса политических изменения и дополнения должны быть зарегистрированы не позднее чем за один год до дня голосования, а при назначении выборов в законодательный орган субъекта Российской Федерации или в исполнительный орган субъекта Российской Федерации, в орган местного самоуправления в случае досрочного прекращения полномочий соответствующего органа - не позднее чем за шесть месяцев до дня голосования. Указанные сроки не распространяются на иные изменения и дополнения, вносимые в уставы политических общественных объединений. (В редакции Федерального закона от 08.08.2024 № 232-ФЗ)",
  quote := "На выборах соответствующего уровня, официальное опубликование (публикация) решения о назначении (проведении) которых состояло"
}

def article84NormP2 : Norm := {
  kind := .effect,
  who := "Политические общественные объединения и избирательные блоки; избирательные комиссии",
  what := "Политическое общественное объединение, признававшееся избирательным объединением и обладавшее правом внесения предложений по кандидатурам в состав комиссий до вступления в силу настоящего Федерального закона, в случае своего преобразования, не затрагивающего его статуса политического общественного объединения, либо в случае своего преобразования в политическую партию сохраняет права, предусмотренные пунктом 7 статьи 23, пунктом 8 статьи 24, пунктом 7 статьи 25, пунктом 7 статьи 26, пунктом 5 статьи 27 настоящего Федерального закона. Добровольное объединение двух и более избирательных объединений, признававшееся избирательным блоком и обладавшее правом внесения предложений по кандидатурам в состав комиссий до вступления в силу настоящего Федерального закона, сохраняет права, предусмотренные пунктом 7 статьи 23, пунктом 8 статьи 24, пунктом 7 статьи 25, пунктом 7 статьи 26, пунктом 5 статьи 27 настоящего Федерального закона. Такой избирательный блок может по решению уполномоченного на то органа предоставить эти права одному из входящих в него избирательных объединений либо избирательному объединению, учредителями которого являются входящие в этот избирательный блок избирательные объединения. Указанное избирательное объединение в случае своего преобразования, не затрагивающего его статуса политического общественного объединения, либо в случае своего преобразования в политическую партию сохраняет право внесения указанных предложений.",
  quote := "Политическое общественное объединение, признававшееся избирательным объединением и обладавшее правом внесения предложений по "
}

def article84OrdinaryRegistrationLeadAtLeastTwelveMonths (monthsBeforeVoting : Nat) : Bool := decide (monthsBeforeVoting ≥ 12)
def article84EarlyElectionRegistrationLeadAtLeastSixMonths (monthsBeforeVoting : Nat) : Bool := decide (monthsBeforeVoting ≥ 6)
theorem article84_ordinary_registration_lead_is_one_year : article84OrdinaryRegistrationLeadAtLeastTwelveMonths 12 = true ∧ article84OrdinaryRegistrationLeadAtLeastTwelveMonths 11 = false := by decide
theorem article84_early_election_registration_lead_is_six_months : article84EarlyElectionRegistrationLeadAtLeastSixMonths 6 = true ∧ article84EarlyElectionRegistrationLeadAtLeastSixMonths 5 = false := by decide

def article84Coverage : ArticleCoverage := {
  articleNumber := 84,
  expectedProvisionIds := ["article-84/paragraph-1", "article-84/paragraph-2"],
  provisions := [
    { id := "article-84/paragraph-1", status := .active, rules := [article84NormP1] },
    { id := "article-84/paragraph-2", status := .active, rules := [article84NormP2] }
  ]
}

theorem article84Coverage_complete : article84Coverage.complete = true := by decide

theorem article84Coverage_valid : article84Coverage.valid = true := by decide

end RFElectionLaw
