#!/usr/bin/env python3
"""Validate that legal-text coverage claims have matching verifiable artifacts."""

import hashlib
import json
import os
import re
import sys
from datetime import date
from pathlib import Path
from urllib.parse import urlparse
from urllib.request import Request, urlopen

from legal_sources import is_permitted_legal_source_url, legal_source_provider

ROOT = Path(__file__).resolve().parents[1]
INVENTORY_PATH = ROOT / "data" / "inventory.json"
COVERAGE_PATH = ROOT / "data" / "coverage.json"
ALLOWED_HOSTS = {"pravo.gov.ru", "publication.pravo.gov.ru"}
STAGES = (
    "locator_pending",
    "locator_recorded",
    "text_archived",
    "structure_parsed",
    "norms_formalized",
    "proofs_checked",
)


def is_official_portal_url(value: str) -> bool:
    if not isinstance(value, str):
        return False
    try:
        parsed = urlparse(value)
        port = parsed.port
    except ValueError:
        return False

    return (
        parsed.scheme == "https"
        and parsed.hostname in ALLOWED_HOSTS
        and port in (None, 443)
        and parsed.username is None
        and parsed.password is None
    )


def is_iso_date(value: str) -> bool:
    try:
        date.fromisoformat(value)
        return True
    except (TypeError, ValueError):
        return False


def artifact_errors(artifact: dict, prefix: str, root: Path) -> list[str]:
    """Validate SHA-256 files or exact upstream Git blobs."""
    errors: list[str] = []
    entries = artifact.get("files")
    if entries is None:
        entries = [artifact]
    elif not isinstance(entries, list) or not entries:
        return [f"{prefix}.files must be a non-empty list"]

    for index, entry in enumerate(entries):
        item_prefix = prefix if len(entries) == 1 and "files" not in artifact else f"{prefix}.files[{index}]"
        path_value = entry.get("path")
        if not isinstance(path_value, str) or not path_value:
            errors.append(f"{item_prefix} missing path")
            continue
        relative = Path(path_value)
        if relative.is_absolute() or ".." in relative.parts:
            errors.append(f"{item_prefix}.path must stay inside the repository")
            continue
        resolved = (root / relative).resolve()
        try:
            resolved.relative_to(root.resolve())
        except ValueError:
            errors.append(f"{item_prefix}.path escapes the repository")
            continue
        if not resolved.is_file():
            errors.append(f"{item_prefix}.path does not exist: {path_value}")
            continue

        content = resolved.read_bytes()
        expected_sha256 = entry.get("sha256")
        expected_git_sha1 = entry.get("git_blob_sha1")
        if expected_sha256:
            if not isinstance(expected_sha256, str) or not re.fullmatch(r"[0-9a-f]{64}", expected_sha256):
                errors.append(f"{item_prefix}.sha256 must be 64 lowercase hexadecimal characters")
            elif hashlib.sha256(content).hexdigest() != expected_sha256:
                errors.append(f"{item_prefix}.sha256 does not match the archived file")
        elif expected_git_sha1:
            if not isinstance(expected_git_sha1, str) or not re.fullmatch(r"[0-9a-f]{40}", expected_git_sha1):
                errors.append(f"{item_prefix}.git_blob_sha1 must be 40 lowercase hexadecimal characters")
            else:
                git_object = b"blob " + str(len(content)).encode("ascii") + b"\0" + content
                if hashlib.sha1(git_object).hexdigest() != expected_git_sha1:
                    errors.append(f"{item_prefix}.git_blob_sha1 does not match the archived Git blob")
        else:
            errors.append(f"{item_prefix} must provide sha256 or git_blob_sha1")
    return errors

def imported_lean_modules(root: Path) -> set[str]:
    """Return Lean modules reachable from the default RFElectionLaw root."""
    module_paths = {
        ".".join(path.relative_to(root).with_suffix("").parts): path
        for path in (root / "RFElectionLaw").rglob("*.lean")
    }
    root_path = root / "RFElectionLaw.lean"
    if not root_path.is_file():
        return set()

    def imports(path: Path) -> list[str]:
        result = []
        comment_depth = 0
        for line in path.read_text(encoding="utf-8").splitlines():
            visible = []
            index = 0
            while index < len(line):
                if line.startswith("/-", index):
                    comment_depth += 1
                    index += 2
                elif line.startswith("-/", index) and comment_depth:
                    comment_depth -= 1
                    index += 2
                elif comment_depth:
                    index += 1
                elif line.startswith("--", index):
                    break
                else:
                    visible.append(line[index])
                    index += 1
            stripped = "".join(visible).strip()
            if not stripped.startswith("import "):
                continue
            declaration = stripped.removeprefix("import ")
            result.extend(
                name for name in declaration.split()
                if re.fullmatch(
                    r"[A-Za-z_][A-Za-z0-9_']*(?:\.[A-Za-z_][A-Za-z0-9_']*)*",
                    name,
                )
            )
        return result

    reachable: set[str] = set()
    pending = [root_path]
    while pending:
        path = pending.pop()
        module = "RFElectionLaw" if path == root_path else ".".join(
            path.relative_to(root).with_suffix("").parts
        )
        if module in reachable:
            continue
        reachable.add(module)
        for imported in imports(path):
            target = module_paths.get(imported)
            if target is not None and imported not in reachable:
                pending.append(target)
    return reachable


