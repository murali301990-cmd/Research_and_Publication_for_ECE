"""Workspace guardrails: naming validation, Simulink .slx/.m pairing, and read-only locks."""

import os
import re
from pathlib import Path
from typing import Dict, List

WORKSPACE_FOLDERS = [
    "00_Project_Management",
    "01_Datasheets_and_References",
    "02_Simulations_and_Calculations",
    "03_Hardware_Design_ECAD",
    "04_Manufacturing_Outputs",
    "05_Firmware_and_Embedded",
    "06_Digital_Oscilloscope_CRO",
    "07_Lab_Testing_and_Verification",
    "08_Study_and_Important_Notes",
    "09_Interactive_Sandboxes",
    "09_AI_Agents_and_Automation",
    "99_Archive",
]

VALID_NAME_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.\-]*$")
BLOCKED_LAUNCH_EXTS = {".exe", ".bat", ".cmd", ".ps1", ".vbs", ".js", ".hta", ".msi", ".scr", ".reg"}
SKIP_DIRS = {".git", "node_modules", "__pycache__", ".venv"}


def ensure_workspace_structure(root: Path) -> List[str]:
    """Create missing 00_–99_ workspace folders if absent."""
    created = []
    for folder in WORKSPACE_FOLDERS:
        target = root / folder
        if not target.exists():
            target.mkdir(parents=True, exist_ok=True)
            created.append(folder)
    return created


def is_read_only_locked(rel_path: str) -> bool:
    """Enforce read-only locks on 04_Manufacturing_Outputs/Rev*/ and 07_Lab_Testing_and_Verification/*.csv."""
    norm = rel_path.replace("\\", "/")
    if norm.startswith("04_Manufacturing_Outputs/Rev"):
        return True
    if norm.startswith("07_Lab_Testing_and_Verification/") and norm.lower().endswith(".csv"):
        return True
    return False


def validate_filename(name: str) -> Dict:
    """Check zero-space and standard naming rules."""
    has_spaces = " " in name
    valid = (not has_spaces) and bool(VALID_NAME_RE.match(name))
    return {"valid": valid, "has_spaces": has_spaces}


def scan_workspace_tree(root: Path, max_per_folder: int = 200) -> Dict:
    """Scan workspace folders, validate naming, check .slx/.m pairs, and tag read-only locks."""
    folders_out = {}
    naming_violations = []
    slx_models = []
    m_scripts = set()
    locked_count = 0

    for folder in WORKSPACE_FOLDERS:
        base = root / folder
        items = []
        if base.exists():
            for cur_root, dirs, files in os.walk(base):
                dirs[:] = sorted(d for d in dirs if d not in SKIP_DIRS)
                for fname in sorted(files):
                    fpath = Path(cur_root) / fname
                    rel = str(fpath.relative_to(root)).replace("\\", "/")
                    chk = validate_filename(fname)
                    locked = is_read_only_locked(rel)
                    if not chk["valid"]:
                        naming_violations.append(rel)
                    if locked:
                        locked_count += 1
                    ext = fpath.suffix.lower()
                    if folder == "02_Simulations_and_Calculations":
                        if ext == ".slx":
                            slx_models.append({"file": rel, "stem": fpath.stem})
                        elif ext == ".m":
                            m_scripts.add(fpath.stem)
                    items.append({
                        "name": fname,
                        "rel_path": rel,
                        "ext": ext,
                        "size_kb": max(1, round(fpath.stat().st_size / 1024)),
                        "naming_ok": chk["valid"],
                        "read_only": locked,
                    })
                    if len(items) >= max_per_folder:
                        break
                if len(items) >= max_per_folder:
                    break
        folders_out[folder] = items

    unpaired_slx = [
        m["file"] for m in slx_models
        if not any(s.startswith(m["stem"].split("_")[0]) for s in m_scripts)
    ] if slx_models else []

    return {
        "root": str(root),
        "folders": folders_out,
        "summary": {
            "total_files": sum(len(v) for v in folders_out.values()),
            "naming_violations": naming_violations[:25],
            "unpaired_slx": unpaired_slx[:25],
            "locked_files_count": locked_count,
        },
    }
