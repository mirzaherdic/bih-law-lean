#!/usr/bin/env python3
"""Ingests the health insurance law and bylaws of Srednjobosanski kanton (MH-3394).

  python3 scripts/corpus/sbk_health_insurance.py [--offline]

  zakon-o-zdravstvenom-osiguranju   the institute's undated copy with 12/15, 11/21 and 12/25; 13/02, 11/04, 5/05, 12/09, 10/12 not found
  pravilnik-…-naknadu-place-…       2/16 with 12/19, 3/22, 4/22, 5/23, 12/26
  pravilnik-…-pomagala              4/26 (items 374 and 375), with the list as 'Prilog'
  odluka-o-premiji-…                11/08 (scan, typed by hand) with 12/15
  statut-zavoda-…                   16/12 (the institute's copy) with 5/17, 3/22, 1/24

The paragraphs stand in scripts/corpus/transcribed/canton-srednjobosanski-<slug>.txt ('# ' part, '## ' and '### ' section, 'Član N.',
an empty line between paragraphs). That text is compared letter by letter (the list of devices word by word) with the source file,
except the scan. Edits: scripts/corpus/amendments/canton-srednjobosanski-<slug>.json; every text they write is looked up in
the amending act. Records: corpus/sources/canton-srednjobosanski--health.md. Python 3 standard library and the vendored pypdf.
"""
import argparse
import collections
import datetime as dt
import difflib
import hashlib
import io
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
from sbk_health_insurance_notes import COPAYMENT, DEVICES, LAW, META, SICK_PAY, STATUTE  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
GAZETTE = "https://www.sbk-ksb.gov.ba/media/documents/"
INSTITUTE = "https://zzo-ksbsbk.com.ba/wp-content/uploads/"
# file -> (URL, SHA-256)
FILES = {
    "law": (INSTITUTE + "2021/02/ZAKON-O-ZDRAVSTVENOM-OSIGURANJU-SBK.pdf", "d84eb49e57e952827356e0cf0863b005f7367e0f9f0060367f79e2a61fa4b516"),
    "statute": (INSTITUTE + "2021/02/Zavod_statutB.pdf", "dca8e5b2f53003e4693b3630d5ea51ab0ecbd9edf7b364ecf3e5d024cc34010f"),
    "11/08": (INSTITUTE + "2026/12/Odluka-o-premiji.pdf", "53a3144d576ca7ccd514216dfc7224e40e182f5321d32cf7d2f534ae5882a59c"),
    "12/15": (GAZETTE + "sluzbene/2015/bosanski_jezik_sluzbene_novine_12_2015.pdf", "6ccb7dc18786bb8dd1e463fefa6cf6767354e6a427f4efeb176cfc196b439baa"),
    "2/16": (GAZETTE + "sluzbene/2016/Sluzbene%20novine%20SBK%20br.%202%20-%202016.pdf", "8faf8c678201300b0d4dbcad40750e4a0bd61037e64b3c9ebbc76438c6ec4dbd"),
    "5/17": (GAZETTE + "sluzbene/2017/Sluzbene_novine_SBK_5_2017.pdf", "880a2e9dcd03220aad9bfd0ebdee679ebe277a7570c21e5366e94d2dfe1b752a"),
    "12/19": (GAZETTE + "sluzbene/2019/Sluzbene%20novine%20SBK%20br.12.pdf", "7b34c8034698f41559feb2ab93279f14af3af5247eb1af33e8158c935fe2a157"),
    "11/21": (GAZETTE + "sluzbene/2021/Slubene%20novine%20SBK%20br.11%20%20-%202021.pdf", "f16e0440a967de08dfb773a804c407314f67968307c406092b750409df5ea48e"),
    "3/22": (GAZETTE + "sluzbene/2022/Slubene%20novine%20SBK%20br.%2003-2022.pdf", "4f32366299743a421c542b59115d2ad07d6cd872f3aca1d87b0448a1e5715b2e"),
    "4/22": (GAZETTE + "sluzbene/2022/Slubene%20novine%20SBK%20br.%2004-2022.pdf", "6d46f7868290d70ef5fc11e487bc938d9d35c087f402c6be6469ae8eef860dde"),
    "5/23": (GAZETTE + "sluzbene/2023/Slubene%20novine%20SBK%20br.%2005-2023.pdf", "4718e0838f79ff08ca2b17daf2335461c473ffc7f62af1cbc959efa65a442476"),
    "1/24": (GAZETTE + "sluzbene/2024/Binder2.pdf", "7e5ec2d3dbcf8b54ccac1c28369ba7405014bbeae7dbe511196c8725a98070cf"),
    "12/25": (GAZETTE + "novine%2012%20slz.pdf", "b2a1c5c925106008bd0670f3eca4e1bda79f2455b814ffa6c85e33a05ca499e4"),
    "4/26": (GAZETTE + "NOVINEE%204-26.pdf", "b02b475aadd0ace4110dfbef6a3a2e2ecbaeae22702c12cef2f81dcd00d6eb23"),
    "12/26": ("https://www.sbk-ksb.gov.ba/files/SN%20-%20br.%2012.pdf", "2c26cc3961f347923b8473723577312dfc18a9fab2e8d93a57e2be5df27d40e3"),
}
# act -> (base file, its pages or None for a scan, amending issue -> 0-based pages with the Bosnian text)
ACTS = {
    LAW: ("law", range(35), {"12/15": [3], "11/21": [294], "12/25": [1]}),
    SICK_PAY: ("2/16", range(116, 119), {"12/19": [185], "3/22": [444], "4/22": [248], "5/23": [270], "12/26": [51]}),
    DEVICES: ("4/26", range(382, 389), {"4/26": [388]}),
    COPAYMENT: ("11/08", None, {"12/15": [7]}),
    STATUTE: ("statute", None, {"5/17": [114], "3/22": [443, 444], "1/24": [476]}),
}
# The first and last words of each base text in its file.
BOUNDS = {
    LAW: ("I - OSNOVNE ODREDBE", '"Službenim novinama Srednjebosanskog kantona".'),
    SICK_PAY: ("Član 1. (Uvodne odredbe)", "od 26. aprila 2013."),
    DEVICES: ("I. OPĆE ODREDBE", "novinama Srednjobosanskog kantona“."),
    STATUTE: ("Na osnovu stava 2. člana 95.", 'osmoga dana od dana objavljivanja u "Službenim novinama Srednjobosanskog kantona".'),
}
# What the file prints or what its text layer reads, and the text written instead: slips of a conversion, not of the act.
SLIPS = {
    LAW: [("Član 18. Kantanalni", "Član 17. Kantanalni")],
    SICK_PAY: [("\u0458\u0435", "je")],     # čl. 10 prints one 'je' in Cyrillic letters
    STATUTE: [("O l -02-536/12", "01-02-536/12"), ("9/2000 J 16/01", "9/2000 i 16/01"), ("zdravstva J socijalne", "zdravstva i socijalne"),
              ("Upravn odbor", "Upravni odbor"), ("zamjenjivati ii slučaju", "zamjenjivati u slučaju"), ("stava l. ovoga", "stava 1. ovoga"),
              ("ureduj", "uređuj"), ("analiticko", "analitičko"),
              ("s Članom 16.", "s članom 16."), ("iz Člana 33.", "iz člana 33."), ("ovoga Člana", "ovoga člana"),
              ("i Članova Upravnoga", "i članova Upravnoga"), ("tri Člana", "tri člana")],
}
RUNNING = {
    SICK_PAY: r"SLUŽBENE NOVINE \nSREDNJOBOSANSKOG KANTONA ?\n \n *Broj 2 – Stranica +\d+ *\n \n23\. februara 2016\. godine",
    DEVICES: r"Broj 4 Službene novine Srednjobosanskog kantona 18\. marta 2026\. godine \n \n16\d\d",
}


