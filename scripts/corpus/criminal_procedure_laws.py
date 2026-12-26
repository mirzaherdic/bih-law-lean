#!/usr/bin/env python3
"""Ingests the criminal procedure codes and the laws on the execution of criminal sanctions of the state, RS and Brčko
(MH-92). The FBiH acts are in corpus/fbih already (MH-1289, MH-1310).

  python3 scripts/corpus/criminal_procedure_laws.py [--offline] [--only KEY]

  state-zkp    Zakon o krivičnom postupku Bosne i Hercegovine: the Parliamentary Assembly's unofficial consolidated text
               (parlament.ba, March 2023, to 65/18), without the words it prints struck through (struck_text.py).
  state-ziks   Zakon BiH o izvršenju krivičnih sankcija, pritvora i drugih mjera: the official consolidated text 22/16.
  brcko-zkp    Zakon o krivičnom postupku Brčko distrikta BiH: the official consolidated text 33/13 with 27/14, 3/19 and
               16/20 applied.
  brcko-ziks   Zakon o izvršenju krivičnih sankcija, pritvora i drugih mjera u Brčko distriktu BiH, 31/11.
  rs-zkp       Zakon o krivičnom postupku Republike Srpske, 53/12, with 91/17, 66/18 and 15/21 applied (Cyrillic).
  rs-ziks      Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske, 63/18, with 55/23 and 29/26 applied.

Each act is built by procurement.build_act: "read" gives the act's lines with its titles taken out (division_titles.py),
"fix" writes the titles on the split articles and adds the deleted ones. The notes and the sources are in
criminal_procedure_notes.py, the edits of the amending laws in scripts/corpus/amendments/<jurisdiction>-<slug>.json.
--offline uses the originals in each act's raw/ folder. Python 3 standard library only.
"""
import argparse
import difflib
import io
import json
import re
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import criminal_procedure_notes as notes  # noqa: E402
import division_titles  # noqa: E402
import doc_text  # noqa: E402
import fetch_act  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import rs_education  # noqa: E402
import struck_text  # noqa: E402

LETTERHEAD = re.compile(r"^(BOSNA I HERCEGOVINA|БОСНА И ХЕРЦЕГОВИНА|Brčko distrikt BiH Брчко|SKUPŠTINA$|BRČKO DISTRIKTA BiH$|"
                        r"СКУПШТИНА$|БРЧКО ДИСТРИКТА БиХ$|(Mladena|Младена) (Maglova|Маглова) 2)")
TOKEN = re.compile(r"\(\d+\)|\d+\)|\d+\.|(?<!\w)[а-шђјљњћџa-z]\)|\w+")
NUMERAL = re.compile(r"(\b[IVXL]{2,}(?=[a-z]?\b))")   # Roman numerals stay in Latin letters
ITEM = re.compile(r"[а-шђјљњћџ]\)")
LABEL = re.compile(r"^(\(\d+\)|\d+\)|\d+\.|[а-шђјљњћџa-z]\))$")


def read_file(raw: bytes, name: str) -> list[str]:
    if raw[:4] == b"%PDF":
        return labour_bylaws.text_lines({}, raw)
    return fetch_act.lines_of(raw, name, "", word_numbering=True)


def original(act: dict, file: str, url: str, offline: bool) -> bytes:
    path = procurement.folder(act) / "raw" / file
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(url))
    return path.read_bytes()


def correct(act: dict, lines: list[str]) -> list[str]:
    """"corrected": (as extracted, as it reads), each standing exactly once (or the given number of times)."""
    text = "\n".join(lines)
    for old, new, *count in act.get("corrected", []):
        if text.count(old) != (count[0] if count else 1):
            raise SystemExit(f"{act['slug']}: {old!r} stands {text.count(old)} times")
        text = text.replace(old, new)
    return text.split("\n")


