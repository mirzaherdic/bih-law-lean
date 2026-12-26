#!/usr/bin/env python3
"""The regression cases of the model pilot (MH-2329): cases.json (fields) and fixtures/fixed.lean (proofs).

  regress.py prompt            prints the field-extraction task, with the provisions' text, for one model
  regress.py check ANSWER.json compares an answer with the expected fields; exit 1 when one differs

The proofs are checked by proof_guard.py. An answer is one JSON object: case id -> field -> value.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CASES = json.loads((Path(__file__).resolve().parent / "cases.json").read_text(encoding="utf8"))["cases"]


def prompt():
    out = ["Read each provision and fill in its fields. Answer with one JSON object only: case id -> field -> value. "
           "Use only the text given here."]
    for case in CASES:
        text = subprocess.run([sys.executable, "scripts/show.py", "article", case["act"], case["article"]], cwd=ROOT,
                              capture_output=True, text=True, check=True).stdout.strip()
        fields = "\n".join(f"- {name}: {what}" for name, (what, _) in case["fields"].items())
        out.append(f"## {case['id']}\n\n{text}\n\nFields:\n{fields}")
    return "\n\n".join(out)


def differences(answer):
    """Fields that differ from the expected ones; a missing or extra field, or one of another type, differs."""
    found = []
    for case in CASES:
        given = answer.get(case["id"]) if isinstance(answer, dict) else None
        given = given if isinstance(given, dict) else {}
        for name, (_, expected) in case["fields"].items():
            value = given.get(name)
            if value != expected or isinstance(value, bool) != isinstance(expected, bool):
                turned = name in case.get("reversed", {}) and value == case["reversed"][name]
                found.append(f"{case['id']}.{name}: {value!r}, expected {expected!r}" + (" (rule reversed)" if turned else ""))
        found += [f"{case['id']}.{name}: unknown field" for name in given if name not in case["fields"]]
    return found


def main(argv):
    if argv == ["prompt"]:
        print(prompt())
        return 0
    if len(argv) == 2 and argv[0] == "check":
        text = Path(argv[1]).read_text(encoding="utf8")
        match = re.search(r"\{.*\}", text, re.S)
        found = differences(json.loads(match[0]) if match else {})
        total = sum(len(c["fields"]) for c in CASES)
        print("\n".join(found + [f"{total - len(found)}/{total} fields right"]))
        return 1 if found else 0
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
