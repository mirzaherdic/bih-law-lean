#!/usr/bin/env python3
"""Writes norms.jsonl of the three sets of standards of the RS Agency for Higher Education (Službeni glasnik RS 73/26; MH-3467).

  python3 scripts/corpus/rs_higher_education_standards_norms.py [--residue] [--compare]

The norms are written by hand, after reading each guideline, in rs_higher_education_standards_norms/*.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | refs. '@ Prilog I' opens an entry; a cite is a numbered point of it ('6.3'),
'S' for a statement printed without a number (cited by the entry alone), or a point of the decision ('I') under '@ čl.'. Quotes are written
in Latin and copied in the script of articles.jsonl: none is the whole point without its number, 'a...b' runs from the words a to the words
b, ' // ' joins pieces. '= 5.1.10 < I:6.6' writes the norms of point 6.6 of the initial standards (I; U: institutions; II: joint studies)
for point 5.1.10, whose text is the same but for what '| old => new' after it changes in their lines ('; ' between changes). Every norm of an annex gets its standard's scope (SCOPE) as the last condition.
--residue prints the text of each entry no quote holds, apart from titles; --compare the word differences of the points written with '='.
"""
import difflib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
STEM = "rs/odluka-o-usvajanju-standarda-za-"
ACTS = (("initial", STEM + "pocetnu-akreditaciju-visokoskolskih-ustanova-i-studijskih-programa"),
        ("institutions", STEM + "akreditaciju-visokoskolskih-ustanova-republike-srpske"),
        ("programmes", STEM + "akreditaciju-studijskih-programa-prvog-i-drugog-ciklusa-studija"))
KEYS = {("initial", "Prilog I"): "I", ("initial", "Prilog II"): "II", ("institutions", "Prilog"): "U", ("programmes", "Prilog"): "P"}
SCOPE = {"I": "standard for initial accreditation", "II": "standard for the initial accreditation of a joint study of domestic and foreign institutions",
         "U": "standard for the accreditation of a higher education institution", "P": "standard for the accreditation of a study programme of the first or second cycle"}
MODALITY = {"o": "obligation", "x": "prohibition", "p": "permission", "d": "definition", "c": "competence"}
NOTES = {"PASS": "the text names no actor (passive)"}
WHO = {
    "DEC": "this Decision", "H": "higher education institution", "HJ": "higher education institution (partner in a joint study programme)", "UNI": "university",
    "HPRIV": "higher education institution (not founded and run with means of the budget of Republika Srpska)", "F": "founder",
    "TEMP": "higher education institution (temporary governing body; privremeni organ upravljanja)", "GB": "higher education institution (governing body; organ upravljanja)",
    "T": "teacher (at a higher education institution; nastavnik)", "A": "associate (at a higher education institution; saradnik)",
    "TCLIN": "teacher (clinical branches of medical sciences, employed part-time at the higher education institution)",
    "ASSESS": "accreditation agency (Agencija za visoko obrazovanje Republike Srpske)", "AG": "accreditation agency (Agencija za visoko obrazovanje Republike Srpske)",
    "STU": "student", "CAND": "candidate for enrolment (kandidat za upis)", "STAFF": "academic staff member (akademsko osoblje)", "SCI": "person elected to a scientific title (lice izabrano u naučno zvanje)",
}
LATIN = dict(zip("абвгдђежзијклмнопрстћуфхцчш", "abvgdđežzijklmnoprstćufhcčš")) | {"љ": "lj", "њ": "nj", "џ": "dž"}
TITLE = re.compile(r"Стандард \d+:$|СТАНДАРД \d+:|Захтјев \d\.\d\.?:? |Смјернице за прим|Смjернице за прим|\d+\. |Овај стандард усклађен је|4\.[12]\. Смјернице")


def latin(c: str) -> str:
    low = c.lower()
    return c if low not in LATIN else LATIN[low] if c == low else LATIN[low].capitalize()


def piece(text: str, spec: str, start: int, where: str) -> tuple[int, int]:
    """The span of `text` (Cyrillic) that the Latin words 'a' or 'a...b' name, from `start` on."""
    index = [i for i, c in enumerate(text) for _ in latin(c)]
    flat = "".join(" " if c == "\n" else latin(c) for c in text)
    offset = index.index(start) if start < len(text) else len(flat)
    first, _, last = spec.partition("...")
    a = flat.find(first, offset)
    if a < 0:
        raise SystemExit(f"{where}: not in the text: {first!r}")
    b = flat.find(last, a + (len(first) if last else 0)) if last else a
    if b < 0:
        raise SystemExit(f"{where}: not in the text after {first!r}: {last!r}")
    end = b + len(last or first)
    return index[a], index[end - 1] + 1


def spans(text: str, spec: str, where: str) -> list[tuple[int, int]]:
    if not spec:
        number = re.match(r"(?:\d+\.)+\s|[IV]+\s", text)
        return [(number.end() if number else 0, len(text))]
    out: list[tuple[int, int]] = []
    for part in spec.split(" // "):
        out.append(piece(text, part, out[-1][1] if out else 0, where))
    return out


def number(v: str) -> int | float | str:
    return int(v) if re.fullmatch(r"\d+", v) else float(v) if re.fullmatch(r"\d+\.\d+", v) else v


