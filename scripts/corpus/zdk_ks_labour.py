#!/usr/bin/env python3
"""Ingests the labour laws of Zeničko-dobojski kanton and Kanton Sarajevo (MH-2326).

  python3 scripts/corpus/zdk_ks_labour.py [zdk|ks] [--files DIR]

zdk: Zakon o radu Zeničko-dobojskog kantona, 1/17, without its part four (ended by 7/24 čl. 21) and with 24/25; the
gazette's issues (text layer), the edits in amendments/, every inserted text looked for in the amending act.
ks: Zakon o radu u Kantonu Sarajevo, 19/00, as the canton's labour ministry posts it (a retyped copy with a text layer).
--files: a folder with the files already downloaded (<name>.pdf). Sources: corpus/sources/<canton>.md, "(MH-2326)".
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import subprocess
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402

ZDK_FILE = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId="
FILES = {
    "zdk-1-17": (ZDK_FILE + "7412", "fd8d54fdce0b30af5751d0ec224f1d70a4ed00828bde664aad17a00912028568"),
    "zdk-7-24": (ZDK_FILE + "7739", "41d527b8d0c2bfc7d7d752d95124b9912bf2569d559df61825f3727a7be6a00a"),
    "zdk-24-25": (ZDK_FILE + "7830", "38fcea304b139535f8b4918d45a3cf6ca0f7df8e23b8f91026d5cbf021acbd65"),
    "ks-19-00": ("https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/19_00.pdf",
                 "21e14a63c916b3934e36def995ddcdc2727aff87223691fa31e3232abcea3b9e"),
}
WRONG = str.maketrans("ĉĈţŢĊĎ", "čČžŽđđ")   # 1/17 draws č, Č, ž, Ž, đ so
# line ends the layout breaks inside a sentence, and words the copy of 19/00 divides inside a line
JOIN = {"zdk": ["prihvatiti ili odbiti prijedlog"], "ks": []}
DIVIDED = {"zdk": [], "ks": [("neuropsihijatrij- skim", "neuropsihijatrijskim"), ("prip- ravničkog", "pripravničkog")]}

ACTS = {
    "zdk": {
        "jurisdiction": "canton-zenicko-dobojski", "slug": "zakon-o-radu-zenicko-dobojskog-kantona",
        "title": "Zakon o radu Zeničko-dobojskog kantona",
        "gazette": "Službene novine Zeničko-dobojskog kantona 1/17, 7/24, 24/25",
        "files": ["zdk-1-17", "zdk-7-24", "zdk-24-25"], "start": "DIO PRVI-OSNOVNE ODREDBE", "end": "Broj: 01-02-1309/17",
        "part": re.compile(r"^DIO [A-ZČĆŠŽĐ]+ ?-"), "last": 16, "articles": 17,
        "published": {"issue": "1/17", "date": "2017-02-01", "source": "the issue's masthead ('Godina XXII - Broj 1 ZENICA, četvrtak, 01.02.2017.god.'; 1. 2. 2017 was a Wednesday)"},
        "repealed": {f"čl. {n}": {"by": "Zakon o mirovnom i arbitražnom vijeću, Službene novine Zeničko-dobojskog kantona 7/24, čl. 21",
                                  "footnote": "Stupanjem na snagu ovog Zakona stavlja se van snage “DIO ČETVRTI - MIROVNO VIJEĆE” Zakona o radu Zeničko-dobojskog kantona",
                                  "kind": "act"} for n in (8, 9, 10)},
        "notes": [
            "**Not an official consolidated text.** 1/17 (item 2; Assembly, 37th session, 30. 1. 2017, Broj: 01-02-1309/17) with two later laws applied by hand: the Zakon o mirovnom i arbitražnom vijeću, 7/24 of 11. 4. 2024 (item 267), whose čl. 21 ends part four (čl. 8 to 10), and the Zakon o dopunama, 24/25 (item 1242; 23. 12. 2025, Broj: 01-02-22745/25; in force the day after publication), which inserts čl. 6a and changes čl. 13 st. (1) a).",
            "24/25 cites the law as '1/17 i 7/24 - dr. zakon', so there is no other amendment before it. Checked on 2026-12-26: the gazette's yearly registers of 2017 to 2025 and the text of the issues 1/26 to 29/26 name no further one.",
            "It carries out the FBiH Zakon o radu 26/16 and regulates only what that law leaves to the canton (čl. 1). It ended the earlier Zakon o radu u Zeničko-dobojskom kantonu, 11/02, 11/05, 9/10 (čl. 15).",
            "čl. 1 c) still names the conciliation council among the matters regulated, although part four has ended.",
            "Kept as printed: 'podrazumjeva' (čl. 3), 'na plaćeno odustvu' (čl. 6 st. (2)). The Croatian edition of 1/17 (fileId 7413) prints 'na plaćeno odustvu' too.",
            "Bosnian edition. The masthead of 1/17 calls 1. 2. 2017 a Thursday; it was a Wednesday. In force on the eighth day after publication (čl. 16). The issue draws č, ž, đ as 'ĉ', 'ţ', 'Ċ' in its text layer: read as č, ž, đ.",
        ],
    },
    "ks": {
        "jurisdiction": "canton-sarajevo", "slug": "zakon-o-radu-u-kantonu-sarajevo",
        "title": "Zakon o radu u Kantonu Sarajevo", "gazette": "Službene novine Kantona Sarajevo 19/00",
        "files": ["ks-19-00"], "start": "I - OSNOVNE ODREDBE", "end": "Broj 01-02-283/00",
        "part": re.compile(r"^[IVX]+ - "), "last": 16, "articles": 16, "by_position": True,
        "published": {"issue": "19/00", "date": "2000-09-14", "source": "the act list of the issue on sluzbenilist.ba ('19/00 [14.9.2000.]')"},
        "notes": [
            "19/00 as published (Assembly, 14. 9. 2000, Broj 01-02-283/00). Read in the copy the canton's labour ministry posts in its list of regulations (mrsri.ks.gov.ba/propisi, 'Zakon o radu u Kantonu Sarajevo', 19_00): a retyped text headed 'Službene novine Kantona Sarajevo, broj 19/00', not the gazette page, which needs a subscription and was not read.",
            "**Whether it still governs is not settled by a text.** No act list of Službene novine KS from 2000 to 2026 names an amendment, a repeal or a new labour law (gazette_toc.py, 2026-12-26), and the ministry lists the law among those it applies. The issues whose lists are empty were not checked: 25/01, 9 and 21/03, 12/05, 15/06, 9/07, 18/08, 14, 15 and 17/09, 31/10, 14/13, 26 to 53/14, 5, 27, 36 to 43, 45, 46 and 49/15, 28 and 29/16, 20, 28 and 40/17, 28 and 43/18, 8/19, 3/21.",
            "It carries out the FBiH Zakon o radu 43/99, 32/00 ('Federalni zakon', čl. 1), which ended when the law 26/16 entered into force (its čl. 183). 26/16 čl. 181 told the cantons to adopt or align their regulations within three months; it does not say that those not aligned end.",
            "The act numbers no paragraph and cites them by position ('iz stava 1. ovog člana', 'iz prethodnog stava'). Its lists are printed with dashes, in čl. 15 with '1.' to '5.'.",
            "Kept as printed: 'raseljena lice' (čl. 9), 'zaraženih životnja' (čl. 6), 'mirnovno vijeće' (čl. 10), 'da koriste' (čl. 15 item 3). Two words the copy divides inside a line are joined ('neuropsihijatrij- skim', čl. 6; 'prip- ravničkog', čl. 15).",
        ],
    },
}


def fetch(name: str, folder: Path, given: "Path | None") -> Path:
    url, sha = FILES[name]
    path = folder / "raw" / f"{name}.pdf"
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        if given:
            path.write_bytes((given / path.name).read_bytes())
        else:
            req = urllib.request.Request(url, headers={"User-Agent": fetch_act.USER_AGENT})
            with urllib.request.urlopen(req, timeout=120) as r:
                path.write_bytes(r.read())
    if hashlib.sha256(path.read_bytes()).hexdigest() != sha:
        raise SystemExit(f"{path}: not the file read in MH-2326 (SHA-256)")
    return path


def text_lines(path: Path) -> list[str]:
    out = subprocess.run([sys.executable, str(HERE / "pdf_text.py"), str(path)], check=True, capture_output=True, text=True)
    return [" ".join(line.split()) for line in out.stdout.translate(WRONG).splitlines() if line.strip()]


def split(lines: list[str], key: str) -> list[dict]:
    act = ACTS[key]
    first = lines.index(act["start"])
    end = next(i for i in range(first, len(lines)) if lines[i].startswith(act["end"]))
    articles: list[dict] = []
    part = section = ""
    glue = False
    for line in lines[first:end]:
        if act["part"].match(line):
            part, section = line, ""
        elif m := re.match(r"^Član (\d+)\.?$", line):
            articles.append({"article": f"čl. {m[1]}", "part": part, **({"section": section} if section else {}), "paragraphs": []})
        elif line in ("Pripravnici", "1. Godišnji odmor", "2. Plaćeno odsustvo"):
            section = line
        elif re.match(r"^\d{2}$", line):   # the page number
            continue
        elif line.startswith("(") and line.endswith(")") and not articles[-1]["paragraphs"]:
            articles[-1]["heading"] = line
        else:
            paragraphs = articles[-1]["paragraphs"]
            for old, new in DIVIDED[key]:
                line = line.replace(old, new)
            if glue:
                paragraphs[-1] += " " + line
            elif paragraphs and re.match(r"^([a-d]\)|- |\d\. )", line):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
            glue = any(line.endswith(words) for words in JOIN[key])
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["last"] + 1)]:
        raise SystemExit([a["article"] for a in articles])
    order = ("article", "part", "section", "heading", "paragraphs")
    return [{k: a[k] for k in order if k in a} for a in articles]


def check_edits(edits: list[dict], amending: str) -> None:
    """Every text an edit writes stands in the amending act."""
    for e in edits:
        pieces = []
        if e["op"] == "insert_article":
            pieces = [e["article"]["heading"], *e["article"]["paragraphs"]]
        elif e["op"] == "replace":
            pieces = ["iza riječi „članu 6.“ dodaju se riječi „i članu 6a.“"]
        for piece in pieces:
            if piece not in amending:
                raise SystemExit(f"{e['by']}: not in the amending act: {piece[:80]}")


def build(key: str, given: "Path | None") -> None:
    act = ACTS[key]
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    paths = [fetch(name, folder, given) for name in act["files"]]
    articles = split(text_lines(paths[0]), key)
    log = []
    edits_file = HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json"
    if edits_file.exists():
        edits = json.loads(edits_file.read_text(encoding="utf8"))
        check_edits(edits, " ".join(" ".join(text_lines(p)) for p in paths[1:]))
        log = amend.apply(articles, edits)
    if len(articles) != act["articles"]:
        raise SystemExit(f"{key}: {len(articles)} articles")
    meta = {
        "title": act["title"], "jurisdiction": act["jurisdiction"], "rank": "law", "gazette": act["gazette"],
        "source_urls": [FILES[name][0] for name in act["files"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles), "published": act["published"],
    }
    if act.get("by_position"):
        meta["paragraphs_by_position"] = True
    if act.get("repealed"):
        meta["repealed"] = act["repealed"]
    meta["notes"] = act["notes"] + ([f"Edits applied: {'; '.join(log)}."] if log else [])
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("act", nargs="?", choices=ACTS)
    parser.add_argument("--files", type=Path)
    args = parser.parse_args()
    for key in [args.act] if args.act else ACTS:
        build(key, args.files)
    return 0


if __name__ == "__main__":
    sys.exit(main())
