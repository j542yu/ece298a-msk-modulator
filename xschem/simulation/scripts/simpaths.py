"""simpaths.py: shared path helpers for the scripts in xschem/simulation/scripts.

Layout assumed:
  xschem/simulation/scripts/   <- this file and every summary script
  xschem/simulation/results/   <- every PNG / Markdown / CSV the scripts write
Paths are anchored to this file, so the scripts work from any working directory.
"""
import os, re

SCRIPTS = os.path.dirname(os.path.abspath(__file__))
SIM = os.path.dirname(SCRIPTS)
RESULTS = os.path.join(SIM, "results")
MODES = ("all", "mm", "glob")


def find_input(path):
    """Return path as given if it exists, else look for it in scripts/, simulation/ and results/."""
    if os.path.exists(path) or os.path.isabs(path):
        return path
    for base in (SCRIPTS, SIM, RESULTS):
        p = os.path.join(base, path)
        if os.path.exists(p):
            return p
    return path


def mode_of(name, default="all"):
    """'mc_dac_mm', 'mc_op_amp_glob/', 'mc_dac_all/mc_*' -> 'mm', 'glob', 'all'."""
    for part in reversed(re.split(r"[/\\]", name.rstrip("/\\"))):
        m = re.search(r"_(all|mm|glob)$", part)
        if m:
            return m[1]
    return default


def out_path(name):
    """Bare file names go to results/; names with a directory are kept as given."""
    os.makedirs(RESULTS, exist_ok=True)
    return name if os.path.dirname(name) else os.path.join(RESULTS, name)