def number_lines(act: dict, lines: list[str], copy: list[str]) -> list[str]:
    """Puts the paragraph and item numbers a Word file lost back from a copy of the gazette text. The copy must hold the
    same words in the same order; what it has besides them must be numbers, each at the start of one of the lines."""
    ours = [(m.group(), i, m.start() == 0) for i, line in enumerate(lines) for m in TOKEN.finditer(line)]
    theirs = TOKEN.findall("\n".join(copy))
    same = difflib.SequenceMatcher(None, [t.casefold() for t, _, _ in ours], [t.casefold() for t in theirs], autojunk=False)
    out, problems = list(lines), []
    for tag, i, j, m, n in same.get_opcodes():
        if tag == "equal":
            continue
        added = theirs[m:n]
        if tag == "insert" and all(LABEL.match(t) for t in added) and len(added) == 1 and ours[i][2]:
            out[ours[i][1]] = added[0] + " " + out[ours[i][1]]
        elif (tag == "replace" and len(added) == 1 and LABEL.match(added[0]) and ours[i][2]):
            problems.append(f"number {ours[i][0]} where the copy has {added[0]}: {lines[ours[i][1]][:60]!r}")
        else:
            problems.append(f"{tag} {' '.join(t for t, _, _ in ours[i:j])[:80]!r} => {' '.join(added)[:80]!r} "
                            f"near {lines[ours[min(i, len(ours) - 1)][1]][:60]!r}")
    allowed = act.get("copy_differences", [])
    if problems != allowed:
        raise SystemExit(f"{act['slug']}: the copy differs:\n  " + "\n  ".join(problems))
    return out


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    raw = original(act, act["file"], act["url"], offline)
    if act.get("struck"):
        lines = struck_text.without_struck(struck_text.struck_lines(raw))
        lines = [y for y in (re.sub(rf"[\s{struck_text.MARK}]+", " ", x).strip() for x in lines) if y]
        lines = [line.replace("lј", "lj").replace("nј", "nj") for line in lines]   # a Cyrillic ј inside Latin words
    else:
        lines = [re.sub(r"\s+", " ", line).strip() for line in read_file(raw, act["file"])]
    # the digraphs ǋ and ǈ in titles in capitals
    lines = [re.sub(r"(?<=[A-ZČĆŽŠĐ])([NL])j(?=[A-ZČĆŽŠĐ])", r"\1J", line) for line in lines]
    lines = labour_bylaws.cut(act, lines)
    for done in ("drop", "end"):   # procurement.prepare cuts again
        act.pop(done, None)
    lines = [line for line in correct(act, lines) if line]
    if act.get("copy"):
        copy = read_file(original(act, act["copy"]["file"], act["copy"]["url"], offline), act["copy"]["file"])
        lines = number_lines(act, lines, labour_bylaws.cut({**act["copy"], "slug": act["slug"]}, copy))
        lines = [line for line in correct({**act, "corrected": act.get("corrected_after", [])}, lines) if line]
    joined = []
    if act.get("cyrillic"):
        joined = [k for k in range(1, len(lines)) if re.match(r"[а-шђјљњћџ]", lines[k]) and not ITEM.match(lines[k])]
        for k in reversed(joined):
            lines[k - 1:k + 1] = [lines[k - 1] + " " + lines[k]]
        lines = ["".join(part if NUMERAL.fullmatch(part) else rs_education.lookalikes(part)[0]
                         for part in NUMERAL.split(line)) for line in lines]
        lines = [re.sub(r"^a\)", "а)", line) for line in lines]   # a Latin letter for the first item
    lines, act["found"] = division_titles.take(lines, act["levels"], act.get("sections", []),
                                               frozenset(act.get("plain", ())), act["layout"].get("title_above", False))
    lost = [line for line in lines if line in act.get("plain", ()) or any(re.match(p, line) for p in act["levels"])]
    if lost:
        raise SystemExit(f"{act['slug']}: titles left in the text: {lost}")
    for before, idents in act.get("deleted", []):   # articles the source leaves out or prints struck through as a whole
        at = lines.index(before)
        lines[at:at] = [x for ident in idents for x in (f"Član {ident[4:]}.", "(brisano)")]
    return [act["start"], *lines], [f"Lines the source breaks inside a sentence joined: {len(joined)}."] if joined else []


def fix(act: dict, articles: list[dict]) -> list[str]:
    deleted = {ident for _, idents in act.get("deleted", []) for ident in idents}
    division_titles.attach([a for a in articles if a["article"] not in deleted], act["found"])
    for i, a in enumerate(articles):
        if a["article"] in deleted:
            articles[i] = {"article": a["article"], "part": articles[i - 1]["part"], "paragraphs": []}
        elif a["article"] in act.get("emptied", {}):   # "Član 340 brisan Zakonom …": the source prints the deletion
            if a["paragraphs"] != [act["emptied"][a["article"]]]:
                raise SystemExit(f"{act['slug']}: {a['article']} reads {a['paragraphs']}")
            a["paragraphs"] = []
    for ident, last in act.get("no_full_stop", {}).items():   # a stop added by "corrected_after" to end the paragraph
        a = next(a for a in articles if a["article"] == ident)
        if not a["paragraphs"][-1].endswith(last + "."):
            raise SystemExit(f"{act['slug']}: {ident} ends otherwise: {a['paragraphs'][-1][-60:]!r}")
        a["paragraphs"][-1] = a["paragraphs"][-1][:-1]
    return []


def cyrillic_reader(raw: bytes) -> list[str]:
    """An amending law of the RS (Latin adopted text) in Cyrillic, the script of the code it amends."""
    return ["".join(part if NUMERAL.fullmatch(part) else rs_education.cyrillic(part) for part in NUMERAL.split(line))
            for line in read_file(raw, "act.zip")]


def plain_reader(raw: bytes) -> list[str]:
    if raw[:2] == b"PK":
        with zipfile.ZipFile(io.BytesIO(raw)) as z:
            name = z.namelist()[0]
            if name.endswith(".doc"):   # 29/26 numbers the items of čl. 53 and 54 with Word's automatic numbers
                return fetch_act.normalise("\n".join(doc_text.doc_paragraphs(z.read(name))))
    return [line for line in read_file(raw, "act.zip") if not LETTERHEAD.match(line)]


def build(key: str, offline: bool) -> None:
    act = notes.ACTS[key]
    act.setdefault("amendments", [])
    act |= {"read": read, "fix": fix}
    reader = cyrillic_reader if act.get("cyrillic") else plain_reader
    procurement.reader, saved = (lambda _: reader), procurement.reader
    try:
        procurement.build_act(act, offline)
    finally:
        procurement.reader = saved
    if act.get("consolidation"):
        path = procurement.folder(act) / "meta.json"
        meta = json.loads(path.read_text(encoding="utf8"))
        meta["consolidation"] = act["consolidation"]
        path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(notes.ACTS))
    args = parser.parse_args()
    for key in notes.ACTS:
        if args.only in (None, key):
            build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
