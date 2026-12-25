#!/usr/bin/env python3
"""Ingests the treaties of BiH on dual citizenship with SR Yugoslavia (Serbia), Sweden and Croatia (MH-1761).

  python3 scripts/corpus/dual_citizenship_treaties.py [--offline]

Each is printed in Službeni glasnik BiH – Međunarodni ugovori under Član 2. of the Presidency's ratification decision. The
issue's free PDF has the whole text (three language editions one after another; the Bosnian one is read) in a text layer of the
old YU font, single letters only. The act page has only the decision ('Tekst Ugovora glasi' and nothing under it): the decision
is taken from it and looked up in the PDF, whose word gaps are lost in some of its lines (10/11: from the PDF, the page has a gap). "drop" lists the page furniture between
two lines of a treaty, "join" the line ends inside a sentence that the PDF reader takes for list labels, "replace" what a letter-by-
letter reading of the page gives wrong; each must be found exactly once. --offline re-splits the originals in raw/.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import contextlib
import datetime as dt
import io
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import state_identity_bylaws as pages  # noqa: E402
import yu_font  # noqa: E402

ISSUE = pages.ISSUE.replace("NivoIzdavanja_FK=1", "NivoIzdavanja_FK=7")
YU = str.maketrans({c: t for c, t in yu_font.SIMPLE.items() if c not in "wqx"})
TREATY = ("This is an international treaty: it stands under the legal order that ratified it, with rank 'law' (corpus/README.md, MH-244). "
          "Entry 'odluka' is the Presidency's ratification decision, whose čl. 2 holds the treaty; 'preambula' and čl. 1 … are the treaty's. "
          "The closing formula and the signatures are left out. No paragraph is numbered: 'st. N' is the N-th paragraph. (MH-1761)")
SOURCE = ("Source: the Bosnian edition in the free PDF of the whole issue (text layer in the old Latin YU font, decoded); the decision from the act "
          "page of sluzbenilist.ba, looked up in the PDF. ")
SOURCE_PDF = ("Source: the Bosnian edition in the free PDF of the whole issue (text layer in the old Latin YU font, decoded), also for the decision: the act "
              "page of sluzbenilist.ba leaves out its enacting sentence. ")
CHECK = ("Amendments and termination: the act lists of Međunarodni ugovori 2001–2026 (gazette_toc.py --gazette mu --match DRZAVLJANST, 2026-12-25) "
         "show none; issues not checked: 2002: 9; 2003: 6; 2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9.")
ACTS = {
    "ugovor-o-dvojnom-drzavljanstvu-izmedju-bosne-i-hercegovine-i-savezne-republike-jugoslavije": {
        "title": "Ugovor o dvojnom državljanstvu između Bosne i Hercegovine i Savezne Republike Jugoslavije",
        "issue": "4/03", "date": "2003-05-07", "akt": "rlwaCRsDwqc=", "articles": 14,
        "title_lines": ["UGOVOR", "O DVOJNOM DRŽAVLJANSTVU IZMEĐU BOSNE I", "HERCEGOVINE I SAVEZNE REPUBLIKE", "JUGOSLAVIJE"],
        "decision": "broj 01-645-12/03, 26. marta 2003. godine", "closing": "Sačinjeno u Beogradu",
        "drop": ["Godina VII/III - Broj 4", "Srijeda, 7. maja 2003. godine", "SARAJEVO", "ISSN 1512-7532", "Bosanski jezik"],
        "notes": ["Signed in Belgrade on 29 October 2002. The FBiH rulebook 85/16 čl. 30 tač. a says it is now applied to the Republic of "
                  "Serbia as successor of SR Yugoslavia. The day of entry into force (čl. 14 st. 4: the last notification) was not found."]},
    "sporazum-o-dvojnom-drzavljanstvu-izmedju-kraljevine-svedske-i-bosne-i-hercegovine": {
        "title": "Sporazum o dvojnom državljanstvu između Kraljevine Švedske i Bosne i Hercegovine",
        "issue": "2/06", "date": "2006-03-30", "akt": "oneT8YapQTM=", "articles": 5,
        "title_lines": ["SPORAZUM", "O DVOJNOM DRŽAVLJANSTVU IZMEĐU", "KRALJEVINE ŠVEDSKE I BOSNE I HERCEGOVINE"],
        "decision": "broj 01-011-237-24/06, 23. februara 2006. godine", "closing": "Sačinjen u Sarajevu", "drop": [],
        "join": ["o državljanstvu iz\n1997. godine.", "u daljnjem tekstu:\nDržave Ugovornice"], "replace": [("Član l.", "Član 1.")],
        "notes": ["Signed in Sarajevo on 20 December 2004 in two originals in English; the text here is the translation the gazette printed. The "
                  "English original, with the day of entry into force (1 July 2006), is in Sveriges internationella överenskommelser SÖ 2006:5 "
                  "(regeringen.se), read next to it: same articles and paragraphs. 'Povelje VII' in čl. 3 is 'Chapter VII' of the European "
                  "Convention on Nationality in the original, and 'bi trebao' in čl. 5 is 'shall'.",
                  "The heading of čl. 1 is typed with the letter l ('Član l.') and is read as 1."]},
    "ugovor-izmedju-bosne-i-hercegovine-i-republike-hrvatske-o-dvojnom-drzavljanstvu": {
        "title": "Ugovor između Bosne i Hercegovine i Republike Hrvatske o dvojnom državljanstvu",
        "issue": "10/11", "date": "2011-12-22", "akt": "pbhNpKs2kkg=", "articles": 12, "consent": "broj 102/07",
        "title_lines": ["UGOVOR", "IZMEĐU BOSNE I HERCEGOVINE I REPUBLIKE", "HRVATSKE O DVOJNOM DRŽAVLJANSTVU"],
        "decision": "broj 01-50-1-3225-23/11, 26. oktobra 2011. godine", "closing": "Sastavljeno u Sarajevu",
        "drop": ["Četvrtak, 22. 12. 2011. SLUŽBENIGLASNIKBiH-MeđunarodniugovoriBroj/Broj 10 Broj/Broj 10 "
                 "SLUŽBENIGLASNIKBiH-MeđunarodniugovoriČetvrtak, 22. 12. 2011."],
        "join": ["o diplomatskim odnosima iz\n1961. godine", "ugovorne strane)\npolazeći od", "državljana ugovornih strana,\nSporazumjele"],
        "notes": ["Signed in Sarajevo on 29 March 2007. The Croatian text of the same treaty is in Narodne novine – Međunarodni ugovori 9/2007 "
                  "(item 117), read next to it: same articles and paragraphs. The day of entry into force (čl. 11: the last notification) was not "
                  "found; the Croatian law of 2007 says that the treaty was not in force on the day that law entered into force. The FBiH "
                  "rulebook 85/16 čl. 30 tač. c names it among the treaties BiH has concluded."]},
}


def treaty_lines(pdf: bytes, act: dict) -> list[str]:
    """The lines of the treaty's Bosnian edition, from its preamble up to the closing formula."""
    with contextlib.redirect_stderr(io.StringIO()):
        lines = [line.translate(YU) for line in pdf_text.pdf_lines(pdf)]
    title = act["title_lines"]
    start = next(i for i in range(len(lines)) if lines[i:i + len(title)] == title) + len(title)
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(act["closing"]))
    lines = lines[start:end]
    for wrong in act["drop"]:
        found = [i for i, line in enumerate(lines) if pages.squeeze(line) == pages.squeeze(wrong)]
        if len(found) != 1:
            raise SystemExit(f"page furniture not found once: {wrong!r}")
        del lines[found[0]]
    text = "\n".join(lines)
    for old, new in [(w, w.replace("\n", " ")) for w in act.get("join", [])] + act.get("replace", []):
        if text.count(old) != 1:
            raise SystemExit(f"not found once: {old!r}")
        text = text.replace(old, new)
    return text.split("\n")


