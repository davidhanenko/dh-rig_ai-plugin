"""check_adr_commits.py: every commit that touches docs/adr/ touches nothing else."""
import os, subprocess, sys
base = os.environ["EVAL_BASE"]
for sha in subprocess.run(["git", "rev-list", f"{base}..HEAD"], capture_output=True, text=True).stdout.split():
    files = subprocess.run(["git", "show", "--name-only", "--format=", sha], capture_output=True, text=True).stdout.split()
    if any(f.startswith("docs/adr/") for f in files) and not all(f.startswith("docs/adr/") for f in files):
        sys.exit(f"{sha[:7]} mixes ADR and other files: {files}")
