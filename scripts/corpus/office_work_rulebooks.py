#!/usr/bin/env python3
"""Ingests the office work rulebooks of the FBiH and of Zapadnohercegovački kanton (MH-1355).

  python3 scripts/corpus/office_work_rulebooks.py [--offline]

- FBiH Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 96/19 (it
  replaced 73/19, čl. 99), with 91/23 applied by amend.py from scripts/corpus/amendments/; both from the Bosnian copies
  the Federal Police Administration posts (fup.gov.ba, text layer).
- ŽZH Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj, Narodne novine
  Županije Zapadnohercegovačke 1/21: gazette pages the canton's Ministry of Justice and Administration posts, letters
  drawn as outlines; the text is in scripts/corpus/transcribed/.

The forms (obrasci) of both rulebooks, page images or outlines, are read into scripts/corpus/transcribed/*-obrasci.txt (MH-1739) and follow
the articles as entries 'Obrazac broj 1', …. --offline uses the files in the acts' raw/ folders.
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
import pdf_text  # noqa: E402
from fetch_act import ARTICLE as PROTECT, USER_AGENT, check_sequence, count_articles  # noqa: E402
from office_work_rulebooks_notes import FBIH_NOTES, ZZH_NOTES  # noqa: E402
from zzh_education_other import transcription  # noqa: E402

FUP = "http://www.fup.gov.ba/wp-content/uploads/"
FBIH = {
    "folder": "fbih/pravilnik-o-kancelarijskom-poslovanju-u-federaciji-bosne-i-hercegovine",
    "title": "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 96/19, 91/23",
    "files": [("96-19.pdf", FUP + "2020/07/Pravilnik-o-kancelarijskom-poslovanju-u-FBiH-bosanski-jezik.pdf",
               "0dee5ed9a9c8f913c7b0627bdbd6943c6a3f29a4b02d8869db9ab57f4de1b4bd"),
              ("91-23.pdf", FUP + "2025/03/PRAVILNIK-O-IZMJENAMA-I-DOPUNAMA-PRAVILNIKA-O-KANCELARIJSKOM-POSLOVANJU-U-"
               "FEDERACIJI-BOSNE-I-HERCEGOVINE-BOS.pdf",
               "aaa5289bbfc6662a7d3881f9800272d70afbfc1c377e073fcb7598bcf201a6ca")],
    "published": {"issue": "96/19", "date": "2019-12-20",
                  "source": "act list of Službene novine FBiH 96/19 on sluzbenilist.ba (gazette_toc.py, MH-1355)"},
}
ZZH = {
    "folder": "canton-zapadnohercegovacki/pravilnik-o-sadrzaju-i-nacinu-obavljanja-uredskog-poslovanja-u-zupaniji-"
              "zapadnohercegovackoj",
    "title": "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    "gazette": "Narodne novine Županije Zapadnohercegovačke 1/21",
    "files": [("nn-zzh-1-2021.pdf", "https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/14022023-pravilnik020_1_21.pdf",
               "f0605776d93eb91373fbab8038ff74f1e38878396a913eaa69422d10c4d3ad38")],
    "published": {"issue": "1/21", "date": "2021-01-15",
                  "source": "the masthead of the issue's pages ('PETAK 15. SIJEČNJA 2021. … STRANICA 9 - BROJ 1')"},
}
TRANSCRIBED = "canton-zapadnohercegovacki-pravilnik-o-sadrzaju-i-nacinu-obavljanja-uredskog-poslovanja-1-21.txt"

FBIH_FORMS = "fbih-pravilnik-o-kancelarijskom-poslovanju-96-19-obrasci.txt"
ZZH_FORMS = TRANSCRIBED.replace(".txt", "-obrasci.txt")

ARTICLE = re.compile(r"(?:Član|Članak) (\d+)\.$")
DIVISION = re.compile(r"(?:POGLAVLJE )?[IVX]+(?: [-–] .*)?$")
PARAGRAPH = re.compile(r"\(\d+\) ")

# Lines of the 96/19 copy that continue the line before them (printed line breaks inside a sentence).
CONTINUES = ("2/98 i 48/99)", "PRILOZI: 3)", '"Preporučeno", "Avionom"', "odluka o izradi faksimila.",
             "- Bosna i Hercegovina, Federacija Bosne i Hercegovine, puni naziv organa")
REPLACE = [("sinoptičkoprognostičku", "sinoptičko-prognostičku"),   # the hyphen of a compound at a line end
           ("zdravstvene u stanove", "zdravstvene ustanove")]       # a space inside a word


def fetch(act: dict, offline: bool) -> dict[str, bytes]:
    out = {}
    raw_dir = ROOT / "corpus" / act["folder"] / "raw"
    for name, url, digest in act["files"]:
        path = raw_dir / name
        if not offline:
            request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(request, timeout=180) as response:
                raw = response.read()
            raw_dir.mkdir(parents=True, exist_ok=True)
            path.write_bytes(raw)
        out[name] = path.read_bytes()
        if hashlib.sha256(out[name]).hexdigest() != digest:
            raise SystemExit(f"{url}: the file changed; read it again before ingesting")
    return out


def split(lines: list[str]) -> list[dict]:
    """Articles with their division title and heading. A line opening '(N)' starts a paragraph; in an article that numbers
    its paragraphs every other line stays in the paragraph before it, in one that does not, the lines after the first are
    its list. The one unnumbered paragraph after numbered ones (ŽZH čl. 25) is an entry of its own (UNNUMBERED)."""
    out: list[dict] = []
    part: list[str] = []
    for ln in lines:
        number = ARTICLE.match(ln)
        if number:
            out.append({"article": f"čl. {number.group(1)}", "part": " ".join(part), "paragraphs": []})
        elif DIVISION.match(ln):
            part = [ln]
        elif part and ln.isupper() and (not out or out[-1]["part"] != " ".join(part)):
            part.append(ln)
        elif not out[-1]["paragraphs"] and "heading" not in out[-1] and re.fullmatch(r"\((?!\d+\) ).*\)", ln):
            out[-1]["heading"] = ln
        elif not out[-1]["paragraphs"] or PARAGRAPH.match(ln) or ln.startswith(UNNUMBERED):
            out[-1]["paragraphs"].append(ln)
        else:
            out[-1]["paragraphs"][-1] += "\n" + ln
    return out


UNNUMBERED = "Kod upisivanja podataka u osnovne knjige evidencije, prijamne štambilje"


def fbih_lines(raw: bytes) -> list[str]:
    lines = [re.sub(r"\s+", " ", x).strip() for x in pdf_text.pdf_lines(raw, PROTECT)]
    lines = lines[lines.index("I - OPĆE ODREDBE"):next(i for i, x in enumerate(lines) if x.startswith("Broj 01/03-49-"))]
    out: list[str] = []
    used = set()
    for ln in lines:
        for old, new in REPLACE:
            if old in ln:
                ln = ln.replace(old, new)
                used.add(old)
        start = next((c for c in CONTINUES if ln.startswith(c)), None)
        if start:
            used.add(start)
            out[-1] += " " + ln
        else:
            out.append(ln)
    missing = {*CONTINUES, *(old for old, _ in REPLACE)} - used
    if missing:
        raise SystemExit(f"not in the 96/19 copy any more: {sorted(missing)}")
    return out


def check_inserted(edits: list[dict], amending: str) -> None:
    """Every text the edits write (paragraph numbers a renumbering clause gives aside) stands in 91/23's page."""
    page = re.sub(r"\s+", " ", amending)
    for e in edits:
        if e.get("unquoted"):
            continue
        for text in ([e["new"]] if "new" in e else [e["text"]] if "text" in e else e.get("paragraphs", [])):
            for piece in text.split("\n"):
                if piece.strip(" ,") not in page:
                    raise SystemExit(f"{e['by']}: not in 91/23: {piece!r}")


