#!/usr/bin/env python3
"""Inspect the exact built app supplied by the caller, without launching it."""
import argparse
from pathlib import Path
from release_support import verify_release

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("app", type=Path)
try:
    metadata = verify_release(parser.parse_args().app)
except (ValueError, OSError) as error:
    raise SystemExit(str(error))
print("PASS release scope, versions, executables, icon, and fixture exclusion:", metadata["version"])
