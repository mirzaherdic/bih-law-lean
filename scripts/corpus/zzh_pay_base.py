#!/usr/bin/env python3
"""Ingests the ŽZH Government's decisions on the salary base of 2023, 2024 and 2025 and its police pay decree of 2008 (MH-1862).

  python3 scripts/corpus/zzh_pay_base.py [--issues DIR]

Whole issues of Narodne novine Županije Zapadnohercegovačke from the Assembly's archive, which its login page opens to anyone as a
guest (button 'Gost') for issues older than 365 days: see `archive` and corpus/SOURCES.md. Checked by SHA-256 and kept in raw/.
The pages set these acts in two columns between other acts, so their text is written here and every line of it is looked for, word for
word, in the text layer of the pages named (labels and spaces apart). The decisions of 2023 and 2024 were amended: amend.py applies
the edit lists in amendments/.
"""
import argparse
import datetime as dt
import hashlib
import html
import http.cookiejar
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402
import usk_education as usk  # noqa: E402
import zzh_gazette  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
ARCHIVE = "https://www.skupstina-zzh.ba/NarodneNovineApp/nn.aspx"
# date of the issue (masthead), pages with the act (from 1), SHA-256 of the issue
ISSUES = {
    "7/08": ("2008-05-26", (2,), "a96447ac73640e02ef41561279f364d37d7116867114d3fab6e636b39f950068"),
    "9/23": ("2023-03-17", (7, 8), "a9ea67c985f252d50a93e37cf2cf84a20ea4cc3b0dd2c2dcd8d6eb498cb6bbc5"),
    "23/23": ("2023-07-05", (3,), "a9d5ffe188a89c81c1d8213da0a76eb2aeb76cca26026d0ce05fb3ddeae53118"),
    "15/24": ("2024-07-08", (4,), "e7c056c436884e7553cf3795e79a2b5e6080dd0c9683b9d7fb854da5212bc24b"),
    "20/24": ("2024-09-10", (2, 3), "4dc8fb50626fc3829ec6da655c320cd4260d9187bcc5254c4b6a4276c9d974e7"),
    "24/24": ("2024-11-14", (5,), "0962ef0f5b01b5a90d9536dc655930d7774d7c97ccc0d8ea4b01d98f55c51392"),
    "6/25": ("2025-03-18", (11,), "522ef9623c44db48eaf3e00aab24dd080f5c44111f82f8ff5989b7c3e0c802ec"),
    "11/25": ("2025-05-23", (19,), "c54c17150fe7e11604a650e695d974199974cc37f294171391a9fbd84539a8a4"),
}
TITLE = ("Odluka o utvrđivanju osnovice za izračun bruto plaće izabranih dužnosnika, nositelja izvršnih funkcija i savjetnika u institucijama "
         "vlasti u Županiji Zapadnohercegovačkoj, državnih službenika i namještenika u tijelima državne službe, zaposlenika u školama koji su "
         "korisnici Proračuna Županije Zapadnohercegovačke i ostalih uposlenika korisnika Proračuna Županije Zapadnohercegovačke")
WHO = TITLE.removeprefix("Odluka o utvrđivanju osnovice ")
SLUG = "odluka-o-utvrdjivanju-osnovice-za-izracun-bruto-place"


def base_articles(lead: str, amounts: tuple[str, ...], end_title: str, end: str, force: str, subject: str) -> list[dict]:
    a, b, c, d, e = amounts
    return [
        {"article": "čl. 1", "heading": subject, "paragraphs": ["\n".join([
            f"{lead} osnovica {WHO} u slijedećim iznosima:",
            f"a) osnovica za izračun bruto plaće izabranih dužnosnika, nositelja izvršnih funkcija i savjetnika u institucijama vlasti u Županiji Zapadnohercegovačkoj iznosi {a} KM,",
            f"b) osnovica za izračun bruto plaće državnih službenika i namještenika u tijelima državne službe u Županiji Zapadnohercegovačkoj iznosi {b} KM,",
            f"c) osnovica za izračun bruto plaće zaposlenika u srednjim školama koje su korisnici Proračuna Županije Zapadnohercegovačke iznosi {c} KM,",
            f"d) osnovica za izračun bruto plaće zaposlenika u osnovnim školama koje su korisnici Proračuna Županije Zapadnohercegovačke iznosi {d} KM,",
            f"e) osnovica za izračun bruto plaće ostalih uposlenika korisnika Proračuna Županije Zapadnohercegovačke iznosi {e} KM."])]},
        {"article": "čl. 2", "heading": end_title, "paragraphs": [end]},
        {"article": "čl. 3", "heading": "(Stupanje na snagu)", "paragraphs": [force]},
    ]


