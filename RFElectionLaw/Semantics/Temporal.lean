import RFElectionLaw.Semantics.References

/-!
# Temporal legal validity

A provision version is valid on a half-open interval [from, until):
the start day is included and the end day is excluded. The day coordinate
is normalized; calendar parsing, timezone conversion, and working-day
calendars are inputs to this model, not inferred here.

A timeline must have non-overlapping versions for each stable provision ID.
The lookup still reports ambiguity instead of silently choosing a version
when a malformed timeline contains overlapping entries.
-/

namespace RFElectionLaw.Semantics.Temporal

open RFElectionLaw.Semantics.References

structure ValidityInterval where
  fromDay : Nat
  untilDayExclusive : Option Nat
  deriving BEq, DecidableEq, Repr

namespace ValidityInterval

def valid (interval : ValidityInterval) : Bool :=
  match interval.untilDayExclusive with
  | none => true
  | some endDay => decide (interval.fromDay < endDay)

def contains (interval : ValidityInterval) (day : Nat) : Bool :=
  decide (interval.fromDay ≤ day) &&
    match interval.untilDayExclusive with
    | none => true
    | some endDay => decide (day < endDay)

/-- Two half-open intervals overlap exactly when each starts before the other's end. -/
def overlaps (left right : ValidityInterval) : Bool :=
  let leftBeforeRightEnd :=
    match right.untilDayExclusive with
    | none => true
    | some endDay => decide (left.fromDay < endDay)
  let rightBeforeLeftEnd :=
    match left.untilDayExclusive with
    | none => true
    | some endDay => decide (right.fromDay < endDay)
  leftBeforeRightEnd && rightBeforeLeftEnd

end ValidityInterval

/-- One edition of one stable structural provision. -/
structure ProvisionVersion where
  provisionId : String
  versionId : String
  validity : ValidityInterval
  status : ProvisionStatus
  sourceUrl : String
  sourceSha256 : String
  quote : String
  deriving BEq, DecidableEq, Repr

def ProvisionVersion.metadataValid (version : ProvisionVersion) : Bool :=
  !version.provisionId.isEmpty &&
    !version.versionId.isEmpty &&
    !version.sourceUrl.isEmpty &&
    !version.sourceSha256.isEmpty

def versionIdsUnique : List ProvisionVersion → Bool
  | [] => true
  | version :: rest =>
      !(rest.any (fun other => other.versionId == version.versionId)) &&
        versionIdsUnique rest

def sameProvisionOverlaps (left right : ProvisionVersion) : Bool :=
  left.provisionId == right.provisionId &&
    left.validity.overlaps right.validity

def versionsNonOverlapping : List ProvisionVersion → Bool
  | [] => true
  | version :: rest =>
      !(rest.any (sameProvisionOverlaps version)) &&
        versionsNonOverlapping rest

/-- Structural timeline checks; SHA-256 contents are checked by the source validator. -/
def timelineWellFormed (timeline : List ProvisionVersion) : Bool :=
  timeline.all (fun version =>
      version.validity.valid && version.metadataValid) &&
    versionIdsUnique timeline &&
    versionsNonOverlapping timeline

def versionsAt (timeline : List ProvisionVersion)
    (provisionId : String) (day : Nat) : List ProvisionVersion :=
  timeline.filter fun version =>
    version.provisionId == provisionId && version.validity.contains day

inductive VersionLookup where
  | missing
  | unique (version : ProvisionVersion)
  | ambiguous (versions : List ProvisionVersion)
  deriving BEq, DecidableEq, Repr

/-- Never select an arbitrary version if a timeline overlaps. -/
def lookupAt (timeline : List ProvisionVersion)
    (provisionId : String) (day : Nat) : VersionLookup :=
  match versionsAt timeline provisionId day with
  | [] => .missing
  | [version] => .unique version
  | versions => .ambiguous versions

inductive TimedReferenceResolution where
  | missingSource
  | ambiguousSource (versions : List ProvisionVersion)
  | sourceNotInForce (status : ProvisionStatus)
  | missingTarget
  | ambiguousTarget (versions : List ProvisionVersion)
  | targetNotInForce (status : ProvisionStatus)
  | resolved (source target : ProvisionVersion)
  deriving BEq, DecidableEq, Repr

/-- Resolve both ends against the provision versions in force on the event day. -/
def resolveReferenceAt (timeline : List ProvisionVersion)
    (reference : CrossReference) (day : Nat) : TimedReferenceResolution :=
  match lookupAt timeline reference.sourceId day with
  | .missing => .missingSource
  | .ambiguous versions => .ambiguousSource versions
  | .unique source =>
      match source.status with
      | .repealed => .sourceNotInForce .repealed
      | .excluded => .sourceNotInForce .excluded
      | .active =>
          match lookupAt timeline reference.targetId day with
          | .missing => .missingTarget
          | .ambiguous versions => .ambiguousTarget versions
          | .unique target =>
              match target.status with
              | .active => .resolved source target
              | .repealed => .targetNotInForce .repealed
              | .excluded => .targetNotInForce .excluded

end RFElectionLaw.Semantics.Temporal