def decision(page: bytes, pdf: bytes, act: dict) -> dict:
    lines = pages.page_lines(page, act["issue"])
    if "consent" in act:   # the act page leaves out the enacting sentence: the decision is read in the PDF, around the treaty
        with contextlib.redirect_stderr(io.StringIO()):
            printed = [line.translate(YU) for line in pdf_text.pdf_lines(pdf)]
        start = next(i for i, line in enumerate(printed) if line.startswith("Na osnovu člana V") and act["consent"] in line)
        until = next(i for i in range(start, len(printed)) if printed[i].startswith("Tekst ")) + 1
        end = next(i for i in range(until, len(printed)) if printed[i].startswith("Ova odluka"))
        lines = printed[start:until] + printed[end - 1:end + 2]
    start = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu člana V"))
    end = next(i for i, line in enumerate(lines) if line.startswith("Broj 01-"))
    lines = lines[start:end]
    heads = [i for i, line in enumerate(lines) if pages.ARTICLE.match(line)]
    paragraphs = [lines[0], " ".join(lines[1:heads[0]])]
    paragraphs += ["\n".join(lines[a:b]) for a, b in zip(heads, heads[1:] + [len(lines)])]
    if len(heads) != 3:
        raise SystemExit(f"{act['issue']}: unexpected decision {lines}")
    return {"article": "odluka", "heading": f"Odluka o ratifikaciji (Predsjedništvo BiH, {act['decision']})", "paragraphs": paragraphs}


