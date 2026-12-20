import RFElectionLaw.LegalNorm

namespace RFElectionLaw

/-!
  Amendment layer for Federal Law No. 261-FZ of 26 July 2026.
  The two inserted 67-FZ paragraphs are reproduced from the archived
  user-supplied consolidated MHTML snapshot. Its transport was unencrypted
  HTTP and the official amendment binary is not archived in this repository.
  The Article 2 temporal condition is cross-checked against secondary copies.
-/

structure FederalLaw261FZOperation where
  item : Nat
  targetArticle : Nat
  paragraphLabel : String
  targetProvisionId : String
  verbatimText : String
  deriving Repr

def federalLaw261FZOperations : List FederalLaw261FZOperation := [
  {
    item := 1
    targetArticle := 35
    paragraphLabel := "14.2-1"
    targetProvisionId := "article-35/paragraph-14.2-1"
    verbatimText := "Если решение организующей выборы избирательной комиссии об отказе в заверении списка кандидатов, списка кандидатов по одномандатным (многомандатным) избирательным округам отменено избирательной комиссией в порядке, установленном пунктами 6 и 7 статьи 75 настоящего Федерального закона, или судом, организующая выборы избирательная комиссия обязана повторно рассмотреть вопрос о заверении списка кандидатов, списка кандидатов по одномандатным (многомандатным) избирательным округам не позднее чем через один день после дня вступления в законную силу соответствующего решения суда или дня принятия соответствующего решения избирательной комиссии, предусмотренного подпунктом \"в\" пункта 6 статьи 75 настоящего Федерального закона."
  },
  {
    item := 2
    targetArticle := 38
    paragraphLabel := "18.1"
    targetProvisionId := "article-38/paragraph-18.1"
    verbatimText := "В случае, предусмотренном пунктом 14.2-1 статьи 35 настоящего Федерального закона, при принятии решения о заверении списка кандидатов, списка кандидатов по одномандатным (многомандатным) избирательным округам документы, необходимые для регистрации списка кандидатов, кандидата, выдвинутого по одномандатному (многомандатному) избирательному округу, могут быть представлены в соответствующую избирательную комиссию после истечения установленного законом срока их представления, но не позднее чем через пять дней со дня принятия избирательной комиссией соответствующего решения и не позднее чем за пятнадцать дней до дня голосования. В таком случае избирательная комиссия обязана принять решение о регистрации кандидата, списка кандидатов либо об отказе в регистрации в течение срока, указанного в пункте 18 настоящей статьи, но не позднее чем за восемь дней до дня голосования."
  }
]

def federalLaw261FZOperationCount : Nat := federalLaw261FZOperations.length

theorem federalLaw261FZOperationCount_exact :
    federalLaw261FZOperationCount = 2 := by rfl

structure FederalLaw261FZTransition where
  effectiveDate : String
  targetProvisionIds : List String
  electionAppointmentCondition : String
  sourceStatus : String
  rule : String
  deriving Repr

def federalLaw261FZTransition : FederalLaw261FZTransition := {
  effectiveDate := "2026-07-26"
  targetProvisionIds := [
    "article-35/paragraph-14.2-1",
    "article-38/paragraph-18.1"
  ]
  electionAppointmentCondition := "appointed_after_effective_date"
  sourceStatus := "secondary_cross_check_only"
  rule := "Положения пункта 14.2-1 статьи 35 и пункта 18.1 статьи 38 Федерального закона от 12 июня 2002 года № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации» применяются к правоотношениям, возникшим в связи с проведением выборов, назначенных после дня вступления в силу настоящего Федерального закона."
}

def federalLaw261FZTransitionTargetCount : Nat :=
  federalLaw261FZTransition.targetProvisionIds.length

theorem federalLaw261FZTransitionTargetCount_exact :
    federalLaw261FZTransitionTargetCount = 2 := by rfl

def federalLaw261FZOfficialBinaryArchived : Bool := false

theorem federalLaw261FZOfficialBinaryArchived_false :
    federalLaw261FZOfficialBinaryArchived = false := by rfl

end RFElectionLaw
