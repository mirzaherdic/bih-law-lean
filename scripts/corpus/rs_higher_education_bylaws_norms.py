#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of four RS bylaws under the Zakon o visokom obrazovanju 67/20 (MH-3469).

  python3 scripts/corpus/rs_higher_education_bylaws_norms.py

The norms are written by hand, after reading each article, in rs_higher_education_bylaws_norms.txt, in the format of
rs_school_bylaws_norms.py: cite | modality | addressee | action | conditions | values | quote | further refs. Besides:
`P1` cites the entry "Prilog 1" as a whole; the quote `~7` is the seventh indent (alineja) of the item; the quote `@31` is
the row of field 31 of the nomenclature with the rows of its disciplines. Every indent of an item that cites one, and every
row of a field of the nomenclature, must be quoted by a norm.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from rs_hunting_norms import value  # noqa: E402
from rs_school_bylaws_norms import refs_of  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

ISSUE = "MH-3469"
LAW = "Zakon o visokom obrazovanju"
WHO = {
    "PR": "this Pravilnik", "H": "higher education institution",
    "HP": "higher education institution (private)",
    "HU": "higher education institution (founding a private university)",
    "MIN": "ministry (Ministarstvo za naučnotehnološki razvoj, visoko obrazovanje i informaciono društvo RS)",
    "M": "minister (ministar za naučnotehnološki razvoj, visoko obrazovanje i informaciono društvo RS)",
    "A": "accreditation agency (Agencija za visoko obrazovanje Republike Srpske)",
    "SV": "council (Savjet za visoko obrazovanje)",
    "REG": "Register of higher education institutions (Registar visokoškolskih ustanova)",
    "OF": "ministry (person authorised to keep the Register; ovlašćeno lice za vođenje Registra)",
    "AREA": "areas of education (oblasti obrazovanja)", "MB": "student register (matična knjiga studenata)",
}


def build(slug: str, lines: list[str]) -> list[str]:
    folder = HERE.parents[1] / "corpus" / "rs" / slug
    texts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen, indents, rows = [], [], {}, {}, set()
    for line in lines:
        cite, mod, who, action, conditions, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        if cite.startswith("P"):
            n, key = "", f"Prilog {cite[1:]}"
            unit, base = "\n".join(texts[key]), f"#prilog-{cite[1:]}"
        else:
            n, st, item = (cite.split(".") + ["", ""])[:3]
            key, paragraphs = f"čl. {n}", texts[f"čl. {n}"]
            if bool(st) != (len(paragraphs) > 1):
                raise SystemExit(f"{slug} {cite}: {len(paragraphs)} paragraphs")
            unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
            key += f" st. {st}" if st else ""
            base = f"#cl-{n}" + (f"-{st}" if st else "")
            if item:
                unit = check_norms.list_item_match(unit, item)[1].strip()
                key, base = f"{key} tač. {item}", f"{base}-t{item}"
            else:
                unit = re.sub(r"^\(\d+\) ", "", unit)
        if spec.startswith("~"):
            dashes = re.findall(r"^‒ (.*)$", unit, re.M)
            left = indents.setdefault(key, set(range(1, len(dashes) + 1)))
            left.remove(int(spec[1:]))
            quote = dashes[int(spec[1:]) - 1]
        elif spec.startswith("@"):
            found = [p for p in unit.split("\n") if re.match(rf"{spec[1:]}\d* \| ", p)]
            rows.update(found)
            quote = "\n".join(found)
        else:
            quote = cut(unit, spec, f"{slug} {cite}")
        refs = [] if more.startswith("=") or not n else refs_of(quote, n)
        refs += [re.sub(r"^L (?=\d)", f"{LAW} čl. ", r.strip()) for r in more.lstrip("=").split(";") if r.strip()]
        full = f"rs/{slug}{base}"
        seen[full] = seen.get(full, 0) + 1
        nid = full + (f".{seen[full]}" if seen[full] > 1 else "")
        norms.append({"id": nid, "article": key, "modality": MODALITY[mod], "addressee": WHO.get(who, who), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()],
                      "values": {k.strip(): value(v.strip()) for k, v in (p.split("=", 1) for p in values.split(";") if p.strip())},
                      "refs": [r for r in dict.fromkeys(refs) if r != key], "quote": quote})
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": "Read: the norm's action or conditions hold every item of the list", "issue": ISSUE})
    for key, left in indents.items():
        if left:
            raise SystemExit(f"{slug} {key}: no norm quotes the indents {sorted(left)}")
        records.append({"provision": key, "status": "covered", "norms": [x["id"] for x in norms if x["article"] == key],
                        "note": "Read: one norm for each indent (alineja); the lines '1.', '2.', … are the titles of the standards", "issue": ISSUE})
    if rows:
        missed = [p for p in texts["Prilog 1"] if re.match(r"\d\d+ \| ", p) and p not in rows]
        if missed:
            raise SystemExit(f"{slug}: rows without a norm: {missed}")
    for name, out in (("norms", norms), ("coverage", records)):
        (folder / f"{name}.jsonl").unlink(missing_ok=True)
        if out:
            (folder / f"{name}.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in out), encoding="utf8")
    problems = check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or f"rs/{slug}: {len(norms)} norms, {len(records)} records; check_norms: no problem")
    return problems


def main() -> int:
    acts: dict[str, list[str]] = {}
    for line in (HERE / "rs_higher_education_bylaws_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("== "):
            acts[line[3:].strip()] = lines = []
        elif line and not line.startswith("#"):
            lines.append(line)
    return 1 if [p for slug, lines in acts.items() for p in build(slug, lines)] else 0


if __name__ == "__main__":
    sys.exit(main())
