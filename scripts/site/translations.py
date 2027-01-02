#!/usr/bin/env python3
"""The Bosnian text of the findings for the website (MH-2644).

    python3 scripts/site/translations.py            # coverage: current, stale and missing translations
    python3 scripts/site/translations.py --json     # the same, machine-readable
    python3 scripts/site/translations.py --check    # exit 1 on a broken file (a stale or missing one is only counted)

The finding (`findings/records/`) stays canonical and in English. `findings/translations/bs/<id>.json` holds its Bosnian
text: `source`, the fingerprint of the English text it was made from, and `text`, one entry per field of `fields()`. When
the English changes the fingerprint no longer matches, the translation is stale and the Bosnian page shows the title
it has and says that the explanation is being translated; it never shows English instead. scripts/site/translate.py makes
and renews translations.
"""
import argparse
import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
RECORDS = ROOT / "findings" / "records"
BOSNIAN = ROOT / "findings" / "translations" / "bs"

ID = re.compile(r"\b(?:BIH|MH)-\d+")
CODE = re.compile(r"(?:https?://\S+|\b[\w.-]+/[\w./…*-]+|\bBihLaw(?:\.\w+)+|\b\w+_\w+\b|\b\w+\.(?:json|jsonl|md|py|lean)\b)")
WORDS = re.compile(r"[a-z]+/[a-z-]*")     # "yes/no", "corpus/": words, not a name to keep
NUMBER = re.compile(r"\d+")
QUOTE = re.compile(r"(?<!\w)'([^'\n]{3,}?)'(?!\w)|\"([^\"\n]{3,}?)\"|«([^»\n]{3,}?)»|“([^”\n]{3,}?)”")
ENGLISH = re.compile(r"\b(?:the|and|of|with|which|not|that|this|from|are|was|were|has|have|by|for|when|whose|under|than)\b", re.I)

MIXED = re.compile(r"\b(?=\w*[a-zčćšžđ])(?=\w*[\u0400-\u04ff])[^\W\d_]+\b", re.I)


def fields(f: dict) -> dict[str, str]:
    """The English text of a finding that a reader sees, by name; a defect's references and terms in law are not prose."""
    out = {"title": f["title"], "explanation": f["explanation"]}
    if f.get("rejected_reason"):
        out["rejected_reason"] = f["rejected_reason"]
    for key, value in (f.get("defect") or {}).items():
        if key == "term" or key.endswith(("_norm", "_norms")):
            continue
        for i, v in enumerate(value if isinstance(value, list) else [value]):
            if isinstance(v, str):
                out[f"defect.{key}.{i}"] = v
    for i, term in enumerate(f.get("open_terms") or []):
        out[f"open_terms.{i}.decided_by"] = term["decided_by"]
        out[f"open_terms.{i}.why"] = term["why"]
    return out


def fingerprint(text: str) -> str:
    return hashlib.sha256(text.encode("utf8")).hexdigest()[:16]


def sources(f: dict) -> dict[str, str]:
    return {name: fingerprint(text) for name, text in fields(f).items()}


def load(directory: Path = BOSNIAN) -> dict[str, dict]:
    return {p.stem: json.loads(p.read_text(encoding="utf8")) for p in sorted(directory.glob("BIH-*.json"))}


def current(f: dict, translation: dict | None) -> dict[str, str]:
    """The Bosnian fields made from the finding's present English text."""
    if not translation:
        return {}
    return {name: translation["text"][name] for name, mark in sources(f).items()
            if translation["source"].get(name) == mark and translation["text"].get(name)}


def state(f: dict, translation: dict | None) -> str:
    done = len(current(f, translation))
    return "current" if done == len(fields(f)) else "stale" if translation else "missing"


def plain(text: str) -> str:
    return CODE.sub(" ", ID.sub(" ", text))


def quotes(text: str) -> list[str]:
    return [next(filter(None, m)) for m in QUOTE.findall(text)]


def problems(f: dict, name: str, english: str, bosnian: str) -> list[str]:
    """What a translation visibly lost or added: ids, code, numbers and the words quoted from a law must survive."""
    out = []
    for what, rx in (("ids", ID), ("names and paths", CODE)):
        a, b = ({x.rstrip(".,;:)") for x in rx.findall(t)} for t in (english, bosnian))
        a = {x for x in a if not WORDS.fullmatch(x)}
        if a - b:
            out.append(f"{what} missing: {sorted(a - b)[:5]}")
    a, b = (Counter(NUMBER.findall(plain(t))) for t in (english, bosnian))
    if a != b:
        out.append(f"numbers differ: missing {dict(a - b)}, added {dict(b - a)}")
    law = " ".join(n["quote"] for n in f["norms"])
    for q in quotes(english):
        original = q in law or (re.search(r"[čćšžđČĆŠŽĐ\u0400-\u04ff]", q) and not ENGLISH.search(q))
        if original and q not in bosnian:
            out.append(f"quote not kept: {q[:80]!r}")
    rest = plain(QUOTE.sub(" ", bosnian))
    if found := ENGLISH.findall(rest):
        out.append(f"English left: {sorted(set(w.lower() for w in found))[:6]}")
    if mixed := [w for w in MIXED.findall(bosnian) if w not in english]:     # some sources mix them
        out.append(f"Latin and Cyrillic letters in one word: {mixed[:3]}")
    if len(english) > 200 and not 0.7 < len(bosnian) / len(english) < 1.5:
        out.append(f"length {len(bosnian)} for {len(english)}")
    return [f"{name}: {p}" for p in out]


def coverage(findings: list[dict], translations: dict[str, dict]) -> dict:
    by: dict[str, list[str]] = {"current": [], "stale": [], "missing": []}
    for f in findings:
        by[state(f, translations.get(f["id"]))].append(f["id"])
    return {"findings": len(findings), **{k: len(v) for k, v in by.items()},
            "without_current_translation": sorted(by["stale"] + by["missing"]),
            "unknown": sorted(set(translations) - {f["id"] for f in findings})}


def records() -> list[dict]:
    return [json.loads(p.read_text(encoding="utf8")) for p in sorted(RECORDS.glob("BIH-*.json"))]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    findings, translations = records(), load()
    report = coverage(findings, translations)
    if a.json:
        print(json.dumps(report, indent=1))
    broken = [f"{i}: no such finding" for i in report["unknown"]]
    for i, t in translations.items():
        if set(t) != {"id", "source", "text"} or t["id"] != i or set(t["source"]) != set(t["text"]):
            broken.append(f"{i}: must hold id, source and text, with the same fields in both")
    for b in broken:
        print(b, file=sys.stderr)
    if not a.json:
        print(f"Bosnian website text: {report['current']} of {report['findings']} findings current, "
              f"{report['stale']} stale, {report['missing']} missing")
    return 1 if a.check and broken else 0


if __name__ == "__main__":
    sys.exit(main())
