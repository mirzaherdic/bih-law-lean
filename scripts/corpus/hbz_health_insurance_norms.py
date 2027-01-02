#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Kanton 10 health insurance law and its three pharmacy rulebooks, and of the
Herzegovina-Neretva rulebook on the free choice of doctor (MH-3388).

  python3 scripts/corpus/hbz_health_insurance_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script. '@ <name>' starts an act (ACTS below).
One line per norm: cite | modality | addressee | action, then in any order c: conditions | v: values | q: quote | r: refs (c and r
separated by ';'). `cite` is '4.1' (čl. 4 st. 1) or '8.2.a' (čl. 8 st. 2 tač. a). q: '@3' is the third line after the lead-in of a list,
without its number, dash or bullet, and '@3-5' those lines; otherwise as in misdemeanour_bylaws_norms.py. An article or paragraph whose
list has no `tač.` form gets a record: '= cite | note' says that all the norms on it together carry its list. Codes: WHO and SHORT.
Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUE = "MH-3388"
ACTS = {
    "law": "canton-10/zakon-o-zdravstvenom-osiguranju",
    "criteria": "canton-10/pravilnik-o-blizim-kriterijima-za-osnivanje-ljekarne-kao-zdravstvene-ustanove",
    "hours": "canton-10/pravilnik-o-pocetku-zavrsetku-i-rasporedu-radnog-vremena-u-ljekarnama",
    "register": "canton-10/pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-verificiranih-ljekarni",
    "choice": "canton-hercegovacko-neretvanski/pravilnik-o-nacinu-ostvarivanja-prava-na-slobodan-izbor-doktora-medicine-i-doktora-stomatologije",
}
FUND = "cantonal health insurance institute"
WHO = {
    "LAW": "this Law", "RB": "this Rulebook",
    "INS": "insured person (osiguranik)", "OSO": "insured person (osigurana osoba)", "ACI": "any person (citizen; građanin)",
    "FAM": "family member of the insured person (član obitelji osiguranika)",
    "CHI": "family member of the insured person (child)", "SPO": "family member of the insured person (spouse)",
    "ZAV": f"{FUND} (Zavod za zdravstveno osiguranje Hercegbosanske županije)",
    "ZHN": f"{FUND} (Zavod zdravstvenog osiguranja Mostar)", "DHN": f"{FUND} (director; direktor Zavoda)",
    "COM": f"{FUND} (Commission appointed by the director; Povjerenstvo)",
    "UV": f"governing board (Upravno vijeće) of the {FUND}", "RAV": f"{FUND} (director; ravnatelj)",
    "CON": f"{FUND} (controller or other authorised person; kontrolor ili druga ovlaštena osoba Zavoda)",
    "MCO": "medical commission (komisija Zavoda s ovlastima liječničke komisije)",
    "EMP": "employer (pravna, odnosno fizička osoba)", "PFO": "legal or natural person (pravna, odnosno fizička osoba)",
    "DOC": "chosen doctor (izabrani doktor medicine primarne zdravstvene zaštite)", "IZD": "chosen doctor (izabrani doktor)",
    "GOV": "government (Vlada Županije)", "ASM": "Assembly (zakonodavno tijelo Županije)",
    "MIN": "cantonal minister of health (županijski ministar nadležan za zdravstvo)",
    "CP": "contribution payer (obveznik uplate doprinosa)",
    "PIO": "competent authority (pension and disability insurance body; nadležno tijelo mirovinskog i invalidskog osiguranja)",
    "VOL": "voluntary health insurance institute (zavod dragovoljnog zdravstvenog osiguranja)",
    "OSG": "insurance company (pravna osoba za osiguranje imovine i osoba)",
    "MZ": "cantonal ministry of health (Ministarstvo rada, zdravstva, socijalne skrbi i prognanih)",
    "MR": "cantonal minister of health (ministar rada, zdravstva, socijalne skrbi i prognanih)",
    "PHI": "health care institution (pharmacy; ljekarna zdravstvena ustanova)",
    "PH": "pharmacy (ljekarna: a health care institution, or a private practice contracted with the Institute)",
    "EXC": "expert commission (stručno povjerenstvo)", "FOU": "founder (osnivač)",
    "UZU": "health care institution (contracted; ugovorna zdravstvena ustanova)",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "RESC": "has residence (prebivalište) in the Canton",
    "NOB": "not insured on another basis", "OFF": "offence (prekršaj)", "BYLAW": "as determined by this Law and the regulations adopted under it",
    "AMD": "as replaced by 2/19 (in force 12. 3. 2019)", "CUT": "the scan cuts off part of the text",
    "ZOO": "Zakon o obveznim odnosima", "ZUP": "Zakon o upravnom postupku", "ZPIO": "regulations on pension and disability insurance",
    "ZMI": "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    "FPR": "Pravilnik o bližim uvjetima u pogledu prostora, opreme i kadra, kriterijima za osnivanje i obavljanje ljekarničke djelatnosti (FBiH)",
    "REG": "Pravilnik o sadržaju i načinu vođenja registra verificiranih ljekarni (Kanton 10)",
    "ZZO": "Zakon o zdravstvenom osiguranju", "ZZZ": "Zakon o zdravstvenoj zaštiti",
    "ZPP": "Zakon o pravima, obvezama i odgovornostima pacijenata",
}
MARK = re.compile(r"^(\[…\]|[–•-]|\d+[.)]|[a-z]\))\s*")


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def quote(entry: dict, article: str, choice: str) -> str:
    """The quote of a norm: '@3' and '@3-5' are lines after the lead-in of the provision's list."""
    if not choice.startswith("@"):
        return writer.quote(entry, article, choice)
    text, problem = check_norms.provision(entry["paragraphs"], check_norms.ARTICLE.fullmatch(article))
    if problem:
        sys.exit(problem)
    first, _, last = choice[1:].partition("-")
    return MARK.sub("", "\n".join(text.split("\n")[int(first):int(last or first) + 1]).strip())


