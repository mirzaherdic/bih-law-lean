#!/usr/bin/env python3
"""Ingests the RS laws on the social card (62/25) and on voluntary pension funds (13/09, 107/19, 100/25), and the RS rulebooks on
foster care (27/14) and on independent social protection work (90/17) (MH-3041).

  python3 scripts/corpus/rs_social_security.py [--offline]

Texts: gazette pages on the site of the Institute for Social Protection of RS (zszrs.org) and the files of the Insurance
Agency of RS (azors.rs.ba). 107/19 and 100/25 are applied by the edit list in scripts/corpus/amendments/; the text of every edit is
looked up in the amending law (107/19: the Agency's PDF; 100/25: the transcription of the scan). Latin letters typed inside Cyrillic
words are read as Cyrillic. --offline reads the originals in raw/.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import legal_domains  # noqa: E402
from rs_education import lookalikes  # noqa: E402
from rs_social_security_notes import NOTES, PUBLISHED  # noqa: E402

HERE = Path(__file__).resolve().parent
CORPUS = HERE.parents[1] / "corpus" / "rs"
ISSUE = "MH-3041"
INSTITUTE = "https://zszrs.org/wp-content/uploads/2024/04/"
AGENCY = "https://azors.rs.ba/wp-content/uploads/"
FUNDS = "zakon-o-dobrovoljnim-penzijskim-fondovima-i-penzijskim-planovima"
SCAN = "transcribed/rs-zakon-o-izmjenama-zakona-o-dobrovoljnim-penzijskim-fondovima-100-25.txt"
SOLO = "transcribed/rs-pravilnik-o-samostalnom-obavljanju-poslova-socijalne-zastite-90-17.txt"
SOCIAL_NOTE = "Social protection; the vocabulary has no domain of its own for social assistance (MH-1549)."

ACTS = [
    {"slug": "zakon-o-socijalnoj-karti", "title": "Закон о социјалној карти", "rank": "law", "gazette": "62/25",
     "url": INSTITUTE + "Zakon-o-Socijalnoj-karti-22Sluzbeni-glasnik-Republike-Srpske22-broj-62-2025.pdf",
     "sha256": "98160e701917218dfc01095e5cccab6776c3c54296a554bfc7a4ebd8ca9bc303", "start": "О СОЦИЈАЛНОЈ КАРТИ", "drop": [("СЛУЖБЕНИ ГЛАСНИК", "Члан 7.")],
     "fixes": [("Социјалне карте je:", "Социјалне карте је:"), ("социјалноекономског", "социјално-економског"),
               ("борачкоинвалидске", "борачко-инвалидске")],
     "domains": ["Pensions and social security", "Personal data"], "domain_note": SOCIAL_NOTE},
    {"slug": FUNDS, "title": "Закон о добровољним пензијским фондовима и пензијским плановима", "rank": "law", "gazette": "13/09, 107/19, 100/25",
     "url": AGENCY + "2022/06/zakon_dpf_penzijski-planovi.pdf", "sha256": "90c9279fb8c8bb4d5334143600d848533162d4bb658253a2d5131759749bd854", "start": "I ОСНОВНЕ ОДРЕДБЕ",
     "join": ["и) улаже имовину добровољног пензијског фонда супротно одредбама", "њ) објави оглас, односно јавни позив или даје информације супротно"], "part": "I ОСНОВНЕ ОДРЕДБЕ",
     "amending": {"107/19": (AGENCY + "2022/06/Zakon_izmjene_dopune_Zakona_dpf_penz_planovima.pdf", "b570fc0e80b3d68b4e35b00a717ea01fdf31f2d91f0620df5aedf7e9fb4d1a40"),
                  "100/25": (AGENCY + "2025/11/broj100.pdf", "b61430a1dc741504ff67d991b6ba364949b30803c3c4eb385f7a630ec4d61263")},
     "domains": ["Pensions and social security"]},
    {"slug": "pravilnik-o-hraniteljstvu", "title": "Правилник о хранитељству", "rank": "bylaw", "gazette": "27/14",
     "url": INSTITUTE + "9.-Pravilnik-o-hraniteljstvu-Sluzbeni-glasnik-Republike-Srpske-27-2014.pdf", "sha256": "e36b592f91f40fbb34031b66550739a36afa9be890adc4e29c4d9df837210d57",
     "start": "О ХРАНИТЕЉСТВУ", "join": ["(2) Програм из става 1. овог члана налази се", "(1) Током надзора над радом хранитеља надлежни",
              "КОРИСНИЦИ НА КОЈЕ СЕ ПРОГРАМ"], "annex": ("Прилог 1.", "Прилог 2."),
     "domains": ["Pensions and social security", "Family law"], "domain_note": SOCIAL_NOTE},
    {"slug": "pravilnik-o-samostalnom-obavljanju-poslova-socijalne-zastite", "title": "Правилник о самосталном обављању послова социјалне заштите",
     "rank": "bylaw", "gazette": "90/17",
     "url": INSTITUTE + "21.-Pravilnik-o-samostalnom-obavljanju-poslova-socijalne-zastite%E2%80%8B%E2%80%8B-Sluzbeni-glasnik-Republike-Srpske-90-2017.pdf",
     "sha256": "6a886ef38a17d62fe5baea0bd1d380043529efc1f5b17cc84609dacb5c5b8032", "transcription": SOLO, "domains": ["Pensions and social security"], "domain_note": SOCIAL_NOTE},
]


def original(folder: Path, url: str, sha256: str, offline: bool) -> bytes:
    path = folder / "raw" / (hashlib.sha256(url.encode()).hexdigest()[:8] + ".pdf")
    raw = path.read_bytes() if offline else fetch_act.download(url)[0]
    if hashlib.sha256(raw).hexdigest() != sha256:
        raise SystemExit(f"{url}: the file has changed (SHA-256 {hashlib.sha256(raw).hexdigest()}): compare it before use")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def transcribed(name: str) -> list[str]:
    lines = (HERE / name).read_text(encoding="utf8").splitlines()
    return [line for line in lines if line and not line.startswith(("#", "==="))]


def squeeze(text: str) -> str:
    """Letters, digits and marks without spaces and hyphens; quotation marks and dashes of all kinds left out."""
    return re.sub(r'[\s\-–­“”„"‟]', "", lookalikes(text)[0])


def source_lines(act: dict, raw: bytes) -> list[str]:
    lines = fetch_act.lines_of(raw, "act.pdf", "application/pdf")
    if "transcription" not in act:
        return fetch_act.prepare(lines, None, [], act.get("start", ""), act.get("drop", []), [], act.get("join", []))[0]
    text = transcribed(act["transcription"])
    # the running header of p. 29 stands inside the page's text
    page = re.sub(r"2\.10\.2017\.\s*СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 90 29", "", "\n".join(lines))
    if squeeze("\n".join(text)) not in squeeze(page):
        raise SystemExit(f"{act['slug']}: the transcription is not the PDF's text, letter by letter")
    return text


def new_texts(edit: dict) -> list[str]:
    if "new" in edit:
        old = [squeeze(line) for line in edit["old"].split("\n")]
        return [line for line in edit["new"].split("\n") if squeeze(line) not in old]
    if edit["op"] == "insert_article":
        return edit["article"]["paragraphs"] + [edit["article"].get("heading", "")]
    return edit.get("paragraphs", []) + [edit.get("text", "")]


def check_edits(edits: list[dict], laws: dict[str, str]) -> None:
    missing = []
    for edit in edits:
        if edit.get("adapted"):   # words joined to the act's own text, read and explained in the edit
            continue
        law = laws[edit["by"].split()[0]]
        for text in new_texts(edit):
            for line in text.split("\n"):
                if line != "(брисано)" and squeeze(line).rstrip(".,") not in law:
                    missing.append(f"{edit['by']} {edit['article']}: not in the amending law: {line[:90]}")
    if missing:
        raise SystemExit("\n".join(missing))


def build(act: dict, offline: bool) -> None:
    folder = CORPUS / act["slug"]
    raw = original(folder, act["url"], act["sha256"], offline)
    lines = [lookalikes(line)[0] for line in source_lines(act, raw)]
    for old, new in act.get("fixes", []):   # a word in Latin letters, a compound's hyphen lost at a line break
        if sum(line.count(old) for line in lines) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} does not stand once in the text")
        lines = [line.replace(old, new) for line in lines]
    annex = []
    if "annex" in act:
        first, last = (lines.index(line) for line in act["annex"])
        annex, lines = lines[first + 1:last], lines[:first]
        annex = [{"article": "Prilog 1", "heading": annex[0], "paragraphs": annex[1:]}]
    articles = fetch_act.split_articles(lines, title_above=True)
    for i, article in enumerate(articles):   # the part title at which the text starts
        if not act.get("part") or article.get("part"):
            break
        articles[i] = {"article": article["article"], "part": act["part"], **article}
    meta = {"title": act["title"], "jurisdiction": "rs", "rank": act["rank"], "gazette": f"Službeni glasnik Republike Srpske {act['gazette']}",
            "source_urls": [act["url"]], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False}
    if "amending" in act:
        laws = {}
        for number, (url, digest) in act["amending"].items():
            pdf = original(folder, url, digest, offline)
            meta["source_urls"].append(url)
            text = transcribed(SCAN) if number == "100/25" else fetch_act.lines_of(pdf, "act.pdf", "application/pdf")
            laws[number] = squeeze("\n".join(text))
        edits = json.loads((HERE / "amendments" / f"rs-{act['slug']}.json").read_text(encoding="utf8"))
        check_edits(edits, laws)
        amend.apply(articles, edits)
    articles += annex
    meta["articles"] = fetch_act.count_articles(articles)
    issue, date = PUBLISHED[act["slug"]]
    meta["published"] = {"issue": issue, "date": date, "source": f"act list of Službeni glasnik Republike Srpske {issue} on online.slglasnik.org (gazette_toc.py, {ISSUE})"}
    meta["notes"] = NOTES[act["slug"]]
    old = folder / "meta.json"
    if old.exists():
        for key, value in json.loads(old.read_text(encoding="utf8")).items():
            if key == "norms_partial" or (key == "fetched_at" and offline):
                meta[key] = value
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    legal_domains.write_domains(folder, act["domains"], ISSUE)
    if act.get("domain_note"):
        path = folder / "domains.json"
        path.write_text(json.dumps({**json.loads(path.read_text(encoding="utf8")), "note": act["domain_note"]}, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"rs/{act['slug']}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading")
    args = parser.parse_args()
    for act in ACTS:
        build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
