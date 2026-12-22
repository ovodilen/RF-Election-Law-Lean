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
The three campaign types named in Article 11(3): an election campaign, a
campaign for a referendum of a constituent entity, and a local referendum
campaign. A federal referendum campaign is deliberately not included.
-/
inductive CampaignScope where
  | election
  | subjectReferendum
  | localReferendum
  deriving DecidableEq, BEq, Repr

/--
The two substantive bases named in Article 11(3): a newly adopted law
containing procedural provisions, or amendments concerning the procedure
for preparing and conducting the corresponding process.
-/
inductive ProcedureChangeBasis where
  | lawContainsProcedureRules
  | amendmentChangesProcedureRules
  deriving DecidableEq, Repr

/--
Facts supplied to the applicability rule. adoptedDuringCampaign and basis
are explicit premises: this module does not independently decide campaign
dates or interpret whether a provision regulates electoral procedure.
-/
structure CampaignNormativeChange where
  campaignScope : CampaignScope
  adoptedDuringCampaign : Bool
  basis : ProcedureChangeBasis
  effectiveDay : Nat
  deriving Repr

/--
The event whose applicable rules are being determined. For an election the
trigger is the date the election is appointed; for a subject or local
referendum it is the date the initiative is put forward.
-/
inductive ElectoralProcessEvent where
  | election (appointmentDay : Nat)
  | subjectReferendum (initiativeDay : Nat)
  | localReferendum (initiativeDay : Nat)
  | federalReferendum (initiativeDay : Nat)
  deriving Repr

def ElectoralProcessEvent.relevantTriggerDay : ElectoralProcessEvent → Nat
  | .election day => day
  | .subjectReferendum day => day
  | .localReferendum day => day
  | .federalReferendum day => day

def ElectoralProcessEvent.campaignScope? : ElectoralProcessEvent → Option CampaignScope
  | .election _ => some .election
  | .subjectReferendum _ => some .subjectReferendum
  | .localReferendum _ => some .localReferendum
  | .federalReferendum _ => none

def campaignScopeMatches
    (scope : CampaignScope)
    (event : ElectoralProcessEvent) : Bool :=
  match event.campaignScope? with
  | some eventScope => decide (scope = eventScope)
  | none => false

/--
Article 11(3) applies only when:
* the law or amendment was adopted during the corresponding campaign;
* it is a procedural law or procedural amendment, as classified by basis;
* the campaign type corresponds to the election, subject referendum, or local
  referendum being considered; and
* the election appointment or referendum initiative occurs strictly after
  the change enters into force.

Campaign-period boundaries and the legal classification of the provision
remain explicit inputs for separate verification.
-/
def article11Paragraph3Applies
    (change : CampaignNormativeChange)
    (event : ElectoralProcessEvent) : Bool :=
  change.adoptedDuringCampaign &&
    campaignScopeMatches change.campaignScope event &&
    change.effectiveDay < event.relevantTriggerDay

theorem article11Paragraph3_excludes_election_on_effective_day
    (change : CampaignNormativeChange)
    (hCampaign : change.adoptedDuringCampaign = true)
    (hScope : change.campaignScope = .election) :
    article11Paragraph3Applies change (.election change.effectiveDay) = false := by
  simp [article11Paragraph3Applies, campaignScopeMatches,
    ElectoralProcessEvent.campaignScope?, ElectoralProcessEvent.relevantTriggerDay,
    hCampaign, hScope]

theorem article11Paragraph3_excludes_referendum_initiated_on_effective_day
    (change : CampaignNormativeChange)
    (hCampaign : change.adoptedDuringCampaign = true)
    (hScope : change.campaignScope = .subjectReferendum) :
    article11Paragraph3Applies change (.subjectReferendum change.effectiveDay) = false := by
  simp [article11Paragraph3Applies, campaignScopeMatches,
    ElectoralProcessEvent.campaignScope?, ElectoralProcessEvent.relevantTriggerDay,
    hCampaign, hScope]

theorem article11Paragraph3_applies_to_election_appointed_later
    (change : CampaignNormativeChange)
    (appointmentDay : Nat)
    (hCampaign : change.adoptedDuringCampaign = true)
    (hScope : change.campaignScope = .election)
    (hDay : change.effectiveDay < appointmentDay) :
    article11Paragraph3Applies change (.election appointmentDay) = true := by
  simp [article11Paragraph3Applies, campaignScopeMatches,
    ElectoralProcessEvent.campaignScope?, ElectoralProcessEvent.relevantTriggerDay,
    hCampaign, hScope, hDay]

theorem article11Paragraph3_applies_to_subject_referendum_initiated_later
    (change : CampaignNormativeChange)
    (initiativeDay : Nat)
    (hCampaign : change.adoptedDuringCampaign = true)
    (hScope : change.campaignScope = .subjectReferendum)
    (hDay : change.effectiveDay < initiativeDay) :
    article11Paragraph3Applies change (.subjectReferendum initiativeDay) = true := by
  simp [article11Paragraph3Applies, campaignScopeMatches,
    ElectoralProcessEvent.campaignScope?, ElectoralProcessEvent.relevantTriggerDay,
    hCampaign, hScope, hDay]

theorem article11Paragraph3_applies_to_local_referendum_initiated_later
    (change : CampaignNormativeChange)
    (initiativeDay : Nat)
    (hCampaign : change.adoptedDuringCampaign = true)
    (hScope : change.campaignScope = .localReferendum)
    (hDay : change.effectiveDay < initiativeDay) :
    article11Paragraph3Applies change (.localReferendum initiativeDay) = true := by
  simp [article11Paragraph3Applies, campaignScopeMatches,
    ElectoralProcessEvent.campaignScope?, ElectoralProcessEvent.relevantTriggerDay,
    hCampaign, hScope, hDay]

theorem article11Paragraph3_excludes_change_outside_campaign
    (change : CampaignNormativeChange)
    (event : ElectoralProcessEvent)
    (h : change.adoptedDuringCampaign = false) :
    article11Paragraph3Applies change event = false := by
  simp [article11Paragraph3Applies, h]

theorem article11Paragraph3_excludes_federal_referendum
    (change : CampaignNormativeChange)
    (initiativeDay : Nat) :
    article11Paragraph3Applies change (.federalReferendum initiativeDay) = false := by
  simp [article11Paragraph3Applies, campaignScopeMatches,
    ElectoralProcessEvent.campaignScope?, ElectoralProcessEvent.relevantTriggerDay]

end RFElectionLaw