def common(session: str, issue: str) -> list[str]:
    return [
        "**The amounts are gross** ('za izračun bruto plaće'): contributions and tax come out of them. Never compare them with the net bases of the federal police pay law or of other cantons without that step.",
        "**The police are item e)**, 'ostali uposlenici korisnika Proračuna', though the text does not name them: the enacting clause cites čl. 85 st. (1) of the Zakon o policijskim službenicima (the common base set by the Government), "
        "and the police pay law of 2026 (14/26, bill text) čl. 35 item e) speaks of item e) of this decision's 2025 version 'koja se odnosi na policijske službenike'. The coefficients: Uredba 7/08 čl. 3.",
        f"Source: {GAZETTE} {issue}, whole issue from the Assembly's archive, open to guests for issues older than 365 days; text layer. {session}",
        "The list labels a) to e) hang in the margin and the text layer gives them after the first line of their item; put back in front.",
    ]


ACTS = {
    SLUG + "-11-25": {
        "title": TITLE + " (11/25)", "issues": ("11/25",), "domains": ("Labour", "Police and internal affairs"),
        "articles": base_articles("Ovom Odlukom utvrđuje se", ("363,32", "712,40", "664,61", "732,74", "399,65"), "(Prestanak važenja ranije Odluke)",
                                  f"Početkom primjene ove Odluke prestaje važiti Odluka o utvrđivanju osnovice {WHO} (‘’Narodne novine Županije Zapadnohercegovačke’’, broj: 20/24, 24/24 i 6/25 ).",
                                  "Ova Odluka stupa na snagu narednog dana od dana objave u “Narodnim novinama Županije Zapadnohercegovačke”, a primjenjivat će se od 01. svibnja 2025. godine.", "(Predmet)"),
        "notes": common("Government, 72nd session, 20. 5. 2025, Broj: 01-628-1/25-72; item 426.", "11/25") + [
            "Item e) for the police ended on 1. 6. 2026 (police pay law 14/26 čl. 35 item e)); the budget execution law for 2026 (28/25, 14/26) čl. 29 then sets the base. What replaced the other items was not looked up here.",
            "Printed so: item e) carries its label twice ('e) osnovica … uposlenika', with a second 'e)' in the margin); written once.",
            "Amendment check (2026-12-25, MH-1862): the text of 12/25 to 27/25 (11. 12. 2025) was searched for 'osnovic': no amendment. The issues after it are open to subscribers only; the law of 10. 6. 2026 cites the decision as 11/25 alone.",
        ]},
    SLUG + "-20-24": {
        "title": TITLE + " (20/24)", "issues": ("20/24", "24/24", "6/25"), "domains": ("Labour", "Police and internal affairs"),
        "articles": base_articles("Ovom Odlukom utvrđuje se", ("339,55", "665,79", "580,50", "684,80", "373,50"), "(Prestanak važenja ranije Odluke)",
                                  f"Početkom primjene ove Odluke prestaje vrijediti Odluka o utvrđivanju osnovice {WHO} (‘’Narodne novine Županije Zapadnohercegovačke’’, broj: 9/23,23/23 i 15/24).",
                                  "Ova Odluka stupa na snagu narednog dana od dana objave u “Narodnim novinama Županije Zapadnohercegovačke”, a primjenjivat će se od 01. kolovoza 2024. godine.", "(Predmet Odluke)"),
        "notes": common("Government, 45th session, 6. 9. 2024, Broj: 01-1073-1/24-45; item 565.", "20/24") + [
            "**Not an official consolidated text**; both amendments change item c) (secondary schools) only: 580,50 KM as published, 621,13 KM from 1. 10. 2024 (24/24, item 639), 664,61 KM from 1. 3. 2025 (6/25, item 302, Broj: 01-281-1/25-64).",
            "**Ended**: applied from 1. 8. 2024 to 30. 4. 2025; replaced by 11/25 (its čl. 2), which names these three issues and no other.",
        ]},
    SLUG + "-9-23": {
        "title": TITLE + " (9/23)", "issues": ("9/23", "23/23", "15/24"), "domains": ("Labour", "Police and internal affairs"),
        "articles": base_articles("Utvrđuje se", ("317,34", "622,23", "580,50", "622,23", "349,06"), "(Prestanak važenja drugog propisa)",
                                  f"Stupanjem na snagu ove Odluke prestaje vrijediti Odluka o utvrđivanju osnovice {WHO} (“Narodne novine Županije Zapadnohercegovačke’’, broj: 32/21).",
                                  "Ova Odluka stupa na snagu danom donošenja, primjenjivat će se od 01. veljače 2023. godine i objavit će se u “Narodnim novinama Županije Zapadnohercegovačke”.", "(Predmet Odluke)"),
        "notes": common("Government, 150th session, 27. 2. 2023, Broj: 01-226-1/23-150; item 121.", "9/23") + [
            "**Not an official consolidated text**; both amendments change item d) (primary schools) only: 622,23 KM as published, 640,15 KM from 1. 5. 2023 (23/23), 684,80 KM from 1. 6. 2024 (15/24).",
            "**Ended**: applied from 1. 2. 2023 to 31. 7. 2024; replaced by 20/24 (its čl. 2), which names these three issues and no other.",
        ]},
    "uredba-o-placama-i-drugim-oblicima-naknada-policijskih-sluzbenika-zupanije-zapadnohercegovacke": {
        "title": "Uredba o plaćama i drugim oblicima naknada policijskih službenika Županije Zapadnohercegovačke", "issues": ("7/08",),
        "domains": ("Labour", "Police and internal affairs"),
        "articles": [
            {"article": "čl. 1", "paragraphs": ["Ovom Uredbom se uređuju plaće, platni razredi i koeficijenti za platne razrede policijskih službenika Županije Zapadnohercegovačke, naknade plaća i druga pitanja od značaja za provođenje ove Uredbe."]},
            {"article": "čl. 2", "paragraphs": ["Plaća policijskog službenika veže se za čin koji taj policijski službenik ima, obračunava se prema zajedničkoj osnovici plaća za sve policijske službenike koju određuje Vlada Županije Zapadnohercegovačke i na temelju koeficijenata koji su utvrđeni za pojedine platne razrede."]},
            {"article": "čl. 3", "paragraphs": ["\n".join([
                "Policijskim službenicima ovisno o dodijeljenom činu utvrđuje se koeficijent u pojedinom platnom razredu, kako slijedi:",
                "ČIN | Koeficijent",
                "I platni razred – generalni inspektor policije | 10,0", "II platni razred – glavni inspektor | 8,0", "III platni razred – samostalni inspektor | 7,0",
                "IV platni razred – viši inspektor | 6,5", "V platni razred – inspektor | 6,0", "VI platni razred – mlađi inspektor | 4,7",
                "VII platni razred – stariji narednik | 4,25", "VIII platni razred – narednik | 4,1", "IX platni razred – stariji policajac | 3,95",
                "X platni razred - policajac | 3,8"])]},
            {"article": "čl. 4", "paragraphs": [
                "Ministar unutarnjih poslova će na prijedlog policijskog komesara u roku od 60 dana od dana stupanja na snagu ove Uredbe donijeti Pravilnik o naknadama plaće i ostalim naknadama policijskih službenika.",
                "Pravilnik iz stavka 1. ovog članka stupa na snagu nakon dobivene suglasnosti Vlade Županije Zapadnohercegovačke."]},
            {"article": "čl. 5", "paragraphs": ["Ova Uredba stupa na snagu narednog dana od dana objave u Narodnim novinama Županiije Zapadnohercegovačke, a primjenjivat će se od 1. travnja 2008. godine."]},
        ],
        "notes": [
            f"Source: {GAZETTE} 7/08 of 26. 5. 2008, item 197, whole issue from the Assembly's archive, open to guests for issues older than 365 days; text layer. Government, 40th session, 14. 5. 2008, Broj: 01-856/08-40.",
            "**Ended for pay from 1. 6. 2026** by the police pay law 14/26 čl. 35 item b) (bill text), which cites it as 7/08 alone, without an amendment; the issues between 2008 and 2026 were not searched for one.",
            "**Its coefficients (3,8 to 10,0) are above those of the federal law (2,70 to 6,95) and go with a lower, gross base**: compare products, never bases. The base: the Government's decisions 9/23, 20/24 and 11/25, item e).",
            "It has no floor and no rule on years of service (Zakon o policijskim službenicima čl. 86 has the latter).",
            "The table of čl. 3 (two columns) is written one row per line, cells joined by ' | '. Printed so: 'Županiije' (čl. 5).",
        ]},
}


