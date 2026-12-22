/-!
Provisional formalization of paragraphs 1 and 2 of Article 11 of Federal Law
No. 67-FZ.

Source under analysis: the user-provided 67-FZ export recorded in
data/source_intake.json, original-file SHA-256
47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba.

The supplied export was received over unencrypted HTTP. The digest identifies
the supplied bytes but does not authenticate the portal origin. The original
file is not yet committed as an archive artifact, so this module is provisional
and does not advance data/coverage.json.
-/

namespace RFElectionLaw

/--
Source categories enumerated by Article 11(1) and Article 11(2).
Election-specific and referendum-specific regulatory acts remain distinct.
-/
inductive Article11SourceCategory where
  | constitutionOfRussianFederation
  | federalLaw67
  | otherFederalLaws
  | constitutionOrCharterOfSubject
  | lawsOfSubjects
  | otherElectionRegulations
  | federalConstitutionalLawOnFederalReferendum
  | otherReferendumRegulations
  deriving DecidableEq, BEq, Repr

/--
Article 11(1): source categories comprising the legislation of the Russian
Federation on elections.
-/
def article11Paragraph1ElectionSourceCategories : List Article11SourceCategory :=
  [ .constitutionOfRussianFederation
  , .federalLaw67
  , .otherFederalLaws
  , .constitutionOrCharterOfSubject
  , .lawsOfSubjects
  , .otherElectionRegulations
  ]

/--
Article 11(2): source categories comprising the legislation of the Russian
Federation on referendums.
-/
def article11Paragraph2ReferendumSourceCategories : List Article11SourceCategory :=
  [ .constitutionOfRussianFederation
  , .federalConstitutionalLawOnFederalReferendum
  , .federalLaw67
  , .otherFederalLaws
  , .constitutionOrCharterOfSubject
  , .lawsOfSubjects
  , .otherReferendumRegulations
  ]

/-- Source categories shared by the two lists in Article 11(1) and (2). -/
def article11SharedSourceCategories : List Article11SourceCategory :=
  [ .constitutionOfRussianFederation
  , .federalLaw67
  , .otherFederalLaws
  , .constitutionOrCharterOfSubject
  , .lawsOfSubjects
  ]

theorem article11_shared_source_categories_are_in_both_lists :
    article11SharedSourceCategories.all
      (fun source =>
        article11Paragraph1ElectionSourceCategories.contains source &&
        article11Paragraph2ReferendumSourceCategories.contains source) = true := by
  decide

theorem article11Paragraph1_includes_all_election_source_categories :
    .constitutionOfRussianFederation ∈ article11Paragraph1ElectionSourceCategories ∧
    .federalLaw67 ∈ article11Paragraph1ElectionSourceCategories ∧
    .otherFederalLaws ∈ article11Paragraph1ElectionSourceCategories ∧
    .constitutionOrCharterOfSubject ∈ article11Paragraph1ElectionSourceCategories ∧
    .lawsOfSubjects ∈ article11Paragraph1ElectionSourceCategories ∧
    .otherElectionRegulations ∈ article11Paragraph1ElectionSourceCategories := by
  decide

theorem article11Paragraph2_includes_all_referendum_source_categories :
    .constitutionOfRussianFederation ∈ article11Paragraph2ReferendumSourceCategories ∧
    .federalConstitutionalLawOnFederalReferendum ∈ article11Paragraph2ReferendumSourceCategories ∧
    .federalLaw67 ∈ article11Paragraph2ReferendumSourceCategories ∧
    .otherFederalLaws ∈ article11Paragraph2ReferendumSourceCategories ∧
    .constitutionOrCharterOfSubject ∈ article11Paragraph2ReferendumSourceCategories ∧
    .lawsOfSubjects ∈ article11Paragraph2ReferendumSourceCategories ∧
    .otherReferendumRegulations ∈ article11Paragraph2ReferendumSourceCategories := by
  decide

theorem article11Paragraph1_excludes_referendum_specific_categories :
    .federalConstitutionalLawOnFederalReferendum ∉ article11Paragraph1ElectionSourceCategories ∧
    .otherReferendumRegulations ∉ article11Paragraph1ElectionSourceCategories := by
  decide

theorem article11Paragraph2_excludes_election_specific_regulations :
    .otherElectionRegulations ∉ article11Paragraph2ReferendumSourceCategories := by
  decide

theorem article11Paragraph1_has_six_source_categories :
    article11Paragraph1ElectionSourceCategories.length = 6 := by
  rfl

theorem article11Paragraph2_has_seven_source_categories :
    article11Paragraph2ReferendumSourceCategories.length = 7 := by
  rfl

end RFElectionLaw