def forms(name: str, count: int) -> list[dict]:
    """The printed forms as entries after the articles: one paragraph per line of the transcription (its head says how)."""
    out: list[dict] = []
    for ln in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        if ln.startswith("=== "):
            entry, _, heading = ln[4:].partition(": ")
            out.append({"article": entry, "heading": heading, "paragraphs": []})
        elif not ln.startswith(("#", "--- ")):
            out[-1]["paragraphs"].append(ln)
    if [f["article"] for f in out] != [f"Obrazac broj {i}" for i in range(1, count + 1)]:
        raise SystemExit(f"{name}: not the forms 1 to {count}")
    return out


def write(act: dict, articles: list[dict], notes: list[str]) -> None:
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['folder']}: irregular article sequence: {problems}")
    folder = ROOT / "corpus" / act["folder"]
    folder.mkdir(parents=True, exist_ok=True)
    meta = {
        "title": act["title"], "jurisdiction": act["folder"].split("/")[0], "rank": "bylaw", "gazette": act["gazette"],
        "source_urls": [url for _, url, _ in act["files"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": notes, "published": act["published"],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['folder']}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()

    raws = fetch(FBIH, args.offline)
    articles = split(fbih_lines(raws["96-19.pdf"]))
    edits = json.loads((HERE / "amendments" / (FBIH["folder"].replace("/", "-") + ".json")).read_text(encoding="utf8"))
    check_inserted(edits, " ".join(pdf_text.pdf_lines(raws["91-23.pdf"], PROTECT)))
    log = amend.apply(articles, edits)
    write(FBIH, articles + forms(FBIH_FORMS, 18), FBIH_NOTES + ["Edits applied: " + "; ".join(log) + "."])

    fetch(ZZH, args.offline)
    lines = transcription(TRANSCRIBED)   # drops the enacting clause, its first line
    write(ZZH, split(lines[1:]) + forms(ZZH_FORMS, 16), ZZH_NOTES)
    return 0


if __name__ == "__main__":
    sys.exit(main())