def archive(year: str, number: str) -> bytes:
    """One issue from the Assembly's archive, entered as the login page invites everyone to: by the button 'Gost', without a name or password."""
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
    opener.addheaders = [("User-Agent", fetch_act.USER_AGENT)]
    with opener.open(ARCHIVE, timeout=60) as r:
        url, page = r.geturl(), r.read().decode("utf8")
    form = {k: html.unescape(v) for k, v in re.findall(r'<input type="hidden" name="([^"]+)"[^>]*? value="([^"]*)"', page)}
    form.update(txtName="", txtPassword="", cmdQuest="Gost")
    with opener.open(url, urllib.parse.urlencode(form).encode(), timeout=60) as r:
        page = r.read().decode("utf8")
    link = re.search(rf'"Href":"(Pregledaj\.ashx\?pdf=[^"]*/pdf/{year}/{number}\.pdf[^"]*)"', page)
    if not link:
        raise SystemExit(f"{number}/{year}: not in the guests' list of the archive")
    href = json.loads(f'"{link[1]}"').replace(" ", "%20")
    with opener.open(urllib.parse.urljoin(ARCHIVE, href), timeout=120) as r:
        return r.read()


def issue(number: str, folder: Path, given: "Path | None") -> bytes:
    n, yy = number.split("/")
    year, name = "20" + yy, f"zzh-20{yy}-{n}.pdf"
    path = folder / "raw" / name
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes((given / name).read_bytes() if given else archive(year, n))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != ISSUES[number][2]:
        raise SystemExit(f"{path}: not the file read in MH-1862 (SHA-256)")
    return raw