def pages(name: str, numbers, offline: bool) -> list[str]:
    url, digest = FILES[name]
    path = ROOT / "corpus" / JURISDICTION / LAW / "raw" / (name.replace("/", "-") + ".pdf")
    if not path.exists():
        if offline:
            raise SystemExit(f"{path} is missing")
        path.parent.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": USER_AGENT}), timeout=300) as r:
            path.write_bytes(r.read())
    data = path.read_bytes()
    if hashlib.sha256(data).hexdigest() != digest:
        raise SystemExit(f"{name}: not the file that was read")
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(data))
    return [reader.pages[n].extract_text() for n in (numbers if numbers is not None else range(len(reader.pages)))]


def squeeze(text: str) -> str:
    return re.sub(r"[\W_]", "", text)


# --- the base texts --------------------------------------------------------------------------------------------------------

def base_text(slug: str) -> str:
    text = (HERE / "transcribed" / f"{JURISDICTION}-{slug}.txt").read_text(encoding="utf8")
    return text.split("\n", 1)[1].strip()


def parse(text: str) -> list[dict]:
    """The articles of a base text; a cell '"' of a table repeats the cell above it."""
    articles: list[dict] = []
    part, sections, above = "", [], []
    for block in re.split(r"\n\n+", text):
        first, _, rest = block.partition("\n")
        if mark := re.match(r"(#{1,3}) ", first):
            level = len(mark[1])
            if level == 1:
                part, sections = first[2:], []
            else:
                sections = sections[:level - 2] + [first[level + 1:]]
        elif re.fullmatch(r"Član \d+\.|Preambula|Prilog", first):
            number = re.search(r"\d+", first)
            entry = {"article": f"čl. {number[0]}" if number else first.replace("Preambula", "preambula")}
            if number and part:
                entry["part"] = part
            if number and sections:
                entry["section"] = " / ".join(sections)
            head, _, tail = rest.partition("\n")
            if re.fullmatch(r"\(.*\)", head) or first == "Prilog":
                entry["heading"], rest = head, tail
            articles.append(entry | {"paragraphs": [rest] if rest else []})
        else:
            lines = block.split("\n")
            cells = [cell.strip() for cell in re.split(r" \|(?= )", lines[0])]
            if len(cells) == 5:
                cells = [above[i] if cell == '"' else cell for i, cell in enumerate(cells)]
                above, lines[0] = cells, re.sub(r" {2,}", " ", " | ".join(cells))     # an empty cell
            articles[-1]["paragraphs"].append("\n".join(lines))
    return articles