def proof_evidence_errors(
    evidence: dict,
    prefix: str,
    root: Path,
    *,
    verify_remote: bool = False,
) -> list[str]:
    """Validate the auditable evidence required before claiming proofs_checked."""
    errors: list[str] = []
    commit = evidence.get("checked_commit")
    if not isinstance(commit, str) or not re.fullmatch(r"[0-9a-f]{40}", commit):
        errors.append(f"{prefix}.checked_commit must be a full lowercase Git commit SHA")

    if not is_iso_date(evidence.get("checked_at")):
        errors.append(f"{prefix}.checked_at must be an ISO date")

    run_id = evidence.get("workflow_run_id")
    if isinstance(run_id, bool) or not isinstance(run_id, int) or run_id <= 0:
        errors.append(f"{prefix}.workflow_run_id must be a positive integer")
        run_id = None

    expected_url = (
        f"https://github.com/ovodilen/RF-Election-Law-Lean/actions/runs/{run_id}"
        if run_id is not None else None
    )
    if evidence.get("workflow_url") != expected_url:
        errors.append(f"{prefix}.workflow_url must identify the matching repository Actions run")
    if evidence.get("workflow_conclusion") != "success":
        errors.append(f"{prefix}.workflow_conclusion must be success")
    if evidence.get("lean_target") != "RFElectionLaw":
        errors.append(f"{prefix}.lean_target must be RFElectionLaw")

    theorems = evidence.get("theorems")
    if not isinstance(theorems, list) or not theorems:
        errors.append(f"{prefix}.theorems must be a non-empty list")
        theorems = []

    reachable_modules = imported_lean_modules(root)
    seen: set[tuple[str, str]] = set()
    for index, theorem in enumerate(theorems):
        item_prefix = f"{prefix}.theorems[{index}]"
        if not isinstance(theorem, dict):
            errors.append(f"{item_prefix} must be an object")
            continue
        module = theorem.get("module")
        name = theorem.get("name")
        if not isinstance(module, str) or not module:
            errors.append(f"{item_prefix}.module is required")
            continue
        relative = Path(module)
        if relative.is_absolute() or ".." in relative.parts or relative.suffix != ".lean":
            errors.append(f"{item_prefix}.module must be a repository-relative .lean path")
            continue
        module_path = (root / relative).resolve()
        try:
            module_path.relative_to(root.resolve())
        except ValueError:
            errors.append(f"{item_prefix}.module escapes the repository")
            continue
        if not module_path.is_file():
            errors.append(f"{item_prefix}.module does not exist: {module}")
            continue
        module_name = ".".join(relative.with_suffix("").parts)
        if module_name not in reachable_modules:
            errors.append(
                f"{item_prefix}.module is not imported by the RFElectionLaw root: {module}"
            )
        if not isinstance(name, str) or not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_'.]*", name):
            errors.append(f"{item_prefix}.name must be a Lean declaration name")
            continue
        key = (module, name)
        if key in seen:
            errors.append(f"{item_prefix} duplicates a theorem reference")
            continue
        seen.add(key)
        source = module_path.read_text(encoding="utf-8")
        declaration = re.compile(rf"(?m)^\s*theorem\s+{re.escape(name)}(?:\s|$)")
        if not declaration.search(source):
            errors.append(f"{item_prefix}.name is not declared as a theorem in {module}")

    if verify_remote and run_id is not None and isinstance(commit, str):
        token = os.environ.get("GITHUB_TOKEN")
        if not token:
            errors.append(f"{prefix} cannot verify the Actions run without GITHUB_TOKEN")
        else:
            api_url = (
                "https://api.github.com/repos/ovodilen/RF-Election-Law-Lean/"
                f"actions/runs/{run_id}"
            )
            request = Request(api_url, headers={
                "Accept": "application/vnd.github+json",
                "Authorization": f"Bearer {token}",
                "X-GitHub-Api-Version": "2022-11-28",
            })
            try:
                with urlopen(request, timeout=20) as response:
                    run = json.loads(response.read().decode("utf-8"))
                if run.get("head_sha") != commit:
                    errors.append(f"{prefix}.checked_commit does not match the Actions run head SHA")
                if run.get("status") != "completed" or run.get("conclusion") != "success":
                    errors.append(f"{prefix} must reference a completed successful Actions run")
                if run.get("html_url") != expected_url:
                    errors.append(f"{prefix}.workflow_url does not match the retrieved Actions run")
                if run.get("path") != ".github/workflows/ci.yml":
                    errors.append(f"{prefix} must reference the repository CI workflow")
                if run.get("event") != "push" or run.get("head_branch") != "main":
                    errors.append(f"{prefix} must reference a CI run pushed to main")

                jobs_request = Request(
                    api_url + "/jobs?per_page=100",
                    headers={
                        "Accept": "application/vnd.github+json",
                        "Authorization": f"Bearer {token}",
                        "X-GitHub-Api-Version": "2022-11-28",
                    },
                )
                with urlopen(jobs_request, timeout=20) as response:
                    jobs = json.loads(response.read().decode("utf-8")).get("jobs", [])
                root_build = next(
                    (job for job in jobs if job.get("name") == "Lean root build"),
                    None,
                )
                if (
                    root_build is None
                    or root_build.get("status") != "completed"
                    or root_build.get("conclusion") != "success"
                ):
                    errors.append(f"{prefix} must include a successful Lean root build job")
            except Exception as error:
                errors.append(f"{prefix} Actions run verification failed: {error}")

    return errors


