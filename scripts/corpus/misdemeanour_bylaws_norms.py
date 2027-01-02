#!/usr/bin/env python3
"""Writes norms.jsonl of the four misdemeanour bylaws of misdemeanour_bylaws.py (MH-2891).

  python3 scripts/corpus/misdemeanour_bylaws_norms.py

The norms are written by hand, after reading each article and form, in the .txt file next to this script: '@ <act>' starts an
act, then one line per norm: cite | modality | addressee | action | conditions | values | quote | refs. `cite` is '4.1.a' (čl. 4 st. 1
tač. a), '3..a' (čl. 3 tač. a, an article without numbered paragraphs) or 'F3' (Obrazac broj 3). Conditions and refs are separated
by ';'. The quote: empty, the whole provision without its number or letter; '#9-18 … #22', those paragraphs of a form; 'a...b', from the
words a to the words b; pieces are joined by ' … '. Run it again after a rebuild of the text. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
MODALITY = {"o": "obligation", "x": "prohibition", "p": "permission", "d": "definition", "c": "competence"}
RECORD = "authority keeping the misdemeanour records"
WHO = {
    "RB": "this Rulebook", "IN": "this Instruction", "CT": "court (sud)", "AB": "authorized body (ovlašteni organ)",
    "CA": "court or authorized body (sud ili ovlašteni organ)", "AG": "Agency (Agencija za identifikacione dokumente)",
    "RK": RECORD, "RN": RECORD + " (internal affairs body of the residence)", "RL": RECORD + " (competent registration court)",
    "UN": "authorized official of the organisational unit competent for misdemeanour proceedings (ovlašteno službeno lice organizacione jedinice)",
    "SE": "law enforcement section of the regional centre (Odsjek za provođenje propisa nadležnog regionalnog centra)",
    "SO": "authorized official of the law enforcement section of the regional centre (ovlašteno službeno lice Odsjeka za provođenje propisa)",
}
SHORT = {"PASSIVE": "the text names no actor (passive)", "ZOP": "Zakon o prekršajima", "ZZLP": "Zakon o zaštiti ličnih podataka",
         "ZUP": "Zakon o upravnom postupku"}


def expand(text: str) -> str:
    return re.sub(r"\b(PASSIVE|ZOP|ZZLP|ZUP)\b", lambda m: SHORT[m[1]], text)


def cite(text: str) -> str:
    if text[0] == "F":
        return f"Obrazac broj {text[1:]}"
    if text.startswith("Obrazac "):   # the entry's own name: "Obrazac UPISA" (MH-3482)
        return text
    art, st, item = (text.split(".") + ["", ""])[:3]
    return f"čl. {art}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")


def ident(text: str) -> str:
    if text[0] == "F":
        return f"obrazac-broj-{text[1:]}"
    if text.startswith("Obrazac "):
        return text.replace("Obrazac ", "obrazac-")
    art, st, item = (text.split(".") + ["", ""])[:3]
    return f"cl-{art}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")


def listed(text: str, separator: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(separator) if x.strip()]


def pick(text: str, choice: str, where: str) -> str:
    start, dots, end = choice.partition("...")
    i = text.find(start)
    j = text.find(end, i + len(start)) if dots else i
    if i < 0 or j < 0:
        sys.exit(f"{where}: not in the text: {choice}")
    return text[i:j + len(end)] if dots else start


def quote(entry: dict, article: str, choice: str) -> str:
    paragraphs = entry["paragraphs"]
    if choice.startswith("#"):
        spans = [c.strip("# ").partition("-") for c in choice.split(" … ")]
        return " … ".join(p for first, _, last in spans for p in paragraphs[int(first) - 1:int(last or first)])
    match = check_norms.ARTICLE.fullmatch(article)
    text, problem = check_norms.provision(paragraphs, match) if match else ("\n".join(paragraphs), None)
    if problem:
        sys.exit(problem)
    text = check_norms.norm_ws(text)
    if choice:
        return " … ".join(pick(text, c.strip(), article) for c in choice.split(" … "))
    return re.sub(r"^(\(\d+\)|[a-z]\)|\d+\)) ", "", text)


def value(text: str):
    return int(text) if text.isdigit() else text


def main() -> int:
    act, norms, seen, entries = "", {}, {}, {}
    for line in (HERE / "misdemeanour_bylaws_norms.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            act, seen = line[2:].strip(), {}
            rows = (CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries = {e["article"]: e for e in map(json.loads, rows)}
            norms[act] = []
            continue
        if not line or line.startswith("#"):
            continue
        f = [x.strip() for x in line.split(" | ")]
        if len(f) > 8:
            sys.exit(f"too many fields: {line}")
        key, mod, who, action, conditions, values, choice, refs = f + [""] * (8 - len(f))
        article, seen[key] = cite(key), seen.get(key, 0) + 1
        entry = entries[article if key[0] == "F" else article.split(" st. ")[0].split(" tač. ")[0]]
        norms[act].append({
            "id": f"{act}#{ident(key)}" + (f".{seen[key]}" if seen[key] > 1 else ""), "article": article, "modality": MODALITY[mod],
            "addressee": WHO.get(who, who), "action": expand(action), "conditions": listed(conditions, ";"),
            "values": {k: value(v) for k, v in (x.split("=") for x in values.split(", ") if x)}, "refs": listed(refs, ";"),
            "quote": quote(entry, article, choice)})
    for name, lines in norms.items():
        (CORPUS / name / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in lines), encoding="utf-8")
        print(name, len(lines), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
