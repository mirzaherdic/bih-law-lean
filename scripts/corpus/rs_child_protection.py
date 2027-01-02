#!/usr/bin/env python3
"""Ingests the RS law on child protection, its rulebooks, the RS law on support for the unemployed parent of four or more children
(MH-3039) and the RS law on temporary maintenance of children (MH-3255).

  python3 scripts/corpus/rs_child_protection.py [--offline] [SLUG ...]

The texts are pages of the Službeni glasnik RS posted by the RS Institute for Social Protection (zszrs.org) and, for 132/22, by the RS
Statistics Institute. No official consolidated text exists for the two amended laws: scripts/corpus/amendments/rs-<slug>.json is applied to
the first text, and every inserted text is looked up in its amending law. 112/23 (letters drawn as outlines), 74/18 (a scan) and 1/26 (only
the adopted text was found) are in transcribed/. Notes: rs_child_protection_notes.py.
"""
import argparse
import contextlib
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path
from urllib.parse import quote

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import rs_education  # noqa: E402
import rs_protection_weapons_hunting as rs  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from rs_child_protection_notes import NOTES  # noqa: E402

rs_education.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
ZS = "https://zszrs.org/wp-content/uploads/"
LAW = ZS + "2024/04/{}-DJECJOJ-ZASTITI-SLUZBENI-GLASNIK-REPUBLIKE-SRPSKE-{}.pdf"
CHANGE = "{}.-ZAKON-O-IZMJENAMA-I-DOPUNAMA-ZAKONA-O"
LISTS = "contents of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, MH-3039)"
MASTHEAD = "masthead of the gazette page"
EVIDENCE = "show no amending act on it"   # words of the notes
FORM = ["Пол:", "ЈМБ:", "* Образац"]
ACTS = {
    "zakon-o-djecjoj-zastiti": {
        "title": "Закон о дјечјој заштити", "head": "ЗАКОН", "start": "О ДЈЕЧЈОЈ ЗАШТИТИ", "end": "Број: 02/1-021-1320/17",
        "gazette": "114/17, 122/18, 107/19, 119/21, 112/23, 45/25", "articles": 77, "rank": "law",
        "published": {"issue": "114/17", "date": "2017-12-22", "source": MASTHEAD},
        "base": {"act": "114/17", "url": LAW.format("1.ZAKON-O", "114-2017")},
        "amendments": [
            {"act": "122/18", "url": LAW.format(CHANGE.format(2), "122-2018"), "end": "Број: 02/1-021-1274/18"},
            {"act": "107/19", "url": LAW.format(CHANGE.format(3), "107-2019"), "end": "Број: 02/1-021-1241/19",
             # a page header inside a word, and compounds cut at a line end
             "fixes": [("задо- 19.12.2019. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 107 5 вољавању", "задовољавању", 1),
                       ("родитељуњеговатељу", "родитељу-његоватељу", 2)]},
            {"act": "119/21", "url": LAW.format(CHANGE.format(4), "119-2021"), "end": "Број: 02/1-021-1088/21",
             "fixes": [("по родице", "породице", 1), ("родитељуњеговатељу", "родитељу-његоватељу", 1), ("родитељу- његоватељу", "родитељу-његоватељу", 1)]},
            {"act": "112/23", "url": LAW.format(CHANGE.format(5), "112-2023"), "transcribed": True},
            {"act": "9/25", "url": ZS + "2024/04/6.-Odluka-Ustanovog-suda-Republike-Srpske-Sluzbeni-glasnik-9-2025.pdf", "court": True},
            {"act": "45/25", "url": ZS + "2026/07/Zakon-o-izmjenama-i-dopunama-Zakona-o-djecijoj-zastiti-Sluzbeni-glasnik-Republike-Srpske-broj-4525.pdf",
             "end": "Број: 02/1-021-648/25", "fixes": [(" 30.5.2025. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 45 5", "", 1)]}],
    },
    "zakon-o-podrsci-nezaposlenom-roditelju-cetvoro-i-vise-djece-u-republici-srpskoj": {
        "title": "Закон о подршци незапосленом родитељу четворо и више дјеце у Републици Српској", "head": "ЗАКОН",
        "start": "О ПОДРШЦИ НЕЗАПОСЛЕНОМ РОДИТЕЉУ", "end": "Број: 02/1-021-1289/22", "gazette": "132/22, 1/26", "articles": 18, "rank": "law",
        "published": {"issue": "132/22", "date": "2022-12-30", "source": MASTHEAD},
        "base": {"act": "132/22", "url": "https://rzs.rs.ba/static/uploads/pravni_akti/o_zavodu/SluzbeniGlasnik_132_22.pdf"},
        "amendments": [{"act": "1/26", "transcribed": "rs-zakon-o-podrsci-nezaposlenom-roditelju-cetvoro-i-vise-djece-1-26.txt", "ext": "zip",
                        "url": "https://www.vijecenarodars.net/images/" + quote("Акти_усвојени_на_17._редовној_сједници_НСРС_одржаној_24.12.2025._године_ћирилица.zip")}],
    },
    "zakon-o-privremenom-izdrzavanju-djece-republike-srpske": {
        "title": "Закон о привременом издржавању дјеце Републике Српске", "head": "ЗАКОН", "start": "О ПРИВРЕМЕНОМ ИЗДРЖАВАЊУ ДЈЕЦЕ",
        "end": "Број: 02/1-021-355/26", "gazette": "29/26", "articles": 23, "rank": "law", "evidence": "show no amending act on it",
        "published": {"issue": "29/26", "date": "2026-04-07", "source": MASTHEAD},
        "base": {"act": "29/26", "url": ZS + "2026/07/Zakon-o-privremenom-izdrzavanju-djece-Republike-Srpske-Sluzbeni-glasnik-Republike-Srpske-broj-2926.pdf"},
    },
}
MEDICAL = ZS + "2024/04/{}-ovlascenog-doktora-medicine-Sluzbeni-glasnik-Republike-Srpske-70-2018.pdf"
ACTS |= {
    "pravilnik-o-postupku-utvrdjivanja-potrebe-djeteta-do-tri-godine-zivota-za-pojacanom-njegom": {
        "title": "Правилник о поступку утврђивања потребе дјетета до три године живота за појачаном његом од овлашћеног доктора медицине",
        "gazette": "70/18", "end": "Број: 11/05-020-3/18", "articles": 8, "annexes": 1,
        "evidence": EVIDENCE, "cuts": FORM,
        "published": {"issue": "70/18", "date": "2018-07-31", "source": MASTHEAD},
        "base": {"act": "70/18", "url": MEDICAL.format("7.-Pravilnik-o-postupku-utvrdjivanja-potrebe-djeteta-do-tri-godine-zivota-za-pojacanom-njegom-od")},
    },
    "pravilnik-o-postupku-utvrdjivanja-potrebe-djeteta-sa-smetnjama-u-razvoju-za-pojacanom-njegom": {
        "title": "Правилник о поступку утврђивања потребе дјетета са сметњама у развоју за појачаном родитељском његом и бригом од овлашћене здравствене установе",
        "annex_fixes": [("ЗДРАВСТВЕ-\nНА УСТАНОВА", "ЗДРАВСТВЕНА УСТАНОВА", 1)],
        "gazette": "70/18", "end": "Број: 11/05-020-2/18", "articles": 8, "annexes": 3,
        "evidence": EVIDENCE, "cuts": FORM,
        "published": {"issue": "70/18", "date": "2018-07-31", "source": MASTHEAD},
        "base": {"act": "70/18", "url": ZS + "2024/04/11.-Pravilnik-o-postupku-utvrdivanja-potrebe-djeteta-sa-smetnjama-u-razvoju-za-pojacanom-rodit."
                 "njegom-i-brigom-od-ovla.zdravstvene-ustanove-Sluzbeni-glasnik-Republike-Srpske-702018.pdf"},
    },
    "pravilnik-o-vodjenju-evidencija-u-djecjoj-zastiti": {
        "title": "Правилник о вођењу евиденција у дјечјој заштити",
        "gazette": "74/18", "end": "Број: 11/05-020-22/18", "articles": 12, "annexes": 3,
        "evidence": EVIDENCE,
        "published": {"issue": "74/18", "date": "2018-08-09", "source": LISTS.format("74/2018")},
        "base": {"act": "74/18", "transcribed": True, "url": ZS + "2024/04/8.-Pravilnik-o-vodjenju-evidencija-o-djecjoj-zastiti-Sluzbeni-glasnik-Republike-Srpske-74-2018.pdf"},
    },
    "pravilnik-o-postupku-utvrdjivanja-potrebe-za-posebnom-njegom-djeteta-koju-pruza-roditelj-njegovatelj": {
        "title": "Правилник о поступку утврђивања потребе за посебном његом дјетета са сметњама у развоју коју пружа родитељ-његоватељ или његоватељ",
        "fixes": [("родитељањеговатеља", "родитеља-његоватеља", 1)],
        "cuts": ["‒ ", "Лични подаци о лицу", "Пол:", "Датум и мјесто", "Адреса пребивалишта", "Употреба медицинских", "Напомена:", "Потписи:", "предсједник Комисије",
                 "члан Комисије", "Чланови Комисије", "Мјесто и датум", "*Образац"],
        "annex_fixes": [("__ЈМБ:", "__ ЈМБ:", 2)],
        "gazette": "14/20", "end": "Број: 11/05-020-4/20", "articles": 11, "annexes": 2,
        "evidence": EVIDENCE,
        "published": {"issue": "14/20", "date": "2020-02-24", "source": LISTS.format("14/2020")},
        "base": {"act": "14/20", "url": ZS + "2024/04/9.-Pravilnik-o-postupku-utvrdj.-potrebe-za-poseb.-njegom-djeteta-sa-smet.-u-razvoju-koju-pruza-"
                 "roditelj-njegovatelj-ili-njegov.-Sl.-Glasnik-Republike-Srpske-142020.pdf"},
    },
}


