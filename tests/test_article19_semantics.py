import csv
import io
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article19SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Article19Semantics", root)

    def test_all_seventeen_provisions_have_stable_semantic_addresses(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        provision_ids = (
            "article-19/paragraph-1",
            "article-19/paragraph-2",
            "article-19/paragraph-2.1",
            "article-19/paragraph-2.1.a",
            "article-19/paragraph-2.1.b",
            "article-19/paragraph-2.1.c",
            "article-19/paragraph-2.1.d",
            "article-19/paragraph-2.1.e",
            "article-19/paragraph-2.2",
            "article-19/paragraph-2.3",
            "article-19/paragraph-2.4",
            "article-19/paragraph-3",
            "article-19/paragraph-4",
            "article-19/paragraph-5",
            "article-19/paragraph-5.1",
            "article-19/paragraph-6",
            "article-19/paragraph-7",
        )
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn(
            "article19_semantic_inventory_matches_structural_coverage", source
        )

    def test_each_norm_has_a_clause_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        declarations = (
            "article19Paragraph1Assessment",
            "article19Paragraph2Assessment",
            "article19Paragraph2AssessmentWithParagraph24",
            "article19Paragraph2_1Assessment",
            "article19Paragraph2_1aAssessment",
            "article19Paragraph2_1bAssessment",
            "article19Paragraph2_1cAssessment",
            "article19Paragraph2_1dAssessment",
            "article19Paragraph2_1dAssessmentWithParagraph24",
            "article19Paragraph2_1AssessmentWithParagraph24",
            "article19Paragraph2_1eAssessment",
            "article19Paragraph2_2Assessment",
            "article19Paragraph2_3Assessment",
            "article19Paragraph2_3AssessmentWithParagraph24",
            "article19Paragraph2_4Assessment",
            "article19Paragraph3Assessment",
            "article19Paragraph4Assessment",
            "article19Paragraph5Assessment",
            "article19Paragraph5_1Assessment",
            "article19Paragraph6VotingAssessment",
            "article19Paragraph6UnitFormationAssessment",
            "article19Paragraph6Assessment",
            "article19Paragraph7Assessment",
            "paragraph23TerritoryQualified",
            "article19TransitionAssessment",
        )
        for declaration in declarations:
            with self.subTest(declaration=declaration):
                self.assertIn(f"def {declaration}", source)

    def test_every_provision_has_a_force_and_source_anchor(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        self.assertIn("def provisionForces", source)
        self.assertIn("def provisionQuoteAnchor", source)
        self.assertIn("every_article19_provision_has_a_legal_force", source)
        self.assertIn("every_article19_provision_has_a_source_anchor", source)

    def test_article19_p5_unknown_timing_is_not_overstated(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        p5_start = source.index("structure Paragraph5Case where")
        p5_end = source.index("def paragraph5TimingAssessment", p5_start)
        self.assertIn("daysBeforeFirstVotingDay : Option Nat", source[p5_start:p5_end])
        for theorem in (
            "article19_p5_unknown_exception_with_impossible_deadline_is_violated",
            "article19_p5_unknown_exception_with_failed_agreement_and_short_deadline_is_violated",
            "article19_p5_unknown_exception_with_short_deadline_and_agreement_is_unresolved",
            "article19_p5_unknown_exception_with_thirty_days_and_agreement_is_satisfied",
            "article19_p5_unknown_exception_with_thirty_days_without_agreement_is_unresolved",
            "article19_p5_unknown_days_before_voting_with_confirmed_exception_is_unresolved",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_article19_p5_rule_record_matches_csv_and_exposes_timing_inputs(self):
        rules = [
            json.loads(line)
            for line in (ROOT / "results" / "article19-rules.jsonl").read_text(
                encoding="utf-8"
            ).splitlines()
            if line.strip()
        ]
        rule = next(
            item for item in rules
            if item["provision_id"] == "article-19/paragraph-5"
        )
        formal = rule["formal_rule"]
        self.assertIn("daysBeforeFirstVotingDay", formal["inputs"])
        self.assertIn("exceptionalCase", formal["inputs"])
        self.assertIn("higherCommissionAgreement", formal["inputs"])
        csv_text = (ROOT / "results" / "article19-rules.csv").read_text(
            encoding="utf-8-sig"
        )
        csv_rows = list(csv.DictReader(csv_text.splitlines()))
        csv_rule = next(
            row for row in csv_rows
            if row["provision_id"] == "article-19/paragraph-5"
        )
        self.assertEqual(json.loads(csv_rule["formal_rule"]), formal)
        expected = io.StringIO(newline="")
        writer = csv.DictWriter(
            expected,
            fieldnames=list(csv_rows[0]),
            lineterminator="\r\n",
        )
        writer.writerow(csv_rule)
        actual_line = next(
            line for line in csv_text.splitlines()
            if line.startswith("fz-67-2002-art19-p5,")
        )
        self.assertEqual(actual_line, expected.getvalue().rstrip("\r\n"))

    def test_article19_p3_unknown_overseas_evidence_is_not_collapsed(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        p3_start = source.index("structure Paragraph3Case where")
        p3_end = source.index("def paragraph3AuthorityAllowed", p3_start)
        case_fields = source[p3_start:p3_end]
        self.assertIn("outsideRussianFederation : Option Bool", case_fields)
        self.assertIn("registeredEligibleParticipantsOnPrecinct : Option Nat", case_fields)
        self.assertIn("| unknown", source[source.index("inductive OverseasFormationAuthority"):p3_start])
        for theorem in (
            "article19_p3_domestic_territory_is_not_applicable",
            "article19_p3_unknown_territory_is_unresolved",
            "article19_p3_non_russian_citizens_are_not_applicable",
            "article19_p3_unknown_citizenship_is_unresolved",
            "article19_p3_unknown_authority_is_unresolved",
            "article19_p3_other_authority_is_not_permitted",
            "article19_p3_unknown_population_without_waiver_is_unresolved",
            "article19_p3_unknown_population_with_waiver_is_allowed",
            "article19_p3_at_population_limit_needs_no_waiver",
            "article19_p3_above_population_limit_without_waiver_is_violated",
            "article19_p3_above_population_limit_with_waiver_is_allowed",
            "article19_p3_unknown_population_waiver_is_unresolved",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_article19_p3_rule_record_matches_csv_and_exposes_evidence_inputs(self):
        rules = [
            json.loads(line)
            for line in (ROOT / "results" / "article19-rules.jsonl").read_text(
                encoding="utf-8"
            ).splitlines()
            if line.strip()
        ]
        rule = next(
            item for item in rules
            if item["provision_id"] == "article-19/paragraph-3"
        )
        formal = rule["formal_rule"]
        for name in (
            "outsideRussianFederation",
            "personsAreRussianCitizens",
            "authority",
            "authorityActsInCountryOfStay",
            "formedWithinFederalLawPeriod",
            "registeredEligibleParticipantsOnPrecinct",
            "paragraph2PopulationLimitDisapplied",
        ):
            self.assertIn(name, formal["inputs"])
        csv_text = (ROOT / "results" / "article19-rules.csv").read_text(
            encoding="utf-8-sig"
        )
        csv_rows = list(csv.DictReader(csv_text.splitlines()))
        csv_rule = next(
            row for row in csv_rows
            if row["provision_id"] == "article-19/paragraph-3"
        )
        self.assertEqual(json.loads(csv_rule["formal_rule"]), formal)
        expected = io.StringIO(newline="")
        writer = csv.DictWriter(
            expected,
            fieldnames=list(csv_rows[0]),
            lineterminator="\r\n",
        )
        writer.writerow(csv_rule)
        actual_line = next(
            line for line in csv_text.splitlines()
            if line.startswith("fz-67-2002-art19-p3,")
        )
        self.assertEqual(actual_line, expected.getvalue().rstrip("\r\n"))

    def test_article19_p2_and_p24_unknown_population_and_location_are_preserved(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        p2_start = source.index("structure Paragraph2Case where")
        p2_end = source.index("def paragraph2AuthorityAllowed", p2_start)
        p2_fields = source[p2_start:p2_end]
        self.assertIn("territory : Option FormationTerritory", p2_fields)
        self.assertIn("authority : Option FormationAuthority", p2_fields)
        self.assertIn("registeredEligibleParticipantsOnPrecinct : Option Nat", p2_fields)
        p24_start = source.index("structure Paragraph24Case where")
        p24_end = source.index("def paragraph24LocationQualified", p24_start)
        p24_fields = source[p24_start:p24_end]
        self.assertIn("location : Option Paragraph24Location", p24_fields)
        self.assertIn("territory : Option FormationTerritory", p24_fields)
        self.assertIn("electorsInUrbanDistrict : Option Nat", p24_fields)
        self.assertIn("eligibleParticipantsOnPrecinct : Option Nat", p24_fields)
        for theorem in (
            "article19_p2_unknown_population_is_unresolved",
            "article19_p2_unknown_population_with_confirmed_exception_is_allowed",
            "article19_p2_unknown_population_leaves_assessment_unresolved",
            "article19_p2_unknown_territory_is_unresolved",
            "article19_p2_unknown_authority_is_unresolved",
            "article19_p2_known_wrong_authority_is_not_permitted",
            "article19_p2_composition_with_unknown_population_is_unresolved",
            "article19_p24_unknown_eligible_population_is_unresolved",
            "article19_p24_exactly_three_thousand_is_not_applicable",
            "article19_p24_unknown_location_is_unresolved",
            "article19_p24_unknown_territory_is_unresolved",
            "article19_p24_unknown_urban_district_elector_count_is_unresolved",
            "article19_p24_unknown_location_makes_assessment_unresolved",
            "article19_p24_empty_precinct_identifier_is_unresolved",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_article19_p2_and_p24_rule_records_match_csv_inputs(self):
        rules = [
            json.loads(line)
            for line in (ROOT / "results" / "article19-rules.jsonl").read_text(
                encoding="utf-8"
            ).splitlines()
            if line.strip()
        ]
        csv_text = (ROOT / "results" / "article19-rules.csv").read_text(
            encoding="utf-8-sig"
        )
        csv_rows = list(csv.DictReader(csv_text.splitlines()))
        expected_inputs = {
            "article-19/paragraph-2": (
                "territory",
                "authority",
                "registeredEligibleParticipantsOnPrecinct",
                "paragraph24AboveLimitException",
            ),
            "article-19/paragraph-2.4": (
                "location",
                "territory",
                "electorsInUrbanDistrict",
                "eligibleParticipantsOnPrecinct",
                "subjectElectionCommissionApproval",
                "cecApprovalAfterSubjectCommission",
                "maximumConvenienceEnsured",
            ),
        }
        for provision_id, names in expected_inputs.items():
            with self.subTest(provision_id=provision_id):
                rule = next(item for item in rules if item["provision_id"] == provision_id)
                formal = rule["formal_rule"]
                for name in names:
                    self.assertIn(name, formal["inputs"])
                csv_rule = next(
                    row for row in csv_rows
                    if row["provision_id"] == provision_id
                )
                self.assertEqual(json.loads(csv_rule["formal_rule"]), formal)
                expected = io.StringIO(newline="")
                writer = csv.DictWriter(
                    expected,
                    fieldnames=list(csv_rows[0]),
                    lineterminator="\r\n",
                )
                writer.writerow(csv_rule)
                actual_line = next(
                    line for line in csv_text.splitlines()
                    if line.startswith(f"{rule['rule_id']},")
                )
                self.assertEqual(
                    actual_line, expected.getvalue().rstrip("\r\n")
                )

    def test_article19_p21_unknown_numeric_evidence_is_not_collapsed(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        start = source.index("structure Paragraph21GroundFacts where")
        end = source.index("def paragraph21aGround", start)
        fields = source[start:end]
        self.assertIn("registeredEligibleParticipantsOnPrecinct : Option Nat", fields)
        self.assertIn("participantsBeforeReduction : Option Nat", fields)
        self.assertIn("participantsAfterReduction : Option Nat", fields)
        self.assertIn(
            "def paragraph21bGround (registeredParticipants : Option Nat) : Option Bool",
            source,
        )
        self.assertIn("(beforeReduction afterReduction : Option Nat) : Option Bool", source)
        for theorem in (
            "article19_p21b_thresholds_are_exact",
            "article19_p21b_unknown_population_is_unresolved",
            "article19_p21c_requires_reduction_to_exactly_fifteen_hundred",
            "article19_p21c_unknown_counts_are_unresolved",
            "article19_p21c_known_wrong_final_count_is_false_with_unknown_start",
            "article19_p21c_known_insufficient_start_is_false_with_unknown_final",
            "article19_p21_aggregate_unknown_thresholds_stay_unresolved",
            "article19_p21_aggregate_known_false_final_count_is_not_a_ground",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_article19_p21_rule_records_match_csv_inputs(self):
        rules = [
            json.loads(line)
            for line in (ROOT / "results" / "article19-rules.jsonl").read_text(
                encoding="utf-8"
            ).splitlines()
            if line.strip()
        ]
        csv_text = (ROOT / "results" / "article19-rules.csv").read_text(
            encoding="utf-8-sig"
        )
        csv_rows = list(csv.DictReader(csv_text.splitlines()))
        expected_inputs = {
            "article-19/paragraph-2.1": (
                "registeredEligibleParticipantsOnPrecinct",
                "participantsBeforeReduction",
                "participantsAfterReduction",
            ),
            "article-19/paragraph-2.1.b": (
                "registeredEligibleParticipantsOnPrecinct",
            ),
            "article-19/paragraph-2.1.c": (
                "participantsBeforeReduction",
                "participantsAfterReduction",
            ),
        }
        for provision_id, names in expected_inputs.items():
            with self.subTest(provision_id=provision_id):
                rule = next(item for item in rules if item["provision_id"] == provision_id)
                self.assertEqual(rule["lean"]["module"], "RFElectionLaw.Article19")
                self.assertEqual(
                    rule["lean"]["semantic_module"],
                    "RFElectionLaw.Article19Semantics",
                )
                self.assertTrue(rule["lean"]["semantic_declarations"])
                formal = rule["formal_rule"]
                for name in names:
                    self.assertIn(name, formal["inputs"])
                csv_rule = next(
                    row for row in csv_rows
                    if row["provision_id"] == provision_id
                )
                self.assertEqual(json.loads(csv_rule["formal_rule"]), formal)
                expected = io.StringIO(newline="")
                writer = csv.DictWriter(
                    expected,
                    fieldnames=list(csv_rows[0]),
                    lineterminator="\r\n",
                )
                writer.writerow(csv_rule)
                actual_line = next(
                    line for line in csv_text.splitlines()
                    if line.startswith(f"{rule['rule_id']},")
                )
                self.assertEqual(
                    actual_line, expected.getvalue().rstrip("\r\n")
                )

    def test_article19_p5_p51_unknown_applicability_is_not_collapsed(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        site_start = source.index("inductive SpecialPrecinctSite where")
        site_end = source.index("def specialPrecinctSiteListed", site_start)
        self.assertIn("| unknown", source[site_start:site_end])
        listed_start = source.index("def specialPrecinctSiteListed")
        listed_end = source.index("structure Paragraph5Case", listed_start)
        self.assertIn("SpecialPrecinctSite) : Option Bool", source[listed_start:listed_end])

        p5_start = source.index("structure Paragraph5Case where")
        p5_end = source.index("def paragraph5TimingAssessment", p5_start)
        p5_fields = source[p5_start:p5_end]
        self.assertIn("subjectOrLocalElectionOrReferendum : Option Bool", p5_fields)
        self.assertIn("usesSubjectLawAlternativeDistrictProcedure : Option Bool", p5_fields)

        higher_start = source.index("structure Paragraph5HigherCommissionCase where")
        higher_end = source.index("def article19Paragraph5HigherCommissionAssessment", higher_start)
        higher_fields = source[higher_start:higher_end]
        self.assertIn("formedByHigherCommission : Option Bool", higher_fields)
        self.assertIn("| unknown", source[source.index("inductive HigherCommissionSiteConsent"):higher_start])

        detention_start = source.index("structure Paragraph5DetentionCase where")
        detention_end = source.index("def article19Paragraph5DetentionAssessment", detention_start)
        self.assertIn("formedBySubjectElectionCommission : Option Bool", source[detention_start:detention_end])

        p51_start = source.index("structure Paragraph51Case where")
        p51_end = source.index("def paragraph51TerritorialCommissionAssessment", p51_start)
        self.assertIn("territorialCommissionCount : Option Nat", source[p51_start:p51_end])

        for theorem in (
            "article19_p5_facts_must_share_the_precinct_identifier",
            "article19_p5_mismatched_site_facts_remain_unresolved",
            "article19_p5_normal_route_requires_thirty_days",
            "article19_p5_exceptional_route_requires_three_days_and_agreement",
            "article19_p5_unknown_exception_with_impossible_deadline_is_violated",
            "article19_p5_unknown_exception_with_failed_agreement_and_short_deadline_is_violated",
            "article19_p5_unknown_exception_with_short_deadline_and_agreement_is_unresolved",
            "article19_p5_unknown_exception_with_thirty_days_and_agreement_is_satisfied",
            "article19_p5_unknown_exception_with_thirty_days_without_agreement_is_unresolved",
            "article19_p5_unknown_days_before_voting_with_confirmed_exception_is_unresolved",
            "article19_p5_matching_site_consent_is_required",
            "article19_p5_detention_route_is_limited_to_enumerated_voting_procedures",
            "article19_p5_unlisted_known_site_is_not_applicable",
            "article19_p5_unknown_site_with_known_no_higher_commission_is_not_applicable",
            "article19_p5_unknown_site_with_known_no_subject_commission_is_not_applicable",
            "article19_p5_aggregate_unknown_site_is_unresolved",
            "article19_p5_aggregate_unlisted_site_is_not_applicable",
            "article19_p5_unknown_site_is_unresolved",
            "article19_p5_unknown_alternative_procedure_choice_is_unresolved",
            "article19_p5_unknown_election_scope_with_alternative_procedure_is_unresolved",
            "article19_p5_unknown_higher_commission_formation_is_unresolved_for_consent_site",
            "article19_p5_confirmed_no_higher_commission_is_not_applicable",
            "article19_p5_unknown_consent_type_is_unresolved",
            "article19_p5_unknown_detention_commission_formation_is_unresolved",
            "article19_p5_non_detention_site_is_not_applicable_when_commission_unknown",
            "article19_p51_unknown_territorial_commission_count_is_unresolved",
            "article19_p51_known_zero_territorial_commissions_is_not_applicable",
            "article19_p51_positive_territorial_commission_with_unknown_direction_is_unresolved",
            "article19_p51_positive_territorial_commission_not_directed_is_violated",
            "article19_p51_out_of_subject_precinct_requires_active_right",
            "article19_p51_is_not_applicable_outside_its_subject_election_scope",
            "article19_p51_unknown_scope_remains_unresolved",
            "article19_p51_territorial_commission_is_optional",
            "article19_p5_formation_requires_a_commission_determined_term",
            "article19_p51_requires_each_delegated_procedure_to_be_settled",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_article19_p5_p51_rule_records_match_csv_inputs(self):
        rules = [
            json.loads(line)
            for line in (ROOT / "results" / "article19-rules.jsonl").read_text(
                encoding="utf-8"
            ).splitlines()
            if line.strip()
        ]
        csv_text = (ROOT / "results" / "article19-rules.csv").read_text(
            encoding="utf-8-sig"
        )
        csv_rows = list(csv.DictReader(csv_text.splitlines()))
        expected_inputs = {
            "article-19/paragraph-5": (
                "precinctKey",
                "site",
                "formationByCommissionProvidedByLaw",
                "commissionDeterminedPrecinctTerm",
                "daysBeforeFirstVotingDay",
                "exceptionalCase",
                "higherCommissionAgreement",
                "districtAssignedByLocationOrShipRegistration",
                "subjectOrLocalElectionOrReferendum",
                "usesSubjectLawAlternativeDistrictProcedure",
                "subjectLawEstablishesAlternativeDistrictProcedure",
                "formedByHigherCommission",
                "consent",
                "consentObtained",
                "formedBySubjectElectionCommission",
                "statutoryVotingGround",
            ),
            "article-19/paragraph-5.1": (
                "electionToSubjectPublicAuthority",
                "organizingSubjectCommissionMakesDecision",
                "precinctOutsideSubjectTerritory",
                "votersHaveActiveRightThere",
                "territorialCommissionCount",
                "territorialCommissionsDirectPrecinctCommissions",
                "cecPrecinctFormationRulesSettled",
                "cecPrecinctCommissionFormationOrAssignmentRulesSettled",
                "cecVoterListPreparationRulesSettled",
                "cecVotingProtocolsOrOutcomeDataRulesSettled",
                "cecVotingOutcomeProcessingRulesSettled",
                "cecElectionResultDeterminationRulesSettled",
                "cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled",
            ),
        }
        semantic_modules = {
            "article-19/paragraph-5": "RFElectionLaw.Article19Semantics",
            "article-19/paragraph-5.1": "RFElectionLaw.Article19Semantics",
        }
        for provision_id, names in expected_inputs.items():
            with self.subTest(provision_id=provision_id):
                rule = next(item for item in rules if item["provision_id"] == provision_id)
                self.assertEqual(rule["lean"]["module"], "RFElectionLaw.Article19")
                self.assertEqual(rule["lean"]["semantic_module"], semantic_modules[provision_id])
                self.assertTrue(rule["lean"]["declarations"])
                self.assertTrue(rule["lean"]["semantic_declarations"])
                if provision_id == "article-19/paragraph-5":
                    self.assertIn("article19Paragraph5Assessment", rule["lean"]["semantic_declarations"])
                else:
                    self.assertIn("article19Paragraph5_1Assessment", rule["lean"]["semantic_declarations"])
                formal = rule["formal_rule"]
                for name in names:
                    self.assertIn(name, formal["inputs"])
                csv_rule = next(row for row in csv_rows if row["provision_id"] == provision_id)
                self.assertEqual(json.loads(csv_rule["formal_rule"]), formal)
                self.assertEqual(csv_rule["lean_module"], rule["lean"]["module"])
                self.assertEqual(csv_rule["lean_declarations"], ";".join(rule["lean"]["declarations"]))
                expected = io.StringIO(newline="")
                writer = csv.DictWriter(
                    expected,
                    fieldnames=list(csv_rows[0]),
                    lineterminator="\r\n",
                )
                writer.writerow(csv_rule)
                actual_line = next(line for line in csv_text.splitlines()
                                   if line.startswith(f"{rule['rule_id']},"))
                self.assertEqual(actual_line, expected.getvalue().rstrip("\r\n"))

    def test_article19_p6_unknown_military_status_and_place_are_not_collapsed(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        place_start = source.index("inductive MilitaryVotingPlace where")
        place_end = source.index("structure Paragraph6VotingCase where", place_start)
        self.assertIn("| unknown", source[place_start:place_end])
        case_start = source.index("structure Paragraph6VotingCase where")
        case_end = source.index("def article19Paragraph6VotingAssessment", case_start)
        self.assertIn("isMilitaryPersonnel : Option Bool", source[case_start:case_end])
        for theorem in (
            "article19_p6_unknown_military_status_at_common_precinct_is_unresolved",
            "article19_p6_confirmed_non_military_status_is_not_applicable_even_with_unknown_place",
            "article19_p6_military_status_with_unknown_place_is_unresolved",
            "article19_p6_military_personnel_at_common_precinct_is_satisfied",
            "article19_p6_military_personnel_at_other_place_is_violated",
            "article19_p6_unknown_military_status_at_unit_precinct_is_unresolved",
            "article19_p6_military_unit_precinct_with_unknown_lawfulness_is_unresolved",
            "article19_p6_unknown_unit_formation_attempt_with_compliance_is_satisfied",
            "article19_p6_unknown_unit_formation_attempt_with_failure_is_unresolved",
            "article19_p6_confirmed_absence_of_unit_formation_is_not_applicable",
            "article19_p6_military_personnel_vote_at_common_precincts",
            "article19_p6_military_unit_precinct_needs_legal_basis",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_numeric_and_procedural_boundaries_have_lean_proofs(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        theorems = (
            "article19_p2_ordinary_limit_includes_exactly_three_thousand",
            "article19_p21d_includes_the_express_paragraph24_case",
            "article19_p23_paragraph24_case_can_establish_the_21d_ground",
            "article19_p2_p24_composition_accepts_a_lawful_large_precinct",
            "article19_p2_p24_exception_requires_the_same_precinct_identifier",
            "article19_p2_p24_exception_is_bound_to_the_same_precinct_population",
            "article19_p2_federal_city_local_head_loses_competence_when_regional_law_assigns_it_elsewhere",
            "article19_p2_unknown_population_is_unresolved",
            "article19_p2_unknown_population_with_confirmed_exception_is_allowed",
            "article19_p2_unknown_population_leaves_assessment_unresolved",
            "article19_p2_unknown_territory_is_unresolved",
            "article19_p2_unknown_authority_is_unresolved",
            "article19_p2_known_wrong_authority_is_not_permitted",
            "article19_p2_known_wrong_authority_with_unknown_territory_is_not_permitted",
            "article19_p2_composition_with_unknown_population_is_unresolved",
            "article19_p24_unknown_eligible_population_is_unresolved",
            "article19_p24_exactly_three_thousand_is_not_applicable",
            "article19_p24_unknown_location_is_unresolved",
            "article19_p24_unknown_territory_is_unresolved",
            "article19_p24_unknown_urban_district_elector_count_is_unresolved",
            "article19_p24_known_nonqualified_location_is_false_with_unknown_territory",
            "article19_p24_unknown_location_makes_assessment_unresolved",
            "article19_p24_empty_precinct_identifier_is_unresolved",
            "article19_p5_formation_requires_a_commission_determined_term",
            "article19_p5_mismatched_site_facts_remain_unresolved",
            "article19_p5_facts_must_share_the_precinct_identifier",
            "article19_p51_requires_each_delegated_procedure_to_be_settled",
            "article19_p2_more_than_three_thousand_needs_exception",
            "article19_p2_inapplicable_paragraph24_does_not_authorize_oversized_precinct",
            "article19_p21b_thresholds_are_exact",
            "article19_p21c_requires_reduction_to_exactly_fifteen_hundred",
            "article19_p21b_unknown_population_is_unresolved",
            "article19_p21c_unknown_counts_are_unresolved",
            "article19_p21c_known_wrong_final_count_is_false_with_unknown_start",
            "article19_p21c_known_insufficient_start_is_false_with_unknown_final",
            "article19_p21_other_known_ground_suffices_with_unknown_thresholds",
            "article19_p21_aggregate_unknown_thresholds_stay_unresolved",
            "article19_p21_aggregate_known_false_final_count_is_not_a_ground",
            "article19_p22_exceptional_boundary_is_seventy_days",
            "article19_p23_federal_campaign_prohibits_triggered_decision",
            "article19_p23_requires_the_selected_21c_ground",
            "article19_p23_outside_territory_does_not_trigger_sequential_approvals",
            "article19_p7_respects_federal_city_publication_authority_transfer",
            "article19_p24_urban_district_threshold_is_strict",
            "article19_p5_normal_route_requires_thirty_days",
            "article19_p5_exceptional_route_requires_three_days_and_agreement",
            "article19_p5_unknown_exception_with_impossible_deadline_is_violated",
            "article19_p5_unknown_exception_with_failed_agreement_and_short_deadline_is_violated",
            "article19_p5_unknown_exception_with_short_deadline_and_agreement_is_unresolved",
            "article19_p5_unknown_exception_with_thirty_days_and_agreement_is_satisfied",
            "article19_p5_unknown_exception_with_thirty_days_without_agreement_is_unresolved",
            "article19_p5_unknown_days_before_voting_with_confirmed_exception_is_unresolved",
            "article19_p51_out_of_subject_precinct_requires_active_right",
            "article19_p51_is_not_applicable_outside_its_subject_election_scope",
            "article19_p51_unknown_scope_remains_unresolved",
            "article19_p5_alt_route_used_outside_subject_local_scope_is_violated",
            "article19_p5_unknown_alt_route_use_outside_scope_is_unresolved",
            "article19_p5_unknown_alt_route_use_with_failed_ordinary_route_is_violated",
            "article19_p5_matching_site_consent_is_required",
            "article19_p5_detention_route_is_limited_to_enumerated_voting_procedures",
            "article19_p5_unlisted_known_site_is_not_applicable",
            "article19_p5_unknown_site_with_known_no_higher_commission_is_not_applicable",
            "article19_p5_unknown_site_with_known_no_subject_commission_is_not_applicable",
            "article19_p5_aggregate_unknown_site_is_unresolved",
            "article19_p5_aggregate_unlisted_site_is_not_applicable",
            "article19_p5_unknown_site_is_unresolved",
            "article19_p5_unknown_alternative_procedure_choice_is_unresolved",
            "article19_p5_unknown_election_scope_with_alternative_procedure_is_unresolved",
            "article19_p5_unknown_higher_commission_formation_is_unresolved_for_consent_site",
            "article19_p5_confirmed_no_higher_commission_is_not_applicable",
            "article19_p5_unknown_consent_type_is_unresolved",
            "article19_p5_unknown_detention_commission_formation_is_unresolved",
            "article19_p5_non_detention_site_is_not_applicable_when_commission_unknown",
            "article19_p51_unknown_territorial_commission_count_is_unresolved",
            "article19_p51_known_zero_territorial_commissions_is_not_applicable",
            "article19_p51_positive_territorial_commission_with_unknown_direction_is_unresolved",
            "article19_p51_positive_territorial_commission_not_directed_is_violated",
            "article19_p6_unknown_military_status_at_common_precinct_is_unresolved",
            "article19_p6_confirmed_non_military_status_is_not_applicable_even_with_unknown_place",
            "article19_p6_military_status_with_unknown_place_is_unresolved",
            "article19_p6_military_personnel_at_common_precinct_is_satisfied",
            "article19_p6_military_personnel_at_other_place_is_violated",
            "article19_p6_unknown_military_status_at_unit_precinct_is_unresolved",
            "article19_p6_military_unit_precinct_with_unknown_lawfulness_is_unresolved",
            "article19_p6_unknown_unit_formation_attempt_with_compliance_is_satisfied",
            "article19_p6_unknown_unit_formation_attempt_with_failure_is_unresolved",
            "article19_p6_confirmed_absence_of_unit_formation_is_not_applicable",
            "article19_p6_military_personnel_vote_at_common_precincts",
            "article19_p6_military_unit_precinct_needs_legal_basis",
            "article19_p51_territorial_commission_is_optional",
            "article19_p21d_unrelated_paragraph24_does_not_suppress_independent_increase_ground",
            "article19_p7_deadline_is_exactly_forty_days",
            "article19_p7_special_information_without_legal_procedure_is_not_compliant",
            "article19_p7_special_information_must_follow_legal_procedure",
            "article19_p7_unknown_special_information_compliance_is_unresolved",
            "article19_p7_no_special_precincts_do_not_require_special_communication_proof",
            "article19_p7_unknown_special_precinct_scope_without_proof_is_unresolved",
            "article19_p7_unknown_special_precinct_scope_with_missing_procedure_is_unresolved",
            "article19_p7_unknown_special_precinct_scope_with_procedure_compliance_is_satisfied",
            "article19_p7_unknown_settlement_election_scope_is_unresolved",
            "article19_p7_unknown_publication_deadline_is_unresolved",
            "article19_p7_unknown_publication_place_is_unresolved",
            "article19_p7_unknown_publication_authority_is_unresolved",
            "article19_p7_unknown_geographic_description_type_is_unresolved",
            "article19_transition_cutoff_is_strict",
            "article19_transition_rejects_invalid_calendar_date",
            "article19_transition_note_does_not_infer_referendum_rule",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_article19_p7_requires_special_information_to_follow_the_statutory_procedure(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        p7_start = source.index("structure Paragraph7Case")
        p7_end = source.index("def article19Paragraph7Assessment", p7_start)
        paragraph7_case = source[p7_start:p7_end]
        self.assertIn(
            "paragraph3Or5SpecialPrecinctsPresent : Option Bool",
            paragraph7_case,
        )
        self.assertIn(
            "electionToSettlementLocalGovernment : Option Bool",
            paragraph7_case,
        )
        self.assertIn("daysBeforeVoting : Option Nat", paragraph7_case)
        self.assertIn("| unknown", source[source.index("inductive PublicationPlace"):source.index("inductive PublicationAuthority")])
        self.assertIn("| unknown", source[source.index("inductive PublicationAuthority"):source.index("inductive PrecinctAreaDescription")])
        self.assertIn("| unknown", source[source.index("inductive PrecinctAreaDescription"):source.index("structure Paragraph7Case")])
        self.assertIn(
            "legalProcedureForCommunicatingSpecialInformationExists : Option Bool",
            paragraph7_case,
        )
        self.assertIn(
            "specialInformationDeliveryFollowsStatutoryProcedure : Option Bool",
            paragraph7_case,
        )
        for theorem in (
            "article19_p7_special_information_without_legal_procedure_is_not_compliant",
            "article19_p7_special_information_must_follow_legal_procedure",
            "article19_p7_unknown_special_information_compliance_is_unresolved",
            "article19_p7_no_special_precincts_do_not_require_special_communication_proof",
            "article19_p7_unknown_special_precinct_scope_without_proof_is_unresolved",
            "article19_p7_unknown_special_precinct_scope_with_missing_procedure_is_unresolved",
            "article19_p7_unknown_special_precinct_scope_with_procedure_compliance_is_satisfied",
            "article19_p7_unknown_settlement_election_scope_is_unresolved",
            "article19_p7_unknown_publication_deadline_is_unresolved",
            "article19_p7_unknown_publication_place_is_unresolved",
            "article19_p7_unknown_publication_authority_is_unresolved",
            "article19_p7_unknown_geographic_description_type_is_unresolved",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_article19_p7_rule_record_captures_special_communication_compliance(self):
        rules = [
            json.loads(line)
            for line in (ROOT / "results" / "article19-rules.jsonl").read_text(
                encoding="utf-8"
            ).splitlines()
            if line.strip()
        ]
        rule = next(
            item for item in rules
            if item["provision_id"] == "article-19/paragraph-7"
        )
        formal = rule["formal_rule"]
        self.assertIn(
            "legalProcedureForCommunicatingSpecialInformationExists",
            formal["inputs"],
        )
        self.assertIn(
            "specialInformationDeliveryFollowsStatutoryProcedure",
            formal["inputs"],
        )
        self.assertIn("electionToSettlementLocalGovernment", formal["inputs"])
        self.assertIn("lawmaking authority", formal["actor"])
        self.assertIn("actor designated by that procedure", formal["rule"])
        csv_text = (ROOT / "results" / "article19-rules.csv").read_text(
            encoding="utf-8-sig"
        )
        csv_rows = list(csv.DictReader(csv_text.splitlines()))
        csv_rule = next(
            row for row in csv_rows
            if row["provision_id"] == "article-19/paragraph-7"
        )
        csv_formal = json.loads(csv_rule["formal_rule"])
        self.assertEqual(csv_formal, formal)
        self.assertIn("Article 19(3) or Article 19(5)", formal["rule"])
        self.assertIn("must comply with it", formal["rule"])
        self.assertEqual(
            rule["lean"]["semantic_module"],
            "RFElectionLaw.Article19Semantics",
        )
        self.assertIn(
            "article19_p7_special_information_must_follow_legal_procedure",
            rule["lean"]["semantic_declarations"],
        )

    def test_unknown_and_not_applicable_are_not_collapsed(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        shared = self.read("RFElectionLaw/Semantics/Assessment.lean")
        self.assertIn("abbrev Assessment := RFElectionLaw.Semantics.Assessment", source)
        self.assertIn("| unresolved", shared)
        self.assertIn("| notApplicable", shared)
        self.assertIn("registeredEligibleParticipantsOnPrecinct", source)
        self.assertNotIn("registeredElectorsOnPrecinct", source)
        self.assertNotIn("specialProceduresNeedCecRegulation", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_source_authentication_limit_is_preserved(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        coverage = self.read("data/coverage.json")
        self.assertIn("does not advance data/coverage.json", source)
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


    def test_article19_unknown_triggers_and_deadlines_are_explicit(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        p1_start = source.index("structure Paragraph1Case where")
        p1_end = source.index("def article19Paragraph1Assessment", p1_start)
        self.assertIn("subjectOrLocalReferendumAppointed : Option Bool", source[p1_start:p1_end])
        p6_start = source.index("structure Paragraph6UnitFormationCase where")
        p6_end = source.index("def article19Paragraph6UnitFormationAssessment", p6_start)
        self.assertIn("unitPrecinctFormationAttempted : Option Bool", source[p6_start:p6_end])
        p22_start = source.index("structure Paragraph22Case where")
        p22_end = source.index("def article19Paragraph2_2Assessment", p22_start)
        self.assertIn("daysBeforeVoting : Option Nat", source[p22_start:p22_end])
        for theorem in (
            "article19_p1_unknown_referendum_appointment_with_compliance_is_satisfied",
            "article19_p1_unknown_referendum_appointment_with_missing_common_network_is_unresolved",
            "article19_p6_unknown_unit_formation_attempt_with_compliance_is_satisfied",
            "article19_p6_unknown_unit_formation_attempt_with_failure_is_unresolved",
            "article19_p6_confirmed_absence_of_unit_formation_is_not_applicable",
            "article19_p22_unknown_exception_with_impossible_deadline_is_violated",
            "article19_p22_unknown_exception_at_exact_deadline_is_unresolved",
            "article19_p22_unknown_days_before_voting_is_unresolved",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_article19_unknown_trigger_and_timing_records_match_exports(self):
        rules = [
            json.loads(line)
            for line in (ROOT / "results" / "article19-rules.jsonl").read_text(
                encoding="utf-8"
            ).splitlines()
            if line.strip()
        ]
        csv_text = (ROOT / "results" / "article19-rules.csv").read_text(
            encoding="utf-8-sig"
        )
        csv_rows = list(csv.DictReader(csv_text.splitlines()))
        for provision_id, expected_inputs in (
            ("article-19/paragraph-1", ("subjectOrLocalReferendumAppointed",)),
            ("article-19/paragraph-2.2", ("exceptionalCase", "daysBeforeVoting")),
            ("article-19/paragraph-6", ("unitPrecinctFormationAttempted",)),
        ):
            with self.subTest(provision_id=provision_id):
                rule = next(item for item in rules if item["provision_id"] == provision_id)
                formal = rule["formal_rule"]
                for name in expected_inputs:
                    self.assertIn(name, formal["inputs"])
                csv_rule = next(
                    row for row in csv_rows
                    if row["provision_id"] == provision_id
                )
                self.assertEqual(json.loads(csv_rule["formal_rule"]), formal)

if __name__ == "__main__":
    unittest.main()