def check_base(slug: str, offline: bool) -> None:
    name, numbers, _ = ACTS[slug]
    if slug == COPAYMENT:
        return                          # a scan: read by eye
    source = "\n".join(pages(name, numbers, offline))
    source = " ".join(re.sub(RUNNING.get(slug, r"(?!)"), "", source).split())
    start, end = BOUNDS[slug]
    at = source.index(start)
    table = source[source.index("LISTA ORTOPEDSKIH"):source.index("Broj: 08-33-641/26")] if slug == DEVICES else ""
    source = source[at:source.index(end, at) + len(end)]
    for old, new in SLIPS.get(slug, []):
        if old not in source:
            raise SystemExit(f"{slug}: {old!r} is not in the source")
        source = source.replace(old, new)
    text = re.sub(r"(?m)^#+ ", "", base_text(slug)).removeprefix("Preambula\n")
    if slug == DEVICES:
        text, annex = text[text.index(start):].split("\nPrilog\n")
        words = lambda t: collections.Counter(re.findall(r"[^\W\d_]+|\d+|%", re.sub(r"(?<=dokumentacija)", " ", t)))  # noqa: E731
        if words(annex) != words(table):
            raise SystemExit(f"{slug}: the list differs: {words(annex) - words(table)} / {words(table) - words(annex)}")
        text = text.strip()
    if slug == STATUTE:
        source = source.replace("donosi: STATUT ZAVODA ZA ZDRAVSTVENO OSIGURANJE SREDNJOBOSANSKOG KANTONA", "donosi:", 1)   # the act's title
    a, b = squeeze(source), squeeze(text)
    if a != b:
        i = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
        raise SystemExit(f"{slug}: source {a[i - 30:i + 40]!r}, text {b[i - 30:i + 40]!r}")


# --- the changes -----------------------------------------------------------------------------------------------------------

def check_insertions(slug: str, edits: list[dict], offline: bool) -> None:
    """Every text an edit writes is in the pages of the amending act it names."""
    printed = {issue: squeeze(" ".join(pages(issue, numbers, offline))) for issue, numbers in ACTS[slug][2].items()}
    for edit in edits:
        if edit["op"] == "replace":
            old, new = (re.findall(r"\w+|\W", edit[k]) for k in ("old", "new"))
            pieces = ["".join(new[c:d]) for op, _, _, c, d in
                      difflib.SequenceMatcher(None, old, new, autojunk=False).get_opcodes() if op in ("insert", "replace")]
        else:
            article = edit.get("article")
            own = article if isinstance(article, dict) else edit
            pieces = [edit.get("text", "")] + own.get("paragraphs", [])
        for line in "\n".join(pieces).split("\n"):
            if line != "(brisano)" and squeeze(line) not in printed[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: not in the issue: {line[:90]!r}")


def write(slug: str, articles: list[dict], log: list[str]) -> None:
    base = ROOT / "corpus" / JURISDICTION / slug
    base.mkdir(parents=True, exist_ok=True)
    old = json.loads((base / "meta.json").read_text(encoding="utf8")) if (base / "meta.json").exists() else {}
    name, _, issues = ACTS[slug]
    meta = {"title": META[slug]["title"], "jurisdiction": JURISDICTION, "rank": "law" if slug == LAW else "bylaw", "gazette": META[slug]["gazette"]}
    if "published" in META[slug]:
        meta["published"] = META[slug]["published"]
    meta |= {"source_urls": list(dict.fromkeys(FILES[key][0] for key in [name, *issues])),
             "fetched_at": old.get("fetched_at") or dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
             "consolidated": False, "articles": len(articles), "paragraphs_by_position": True,
             "notes": META[slug]["notes"] + ["Edits applied: " + "; ".join(log) + ".", "Recipe: scripts/corpus/sbk_health_insurance.py."]}
    meta |= {key: old[key] for key in ("norms_partial", "validity") if key in old}
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (base / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{JURISDICTION}/{slug}: {len(articles)} entries, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/ only")
    args = parser.parse_args()
    for slug in ACTS:
        check_base(slug, args.offline)
        articles = parse(base_text(slug))
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        check_insertions(slug, edits, args.offline)
        write(slug, articles, amend.apply(articles, edits))
    return 0


if __name__ == "__main__":
    sys.exit(main())