def read(source: dict, slug: str, offline: bool) -> list[str]:
    name = f"{source['act'].replace('/', '-')}.{source.get('ext', 'pdf')}"
    raw = rs_education.fetch({"slug": slug}, {"file": name, "url": source["url"]}, offline)
    if source.get("transcribed"):
        own = f"rs-{slug}-{source['act'].replace('/', '-')}.txt"
        path = HERE / "transcribed" / (own if source["transcribed"] is True else source["transcribed"])
        return [x for x in path.read_text(encoding="utf8").splitlines() if x and x[0] not in "#="]
    with contextlib.redirect_stderr(io.StringIO()):
        return pdf_text.pdf_lines(raw)


def fixed(lines: list[str], fixes: list[tuple[str, str, int]], where: str) -> list[str]:
    text = "\n".join(lines)
    for old, new, count in fixes:
        if text.count(old) != count:
            raise SystemExit(f"{where}: {old!r} found {text.count(old)} times, not {count}")
        text = text.replace(old, new)
    return text.split("\n")


def amending_text(source: dict, slug: str, offline: bool) -> str:
    lines = rs.clean(read(source, slug, offline))
    if source.get("court"):
        first = next(i for i, x in enumerate(lines) if "члан 6. став 2. Закона о измјенама и допунама Закона о дјечјој заштити" in x)
        return lines[first]
    if not source.get("transcribed"):
        lines = rs.between(lines, lambda x: x.startswith("У Закону о дјечјој заштити"), source["end"])
    return "\n".join(fixed(lines, source.get("fixes", []), f"{slug} {source['act']}"))


