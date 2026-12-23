import RFElectionLaw.Semantics.Temporal

/-!
Finite temporal examples. Day numbers are normalized coordinates and all
URLs, hashes, provision IDs, and quotations below are synthetic test data.
-/

namespace RFElectionLaw.Semantics.TemporalExamples

open RFElectionLaw.Semantics.References
open RFElectionLaw.Semantics.Temporal

def sourceV1 : ProvisionVersion :=
  {
    provisionId := "law-a:article-1"
    versionId := "law-a:article-1@v1"
    validity := ⟨0, some 10⟩
    status := .active
    sourceUrl := "https://example.test/law-a-v1"
    sourceSha256 := "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
    quote := "Первая редакция исходного положения."
  }

def sourceV2 : ProvisionVersion :=
  {
    provisionId := "law-a:article-1"
    versionId := "law-a:article-1@v2"
    validity := ⟨10, none⟩
    status := .active
    sourceUrl := "https://example.test/law-a-v2"
    sourceSha256 := "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
    quote := "Вторая редакция исходного положения."
  }

def targetV1 : ProvisionVersion :=
  {
    provisionId := "law-b:article-2"
    versionId := "law-b:article-2@v1"
    validity := ⟨0, some 20⟩
    status := .active
    sourceUrl := "https://example.test/law-b-v1"
    sourceSha256 := "cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"
    quote := "Действующее целевое положение."
  }

def targetRepealed : ProvisionVersion :=
  {
    provisionId := "law-b:article-2"
    versionId := "law-b:article-2@repealed"
    validity := ⟨20, none⟩
    status := .repealed
    sourceUrl := "https://example.test/law-b-repeal"
    sourceSha256 := "dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd"
    quote := "Положение утратило силу."
  }

def timeline : List ProvisionVersion :=
  [sourceV1, sourceV2, targetV1, targetRepealed]

def reference : CrossReference :=
  {
    sourceId := "law-a:article-1"
    targetId := "law-b:article-2"
    kind := .internal
    quote := "в соответствии со статьёй 2"
  }

theorem timeline_is_well_formed :
    timelineWellFormed timeline = true := by
  decide

theorem first_edition_applies_before_amendment :
    lookupAt timeline "law-a:article-1" 9 = .unique sourceV1 := by
  decide

theorem second_edition_applies_on_amendment_day :
    lookupAt timeline "law-a:article-1" 10 = .unique sourceV2 := by
  decide

theorem reference_uses_first_edition_before_amendment :
    resolveReferenceAt timeline reference 9 =
      .resolved sourceV1 targetV1 := by
  decide

theorem reference_resolves_before_target_repeal :
    resolveReferenceAt timeline reference 19 =
      .resolved sourceV2 targetV1 := by
  decide

theorem reference_target_is_repealed_on_repeal_day :
    resolveReferenceAt timeline reference 20 =
      .targetNotInForce .repealed := by
  decide

def overlappingTimeline : List ProvisionVersion :=
  [sourceV1, { sourceV2 with
    versionId := "law-a:article-1@overlap"
    validity := ⟨5, none⟩
  }]

theorem overlapping_versions_are_not_well_formed :
    timelineWellFormed overlappingTimeline = false := by
  decide

theorem lookup_reports_overlapping_versions :
    lookupAt overlappingTimeline "law-a:article-1" 7 =
      .ambiguous [
        sourceV1,
        { sourceV2 with
          versionId := "law-a:article-1@overlap"
          validity := ⟨5, none⟩
        }
      ] := by
  decide

theorem interval_end_is_exclusive :
    ValidityInterval.contains ⟨0, some 10⟩ 10 = false := by
  decide

end RFElectionLaw.Semantics.TemporalExamples
