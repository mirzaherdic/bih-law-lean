#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS law on the rights of veterans, war invalids and families of fallen veterans
(MH-3256: čl. 1 to 78; MH-3257: čl. 79 to 134).

  python3 scripts/corpus/rs_veterans_norms.py

The norms are written by hand, after reading each article, in scripts/corpus/rs_veterans_norms/<first article>.txt (read in the order of
the articles). One line per norm: cite | modality | addressee | action, then in any order
c: conditions | v: values | q: quote | r: refs. `cite` is '4.1' (čl. 4 st. 1). q: '@3' is the third item of the provision's list, 'a...b' the
text from the words a to the words b, pieces are joined by ' … '; left out, the whole provision. Lists lettered in Cyrillic have no `tač.`
form: a norm quoting one item gets its letter, in Latin, at the end of `action`. '= cite | note' records that the norms on that provision
together carry its list (coverage.jsonl). Codes: WHO and SHORT below. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUES = {"1": "MH-3256", "79": "MH-3257"}   # by file
ACT = "rs/zakon-o-pravima-boraca-vojnih-invalida-i-porodica-poginulih-boraca-odbrambeno-otadzbinskog-rata-republike-srpske"
LETTERS = dict(zip("абвгдђежзијклљмн", ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n"]))
WHO = {
    "LAW": "this Law",
    "FI": "first-instance authority (city or municipal administration body for veterans' and invalids' protection; prvostepeni organ)",
    "MIN": "Ministry (Ministarstvo rada i boračko-invalidske zaštite)",
    "MR": "Minister (ministar rada i boračko-invalidske zaštite)",
    "GOV": "Government (Vlada Republike Srpske)",
    "BO": "Veterans' Organisation of Republika Srpska (Boračka organizacija)",
    "VET": "veteran (borac)",
    "VI": "military invalid (vojni invalid)",
    "RVI": "war military invalid (ratni vojni invalid)",
    "MVI": "peacetime military invalid (mirnodopski vojni invalid)",
    "FAM": "member of the family of a fallen veteran (član porodice poginulog borca)",
    "FAMILY": "family of a fallen veteran (porodica poginulog borca)",
    "FDI": "member of the family of a deceased military invalid (član porodice umrlog vojnog invalida)",
    "FML": "family member (fallen or deceased person's; član porodice)",
    "BPI": "beneficiary of the personal disability benefit (korisnik lične invalidnine)",
    "BFI": "beneficiary of the family disability benefit (korisnik porodične invalidnine)",
    "CHF": "child of a fallen veteran (dijete poginulog borca)",
    "HIRE": "republic administration bodies, bodies of local self-government units, public enterprises and companies wholly or majority owned by the "
            "Republic, a municipality or a city, and other entities founded by law or by the Government",
    "SERVE": "republic bodies, public institutions and other entities that decide on citizens' requests or provide services to citizens",
    "PI": "personal disability benefit (lična invalidnina)", "CARE": "allowance for care and assistance (dodatak za njegu i pomoć)",
    "ORT": "orthopaedic allowance (ortopedski dodatak)", "FI_B": "family disability benefit (porodična invalidnina)",
    "BEN": "beneficiary (korisnik prava)", "PARTY": "party (stranka)",
    "COM": "medical commission (ljekarska komisija)", "COM_M": "member of a medical commission (član ljekarske komisije)",
    "COM1": "first-instance medical commission (prvostepena ljekarska komisija)", "COM2": "second-instance medical commission (drugostepena ljekarska komisija)",
    "SUP": "supervisory authority", "SUPD": "supervised body (organ nad kojim se vrši nadzor)", "SUPW": "authorised workers of the Ministry (ovlašćeni radnici Ministarstva)",
    "INSP": "competent inspectorates (nadležne inspekcije)", "REP": "Republika Srpska (its budget; budžet Republike Srpske)",
    "DEC": "authorities competent to decide on rights under this Law (organi nadležni za rješavanje o pravima)",
    "RECIP": "person who was paid a cash payment without a right to it (lice kome je isplaćeno novčano primanje na koje nije imalo pravo)",
    "VET1V": "person of čl. 2 st. 1 tač. v (member of the armed forces of Republika Srpska Krajina)",
    "BODIES": "legal person, republic body, body of a local self-government unit and public institution",
    "VA": "veteran's allowance (borački dodatak)", "SC": "special cash compensation (posebna novčana naknada)",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)",
    "HEALTHREG": "in accordance with the regulations on health protection and health insurance",
    "LABREG": "in accordance with the regulations on labour and employment",
    "VET12": "veteran of čl. 2 st. 1 or 2", "VET124": "veteran of čl. 2 st. 1, 2 or 4",
    "NOINS": "the person cannot be insured on any other ground",
    "TRANS": "transitional", "LAW4926": "'this Law' in this provision, inserted by 49/26, may mean the amending law",
    "REGBASE": "the base is that of čl. 16 st. 3",
}

VALUES = {"FINE": "fine_min_km=1000, fine_max_km=3000", "SIX": "deadline_months=6, deadline_from=entry into force of this Law"}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def value(text: str):
    return float(text) if re.fullmatch(r"\d+\.\d+", text) else writer.value(text)


def quote(entry: dict, article: str, choice: str) -> tuple[str, str]:
    """The quote of a norm and, when it is one item of a list, the item's letter in Latin."""
    text, problem = check_norms.provision(entry["paragraphs"], check_norms.ARTICLE.fullmatch(article))
    if problem:
        sys.exit(f"{article}: {problem}")
    if not choice:
        return re.sub(r"^\(\d+\) ", "", check_norms.norm_ws(text)), ""
    lines, flat, pieces, letter = text.split("\n"), check_norms.norm_ws(text), [], ""
    for piece in choice.split(" … "):
        if piece.startswith("@"):
            label, _, words = lines[int(piece[1:])].strip().partition(") ")
            letter = LETTERS[label]
            pieces.append(words)
        else:
            pieces.append(writer.pick(flat, piece, article))
    return " … ".join(pieces), letter


def norm(line: str, entries: dict, seen: dict) -> dict:
    """The norm of one line; `seen` counts the norms already written on each provision."""
    key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
    extra = dict(x.split(": ", 1) for x in rest)
    if len(extra) != len(rest) or set(extra) - set("cvqr"):
        sys.exit(f"wrong fields: {line}")
    article, seen[key] = writer.cite(key), seen.get(key, 0) + 1
    entry = entries[article.split(" st. ")[0]]
    words, letter = quote(entry, article, extra.get("q", ""))
    values = re.sub(r"\b(FINE|SIX)\b", lambda m: VALUES[m[1]], extra.get("v", ""))
    return {
        "id": f"{ACT}#{writer.ident(key)}" + (f".{seen[key]}" if seen[key] > 1 else ""), "article": article,
        "modality": writer.MODALITY[mod], "addressee": WHO.get(who) or who, "action": expand(action) + (f" (tač. {letter})" if letter else ""),
        "conditions": listed(extra.get("c", "")),
        "values": {k: value(v) for k, v in (x.split("=", 1) for x in values.split(", ") if x)},
        "refs": listed(extra.get("r", "")), "quote": words}


def main() -> int:
    norms, records, seen = [], [], {}
    rows = (writer.CORPUS / ACT / "articles.jsonl").read_text(encoding="utf-8").splitlines()
    entries = {e["article"]: e for e in map(json.loads, rows)}
    for file in sorted(Path(__file__).with_suffix("").glob("*.txt"), key=lambda p: int(p.stem)):
        for line in file.read_text(encoding="utf-8").splitlines():
            if line.startswith("= "):
                key, note = line[2:].split(" | ")
                article = writer.cite(key)
                records.append({"provision": article, "status": "covered", "norms": [n["id"] for n in norms if n["article"] == article],
                                "note": f"Read in {ISSUES[file.stem]}: {note}.", "issue": ISSUES[file.stem]})
            elif line and not line.startswith("#"):
                norms.append(norm(line, entries, seen))
    for name, lines in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (writer.CORPUS / ACT / name).write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in lines), encoding="utf-8")
    print(len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
