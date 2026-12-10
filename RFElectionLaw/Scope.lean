/-!
A formal vocabulary for the source classes enumerated by Article 11 of
Federal Law No. 67-FZ. This is a classification of source types, not an
exhaustive list of individual legal instruments.
-/

namespace RFElectionLaw

inductive LegalSourceClass where
  | constitution
  | federalConstitutionalLaw
  | federalLaw
  | regionalConstitutionOrCharter
  | regionalLaw
  | otherElectionNormativeAct
  | otherReferendumNormativeAct
  deriving DecidableEq, Repr

def electionSourceClasses : List LegalSourceClass :=
  [ .constitution
  , .federalLaw
  , .regionalConstitutionOrCharter
  , .regionalLaw
  , .otherElectionNormativeAct
  ]

def referendumSourceClasses : List LegalSourceClass :=
  [ .constitution
  , .federalConstitutionalLaw
  , .federalLaw
  , .regionalConstitutionOrCharter
  , .regionalLaw
  , .otherReferendumNormativeAct
  ]

theorem election_sources_exclude_referendum_fkz :
    LegalSourceClass.federalConstitutionalLaw ∉ electionSourceClasses := by
  decide

theorem referendum_sources_include_referendum_fkz :
    LegalSourceClass.federalConstitutionalLaw ∈ referendumSourceClasses := by
  decide

theorem referendum_source_classes_are_more_specific :
    referendumSourceClasses.length = electionSourceClasses.length + 1 := by
  rfl

end RFElectionLaw
