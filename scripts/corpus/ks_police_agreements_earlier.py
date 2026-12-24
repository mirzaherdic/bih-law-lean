#!/usr/bin/env python3
"""Ingests the collective agreements for the Kanton Sarajevo police that came before 13/26 (MH-1580): KS 14/20, 42/20, 6/22, 4/24.

  python3 scripts/corpus/ks_police_agreements_earlier.py [--offline]

Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo, four agreements, each ended by the next; the one
in force (13/26) is ks_police_agreement.py. The recipe

  1. reads the gazette pages a cantonal ministry posts, checked by SHA-256 (42/20 is set in Type 3 fonts: type3_text.py);
  2. splits them into articles: '(1)' paragraphs, lettered items (14/20 also '1)' and '-'), the title in brackets under each 'Član N.',
     the table of ranks in rows;
  3. compares 6/22 and 4/24 word for word with the copies the police union posts.

The amending agreement 20/22 was not found, except the page with its signatures (corpus/sources/canton-sarajevo--police-and-pay.md).
--offline reads the files in each act's raw/ folder. Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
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

import pdf_text  # noqa: E402
import type3_text  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from ks_police_agreement import AGENT, JURISDICTION, SLUG, heading  # noqa: E402

TABLE = json.loads((HERE / "outline_glyphs" / "ks-sluzbene-novine-type3.json").read_text(encoding="utf8"))
LABOUR = "https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/"
UNION = "https://sindikatpolicijeks.co.ba/v3/wp-content/uploads/"
TITLE = "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo"
ARTICLE = re.compile(r"Član (\d+a?)\.$")
PART = re.compile(r"[IVX]+ [-–] [A-ZČĆŽŠĐ ,]+$")
CAPITALS = re.compile(r"[A-ZČĆŽŠĐ ,]+$")
PARAGRAPH = re.compile(r"\((\d+)\) ")
ROW = re.compile(r" ?\b([IVX]+) (\D+?) (\d,\d\d)")
HEADER = re.compile(r"(PLATNI RAZRED|Platni razred) (ČIN|Činovi) (KOEFICIJENT|Koeficijent)(?: |$)")
# 4/24: the text layer gives č, ž and đ as other letters.
WRONG = str.maketrans("ĉĈţŢĊ", "čČžŽđ")
TIMES = re.compile(r"(\d\d,\d\d)- (\d\d,\d\d)")   # '07,00-' / '15,30' over two lines
HYPHEN = ("prebivalištaboravišta", "prebivališta-boravišta")   # printed over two lines; the hyphen joins two words
FIRST = "I - OPĆE ODREDBE"
CLAUSE = ("Its čl. 3 st. (3) applies the most favourable right ('najpovoljnije pravo') to the worker where the Zakon o radu, other regulations on "
          "employment and the agreements regulate a right differently")

COMMON = ("Collective agreement, not a law or a bylaw: recorded with rank 'bylaw' because the schema has no rank for it. Concluded under čl. 137 and "
          "138 of the FBiH Zakon o radu by the Government of the Canton, as employer, and the police union, so it stands below a law.")
NO_NORMS = ("No norms extracted: the agreement has ended; ingested in MH-1580 to know which right applied to dismissals and payments of its time.")

ACTS = {
    "14/20": {
        "file": ("mrsri-14_20.pdf", LABOUR + "14_20.pdf", "190ff09c95bed8d826171ea47b53667615b8c3821f8d314991499742acba89bb"),
        "end": "Broj SPKS-180/20", "articles": 77, "hyphens": 2, "item": r"[a-z]\) ", "published": "2020-04-16",
        # Lists printed with '1)' or dashes, by article; čl. 53 prints '(2)' twice.
        "items": {"čl. 1": r"\d\) ", "čl. 2": "- ", "čl. 68": "- "}, "repeated": ("čl. 53", "(2) Poslodavac će "),
        "notes": [
            "**Ended**: signed on 31. 3. 2020 (Broj SPKS-180/20 and 02/1-30-9133/20), in force and applied from 1. 4. 2020 for three months (čl. 77 st. (1) and "
            "(2)); its rules on rights and obligations at most three months longer (čl. 74), until 42/20, applied from 1. 10. 2020, replaced it (42/20 "
            "čl. 78 st. (3), except čl. 33 and 43, kept to 31. 12. 2020). It replaced 4/18 with 46/19 (čl. 77 st. (3)), which are not in corpus/ (not found, MH-1580).",
            CLAUSE + ". Surplus: čl. 21; severance: čl. 37 (five salaries to 15 years of insurance, ten above).",
            "Source: the pages of Službene novine Kantona Sarajevo 14/20 of 16. 4. 2020 (text layer) on the site of the canton's Ministry for labour, social "
            "policy, displaced persons and refugees, linked from its list 'Propisi'.",
            "Kept as printed: two paragraphs '(2)' in čl. 53; the quotation mark that closes čl. 21 st. (7) without an opening one; 'iz stava 1)' (čl. 25 st. (2)); 'stava 5. ovog člana' "
            "in čl. 55 st. (4), where the arbitrators are in st. (2); 'otakazati' (čl. 66), 'sastanicma' (čl. 65), 'Fedracije' (čl. 77), 'plata' and "
            "'plaća' side by side. The lines '1)' of čl. 1 and the dashes of čl. 2 and 68 are list items."],
    },
    "42/20": {
        "file": ("mrsri-42_20_kol_ugovor_sindikat_policije.pdf", LABOUR + "42_20_kol_ugovor_sindikat_policije.pdf",
                 "ba3c663b4a4592aec5cac886e856e4cbaaefe62a5d258409be765456739aa890"),
        "end": "Broj SPKS - 543/20.", "articles": 78, "hyphens": 1, "item": r"[a-z]\) ", "published": "2020-10-22", "type3": True,
        "notes": [
            "**Ended**: signed on 16. 10. 2020 (Broj SPKS - 543/20 and 02/01-04-40394/20), in force and applied from 1. 10. 2020 to 31. 12. 2021 (čl. 78 st. (1); "
            "čl. 32 and 42 from 1. 1. 2021, st. (2)), its rules at most three months longer (čl. 74); replaced by 6/22, applied from 1. 1. 2022 (its last "
            "article). It replaced 14/20 (čl. 78 st. (3)).",
            CLAUSE + " (here 'ugovorom ili drugim pojedinačnim aktima', without naming a collective agreement). Surplus: čl. 20; severance: čl. 36 (five "
            "salaries to 15 years of insurance, ten above; only for the surplus of čl. 20 st. (1) a) and b)).",
            "Source: the pages of Službene novine Kantona Sarajevo 42/20 of 22. 10. 2020 on the site of the canton's Ministry for labour, social policy, "
            "displaced persons and refugees, linked from its list 'Propisi'. They are set in Type 3 fonts without Unicode maps, read by "
            "scripts/corpus/type3_text.py; a second reading, its letters found from the words of 14/20 and 6/22, gave every glyph the same letter.",
            "Kept as printed: 'ovog ovog' (čl. 68), 'mraju' and 'šrajka' (čl. 57), 'eventulano' (čl. 42), 'posječne' (čl. 35), 'nadložnosti' (čl. 14), 'namješetenike' (čl. 6), "
            "'donešena' (čl. 78)."],
    },
    "6/22": {
        "file": ("mrsri-6_22.pdf", LABOUR + "6_22.pdf", "e0cb615558c568615e73d9d0f1ed8c4d7ef99839ccd4f21bf007e5a6d1f78b8e"),
        "copy": ("sindikat-policije-6-22.pdf", UNION + "2022/02/Kolektivni_ugovor_policija_2022.pdf",
                 "e30327df66fc33a15f356a92259bd06abc049edff15c87ad0ec5a1b38e015fcd"),
        "end": "Broj SPKS-24/22", "articles": 82, "hyphens": 0, "item": r"[a-z]\) ", "published": "2022-02-10",
        "sequence": ["čl. 81 follows čl. 81"],
        "notes": [
            "**Ended**: signed on 4. 2. 2022 (Broj SPKS-24/22 and 02/01-30-2875/22), in force from that day, applied from 1. 1. 2022 to 31. 12. 2023 (the first čl. 81), at most "
            "three months longer (čl. 74 st. (2)); replaced by 4/24, applied from 1. 1. 2024 (4/24, the second čl. 81). It replaced 42/20 (the second čl. 81).",
            "**The amending agreement is not applied**: Kolektivni ugovor o izmjenama …, signed on 4. 4. 2022, Službene novine Kantona Sarajevo 20/22 of 19. 5. 2022. "
            "Only the end of it, with the signatures, was found (p. 19 of the issue); what it changed was not read. This is the text of 6/22 as first published, so an "
            "article may have read differently from the spring of 2022. Čl. 3, 20 and 36 read the same in 4/24.",
            CLAUSE + ". Surplus: čl. 20; severance: čl. 36 (five salaries to 15 years of insurance, ten above; only for the surplus of čl. 20 st. (1) a) and b)).",
            "Source: the pages of Službene novine Kantona Sarajevo 6/22 of 10. 2. 2022 (text layer) on the site of the canton's Ministry for labour, social policy, "
            "displaced persons and refugees, linked from its list 'Propisi'; compared word for word with the copy of the police union: no difference.",
            "Kept as printed: the last article is numbered 'Član 81.' again (it would be 82); 'ovog ovog' (čl. 68), 'naorganizaciju' (čl. 55), 'se ne dogovore' with "
            "'se' twice (čl. 24 st. (2)), 'prekovremni' (čl. 15), 'incijativu' (čl. 73, 76), 'šrajka' and 'najksanije' (čl. 57), 'Kolektivim' (čl. 70)."],
    },
    "4/24": {
        "file": ("mup-4-24.pdf", "https://mup.ks.gov.ba/sites/default/files/2024-02/kolektivni%20ugovor%20%20Vlada%20i%20sindikat%20policije.pdf",
                 "9c229863a7b05bf4202c0f7768a76dd0870610f7c6fbfb18cbdeb9b773b5cda3"),
        "copy": ("sindikat-policije-4-24.pdf", UNION + "2024/02/KU_policija_2024.pdf",
                 "ba0132d915e65eb2058683dad6577e36c7be3526333dc98e81babc718eb8730e"),
        "end": "Broj 09/24", "articles": 83, "hyphens": 2, "item": r"[a-z]\) ", "published": "2024-02-01",
        "sequence": ["čl. 81 follows čl. 81"],
        "notes": [
            "**Ended**: signed on 19. 1. 2024 (Broj 09/24 and 02/01-30-1698/24), in force from that day, applied from 1. 1. 2024 to 31. 12. 2025 (the first čl. 81), at most "
            "three months longer (čl. 74 st. (2)); replaced by 13/26, applied from 1. 1. 2026 (13/26 čl. 82). It replaced 6/22 with 20/22 (the second čl. 81).",
            CLAUSE + ". Surplus: čl. 20; severance: čl. 36 (five salaries to 15 years of insurance, ten above; only for the surplus of čl. 20 st. (1) a) and b)).",
            "Source: the pages of Službene novine Kantona Sarajevo 4/24 of 1. 2. 2024 on the site of the canton's Ministry of Internal Affairs (list 'Propisi MUP'); "
            "the text layer gives č, ž and đ as 'ĉ', 'ţ' and 'Ċ', corrected. Compared word for word with the copy of the police union: no difference.",
            "Kept as printed: čl. 37a between čl. 37 and 38; the last article is numbered 'Član 81.' again (it would be 82); 'ovog ovog' (čl. 68), 'prekovremni' (čl. 15), 'incijativu' (čl. 73, 76), 'šrajka' and 'najksanije' "
            "(čl. 57), 'Kolektivim' (čl. 70)."],
    },
}


def folder(issue: str) -> Path:
    return ROOT / "corpus" / JURISDICTION / f"{SLUG}-{issue.replace('/', '-')}"


def fetch(issue: str, source: tuple[str, str, str], offline: bool) -> bytes:
    name, url, digest = source
    path = folder(issue) / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": AGENT}), timeout=50) as response:
            path.write_bytes(response.read())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != digest:
        raise SystemExit(f"{name}: not the file this recipe was written for")
    return raw


def text_lines(raw: bytes, act: dict) -> tuple[str, list[str]]:
    """The preamble and the lines from the first chapter's title to the signatures."""
    if act.get("type3"):
        pages = type3_text.page_lines(raw, TABLE)
        lines = pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(pages, ARTICLE)), ARTICLE)
    else:
        lines = [line.translate(WRONG) for line in pdf_text.pdf_lines(raw, ARTICLE)]
    start = lines.index(FIRST)
    if not " ".join(lines[start - 3:start]).endswith("KOLEKTIVNI UGOVOR IZMEĐU VLADE KANTONA SARAJEVO I SINDIKATA POLICIJE KANTONA SARAJEVO"):
        raise SystemExit("title not as expected")
    preamble = lines[start - 4]
    preamble = preamble[preamble.index("Na osnovu člana 137. i 138. Zakona o radu"):]
    text = "\n".join(lines[start:lines.index(act["end"])])
    if text.count(HYPHEN[0]) != act["hyphens"]:
        raise SystemExit(f"prebivališta-boravišta: {text.count(HYPHEN[0])}, not as expected")
    return preamble, TIMES.sub(r"\1-\2", text.replace(*HYPHEN)).split("\n")


