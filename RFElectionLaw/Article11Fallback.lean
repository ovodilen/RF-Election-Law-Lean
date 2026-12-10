/-!
Provisional formalization of paragraphs 4 and 5 of Article 11 of Federal Law
No. 67-FZ.

Source under analysis: user-provided 67-FZ export recorded in
data/source_intake.json, original-file SHA-256
47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba.

The supplied export was received over unencrypted HTTP. The digest identifies
the bytes supplied for analysis but does not authenticate the portal origin.
The original file is not yet committed as an archive artifact. This module is
therefore provisional and does not advance data/coverage.json.
-/

namespace RFElectionLaw

/-- State of the mandate of the relevant regional or local public body. -/
inductive PublicBodyMandateState where
  | stillInTerm
  | termExpired
  | powersTerminatedEarly
  deriving DecidableEq, BEq, Repr

/--
Status of the relevant regional law. A court-inapplicable provision is kept
distinct from a law that is absent or remains applicable.
-/
inductive RegionalLawStatus where
  | lawAbsent
  | lawApplicable
  | provisionsInapplicableByCourt
  deriving DecidableEq, BEq, Repr

/-- The part of the regional regulation for which Article 11 supplies a fallback. -/
inductive RegionalFallbackExtent where
  | entireRegionalLawMissing
  | courtInapplicableProvisions
  deriving DecidableEq, BEq, Repr

def regionalFallbackExtent? : RegionalLawStatus → Option RegionalFallbackExtent
  | .lawAbsent => some .entireRegionalLawMissing
  | .lawApplicable => none
  | .provisionsInapplicableByCourt => some .courtInapplicableProvisions

/--
Article 11(4): the public body's mandate must have expired or its powers must
have been terminated early, and the regional election law must be absent or
contain provisions that cannot be applied because a court declared them
invalid and inapplicable.
-/
def article11Paragraph4Applies
    (mandate : PublicBodyMandateState)
    (regionalElectionLaw : RegionalLawStatus) : Bool :=
  (match mandate with
    | .stillInTerm => false
    | .termExpired => true
    | .powersTerminatedEarly => true) &&
  (regionalFallbackExtent? regionalElectionLaw).isSome

theorem article11Paragraph4_not_triggered_while_mandate_continues
    (law : RegionalLawStatus) :
    article11Paragraph4Applies .stillInTerm law = false := by
  simp [article11Paragraph4Applies]

theorem article11Paragraph4_not_triggered_when_regional_law_applies
    (mandate : PublicBodyMandateState) :
    article11Paragraph4Applies mandate .lawApplicable = false := by
  cases mandate <;> simp [article11Paragraph4Applies, regionalFallbackExtent?]

theorem article11Paragraph4_triggers_after_mandate_expiry_when_law_absent :
    article11Paragraph4Applies .termExpired .lawAbsent = true := by
  rfl

theorem article11Paragraph4_triggers_after_early_termination_when_provisions_are_court_inapplicable :
    article11Paragraph4Applies .powersTerminatedEarly .provisionsInapplicableByCourt = true := by
  rfl

theorem article11Paragraph4_absent_law_selects_full_regional_law_gap :
    regionalFallbackExtent? .lawAbsent = some .entireRegionalLawMissing := by
  rfl

theorem article11Paragraph4_court_ruling_limits_fallback_to_inapplicable_provisions :
    regionalFallbackExtent? .provisionsInapplicableByCourt =
      some .courtInapplicableProvisions := by
  rfl

/-- The body conducting an Article 11(4) election. -/
inductive Article11Commission where
  | correspondingElectionCommission
  | correspondingReferendumCommission
  deriving DecidableEq, BEq, Repr

def article11Paragraph4Commission : Article11Commission :=
  .correspondingElectionCommission

theorem article11Paragraph4_uses_corresponding_election_commission :
    article11Paragraph4Commission = .correspondingElectionCommission := by
  rfl

/-- Federal sources listed as the baseline for Article 11(4). -/
inductive Article11FederalBasis where
  | federalLaw67
  | otherFederalLawsForElectoralRights
  | otherFederalLawsForReferendumParticipation
  deriving DecidableEq, BEq, Repr

def article11Paragraph4FederalBases : List Article11FederalBasis :=
  [.federalLaw67, .otherFederalLawsForElectoralRights]

theorem article11Paragraph4_basis_includes_federal_law_67 :
    .federalLaw67 ∈ article11Paragraph4FederalBases := by
  simp [article11Paragraph4FederalBases]

