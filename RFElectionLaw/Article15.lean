import RFElectionLaw.Article14

namespace RFElectionLaw

/-- Paragraph 1: the appointment and conduct of a referendum are mandatory
when both the applicable initiative procedure and its deadlines have been
complied with. The applicable instruments depend on referendum level. -/
structure Article15Paragraph1Facts where
  initiativeProcedureComplied : Bool
  initiativeDeadlinesComplied : Bool
  deriving Repr

def article15Paragraph1MustAppoint
    (facts : Article15Paragraph1Facts) : Bool :=
  facts.initiativeProcedureComplied &&
    facts.initiativeDeadlinesComplied

theorem article15Paragraph1_requires_procedure_compliance
    (facts : Article15Paragraph1Facts)
    (hProcedure : facts.initiativeProcedureComplied = false) :
    article15Paragraph1MustAppoint facts = false := by
  simp [article15Paragraph1MustAppoint, hProcedure]

theorem article15Paragraph1_requires_deadline_compliance
    (facts : Article15Paragraph1Facts)
    (hDeadlines : facts.initiativeDeadlinesComplied = false) :
    article15Paragraph1MustAppoint facts = false := by
  simp [article15Paragraph1MustAppoint, hDeadlines]

theorem article15Paragraph1_mandates_appointment_when_both_conditions_hold
    (facts : Article15Paragraph1Facts)
    (hProcedure : facts.initiativeProcedureComplied = true)
    (hDeadlines : facts.initiativeDeadlinesComplied = true) :
    article15Paragraph1MustAppoint facts = true := by
  simp [article15Paragraph1MustAppoint, hProcedure, hDeadlines]

/-- Paragraph 2: a decision by a public authority on the substance of a
referendum-eligible question does not by itself exclude holding a referendum. -/
def article15Paragraph2MeritsDecisionBarsReferendum
    (_ : Bool) : Bool :=
  false

theorem article15Paragraph2_prior_merits_decision_is_not_a_bar
    (publicAuthorityMadeMeritsDecision : Bool) :
    article15Paragraph2MeritsDecisionBarsReferendum
      publicAuthorityMadeMeritsDecision = false := by
  rfl

/-- Paragraph 3 delegates federal referendum appointment to the Constitution
of the Russian Federation and the federal constitutional law. This module
checks compliance with those sources without duplicating their procedures. -/
structure Article15Paragraph3Facts where
  constitutionAndFederalConstitutionalLawComplied : Bool
  deriving Repr

def article15Paragraph3AppointmentComplies
    (facts : Article15Paragraph3Facts) : Bool :=
  facts.constitutionAndFederalConstitutionalLawComplied

theorem article15Paragraph3_requires_constitutional_and_federal_constitutional_law_compliance
    (facts : Article15Paragraph3Facts)
    (hNotCompliant :
      facts.constitutionAndFederalConstitutionalLawComplied = false) :
    article15Paragraph3AppointmentComplies facts = false := by
  simp [article15Paragraph3AppointmentComplies, hNotCompliant]

/-- Paragraph 4: a subject-level referendum is appointed by the subject's
legislative body in accordance with the enumerated federal and regional sources. -/
structure Article15Paragraph4Facts where
  appointedBySubjectLegislativeBody : Bool
  compliesWithThisFederalLaw : Bool
  compliesWithOtherFederalLaw : Bool
  compliesWithSubjectConstitutionOrCharter : Bool
  compliesWithSubjectLaw : Bool
  deriving Repr

def article15Paragraph4AppointmentComplies
    (facts : Article15Paragraph4Facts) : Bool :=
  facts.appointedBySubjectLegislativeBody &&
    facts.compliesWithThisFederalLaw &&
    facts.compliesWithOtherFederalLaw &&
    facts.compliesWithSubjectConstitutionOrCharter &&
    facts.compliesWithSubjectLaw

theorem article15Paragraph4_requires_subject_legislative_body
    (facts : Article15Paragraph4Facts)
    (hWrongBody : facts.appointedBySubjectLegislativeBody = false) :
    article15Paragraph4AppointmentComplies facts = false := by
  simp [article15Paragraph4AppointmentComplies, hWrongBody]

theorem article15Paragraph4_requires_all_enumerated_sources
    (facts : Article15Paragraph4Facts)
    (h67 : facts.compliesWithThisFederalLaw = true)
    (hFederal : facts.compliesWithOtherFederalLaw = true)
    (hCharter : facts.compliesWithSubjectConstitutionOrCharter = true)
    (hSubject : facts.compliesWithSubjectLaw = true)
    (hBody : facts.appointedBySubjectLegislativeBody = true) :
    article15Paragraph4AppointmentComplies facts = true := by
  simp [article15Paragraph4AppointmentComplies, h67, hFederal,
    hCharter, hSubject, hBody]

