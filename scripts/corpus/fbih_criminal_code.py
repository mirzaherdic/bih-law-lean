#!/usr/bin/env python3
"""Ingests the FBiH Krivični zakon (Službene novine FBiH 36/03) as amended to 58/25 (MH-1292).

  python3 scripts/corpus/fbih_criminal_code.py [--offline]

No official consolidated text was found. The texts are the Government of FBiH's registers of laws (fbih_register.py), its
Bosnian copies of the acts as published, not gazette pages; the correction 21/04 and the two amending laws the High
Representative imposed (69/04, 31/23) are not in the registers and come from the Prosecutor's Office of BiH, whose copy of
36/03 also settles the register's typing slips (SLIPS). amend.py applies the edits in
scripts/corpus/amendments/fbih-<slug>.json and labour_bylaws checks every inserted text against the amending act. The
build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

GOVERNMENT = "https://fbihvlada.gov.ba/"
REGISTER = GOVERNMENT + "bosanski/zakoni/"
PROSECUTOR = "https://tuzilastvobih.gov.ba/files/docs/"

# Typing slips of the register's page: (as typed, as the Prosecutor's Office's copy of 36/03 has it, how often).
SLIPS = [
    ("premamaloljetnicima", "prema maloljetnicima", 1), ("premasvakom", "prema svakom", 1),
    ("krivi9čno", "krivično", 1), ("pravosnažnostii", "pravosnažnosti", 3), ("utvređenom", "utvrđenom", 1),
    ("neuračinljivost", "neuračunljivost", 1), ("K A Z N E", "KAZNE", 1), ("šestdeset", "šezdeset", 2),
    ("šeztdesetinu", "šezdesetinu", 1), ("ranije činjeno", "ranije učinjeno", 1),
    ("u skladu bračnim", "u skladu sa bračnim", 1), ("Obvezno psihijatrijsko", "Obavezno psihijatrijsko", 1),
    ("učionitelju", "učinitelju", 1), ("upotrebljeni ili su bili", "upotrijebljeni ili su bili", 1),
    ("nadležni ogran", "nadležni organ", 1), ("maloljetničkog zatvor\n", "maloljetničkog zatvora\n", 1),
    ("krivično opravnim", "krivično-popravnim", 1), ("(mlađa unoljetna", "(mlađa punoljetna", 1),
    ("odjeljenju stanove", "odjeljenju ustanove", 1), ("pribavljenekrivičnim", "pribavljene krivičnim", 1),
    ("\n?) zabrana", "\na) zabrana", 1), ("prouzrrokovanu", "prouzrokovanu", 1), ("Član122.", "Član 122.", 1),
    ("koje je činitelj", "koje je učinitelj", 1), ("odobrenja rukovodeći ", "odobrenja rukovodećih ", 1),
    ("Osnovii", "Osnovi", 1), ("daljnje bavljanje", "daljnje bavljenje", 1), ("čini ostupnim", "čini dostupnim", 1),
    ("ugožavanja", "ugrožavanja", 1), ("učinjenjekrivičnih", "učinjenje krivičnih", 1),
    ("obraćenju", "obraćanju", 1), ("zatvorado", "zatvora do", 1), ("glasanjen", "glasanjem", 1),
    ("glasnja", "glasanja", 1), ("znatne privredna", "znatne privredne", 1), ("cijelini", "cjelini", 1),
    ("protupravo ", "protupravno ", 1),
    ("donesenima", "donesenim", 1), ("protuprave", "protupravne", 2), ("tvrkom", "tvrtkom", 1),
    ("porijetku", "porijeklu", 1), ("postepanjem", "postupanjem", 2), ("\natvorenih", " zatvorenih", 1),
    ("neupotrebljiivom", "neupotrebljivom", 1), ("iprisvajanje", "i prisvajanje", 1), ("naričite", "naročite", 2),
    ("prisilii", "prisili", 1), ("municijum", "municijom", 1), ("bllizu", "blizu", 1),
    ("dužnostii", "dužnosti", 1), ("zapovijedinadređenog", "zapovijedi nadređenog", 1),
    ("izrečenihkrivičnopravnih", "izrečenih krivičnopravnih", 1), ("Uskađivanje", "Usklađivanje", 1),
    ("funkcijui", "funkciji", 1), ("iz stav 1. ovog člana vrši", "iz stava 1. ovog člana vrši", 1),
    ("koji je ušestvovao", "koji je učestvovao", 1), ("krivičnim dijelom", "krivičnim djelom", 1),
    # čl. 287 cites čl. 286 on lines of their own, without the opening parenthesis
    ("ko krađu\nČlan 286.\nKrađa, stav 1.)", "ko krađu (član 286. Krađa, stav 1.)", 1),
    ("djela krađe\nČlan 286.,\nstav 1.)", "djela krađe (član 286. stav 1.)", 1),
    ("učini krađu\nČlan 286. ,\nstav 2.)\n", "učini krađu (član 286. stav 2.) ", 1),
    ("ko krađu\nČlan 286.\nstav 1.)", "ko krađu (član 286. stav 1.)", 1), ("imao akvo", "imao kakvo", 1),
    ("godine Član 62.. Uvjetna osuda", "godine (član 62. Uvjetna osuda", 1),
]

DIVISION = re.compile(r"^(?:GLAVA )?([XVI]+|1) ?- ?(GLAVA .+)$")
ARTICLE = re.compile(r"^Član (\d+)\.?$")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The page's lines without the division titles (put into act["divisions"]), slips corrected, broken lines joined."""
    text = "\n".join(re.sub(r"\s+", " ", line).strip() for line in fbih_register.text_lines(labour_bylaws.source(act, offline))
                     if line.strip())
    done = []
    for old, new, count in SLIPS:
        if text.count(old) != count:
            raise SystemExit(f"slip {old!r} found {text.count(old)} times, expected {count}")
        text = text.replace(old, new)
        done.append(f"{old.strip()!r} -> {new.strip()!r}")
    raw = text.split("\n")
    raw = raw[raw.index("OPĆI DIO"):]
    raw = raw[:next(i for i, line in enumerate(raw) if line == "Predsjedavajući")]
    out: list[str] = []
    joins = []
    divisions = act["divisions"] = {}
    half, chapter, title = "", "", []
    heading = False
    for line in raw:
        if line in ("OPĆI DIO", "POSEBNI DIO"):
            half = line
            continue
        found = DIVISION.match(line)
        if found:
            chapter, title = f"{found[1].replace('1', 'I')} - {found[2]}", []
            continue
        number = ARTICLE.match(line)
        if chapter and not number:   # the chapter's title, on one or more lines
            title.append(line)
            continue
        if number:
            if chapter:
                divisions[int(number[1])] = f"{half} / {' - '.join([chapter] + ([' '.join(title)] if title else []))}"
                chapter = ""
            out.append(f"Član {number[1]}.")
            heading = True
            continue
        if heading:
            out.append(line)
            heading = False
            continue
        above = out[-1]
        label = re.match(r"^(\(\d+\)|[a-zčćžšđ]\)|\d+\)|- )", line)
        after_heading = ARTICLE.match(out[-2]) is not None
        if not label and (line[0].islower() or (not after_heading and above[-1] not in ".:;")):
            out[-1] = above + " " + line
            joins.append(f"{above[-20:]!r} / {line[:20]!r}")
        else:
            out.append(re.sub(r"^(\(\d+\))(?=\S)", r"\1 ", line))
    return out, [
        f"Typing slips of the register's page corrected to the words of the Prosecutor's Office's copy ({len(done)}): "
        + "; ".join(done) + ".",
        f"Lines the register's page breaks inside a sentence or a title joined ({len(joins)}×), most of them the penalty "
        "clause ('kaznit će se …') it prints on a line of its own.",
    ]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Puts the division titles back on the articles."""
    part = ""
    for i, a in enumerate(articles):
        part = act["divisions"].get(int(a["article"][4:]), part)
        rest = {k: v for k, v in a.items() if k not in ("article", "part")}
        articles[i] = {"article": a["article"], "part": part, **rest}
    return ["The chapters are printed '1-GLAVA PRVA', 'II- GLAVA DRUGA', 'GLAVA XXVII- GLAVA DVADESET SEDMA'; written "
            "'I - GLAVA PRVA', 'II - GLAVA DRUGA', 'XXVII - GLAVA DVADESET SEDMA'. The first has no title."]


def amending(act: str, file: str, url: str) -> dict:
    return {"act": act, "file": file, "url": url}


def repealed(by: str, footnote: str, *ranges: tuple[int, int]) -> dict:
    return {f"čl. {n}": {"by": by, "footnote": footnote} for first, last in ranges for n in range(first, last + 1)}


NOTES: list[str] = [
    "Text of 36/03 from the Government of the Federation's register of laws, with every amending act applied from its published "
    "text (scripts/corpus/amendments/fbih-krivicni-zakon-federacije-bosne-i-hercegovine.json, one entry per change). No official "
    "consolidated text was found; 58/25 čl. 62 authorises the legislative commissions of both houses to establish one.",
    "The register's text of 36/03 was compared word by word with the copy the Prosecutor's Office of BiH publishes: 185 differences, "
    "nearly all typing slips of one side. The slips of the register page are corrected (SLIPS in the recipe, each with a "
    "checked count).",
    "The act lists of the gazette were read for 2003 to 2026 and name no amending act other than those listed; the lists of "
    "issues 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22 could not be read.",
    "37/03 corrects only the name of a signatory. 21/04 is a correction of the text; where it quotes 'izbjegavanje poziva' the act has "
    "'izbjegavanja poziva'.",
    "69/04 is the law the High Representative enacted by decision 302/04 of 26 November 2004; 18/05 is the same law as adopted by "
    "the Parliament and repeats its changes, so its edits change nothing more. 31/23 is the law the High Representative enacted by "
    "decision 11/23 of 27 April 2023 (čl. 382b).",
    "Printing slips of the amending acts' pages corrected: 42/11 'osu|enim', 46/16 'krivično cijelo iz' (čl. 210b).",
    "58/25 prints the headings of the articles it inserts or replaces in parentheses; they are kept so. It replaces "
    "'maloljetnik' by 'dijete' in čl. 224 (its čl. 55), which is applied to that article's heading too.",
    "Chapter X (čl. 79 to 109, juveniles) was deleted by 58/25; the law on children in criminal proceedings (7/14) governs the matter. "
    "The earlier acts' edits on articles deleted later are applied before the deletion.",
    "References the amendments left pointing to a neighbouring article are kept as published: čl. 56 cites čl. 53 for the joinder of "
    "offences (čl. 54), čl. 75 st. 5 cites čl. 65 for čl. 66, čl. 77 st. 4 cites čl. 66 st. 5, which does not exist, and čl. 382b "
    "st. 10 cites čl. 113 and 114 for the legal consequences of a conviction (čl. 117 and 118).",
]

ACT = {
    "jurisdiction": "fbih",
    "slug": "krivicni-zakon-federacije-bosne-i-hercegovine",
    "title": "Krivični zakon Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, "
               "76/14, 46/16, 75/17, 31/23, 58/25",
    "url": REGISTER + "2003/zakoni/47bos.htm",
    "published": {"issue": "36/03", "date": "2003-07-29",
                  "source": "act list of Službene novine FBiH 36/03 on sluzbenilist.ba (gazette_toc.py, MH-1292)"},
    "consolidated": False,
    "reader": "fbih_register",
    "read": read,
    "start": "Član 1.",
    "layout": {"title_below": True},
    "fix": fix,
    "amendments": [
        amending("21/04", "21-04.pdf", PROSECUTOR + "zakoni/Krivicni_zakon_FBiH_ispravka_21_04_bos.pdf"),
        amending("69/04", "69-04.pdf", PROSECUTOR + "zakoni/Krivicni_zakon_FBiH_izmjene_69_04_bos.pdf"),
        amending("18/05", "18-05.html", REGISTER + "2005/zakoni/7bos.htm"),
        amending("42/10", "42-10.html", REGISTER + "2010/zakoni/32bos.html"),
        amending("42/11", "42-11.html", REGISTER + "2011/zakoni/9bos.html"),
        amending("59/14", "59-14.html", REGISTER + "2014/zakoni/21.html"),
        amending("76/14", "76-14.html", REGISTER + "2014/zakoni/35.htm"),
        amending("46/16", "46-16.html", REGISTER + "2016/zakoni/15.html"),
        amending("75/17", "75-17.html", REGISTER + "2017/zakoni/19.html"),
        amending("31/23", "31-23.pdf", PROSECUTOR + "KZ_FBiH_dopuna_31_23_bos.pdf"),
        amending("58/25", "58-25.html", GOVERNMENT + "bs/22-zakon-o-izmjenama-i-dopunama-krivicnog-zakona-federacije-bih"),
    ],
    "repealed": {
        **repealed("58/25 čl. 19", 'Iza člana 78. naziv: "X - GLAVA DESETA PRAVILA O ODGOJNIM PREPORUKAMA, O ODGOJNIM MJERAMA I O '
                   'KAŽNJAVANJU MALOLJETNIKA" i čl. 79. do 109. brišu se.', (79, 109)),
        **repealed("58/25 čl. 41", "Čl. 204., 205., 206. i 207. brišu se.", (204, 207)),
        **repealed("58/25 čl. 43", "Član 209. briše se.", (209, 209)),
        **repealed("58/25 čl. 45", "Čl. 211., 212. i 213. brišu se.", (211, 213)),
        **repealed("42/10 čl. 69", "Naziv GLAVE XXXIII „KRIVIČNA DJELA PROTIV ORUŽANIH SNAGA FEDERACIJE“ i čl. 399. do 418. brišu "
                   "se.", (399, 418)),
    },
    "also": [PROSECUTOR + "zakoni/Krivicni_zakon_FBiH_36_03_bos.pdf",
             PROSECUTOR + "Krivicni_zakon_FBiH_ispravka_37_03_bos.pdf",
             PROSECUTOR + "Krivicni_zakon_FBiH_izmjene_i_dopune_58_25_bos.pdf"],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
