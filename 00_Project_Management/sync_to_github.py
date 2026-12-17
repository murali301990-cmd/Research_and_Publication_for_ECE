#!/usr/bin/env python
"""Commit and push this workspace to its GitHub repo, with safety guards.

Run after finishing a new idea / lesson / sandbox / book:

    python 00_Project_Management/sync_to_github.py -m "Add Ch1 L1.3 sandbox"
    python 00_Project_Management/sync_to_github.py --dry-run      # checks only

What it does
  1. Stages everything not excluded by .gitignore (git add -A).
  2. BLOCKS if a staged file is >= 95 MB and not tracked by Git LFS
     (GitHub rejects single files over 100 MB), or if an added line looks
     like a credential. Nothing is committed in that case.
  3. Commits, then pushes `HEAD` to origin/main with the GitHub CLI login
     (never force-pushes; a rejected push is reported, not overridden).

The repo is PUBLIC, so the guards matter. Exit code 0 = synced or nothing to
do; non-zero = blocked/failed (the message says why).
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BRANCH = "main"
REMOTE = "origin"
HARD_LIMIT = 95 * 1024 * 1024  # GitHub hard-rejects > 100 MB per file
WARN_LIMIT = 50 * 1024 * 1024  # GitHub warns above 50 MB

# Credential-looking strings (same family as the pre-publication scan).
SECRET_RE = re.compile(
    r"(sk-[A-Za-z0-9_-]{20,}|gh[pous]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}"
    r"|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|xox[baprs]-[A-Za-z0-9-]{10,}"
    r"|-----BEGIN [A-Z ]*PRIVATE KEY-----"
    r"|(?i:api[_-]?key|secret|password|passwd|token)[\"' ]*[:=][\"' ]*[A-Za-z0-9_\-]{16,})"
)
# Big generated text formats are skipped by the secret scan (as in the original scan).
SCAN_EXCLUDES = [":(exclude)*.svg", ":(exclude)*.html", ":(exclude)*.kicad_sch",
                 ":(exclude)*.jsonl", ":(exclude)*.log", ":(exclude)*.lock",
                 ":(exclude)package-lock.json"]


def gh_exe() -> str:
    return shutil.which("gh") or r"C:\Program Files\GitHub CLI\gh.exe"


def git(*args, check=True):
    p = subprocess.run(["git", *args], cwd=ROOT, text=True, capture_output=True,
                       encoding="utf-8", errors="replace")
    if check and p.returncode != 0:
        sys.exit(f"git {' '.join(args)} failed:\n{p.stderr.strip() or p.stdout.strip()}")
    return p


def lfs_tracked(path: str) -> bool:
    out = git("check-attr", "filter", "--", path, check=False).stdout
    return out.strip().endswith("lfs")


def staged_files():
    """[(status, path)] for added/modified/renamed files in the index."""
    out = git("diff", "--cached", "--name-status", "--no-renames", "-z", "--diff-filter=AM").stdout
    parts = [p for p in out.split("\0") if p]
    return list(zip(parts[0::2], parts[1::2]))


def size_problems(files):
    blocked, warned = [], []
    for _, path in files:
        full = ROOT / path
        try:
            size = full.stat().st_size
        except OSError:
            continue
        if size >= HARD_LIMIT and not lfs_tracked(path):
            blocked.append((path, size))
        elif size >= WARN_LIMIT and not lfs_tracked(path):
            warned.append((path, size))
    return blocked, warned


def secret_hits():
    """Scan added lines of the staged diff; returns [(file, lineno_in_diff, kind)]."""
    cmd = ["git", "diff", "--cached", "-U0", "--no-color", "--diff-filter=AM", "--",
           ".", *SCAN_EXCLUDES]
    proc = subprocess.Popen(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                            text=True, encoding="utf-8", errors="replace")
    hits, current = [], "?"
    for n, line in enumerate(proc.stdout, 1):
        if line.startswith("+++ b/"):
            current = line[6:].strip()
        elif line.startswith("+") and not line.startswith("+++"):
            if len(line) < 4000 and SECRET_RE.search(line):
                hits.append((current, n))  # never print the matched value
    proc.wait()
    return hits


def mb(n):
    return f"{n / 1e6:.1f} MB"


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("-m", "--message", help="commit message (default: auto summary)")
    ap.add_argument("--dry-run", action="store_true", help="run all checks, commit nothing")
    ap.add_argument("--skip-secret-scan", action="store_true",
                    help="only after manually confirming a secret-scan hit is a false positive")
    args = ap.parse_args()

    if (ROOT / ".git" / "index.lock").exists():
        sys.exit("Another git operation is running (.git/index.lock exists). Try again shortly.")

    git("add", "-A")
    files = staged_files()
    if not files:
        print("Nothing new to commit.")
        if not args.dry_run:
            push(args)  # still push any earlier local commits
        return

    blocked, warned = size_problems(files)
    if blocked:
        git("reset", "-q")
        print("BLOCKED: files >= 95 MB that are not Git LFS tracked (GitHub rejects > 100 MB):")
        for p, s in blocked:
            print(f"  {mb(s):>10}  {p}")
        print('Fix: git lfs track "<path>"  (then re-run), or add the path to .gitignore.')
        sys.exit(2)

    if not args.skip_secret_scan:
        hits = secret_hits()
        if hits:
            git("reset", "-q")
            print("BLOCKED: added lines look like credentials (values not shown):")
            for f, n in hits[:20]:
                print(f"  {f}  (diff line {n})")
            print("Remove the secret (or .gitignore the file). If it is a false positive, "
                  "re-run with --skip-secret-scan.")
            sys.exit(3)

    tops = sorted({p.split("/")[0] if "/" in p else p for _, p in files})
    print(f"Staged {len(files)} file(s) in: {', '.join(tops[:6])}{' ...' if len(tops) > 6 else ''}")
    for p, s in warned:
        print(f"  note: {mb(s)} (over GitHub's 50 MB warning level): {p}")

    if args.dry_run:
        git("reset", "-q")
        print("Dry run OK: checks passed, nothing committed.")
        return

    msg = args.message or f"Update workspace ({len(files)} files: {', '.join(tops[:4])})"
    git("commit", "-q", "-m", msg)
    print("Committed:", git("log", "--oneline", "-1").stdout.strip())
    push(args)


def push(args):
    helper = f'!"{gh_exe()}" auth git-credential'.replace("\\", "/")
    cmd = ["git", "-c", "credential.helper=", "-c", f"credential.helper={helper}",
           "-c", "http.postBuffer=524288000", "push", REMOTE, f"HEAD:refs/heads/{BRANCH}"]
    env = dict(os.environ, GIT_TERMINAL_PROMPT="0")
    p = subprocess.run(cmd, cwd=ROOT, text=True, capture_output=True,
                       encoding="utf-8", errors="replace", env=env)
    tail = (p.stderr or p.stdout).strip().splitlines()[-4:]
    print("\n".join(tail))
    if p.returncode != 0:
        print("PUSH FAILED (not forced). If 'rejected'/'non-fast-forward': the GitHub repo has "
              "changes not in this folder; pull/merge before retrying. If auth failed: run "
              f'"{gh_exe()}" auth login.')
        sys.exit(4)
    url = git("remote", "get-url", REMOTE, check=False).stdout.strip().removesuffix(".git")
    sha = git("rev-parse", "--short", "HEAD").stdout.strip()
    print(f"Pushed {sha} -> {url}/commit/{sha}")


if __name__ == "__main__":
    main()