theorem article11Paragraph4_basis_includes_other_federal_electoral_rights_laws :
    .otherFederalLawsForElectoralRights ∈ article11Paragraph4FederalBases := by
  simp [article11Paragraph4FederalBases]

/--
The Presidential-decree source is supplementary only: Article 11(4) names it
for the part not regulated by law, when the existing legal basis is insufficient.
-/
inductive PresidentialDecreeFallback where
  | notNeeded
  | onlyForUnregulatedPart
  deriving DecidableEq, BEq, Repr

def article11Paragraph4DecreeUse
    (existingLegalBasisSufficient : Bool) : PresidentialDecreeFallback :=
  if existingLegalBasisSufficient then
    .notNeeded
  else
    .onlyForUnregulatedPart

theorem article11Paragraph4_no_presidential_decree_when_existing_basis_sufficient :
    article11Paragraph4DecreeUse true = .notNeeded := by
  rfl

theorem article11Paragraph4_presidential_decree_only_for_unregulated_part_when_basis_insufficient :
    article11Paragraph4DecreeUse false = .onlyForUnregulatedPart := by
  rfl

/-- The two referendum levels covered by Article 11(5). -/
inductive Article11ReferendumLevel where
  | subject
  | local
  deriving DecidableEq, BEq, Repr

structure Article11ReferendumFallbackCase where
  level : Article11ReferendumLevel
  regionalLaw : RegionalLawStatus
  deriving Repr

/--
Article 11(5): a subject or local referendum has a statutory fallback when
the corresponding regional referendum law is absent, or its provision has
been declared invalid and inapplicable by a court.
-/
def article11Paragraph5Applies
    (referendum : Article11ReferendumFallbackCase) : Bool :=
  (regionalFallbackExtent? referendum.regionalLaw).isSome

theorem article11Paragraph5_not_triggered_when_regional_law_applies
    (level : Article11ReferendumLevel) :
    article11Paragraph5Applies
      { level := level, regionalLaw := .lawApplicable } = false := by
  simp [article11Paragraph5Applies, regionalFallbackExtent?]

theorem article11Paragraph5_triggers_when_regional_law_absent
    (level : Article11ReferendumLevel) :
    article11Paragraph5Applies
      { level := level, regionalLaw := .lawAbsent } = true := by
  rfl

theorem article11Paragraph5_triggers_when_provisions_are_court_inapplicable
    (level : Article11ReferendumLevel) :
    article11Paragraph5Applies
      { level := level, regionalLaw := .provisionsInapplicableByCourt } = true := by
  rfl

theorem article11Paragraph5_absent_law_selects_full_regional_law_gap
    (level : Article11ReferendumLevel) :
    regionalFallbackExtent? .lawAbsent = some .entireRegionalLawMissing := by
  rfl

theorem article11Paragraph5_court_ruling_limits_fallback_to_inapplicable_provisions
    (level : Article11ReferendumLevel) :
    regionalFallbackExtent? .provisionsInapplicableByCourt =
      some .courtInapplicableProvisions := by
  rfl

def article11Paragraph5Commission : Article11Commission :=
  .correspondingReferendumCommission

theorem article11Paragraph5_uses_corresponding_referendum_commission :
    article11Paragraph5Commission = .correspondingReferendumCommission := by
  rfl

def article11Paragraph5FederalBases : List Article11FederalBasis :=
  [.federalLaw67, .otherFederalLawsForReferendumParticipation]

theorem article11Paragraph5_basis_includes_federal_law_67 :
    .federalLaw67 ∈ article11Paragraph5FederalBases := by
  simp [article11Paragraph5FederalBases]

theorem article11Paragraph5_basis_includes_other_federal_referendum_rights_laws :
    .otherFederalLawsForReferendumParticipation ∈ article11Paragraph5FederalBases := by
  simp [article11Paragraph5FederalBases]

def article11Paragraph5DecreeUse
    (existingLegalBasisSufficient : Bool) : PresidentialDecreeFallback :=
  if existingLegalBasisSufficient then
    .notNeeded
  else
    .onlyForUnregulatedPart

theorem article11Paragraph5_no_presidential_decree_when_existing_basis_sufficient :
    article11Paragraph5DecreeUse true = .notNeeded := by
  rfl

theorem article11Paragraph5_presidential_decree_only_for_unregulated_part_when_basis_insufficient :
    article11Paragraph5DecreeUse false = .onlyForUnregulatedPart := by
  rfl

end RFElectionLaw
