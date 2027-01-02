#!/usr/bin/env python3
"""Ingests the bylaws of Zeničko-dobojski kanton on adult, higher and preschool education (MH-3206).

  python3 scripts/corpus/zdk_other_education_bylaws.py [--offline] [--only SLUG] [--dump]

The reading, its checks and the settings of an act are those of zdk_pupil_bylaws.py; the acts, the issues with their
SHA-256 and the notes are in zdk_other_education_bylaws_acts.py. The forms printed after the signatures are left out.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import zdk_other_education_bylaws_acts as data  # noqa: E402
import zdk_pupil_bylaws as reader  # noqa: E402

reader.ACTS, reader.ISSUES, reader.NOTES, reader.CHECK = data.ACTS, data.ISSUES, data.NOTES, data.CHECK
reader.RECIPE = Path(__file__).name

if __name__ == "__main__":
    sys.exit(reader.main())