def squeeze(text: str) -> str:
    return re.sub(r"[\s|]+", "", text)


def page_text(raw: bytes, pages: tuple[int, ...]) -> str:
    return " ".join(row.text for row in zzh_gazette.rows(raw) if row.page in pages)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--issues", type=Path, help="folder with the issues already downloaded (zzh-YYYY-N.pdf)")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        folder = ROOT / "corpus" / JURISDICTION / slug
        folder.mkdir(parents=True, exist_ok=True)
        texts = {n: page_text(issue(n, folder, args.issues), ISSUES[n][1]) for n in act["issues"]}
        base = act["issues"][0]
        printed = squeeze(texts[base])
        articles = json.loads(json.dumps(act["articles"]))
        for article in articles:
            if squeeze(article.get("heading", "")) not in printed:
                raise SystemExit(f"{slug} {article['article']}: heading not on the page")
            for line in "\n".join(article["paragraphs"]).split("\n"):
                if squeeze(re.sub(r"^[a-e]\) ", "", line)) not in printed:
                    raise SystemExit(f"{slug} {article['article']}: not on the page: {line}")
        log = []
        if len(act["issues"]) > 1:
            edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
            usk.check_inserted(edits, texts)
            log = amend.apply(articles, edits)
        meta = {
            "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"{GAZETTE} " + ", ".join(act["issues"]),
            "source_urls": [ARCHIVE], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": len(articles),
            "published": {"issue": base, "date": ISSUES[base][0], "source": "the issue's masthead"},
            "source_files": {n: {"date": ISSUES[n][0], "pages": list(ISSUES[n][1]), "sha256": ISSUES[n][2]} for n in act["issues"]},
            "notes": act["notes"] + ([f"Edits applied: {'; '.join(log)}."] if log else []),
        }
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