/-- Authorities named in paragraph 5 for appointment of a local referendum. -/
inductive Article15LocalAppointmentAuthority where
  | municipalRepresentativeBody
  | court
  | other
  deriving DecidableEq, Repr

/-- Paragraph 5: a representative municipal body appoints the local referendum.
A court is the statutory fallback if the body is absent or has not decided
within the prescribed period. -/
structure Article15Paragraph5Facts where
  authority : Article15LocalAppointmentAuthority
  representativeBodyExists : Bool
  representativeBodyFailedToDecideWithinDeadline : Bool
  compliesWithThisFederalLaw : Bool
  compliesWithSubjectConstitutionOrCharter : Bool
  compliesWithSubjectLaw : Bool
  compliesWithMunicipalCharter : Bool
  deriving Repr

def article15Paragraph5AuthorityAllowed
    (facts : Article15Paragraph5Facts) : Bool :=
  match facts.authority with
  | .municipalRepresentativeBody => facts.representativeBodyExists
  | .court =>
      !facts.representativeBodyExists ||
        facts.representativeBodyFailedToDecideWithinDeadline
  | .other => false

def article15Paragraph5AppointmentComplies
    (facts : Article15Paragraph5Facts) : Bool :=
  article15Paragraph5AuthorityAllowed facts &&
    facts.compliesWithThisFederalLaw &&
    facts.compliesWithSubjectConstitutionOrCharter &&
    facts.compliesWithSubjectLaw &&
    facts.compliesWithMunicipalCharter

theorem article15Paragraph5_court_is_fallback_when_representative_body_absent
    (facts : Article15Paragraph5Facts)
    (hAuthority : facts.authority = .court)
    (hAbsent : facts.representativeBodyExists = false) :
    article15Paragraph5AuthorityAllowed facts = true := by
  simp [article15Paragraph5AuthorityAllowed, hAuthority, hAbsent]

theorem article15Paragraph5_court_is_fallback_after_failure_to_decide
    (facts : Article15Paragraph5Facts)
    (hAuthority : facts.authority = .court)
    (hExists : facts.representativeBodyExists = true)
    (hFailed : facts.representativeBodyFailedToDecideWithinDeadline = true) :
    article15Paragraph5AuthorityAllowed facts = true := by
  simp [article15Paragraph5AuthorityAllowed, hAuthority, hExists, hFailed]

theorem article15Paragraph5_rejects_court_without_fallback_condition
    (facts : Article15Paragraph5Facts)
    (hAuthority : facts.authority = .court)
    (hExists : facts.representativeBodyExists = true)
    (hNotFailed : facts.representativeBodyFailedToDecideWithinDeadline = false) :
    article15Paragraph5AuthorityAllowed facts = false := by
  simp [article15Paragraph5AuthorityAllowed, hAuthority, hExists, hNotFailed]

theorem article15Paragraph5_rejects_unnamed_authority
    (facts : Article15Paragraph5Facts)
    (hAuthority : facts.authority = .other) :
    article15Paragraph5AuthorityAllowed facts = false := by
  simp [article15Paragraph5AuthorityAllowed, hAuthority]

theorem article15Paragraph5_requires_municipal_charter_compliance
    (facts : Article15Paragraph5Facts)
    (hCharter : facts.compliesWithMunicipalCharter = false) :
    article15Paragraph5AppointmentComplies facts = false := by
  simp [article15Paragraph5AppointmentComplies, hCharter]

/-- Paragraph 6 distinguishes voting-day eligibility from the publication
lead-time required for the appointment decision. Calendar classification
(weekday, pre-holiday, holiday, and working-Sunday status) is supplied as
explicit legal facts. -/
structure Article15Paragraph6Facts where
  level : ReferendumLevel
  isSunday : Bool
  isPreHoliday : Bool
  isNonWorkingHoliday : Bool
  isDayAfterNonWorkingHoliday : Bool
  sundayDeclaredWorkingDay : Bool
  officialPublicationLeadDays : Nat
  deriving Repr

def article15Paragraph6VotingDayAllowed
    (facts : Article15Paragraph6Facts) : Bool :=
  facts.isSunday &&
    !facts.isPreHoliday &&
    !facts.isNonWorkingHoliday &&
    !facts.isDayAfterNonWorkingHoliday &&
    !facts.sundayDeclaredWorkingDay