def norm(line: str, act: str, entries: dict, seen: dict) -> dict:
    """The norm of one line; `seen` counts the norms already written on each provision."""
    key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
    extra = dict(x.split(": ", 1) for x in rest)
    if len(extra) != len(rest) or set(extra) - set("cvqr"):
        sys.exit(f"wrong fields: {line}")
    article, seen[key] = writer.cite(key), seen.get(key, 0) + 1
    entry = entries[re.split(r" (?:st|tač)\. ", article)[0]]
    return {
        "id": f"{act}#{writer.ident(key)}" + (f".{seen[key]}" if seen[key] > 1 else ""), "article": article,
        "modality": writer.MODALITY[mod], "addressee": WHO.get(who, who), "action": expand(action),
        "conditions": listed(extra.get("c", "")),
        "values": {k: writer.value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z_0-9]+=)", extra.get("v", "")) if x)},
        "refs": listed(extra.get("r", "")), "quote": quote(entry, article, extra.get("q", ""))}


def main() -> int:
    act, norms, records, seen, entries = "", {}, {}, {}, {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            act, seen = ACTS[line[2:].strip()], {}
            rows = (writer.CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries, norms[act], records[act] = {e["article"]: e for e in map(json.loads, rows)}, [], []
        elif line.startswith("= "):
            key, note = line[2:].split(" | ")
            article = writer.cite(key)
            records[act].append({"provision": article, "status": "covered", "norms": [n["id"] for n in norms[act] if n["article"] == article],
                                 "note": f"Read in {ISSUE}: {note}.", "issue": ISSUE})
        elif line and not line.startswith("#"):
            norms[act].append(norm(line, act, entries, seen))
    for name in norms:
        for file, lines in (("norms.jsonl", norms[name]), ("coverage.jsonl", records[name])):
            if lines:
                (writer.CORPUS / name / file).write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in lines), encoding="utf-8")
        print(name, len(norms[name]), "norms,", len(records[name]), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