def main() -> int:
    source: dict[tuple[str, str], tuple[str, list[list[str]]]] = {}   # (entry key, point) -> its text and its rows
    failed = False
    for name, act in ACTS:
        folder = CORPUS / act
        entries = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
        held: dict[tuple[str, int], list[tuple[int, int]]] = {}
        norms, seen, entry = [], {}, ""
        for line in (HERE / "rs_higher_education_standards_norms" / f"{name}.txt").read_text(encoding="utf8").splitlines():
            if not line or line.startswith("#"):
                continue
            if line.startswith("@ "):
                entry = line[2:].strip()
                continue
            key = KEYS.get((name, entry), "")
            if line.startswith("= "):
                head, _, changes = line[2:].partition("|")
                cite, _, origin = (x.strip() for x in head.partition("<"))
                other, rows = source[tuple(origin.split(":"))]
                rows = [list(r) for r in rows]
                for change in filter(None, (c.strip() for c in changes.split("; "))):
                    old, _, new = (x.strip() for x in change.partition("=>"))
                    if not any(old in cell for r in rows for cell in r):
                        raise SystemExit(f"{name} {cite}: nothing to change: {old!r}")
                    rows = [[cell.replace(old, new) for cell in r] for r in rows]
                if "--compare" in sys.argv:
                    mine = next(p for p in entries[entry] if p.startswith(cite + ". "))
                    a, b = other.split()[1:], mine.split()[1:]
                    diff = [f"-[{' '.join(a[i:j])}] +[{' '.join(b[k:m])}]" for tag, i, j, k, m in difflib.SequenceMatcher(None, a, b, False).get_opcodes() if tag != "equal"]
                    print(f"{key}:{cite} < {origin}:", "".join(map(latin, "  ".join(diff))) or "same")
            else:
                f = [x.strip() for x in line.split("|")] + [""] * 8
                cite, rows = f[0], [f[1:8]]
            for mod, who, action, conds, values, spec, refs in rows:
                where = f"{name} {entry} {cite}"
                if entry == "čl.":
                    article, paragraphs = f"čl. {cite}", entries[f"čl. {cite}"]
                    position, base = 0, f"{act}#cl-{cite}"
                elif cite == "S":
                    article, paragraphs, base = entry, entries[entry], f"{act}#" + entry.lower().replace("prilog i", "prilog-I").replace("Ii", "II")
                    first = spec.split("...")[0].split(" // ")[0]
                    position = next((i for i, p in enumerate(paragraphs) if not re.match(r"\d+\.\d|\d+\. |СТАНДАРД|Захтјев", p) and first in "".join(map(latin, p))), None)
                    if position is None:
                        raise SystemExit(f"{where}: no statement with {first!r}")
                else:
                    article, paragraphs = f"{entry} tač. {cite}", entries[entry]
                    (position,) = [i for i, p in enumerate(paragraphs) if re.match(re.escape(cite) + r"\.\s", p)]
                    source.setdefault((key, cite), (paragraphs[position], []))[1].append([mod, who, action, conds, values, spec, refs])
                    base = f"{act}#prilog" + (f"-{entry.split()[1]}" if " " in entry else "") + "-t" + cite.replace(".", "-")
                text = paragraphs[position]
                found = spans(text, spec, where)
                held.setdefault((article.split(" tač.")[0], position), []).extend(found)
                seen[base] = seen.get(base, 0) + 1
                norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": article, "modality": MODALITY[mod],
                              "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")) if who.split(";")[0].strip() in WHO else who,
                              "action": action,
                              "conditions": [NOTES.get(c.strip(), c.strip()) for c in conds.split(";") if c.strip()] + ([SCOPE[key]] if key else []),
                              "values": {k.strip(): number(v.strip()) for k, v in (p.split("=", 1) for p in values.split(";") if p.strip())},
                              "refs": [r.strip() for r in refs.split(";") if r.strip()],
                              "quote": " … ".join(" ".join(text[a:b].split()) for a, b in found)})
        (folder / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in norms), encoding="utf8")
        for art, paragraphs in entries.items():
            for i, text in enumerate(paragraphs):
                if art == "preambula" or TITLE.match(text) and not re.match(r"\d+\.\d", text) or re.match(r"4\.[12]\. Смјернице", text):
                    continue
                marks = bytearray(len(text))
                for a, b in held.get((art, i), []):
                    marks[a:b] = b"\1" * (b - a)
                left = re.sub(r"\n+", " ", "".join(c if not m else "\n" for c, m in zip(text, marks)))
                left = re.sub(r"^(?:\d+\.)+\s*|^[IV]+ ", "", left).strip(" ,.;:\n–-•")
                if (art, i) not in held:
                    print(f"{name} {art} [{i}]: no norm: {text[:80]}")
                    failed = True
                elif "--residue" in sys.argv and re.search(r"\w{3}", left):
                    print(f"{name} {art} [{i}] {text[:7]}: left: {''.join(map(latin, left))[:400]}")
        problems = check_norms.check(folder, folder / "norms.jsonl")
        failed = failed or bool(problems)
        print("\n".join(problems[:40]) or f"{act}: {len(norms)} norms; check_norms: no problem")
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
