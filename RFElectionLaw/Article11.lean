/-!
Provisional formalization of paragraph 3 of Article 11 of Federal Law No. 67-FZ.

Source under analysis: user-provided export recorded in data/source_intake.json,
original-file SHA-256
47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba.

The supplied export was received over unencrypted HTTP. The digest identifies
the bytes supplied for analysis but does not authenticate the portal origin.
The original file is not yet committed as an archive artifact. This module is
therefore a provisional model and does not advance data/coverage.json.
-/

namespace RFElectionLaw

/--
A qualifying law adoption or amendment made during an election or referendum
campaign, within the scope of Article 11(3).
-/
inductive CampaignNormativeChangeKind where
  | adoptionOfLaw
  | amendmentOfLaw
  deriving DecidableEq, Repr

/--
A change covered by Article 11(3). effectiveDay is an abstract calendar-day
index for the date on which the law or amendment enters into force.
-/
structure CampaignNormativeChange where
  kind : CampaignNormativeChangeKind
  effectiveDay : Nat
  deriving Repr

/--
The event whose applicable rules are being determined. For an election the
relevant date is the date the election is appointed; for a referendum it is
the date the referendum initiative is put forward.
-/
inductive ElectoralProcessEvent where
  | election (appointmentDay : Nat)
  | referendum (initiativeDay : Nat)
  deriving Repr

def ElectoralProcessEvent.relevantTriggerDay : ElectoralProcessEvent → Nat
  | .election day => day
  | .referendum day => day

/--
Article 11(3): a qualifying campaign-period change applies to an election or
referendum only when its respective trigger occurs strictly after the date
the change enters into force.
-/
def article11Paragraph3Applies
    (change : CampaignNormativeChange)
    (event : ElectoralProcessEvent) : Bool :=
  change.effectiveDay < event.relevantTriggerDay

theorem article11Paragraph3_excludes_election_on_effective_day
    (change : CampaignNormativeChange) :
    article11Paragraph3Applies change (.election change.effectiveDay) = false := by
  simp [article11Paragraph3Applies, ElectoralProcessEvent.relevantTriggerDay]

theorem article11Paragraph3_excludes_referendum_initiated_on_effective_day
    (change : CampaignNormativeChange) :
    article11Paragraph3Applies change (.referendum change.effectiveDay) = false := by
  simp [article11Paragraph3Applies, ElectoralProcessEvent.relevantTriggerDay]

theorem article11Paragraph3_applies_to_election_appointed_later
    (change : CampaignNormativeChange)
    (appointmentDay : Nat)
    (h : change.effectiveDay < appointmentDay) :
    article11Paragraph3Applies change (.election appointmentDay) = true := by
  simp [article11Paragraph3Applies, ElectoralProcessEvent.relevantTriggerDay, h]

theorem article11Paragraph3_applies_to_referendum_initiated_later
    (change : CampaignNormativeChange)
    (initiativeDay : Nat)
    (h : change.effectiveDay < initiativeDay) :
    article11Paragraph3Applies change (.referendum initiativeDay) = true := by
  simp [article11Paragraph3Applies, ElectoralProcessEvent.relevantTriggerDay, h]

end RFElectionLaw
