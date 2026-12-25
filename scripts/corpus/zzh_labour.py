#!/usr/bin/env python3
"""Ingests the Zakon o radu of Županija Zapadnohercegovačka, 11/17 with 23/25 applied (MH-1884).

  python3 scripts/corpus/zzh_labour.py [--files DIR]

11/17: gazette pages 374 ff. as the canton's labour ministry posts them (text layer). 23/25: the gazette pages the canton's Ministry of
Justice posts together with 11/17; that layer is an OCR reading ('dij ela', '0 radu'), so the edit list in amendments/ was
written from the page and every word of it is looked for in the layer, READ holding what the layer misreads. Pages are read by
zzh_gazette.rows and assembled here: '(N)' starts a paragraph when N is the next number and the line before does not end in
'stavak', 'stavka' …; other labels start an item; every other line continues the one before.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402
import zzh_gazette  # noqa: E402

JURISDICTION, SLUG = "canton-zapadnohercegovacki", "zakon-o-radu"
FILES = {
    "nn-zzh-11-2017-zakon-o-radu.pdf": (
        "https://www.mzrss-zzh.com/propisi/sektor-rada/zakoni-zzh/NN%2011-17%20Zakon%20o%20radu.pdf",
        "02743ab746da5fa0e72e1895e890fdf065359da142b445284d0ab8490d0ecff3"),
    "nn-zzh-11-2017-23-2025-mp.pdf": (
        "https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-o-radu-11-17_23-25.pdf",
        "51d76ec7983025ebefc585d146039fffe67dcecdbd16894356ef4239b0f80c7d"),
}
CITED = re.compile(r"(?i)\b(stav\w*|st\.|član\w*|i|od|do|točk\w*)$")
PARAGRAPH = re.compile(r"^\((\d{1,2})\)\s*(\S.*)$")
ITEM = re.compile(r"^([a-zčćđšž]\)|\d{1,2}\)|\d{1,2}\.)\s+\S")
READ = {"o", "dijela", "je", "točka", "zamjenjuje"}   # words of 23/25 the layer breaks or misreads, read on the page


def words(text: str) -> list[str]:
    return re.findall(r"\w+", text)


def fetch(name: str, folder: Path, given: "Path | None") -> bytes:
    url, sha = FILES[name]
    path = folder / "raw" / name
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        if given:
            path.write_bytes((given / name).read_bytes())
        else:
            req = urllib.request.Request(url, headers={"User-Agent": fetch_act.USER_AGENT})
            with urllib.request.urlopen(req, timeout=120) as r:
                path.write_bytes(r.read())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{path}: not the file read in MH-1884 (SHA-256)")
    return raw


def base(raw: bytes) -> list[dict]:
    rows = zzh_gazette.rows(raw)
    start = next(i for i, r in enumerate(rows) if r.text.startswith("POGLAVLJE I."))
    end = next(i for i in range(start, len(rows)) if rows[i].text.startswith("Bosna i Hercegovina"))
    articles: list[dict] = []
    part, state = "", "body"
    for r in rows[start:end]:
        text = " ".join(r.text.split())
        if m := re.match(r"^Članak (\d+)\.$", text):   # čl. 106 is not set in bold
            articles.append({"article": f"čl. {m[1]}", "part": part, "lines": []})
            state = "heading"
            continue
        if r.bold and state == "heading":
            articles[-1]["heading"] = (articles[-1].get("heading", "") + " " + text).strip()
            continue
        if r.bold:
            part = text if state == "body" else part + (" " if state == "part" else "") + text
            state = "part"
            continue
        if state == "part":
            raise SystemExit(f"text after a division title: {text!r}")
        state = "body"
        text = " ".join(r.full.split())
        lines = articles[-1]["lines"]
        last = max((int(PARAGRAPH.match(x)[1]) for x in lines if PARAGRAPH.match(x)), default=0)
        m = PARAGRAPH.match(text)
        if not lines or (m and int(m[1]) == last + 1 and not CITED.search(lines[-1])):
            lines.append(f"({m[1]}) {m[2]}" if m else text)
        elif not m and ITEM.match(text) and not CITED.search(lines[-1]) and not text.startswith("k) i l) ovoga članka"):
            lines.append("\n" + text)
        else:
            lines[-1] += " " + text
    for a in articles:
        body = "\x00".join(a.pop("lines")).replace("\x00\n", "\n")
        if a["article"] == "čl. 167":   # points 67 to 70 run on in the line of point 66
            body = re.sub(r"(?<=,) (?=(67|68|69|70)\. )", "\n", body)
        a["paragraphs"] = body.split("\x00")
    numbers = [int(a["article"][4:]) for a in articles]
    if numbers != list(range(1, 178)):
        raise SystemExit(f"articles: {numbers}")
    return articles


def amending_text(raw: bytes) -> str:
    rows = zzh_gazette.rows(raw)
    start = next(i for i, r in enumerate(rows) if r.text == "ZAKONA O RADU")
    end = next(i for i in range(start, len(rows)) if rows[i].text.startswith("Bosna i Hercegovina"))
    return " ".join(r.full for r in rows[start:end])


def check_edits(edits: list[dict], text: str) -> None:
    known = set(words(text)) | READ
    for e in edits:
        if re.fullmatch(r"\n\d+\. ", e.get("new", "")):   # a point moved to the next number
            continue
        pieces = [e.get("text") or "", *e.get("paragraphs", [])]
        if e["op"] == "replace":
            pieces.append(e["new"])
            known_here = known | set(words(e["old"]))
        else:
            known_here = known
        if e["op"] == "insert_article":
            pieces += [e["article"]["heading"], *e["article"]["paragraphs"]]
        if missing := set(words(" ".join(pieces))) - known_here:
            raise SystemExit(f"{e['by']}: words not in 23/25: {missing}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--files", type=Path, help="folder with the two files already downloaded")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    folder.mkdir(parents=True, exist_ok=True)
    first, second = (fetch(n, folder, args.files) for n in FILES)
    articles = base(first)
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    check_edits(edits, amending_text(second))
    log = amend.apply(articles, edits)
    law = "Zakon o izmjenama i dopunama Zakona o radu, Narodne novine Županije Zapadnohercegovačke 23/25"
    repealed = {}
    for low, high, art, words_ in (
            (122, 135, "čl. 7", "Poglavlje „XV. Reprezentativnost sindikata i udruge poslodavaca“ i članci 122. do 135. brišu se."),
            (148, 153, "čl. 10", "Poglavlje „XVII. Mirno rješavanje kolektivnih radnih sporova“ i članci 148. do 153. brišu se.")):
        for n in range(low, high + 1):
            repealed[f"čl. {n}"] = {"by": f"{law}, {art}", "footnote": words_}
    meta = {
        "title": "Zakon o radu", "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25",
        "source_urls": [u for u, _ in FILES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles),
        "published": {"issue": "11/17", "date": "2017-08-10", "source": "the masthead of the gazette page ('ČETVRTAK 10. KOLOVOZA 2017.')"},
        "repealed": repealed,
        "notes": [
            "**Not an official consolidated text.** 11/17 of 10. 8. 2017 (item 278; Assembly, continuation of the 26th session, 10. 8. 2017; in force 11. 8. 2017, čl. 177) "
            "with 23/25 of 21. 10. 2025 (item 664; 23rd session, 21. 10. 2025, Broj: 01-02-1-XXIII-1224/25; in force 29. 10. 2025, its čl. 15) applied by hand. The canton's Ministry of Justice lists the law as 11/17 and 23/25.",
            "Sources: 11/17 from the labour ministry's page (text layer), 23/25 from the Ministry of Justice's file (an OCR layer; its misreadings were settled on the page). Both are posted openly. "
            "The guest entry of the gazette's archive was not used (MH-1872).",
            "**The act numbers its paragraphs, '(1)', where an article has more than one.** Čl. 122 to 135 (representativeness) and 148 to 153 (peaceful settlement) are deleted by 23/25 čl. 7 and 10; the articles keep their numbers. "
            "Its čl. 13 lets proceedings begun under them end under them.",
            "23/25 čl. 12: the new point 53 of čl. 167 st. (1) (unpaid salary) moves the old points 53 to 71 to 54 to 72, and the old point 71, on the same matter, is replaced by the one on čl. 162a.",
            "23/25 čl. 14: the Government adopts the decree of čl. 20a st. (3) within 90 days; not searched for.",
            "Printed so and kept: 'za za područje' (čl. 156), '5svoje' (čl. 167), brackets left open in čl. 167 and 168, 'Federacije. teritoriju.' (deleted čl. 127).",
            f"Edits applied: {'; '.join(log)}.",
        ],
    }
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