def annexes(lines: list[str], act: dict) -> list[dict]:
    """The forms printed after the signature: one paragraph per printed line; the lines the reader joined are cut again."""
    heads = [i for i, x in enumerate(lines) if re.match(r"ПРИЛОГ \d\.$", x)]
    out = []
    for n, head in enumerate(heads, 1):
        text = "\n".join(lines[head + 1:heads[n] if n < len(heads) else None])
        text = re.sub(r"_{3,}(?: _{3,})*", "___", text)
        for mark in act.get("cuts", []):
            text = re.sub(r"(?<=\S) (?=" + re.escape(mark) + ")", "\n", text)
        rows = [x.strip() for x in text.split("\n") if x.strip()]
        out.append({"article": f"Prilog {n}", "paragraphs": rows})
    if len(out) != act["annexes"]:
        raise SystemExit(f"{len(out)} annexes, not {act['annexes']}")
    return out


def build(slug: str, offline: bool) -> None:
    act = ACTS[slug]
    base = rs.clean(read(act["base"], slug, offline))
    law = act.get("rank") == "law"
    if law:
        first = next(i for i, x in enumerate(base) if x == act["head"] and base[i + 1].startswith(act["start"]))
        first = next(i for i in range(first, len(base)) if base[i].startswith(("ГЛАВА", "Члан")))
        last = next(i for i in range(first, len(base)) if base[i].startswith(act["end"]))
        after: list[str] = []
    else:
        last = next(i for i, x in enumerate(base) if x.startswith(act["end"]))
        first = max(i for i in range(last) if base[i] == "Члан 1.")
        after = base[next(i for i in range(last, len(base)) if base[i].startswith("ПРИЛОГ 1")):]
        after = after[:next((i for i, x in enumerate(after) if x.startswith("На основу члана")), None)]
    articles = rs.split(fixed(base[first:last], act.get("fixes", []), slug))
    rs.check(articles, slug + " (first text)")
    log = []
    if act.get("amendments"):
        texts = {a["act"]: amending_text(a, slug, offline) for a in act["amendments"]}
        edits = json.loads((HERE / "amendments" / f"rs-{slug}.json").read_text(encoding="utf8"))
        problems = rs_education.check_insertions(edits, {k: [t] for k, t in texts.items()}, strict=texts, gazette_only=frozenset(texts))
        if problems:
            raise SystemExit("inserted text not found in the amending laws:\n  " + "\n  ".join(problems))
        try:
            log = amend.apply(articles, edits)
        except amend.EditError as error:
            raise SystemExit(f"{slug}: {error}")
        rs.check(articles, slug)
    if after:
        articles += annexes(fixed(after, act.get("annex_fixes", []), slug + " annexes"), act)
    if count_articles(articles) != act["articles"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, not {act['articles']}")
    amended = bool(act.get("amendments"))
    gazette = "Službeni glasnik Republike Srpske " + act["gazette"]
    meta = {
        "title": act["title"], "jurisdiction": "rs", "rank": act.get("rank", "bylaw"), "gazette": gazette,
        "source_urls": [s["url"] for s in [act["base"], *act.get("amendments", [])]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not amended,
        **({} if amended else {"consolidation": {"status": "as_published", "by": gazette, "by_bs": gazette, "evidence": act["evidence"]}}),
        "articles": count_articles(articles), "published": act["published"], "notes": NOTES[slug],
    }
    folder = ROOT / "corpus" / "rs" / slug
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    print(f"corpus/rs/{slug}: {meta['articles']} articles ({len(log)} edits applied)")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("slugs", nargs="*", metavar="SLUG")
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    args = parser.parse_args()
    for slug in args.slugs or ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