def rows(lines: list[str]) -> list[str]:
    """The table of ranks and coefficients: header and ten rows, which the text layer runs together."""
    at = next(i for i, line in enumerate(lines) if HEADER.match(line))
    header = HEADER.match(lines[at])
    end = next(i for i in range(at, len(lines)) if ARTICLE.match(lines[i]))
    rest = " ".join([lines[at][header.end():], *lines[at + 1:end]]).strip()
    found = ROW.findall(rest)
    if len(found) != 10 or " ".join(" ".join(r) for r in found) != rest:
        raise SystemExit(f"table: {len(found)} rows read, or text left over: {rest[:200]!r}")
    return lines[:at] + [" | ".join(header.groups())] + [" | ".join(r) for r in found] + lines[end:]


def split(lines: list[str], act: dict) -> list[dict]:
    articles: list[dict] = []
    part = ""
    in_table = False
    repeated = act.get("repeated", ("", " "))
    for line in lines:
        found = ARTICLE.match(line)
        if found:
            articles.append({"article": f"čl. {found[1]}", "part": part, "heading": "", "paragraphs": []})
            in_table = False
            continue
        if PART.match(line):
            part = line
            continue
        if CAPITALS.match(line) and articles and articles[-1]["part"] != part:   # the second line of a chapter's title
            part += " " + line
            continue
        a = articles[-1]
        if not a["heading"]:
            a["heading"], line = heading(line)
            if not line:
                continue
        paragraphs = a["paragraphs"]
        in_table = in_table or bool(re.match(r"platni razred \|", line, re.I))
        number = PARAGRAPH.match(line)
        numbered = [p for p in paragraphs if PARAGRAPH.match(p)]
        if number and (int(number[1]) == len(numbered) + 1 or (a["article"] == repeated[0] and line.startswith(repeated[1]))):
            paragraphs.append(line)
        elif not paragraphs:
            paragraphs.append(line)
        elif in_table or re.match(act["item"], line) or (a["article"] in act.get("items", {}) and re.match(act["items"][a["article"]], line)):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs[-1] += " " + line   # the rest of a sentence after a column, a page or a colon
    return articles


