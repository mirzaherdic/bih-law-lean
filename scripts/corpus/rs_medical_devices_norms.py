#!/usr/bin/env python3
"""Norms of Prilog 1, the List of medical devices, of the RS Pravilnik o uslovima i postupku za obezbjeđivanje
medicinskih sredstava (14/25, 20/25, 28/26; MH-462), written at the end of the act's norms.jsonl.

  rs_medical_devices_norms.py           rewrite the Prilog 1 norms (the norms on čl. 1–58 are kept as they are)
  rs_medical_devices_norms.py --check   exit 1 if norms.jsonl differs from what the script writes

The List is the entry "Prilog 1" of articles.jsonl: device rows of 15 cells joined by " | " (MH-456,
rs_medical_devices_list.py), under group and subgroup titles, and ten notes printed over the table's width.
Each device row gets one `competence` norm, cited `Prilog 1 tač. G.R` (corpus/README.md "Annexes printed as
tables"): the addressee is the proposer ("Медицинско средство предлаже"); the action names the device, the three
columns of "Надлежност за прописивање или одобравање" (chosen doctor, doctor specialist, decision of the Fund), the
duration or quantity and the contracted supplier; `values` carry the code, those columns, the return, assessment of
functionality and repair columns ("yes" / "no", as printed "ДА" / "НЕ") and the numbers of the duration or quantity;
`conditions` are the medical indications; `refs` the articles of the last column; the quote is the whole row. The
column "Израда – стандард материјала" (make and material standard) is in the quote only. The notes' norms are written
by hand in the data file.

English text comes from rs_medical_devices_norms.json, keyed by the cell text as printed, so a cell the data does
not know (after a re-ingest) stops the script.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_norms  # noqa: E402

ACT = check_norms.CORPUS / "rs" / "pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinskih-sredstava"
DATA = Path(__file__).resolve().parent / "rs_medical_devices_norms.json"
ENTRY = "Prilog 1"
YES_NO = {"ДА": "yes", "НЕ": "no", "": "no"}


def refs_of(cell: str) -> list[str]:
    """"Чл. 8, 12. и 13." -> ["čl. 8", "čl. 12", "čl. 13"]."""
    return [f"čl. {n}" for n in re.findall(r"\d+", cell)]


def row_norm(rel: str, key: str, row: str, data: dict) -> dict:
    cells = row.split(" | ")
    if len(cells) != 15:
        raise SystemExit(f"{ENTRY} {key}: {len(cells)} cells, not 15")
    (_, code, name, proposer, chosen, specialist, fund, ret, assess, repair, duration, indications, _make, supplier,
     article) = cells
    missing = [what for what, table, cell in [("name", "names", name), ("proposer", "proposers", proposer),
                                             ("duration", "durations", duration), ("supplier", "suppliers", supplier),
                                             ("indications", "indications", indications)] if cell not in data[table]]
    if missing:
        raise SystemExit(f"{ENTRY} {key}: no translation for its {', '.join(missing)} (rs_medical_devices_norms.json)")
    chosen_v = {"ДА": "yes", "": "no"}.get(chosen, chosen)
    if chosen == "ДА (Доктор стоматологије)":
        chosen_v = "yes (doctor of dentistry)"
    elif chosen not in ("ДА", ""):
        raise SystemExit(f"{ENTRY} {key}: chosen-doctor cell {chosen!r} not read")
    for cell in (specialist, fund, ret, assess, repair):
        if cell not in YES_NO:
            raise SystemExit(f"{ENTRY} {key}: cell {cell!r} is not ДА, НЕ or empty")
    dur = data["durations"][duration]
    values = {"code": code} if code else {}
    values.update({"chosen_doctor": chosen_v, "doctor_specialist": YES_NO[specialist], "fund_decision": YES_NO[fund],
                   "return_required": YES_NO[ret], "functionality_assessment": YES_NO[assess],
                   "repair_possible": YES_NO[repair]})
    values.update(dur["values"])
    device = f"{code} " if code else "(no code printed) "
    action = (f"proposes the medical device {device}'{data['names'][name]}'; competence to prescribe or approve it "
              f"(columns of the List): chosen doctor (family medicine doctor or paediatrician): {chosen_v}; "
              f"doctor specialist: {YES_NO[specialist]}; decision of the Fund (rješenje Fonda): {YES_NO[fund]}; "
              f"duration or quantity: {dur['en']}; contracted supplier: {data['suppliers'][supplier]}")
    return {"id": f"{rel}#prilog-1-t{key.removeprefix('tač. ')}", "article": f"{ENTRY} {key}", "modality": "competence",
            "addressee": data["proposers"][proposer], "action": action,
            "conditions": list(data["indications"][indications]), "values": values, "refs": refs_of(article),
            "quote": row}


def build() -> list[str]:
    rel = ACT.relative_to(check_norms.CORPUS).as_posix()
    articles = [json.loads(ln) for ln in (ACT / "articles.jsonl").read_text(encoding="utf8").splitlines() if ln.strip()]
    entry = next(a for a in articles if a["article"] == ENTRY)
    data = json.loads(DATA.read_text(encoding="utf8"))
    notes: dict[str, list[dict]] = {}
    for n in data["notes"]:
        notes.setdefault(f"napomena {n['note']}", []).append(n)
    out = []
    for key, i in check_norms.annex_units(entry["paragraphs"]):
        if key.startswith("tač. "):
            out.append(row_norm(rel, key, entry["paragraphs"][i], data))
            continue
        if key not in notes:
            raise SystemExit(f"{ENTRY} {key}: no norms in rs_medical_devices_norms.json")
        for k, n in enumerate(notes.pop(key), 1):
            out.append({"id": f"{rel}#prilog-1-n{key.removeprefix('napomena ')}" + (f".{k}" if k > 1 else ""),
                        "article": f"{ENTRY} {key}", **{f: n[f] for f in check_norms.FIELDS[2:]}})
    if notes:
        raise SystemExit(f"notes in the data that the List does not print: {sorted(notes)}")
    kept = [ln for ln in (ACT / "norms.jsonl").read_text(encoding="utf8").splitlines()
            if ln.strip() and not json.loads(ln)["article"].startswith(ENTRY)]
    return kept + [json.dumps(n, ensure_ascii=False) for n in out]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--check", action="store_true", help="exit 1 if norms.jsonl differs")
    args = parser.parse_args()
    text = "\n".join(build()) + "\n"
    path = ACT / "norms.jsonl"
    if args.check:
        if path.read_text(encoding="utf8") != text:
            print(f"{path.relative_to(check_norms.ROOT)}: Prilog 1 norms differ from rs_medical_devices_norms.py's")
            return 1
        return 0
    path.write_text(text, encoding="utf8")
    print(f"{path.relative_to(check_norms.ROOT)}: {text.count(chr(10))} norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