def article15Paragraph6PublicationLeadTimeAllowed
    (facts : Article15Paragraph6Facts) : Bool :=
  match facts.level with
  | .federal | .subject => 60 <= facts.officialPublicationLeadDays
  | .local => 45 <= facts.officialPublicationLeadDays

def article15Paragraph6AppointmentComplies
    (facts : Article15Paragraph6Facts) : Bool :=
  article15Paragraph6VotingDayAllowed facts &&
    article15Paragraph6PublicationLeadTimeAllowed facts

theorem article15Paragraph6_requires_sunday
    (facts : Article15Paragraph6Facts)
    (hNotSunday : facts.isSunday = false) :
    article15Paragraph6VotingDayAllowed facts = false := by
  simp [article15Paragraph6VotingDayAllowed, hNotSunday]

theorem article15Paragraph6_excludes_preholiday
    (facts : Article15Paragraph6Facts)
    (hPreHoliday : facts.isPreHoliday = true) :
    article15Paragraph6VotingDayAllowed facts = false := by
  simp [article15Paragraph6VotingDayAllowed, hPreHoliday]

theorem article15Paragraph6_excludes_working_sunday
    (facts : Article15Paragraph6Facts)
    (hWorking : facts.sundayDeclaredWorkingDay = true) :
    article15Paragraph6VotingDayAllowed facts = false := by
  simp [article15Paragraph6VotingDayAllowed, hWorking]

theorem article15Paragraph6_requires_sixty_days_for_federal_and_subject
    (facts : Article15Paragraph6Facts)
    (hLevel : facts.level = .federal ∨ facts.level = .subject)
    (hTooLate : facts.officialPublicationLeadDays < 60) :
    article15Paragraph6PublicationLeadTimeAllowed facts = false := by
  rcases hLevel with hFederal | hSubject
  · simp [article15Paragraph6PublicationLeadTimeAllowed, hFederal,
      Nat.not_le_of_gt hTooLate]
  · simp [article15Paragraph6PublicationLeadTimeAllowed, hSubject,
      Nat.not_le_of_gt hTooLate]

theorem article15Paragraph6_requires_forty_five_days_for_local
    (facts : Article15Paragraph6Facts)
    (hLocal : facts.level = .local)
    (hTooLate : facts.officialPublicationLeadDays < 45) :
    article15Paragraph6PublicationLeadTimeAllowed facts = false := by
  simp [article15Paragraph6PublicationLeadTimeAllowed, hLocal,
    Nat.not_le_of_gt hTooLate]

theorem article15Paragraph6_accepts_local_publication_at_forty_five_days
    (facts : Article15Paragraph6Facts)
    (hLocal : facts.level = .local)
    (hLead : facts.officialPublicationLeadDays = 45) :
    article15Paragraph6PublicationLeadTimeAllowed facts = true := by
  simp [article15Paragraph6PublicationLeadTimeAllowed, hLocal, hLead]

/-- Statutory purposes for which paragraph 7 permits postponement. -/
inductive Article15PostponementPurpose where
  | coincideWithAppointedElection
  | coincideWithAnotherAppointedReferendum
  | other
  deriving DecidableEq, Repr

/-- Paragraph 7: an authorized body may postpone a subject or local referendum
only under a subject law or municipal charter, at least 25 days before the
scheduled vote, by a later date no more than 90 days away, to coincide with
an appointed election or another appointed referendum. -/
structure Article15Paragraph7Facts where
  level : ReferendumLevel
  legalInstrumentAllowsPostponement : Bool
  bodyAuthorizedToPostpone : Bool
  decisionLeadDays : Nat
  postponementDelayDays : Nat
  purpose : Article15PostponementPurpose
  deriving Repr

def article15Paragraph7MayPostpone
    (facts : Article15Paragraph7Facts) : Bool :=
  match facts.level with
  | .federal => false
  | .subject | .local =>
      facts.legalInstrumentAllowsPostponement &&
        facts.bodyAuthorizedToPostpone &&
        25 <= facts.decisionLeadDays &&
        1 <= facts.postponementDelayDays &&
        facts.postponementDelayDays <= 90 &&
        facts.purpose != .other

theorem article15Paragraph7_does_not_apply_to_federal_referendum
    (facts : Article15Paragraph7Facts)
    (hFederal : facts.level = .federal) :
    article15Paragraph7MayPostpone facts = false := by
  simp [article15Paragraph7MayPostpone, hFederal]