def validate(
    inventory: dict, coverage: dict, root: Path = ROOT, *, verify_remote: bool = False
) -> list[str]:
    errors: list[str] = []
    reachable_modules = imported_lean_modules(root)
    if coverage.get("schema_version") != 1:
        errors.append("coverage schema_version must be 1")
    if coverage.get("measurement_unit") != "whole_act":
        errors.append("coverage measurement_unit must be whole_act")
    partial = coverage.get("partial_formalizations")
    if not isinstance(partial, dict):
        errors.append("coverage must describe partial_formalizations separately")
    elif partial.get("index") != "results/README.md" or partial.get("counted_in_whole_act_stage") is not False:
        errors.append("coverage partial_formalizations must link the index and remain outside whole-act stages")
    if coverage.get("stage_order") != list(STAGES):
        errors.append("coverage stage_order does not match the supported stage sequence")
    if not is_iso_date(coverage.get("as_of")):
        errors.append("coverage as_of must be an ISO date")

    inventory_acts = inventory.get("acts", [])
    inventory_by_id = {act.get("id"): act for act in inventory_acts}
    records = coverage.get("acts", [])
    record_ids = [record.get("act_id") for record in records]
    if len(record_ids) != len(set(record_ids)):
        errors.append("coverage act_id values must be unique")
    if set(record_ids) != set(inventory_by_id):
        errors.append("coverage records must match the current-law inventory exactly")

    for index, record in enumerate(records):
        prefix = f"coverage.acts[{index}]"
        act_id = record.get("act_id")
        act = inventory_by_id.get(act_id)
        stage = record.get("stage")
        if act is None:
            errors.append(f"{prefix} references an unknown current act: {act_id}")
            continue
        if stage not in STAGES:
            errors.append(f"{prefix}.stage is invalid")
            continue

        locator_status = act.get("official_portal_locator", {}).get("status")
        if stage == "locator_pending":
            if locator_status != "exact_document_locator_pending":
                errors.append(f"{prefix} is pending but the inventory has a recorded locator")
        elif locator_status not in {"direct_locator", "latest_amendment_locator"}:
            errors.append(f"{prefix} claims progress without an exact official locator")

        stage_index = STAGES.index(stage)
        official_text = record.get("official_text_artifact")
        structure = record.get("structure_artifact")
        lean_module = record.get("lean_module")

        if stage_index >= STAGES.index("text_archived"):
            if not isinstance(official_text, dict):
                errors.append(f"{prefix} must provide official_text_artifact at stage {stage}")
            else:
                errors.extend(artifact_errors(official_text, f"{prefix}.official_text_artifact", root))
                for field in ("source_url", "captured_on", "edition_as_of"):
                    if not official_text.get(field):
                        errors.append(f"{prefix}.official_text_artifact missing {field}")
                if not is_permitted_legal_source_url(official_text.get("source_url", "")):
                    errors.append(f"{prefix}.official_text_artifact source_url must use pravo.gov.ru, consultant.ru or garant.ru")
                provider = legal_source_provider(official_text.get("source_url", ""))
                source_provider = official_text.get("source_provider")
                source_class = official_text.get("source_class")
                if provider in {"consultant.ru", "garant.ru"}:
                    if source_provider != provider:
                        errors.append(f"{prefix}.official_text_artifact source_provider must match {provider}")
                    if source_class != "permitted_reference_text":
                        errors.append(f"{prefix}.official_text_artifact source_class must be permitted_reference_text")
                elif source_provider is not None and source_provider != provider:
                    errors.append(f"{prefix}.official_text_artifact source_provider must match its URL host")
                elif source_class is not None and source_class != "official_publication":
                    errors.append(f"{prefix}.official_text_artifact source_class for pravo.gov.ru must be official_publication")
                paths = [entry.get("path", "") for entry in official_text.get("files", [])]
                if not paths:
                    paths = [official_text.get("path", "")]
                for path_value in paths:
                    if isinstance(path_value, str) and "structure-preview" in path_value.replace("\\", "/").split("/"):
                        errors.append(f"{prefix}.official_text_artifact cannot use a structure preview as official text")
                if not is_iso_date(official_text.get("captured_on")):
                    errors.append(f"{prefix}.official_text_artifact captured_on must be an ISO date")
                if not is_iso_date(official_text.get("edition_as_of")):
                    errors.append(f"{prefix}.official_text_artifact edition_as_of must be an ISO date")
        elif official_text is not None:
            errors.append(f"{prefix} cannot attach an official text before text_archived")

        if stage_index >= STAGES.index("structure_parsed"):
            if not isinstance(structure, dict):
                errors.append(f"{prefix} must provide structure_artifact at stage {stage}")
            else:
                errors.extend(artifact_errors(structure, f"{prefix}.structure_artifact", root))
                source_sha = structure.get("source_sha256")
                if not isinstance(source_sha, str) or not re.fullmatch(r"[0-9a-f]{64}", source_sha):
                    errors.append(
                        f"{prefix}.structure_artifact.source_sha256 must be 64 lowercase hexadecimal characters"
                    )
                elif isinstance(official_text, dict) and source_sha != official_text.get("sha256"):
                    errors.append(
                        f"{prefix}.structure_artifact.source_sha256 does not match "
                        "official_text_artifact.sha256"
                    )
        elif structure is not None:
            errors.append(f"{prefix} cannot attach structure_artifact before structure_parsed")

        if stage_index >= STAGES.index("norms_formalized"):
            if not isinstance(lean_module, str) or not lean_module:
                errors.append(f"{prefix} must provide lean_module at stage {stage}")
            else:
                module_path = Path(lean_module)
                if module_path.is_absolute() or ".." in module_path.parts:
                    errors.append(f"{prefix}.lean_module must stay inside the repository")
                elif not (root / module_path).is_file():
                    errors.append(f"{prefix}.lean_module does not exist: {lean_module}")
                elif module_path.suffix != ".lean":
                    errors.append(f"{prefix}.lean_module must refer to a .lean file")
                elif ".".join(module_path.with_suffix("").parts) not in reachable_modules:
                    errors.append(
                        f"{prefix}.lean_module is not imported by the RFElectionLaw root: {lean_module}"
                    )
        elif lean_module is not None:
            errors.append(f"{prefix} cannot attach lean_module before norms_formalized")

        proof_evidence = record.get("proof_evidence")
        if stage == "proofs_checked":
            if not isinstance(proof_evidence, dict):
                errors.append(f"{prefix} must provide proof_evidence at stage proofs_checked")
            else:
                errors.extend(proof_evidence_errors(
                    proof_evidence,
                    f"{prefix}.proof_evidence",
                    root,
                    verify_remote=verify_remote,
                ))
        elif proof_evidence is not None:
            errors.append(f"{prefix} cannot attach proof_evidence before proofs_checked")

    return errors


def main() -> int:
    try:
        inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
        coverage = json.loads(COVERAGE_PATH.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        print(f"coverage load failed: {error}", file=sys.stderr)
        return 2

    errors = validate(inventory, coverage, verify_remote=bool(os.environ.get("GITHUB_TOKEN")))
    if errors:
        print("\n".join(f"ERROR: {error}" for error in errors), file=sys.stderr)
        return 1

    counts = {stage: 0 for stage in STAGES}
    for record in coverage["acts"]:
        counts[record["stage"]] += 1
    print(f"OK: {len(coverage['acts'])} coverage records match the current-law inventory")
    print(f"OK: {counts['locator_recorded']} official locators recorded; {counts['locator_pending']} pending")
    print(f"STATUS: {counts['text_archived']} texts archived; {counts['structure_parsed']} parsed; "
          f"{counts['norms_formalized']} formalized; {counts['proofs_checked']} proofs checked")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