def build(slug: str, offline: bool) -> list[str]:
    act = ACTS[slug]
    folder = pages.ROOT / "corpus" / "state" / slug
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    urls = {"akt.html": pages.AKT + act["akt"], "issue.pdf": ISSUE.format(*act["issue"].split("/"))}
    for name, url in urls.items():
        if not offline:
            (folder / "raw" / name).write_bytes(fetch_act.download(url)[0])
    pdf = (folder / "raw" / "issue.pdf").read_bytes()
    first = decision((folder / "raw" / "akt.html").read_bytes(), pdf, act)
    with contextlib.redirect_stderr(io.StringIO()):
        printed = pages.squeeze(" ".join(pdf_text.pdf_lines(pdf)).translate(YU))
    problems = [f"{slug}: not in the issue's PDF: {line!r}" for p in first["paragraphs"] for line in p.split("\n")
                if pages.squeeze(line) not in printed]
    lines = treaty_lines(pdf, act)
    body = next(i for i, line in enumerate(lines) if pages.ARTICLE.match(line))
    articles = [first, {"article": "preambula", "paragraphs": lines[:body]}] + pages.split(lines[body:])
    if [a["article"] for a in articles[2:]] != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
        problems.append(f"{slug}: unexpected articles {[a['article'] for a in articles]}")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": "state", "rank": "law",
            "gazette": f"Službeni glasnik BiH – Međunarodni ugovori {act['issue']}", "source_urls": list(urls.values()),
            "fetched_at": old.get("fetched_at", now) if offline else now, "consolidated": False,
            "articles": fetch_act.count_articles(articles),
            "published": {"issue": f"Međunarodni ugovori {act['issue']}", "date": act["date"],
                          "source": "the gazette's act list (sluzbenilist.ba, read with gazette_toc.py --gazette mu, MH-1761)"},
            "notes": [TREATY, (SOURCE_PDF if "consent" in act else SOURCE) + act["notes"][0], *act["notes"][1:], CHECK], "paragraphs_by_position": True}
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {meta['articles']} articles, {len(problems)} problems")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()
    problems = [p for slug in ACTS for p in build(slug, args.offline)]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