theorem article15Paragraph7_requires_twenty_five_days_notice
    (facts : Article15Paragraph7Facts)
    (hSubject : facts.level = .subject)
    (hTooLate : facts.decisionLeadDays < 25) :
    article15Paragraph7MayPostpone facts = false := by
  simp [article15Paragraph7MayPostpone, hSubject,
    Nat.not_le_of_gt hTooLate]

theorem article15Paragraph7_delay_cannot_exceed_ninety_days
    (facts : Article15Paragraph7Facts)
    (hSubject : facts.level = .subject)
    (hTooLong : 90 < facts.postponementDelayDays) :
    article15Paragraph7MayPostpone facts = false := by
  simp [article15Paragraph7MayPostpone, hSubject,
    Nat.not_le_of_gt hTooLong]

theorem article15Paragraph7_requires_later_date
    (facts : Article15Paragraph7Facts)
    (hSubject : facts.level = .subject)
    (hSameOrEarlier : facts.postponementDelayDays = 0) :
    article15Paragraph7MayPostpone facts = false := by
  simp [article15Paragraph7MayPostpone, hSubject, hSameOrEarlier]

theorem article15Paragraph7_requires_election_or_another_referendum
    (facts : Article15Paragraph7Facts)
    (hSubject : facts.level = .subject)
    (hOther : facts.purpose = .other) :
    article15Paragraph7MayPostpone facts = false := by
  simp [article15Paragraph7MayPostpone, hSubject, hOther]

theorem article15Paragraph7_accepts_postponement_within_statutory_window
    (facts : Article15Paragraph7Facts)
    (hLevel : facts.level = .subject ∨ facts.level = .local)
    (hInstrument : facts.legalInstrumentAllowsPostponement = true)
    (hAuthorized : facts.bodyAuthorizedToPostpone = true)
    (hNotice : 25 <= facts.decisionLeadDays)
    (hLater : 1 <= facts.postponementDelayDays)
    (hLimit : facts.postponementDelayDays <= 90)
    (hPurpose :
      facts.purpose = .coincideWithAppointedElection ∨
        facts.purpose = .coincideWithAnotherAppointedReferendum) :
    article15Paragraph7MayPostpone facts = true := by  rcases hLevel with hSubject | hLocal
  · rcases hPurpose with hElection | hReferendum
    · simp [article15Paragraph7MayPostpone, hSubject, hInstrument,
        hAuthorized, hNotice, hLater, hLimit, hElection]
    · simp [article15Paragraph7MayPostpone, hSubject, hInstrument,
        hAuthorized, hNotice, hLater, hLimit, hReferendum]
  · rcases hPurpose with hElection | hReferendum
    · simp [article15Paragraph7MayPostpone, hLocal, hInstrument,
        hAuthorized, hNotice, hLater, hLimit, hElection]
    · simp [article15Paragraph7MayPostpone, hLocal, hInstrument,
        hAuthorized, hNotice, hLater, hLimit, hReferendum]

/-- Decisions whose publication is regulated by paragraph 8. -/
inductive Article15DecisionKind where
  | appointment
  | postponement
  deriving DecidableEq, Repr

/-- Paragraph 8: the appointment decision and a postponement decision under
paragraph 7 must each be officially published within five days after adoption. -/
structure Article15Paragraph8Facts where
  decisionKind : Article15DecisionKind
  officiallyPublished : Bool
  daysAfterAdoption : Nat
  deriving Repr

def article15Paragraph8PublicationComplies
    (facts : Article15Paragraph8Facts) : Bool :=
  facts.officiallyPublished && facts.daysAfterAdoption <= 5

theorem article15Paragraph8_requires_official_publication
    (facts : Article15Paragraph8Facts)
    (hNotPublished : facts.officiallyPublished = false) :
    article15Paragraph8PublicationComplies facts = false := by
  simp [article15Paragraph8PublicationComplies, hNotPublished]

theorem article15Paragraph8_rejects_publication_after_five_days
    (facts : Article15Paragraph8Facts)
    (hLate : 5 < facts.daysAfterAdoption) :
    article15Paragraph8PublicationComplies facts = false := by
  simp [article15Paragraph8PublicationComplies,
    Nat.not_le_of_gt hLate]

theorem article15Paragraph8_accepts_publication_on_fifth_day
    (facts : Article15Paragraph8Facts)
    (hPublished : facts.officiallyPublished = true)
    (hFifthDay : facts.daysAfterAdoption = 5) :
    article15Paragraph8PublicationComplies facts = true := by
  simp [article15Paragraph8PublicationComplies, hPublished, hFifthDay]

end RFElectionLaw