def words(preamble: str, lines: list[str]) -> list[str]:
    return " ".join([preamble, *lines]).split()


def build(issue: str, offline: bool) -> None:
    act = ACTS[issue]
    preamble, lines = text_lines(fetch(issue, act["file"], offline), act)
    sources = [act["file"][1]]
    if "copy" in act:
        if words(*text_lines(fetch(issue, act["copy"], offline), act)) != words(preamble, lines):
            raise SystemExit(f"{issue}: the union's copy differs")
        sources.append(act["copy"][1])
    lines = rows(lines)
    articles = split(lines, act)
    joined = " ".join(" ".join([a["heading"], *a["paragraphs"]]) for a in articles).split()
    plain = " ".join(line for line in lines if not ARTICLE.match(line)).split()
    parts = " ".join(dict.fromkeys(a["part"] for a in articles)).split()
    if sorted(joined + parts) != sorted(plain):
        raise SystemExit(f"{issue}: words lost or added in the split")
    problems = check_sequence(articles)
    if problems != act.get("sequence", []) or count_articles(articles) != act["articles"]:
        raise SystemExit(f"{issue}: irregular sequence: {problems} ({count_articles(articles)})")
    articles.insert(0, {"article": "preambula", "paragraphs": [preamble]})
    date = dt.date.fromisoformat(act["published"])
    meta = {
        "title": f"{TITLE} ({issue})", "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"Službene novine Kantona Sarajevo {issue}",
        "source_urls": sources, "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": [COMMON, *act["notes"], NO_NORMS],
        "published": {"issue": issue, "date": act["published"],
                      "source": f"the act list on sluzbenilist.ba ({date.day}.{date.month}.{date.year}, gazette_toc.py --gazette ks, MH-1580)"},
    }
    target = folder(issue)
    with (target / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (target / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{target.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    offline = parser.parse_args().offline
    for issue in ACTS:
        build(issue, offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
