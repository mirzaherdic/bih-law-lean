#!/usr/bin/env python3
"""Builds the three death-penalty protocols that bind BiH (MH-244, for candidate BIH-0022).

  python3 scripts/corpus/death_penalty_protocols.py [--offline]

The BiH Constitution makes the European Convention "i u njenim protokolima" directly applicable (čl. II st. 2)
and lists the ICCPR with its "Opcioni protokoli (1966 i 1989)" in Aneks I. The acts written here:

  1. Protokol 13. Evropske konvencije … koji se odnosi na ukidanje smrtne kazne u svim okolnostima: the
     Presidency's ratification decision with the Protocol's text, Službeni glasnik BiH – Međunarodni ugovori 8/03,
     Bosnian edition (pp. 219-220 of the issue, PDF pages 115-116), from the gazette's free PDF on sluzbenilist.ba.
     The text layer uses the old YU font (its single-letter code points; this edition spells nj and lj with two
     letters) and needs word gaps from 0.08 em, as in Službene novine KS 24/17 (ks_spatial.py).
  2. Protokol broj 6. uz Konvenciju … koji se odnosi na ukidanje smrtne kazne: the Bosnian translation published
     by the European Court of Human Rights (echr.coe.int, "Neslužbeni prijevod"); Službeni glasnik BiH 6/99, which
     published the Convention with its protocols, has no free text.
  3. Drugi fakultativni protokol uz Međunarodni pakt o građanskim i političkim pravima čiji je cilj ukidanje smrtne
     kazne: the Bosnian text posted by the Ministry of Human Rights and Refugees of BiH (mhrr.gov.ba, which times
     out from the runner; read from the Wayback Machine's copy). Its ratification, Službeni glasnik BiH 31/00, has
     no free text.

Each act gets corpus/state/<slug>/{meta.json,articles.jsonl}: "preambula", the protocol's articles "čl. 1" …, and
for Protocol 13 the entry "odluka" (the ratification decision: enacting sentence and its čl. 1-3, the Protocol's
text in its čl. 2 being the following entries). The closing formula ("Sačinjeno u …") is left out. meta.json notes
written by hand are kept on a re-run (the generated ones are printed). --offline uses the originals already in each
act's raw/ folder.
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT  # noqa: E402

YU = str.maketrans({c: t for c, t in yu_font.SIMPLE.items() if c not in "wqx"})
SECTION = re.compile(r"^(Član|ČLAN) (\d+)\.$")
WAYBACK_OP2 = ("https://web.archive.org/web/20240925182449id_/http://www.mhrr.gov.ba/ljudska_prava/"
               "Gradanska_i_politicka_prava/Drugi%20fakultativni%20protokol%20uz%20Medunarodni%20pakt%20o%20gradanskim"
               "%20i%20politickim%20pravima%20ciji%20je%20cilj%20ukidanje%20smrtne%20kazne.pdf")

ACTS = {
    "p13": {
        "slug": "protokol-13-evropske-konvencije-o-zastiti-ljudskih-prava-i-osnovnih-sloboda-koji-se-odnosi-na-"
                "ukidanje-smrtne-kazne-u-svim-okolnostima",
        "title": "Protokol 13. Evropske konvencije o zaštiti ljudskih prava i osnovnih sloboda, koji se odnosi na "
                 "ukidanje smrtne kazne u svim okolnostima",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 8/03 (Odluka Predsjedništva BiH o ratifikaciji, "
                   "broj 01-1205-17/03 od 28. 5. 2003; saglasnost Parlamentarne skupštine BiH: Međunarodni ugovori 10/03)",
        "url": "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja=8&NivoIzdavanja_FK=7&GodinaIzdanja=2003",
        "file": "sg-bih-mu-8-03.pdf",
    },
    "p6": {
        "slug": "protokol-broj-6-uz-konvenciju-o-zastiti-ljudskih-prava-i-osnovnih-sloboda-koji-se-odnosi-na-"
                "ukidanje-smrtne-kazne",
        "title": "Protokol broj 6. uz Konvenciju o zaštiti ljudskih prava i osnovnih sloboda koji se odnosi na "
                 "ukidanje smrtne kazne",
        "gazette": "Službeni glasnik BiH 6/99 (publication of the Convention with its protocols; text not read, "
                   "see notes); text read: Council of Europe / European Court of Human Rights, Bosnian translation",
        "url": "https://www.echr.coe.int/documents/d/echr/Convention_BOS",
        "file": "Convention_BOS.pdf",
    },
    "op2": {
        "slug": "drugi-fakultativni-protokol-uz-medjunarodni-pakt-o-gradjanskim-i-politickim-pravima-ciji-je-cilj-"
                "ukidanje-smrtne-kazne",
        "title": "Drugi fakultativni protokol uz Međunarodni pakt o građanskim i političkim pravima čiji je cilj "
                 "ukidanje smrtne kazne",
        "gazette": "Službeni glasnik BiH 31/00 (Odluka Predsjedništva BiH o ratifikaciji; saglasnost Parlamentarne "
                   "skupštine BiH: 27/00; texts not read, see notes); text read: Ministry of Human Rights and Refugees of BiH",
        "url": WAYBACK_OP2,
        "file": "mhrr-drugi-fakultativni-protokol.pdf",
    },
}


def folder(key: str) -> Path:
    return ROOT / "corpus" / "state" / ACTS[key]["slug"]


def source(key: str, offline: bool) -> bytes:
    path = folder(key) / "raw" / ACTS[key]["file"]
    if not offline:
        request = urllib.request.Request(ACTS[key]["url"], headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=120) as response:
            data = response.read()
        if not data.startswith(b"%PDF"):
            raise SystemExit(f"{ACTS[key]['url']}: not a PDF (login page?)")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    return path.read_bytes()


def cut(lines: list[str], start: str, end: str) -> list[str]:
    """The lines from the first that equals `start` up to (not including) the first after it that equals `end`."""
    i = lines.index(start)
    return lines[i:lines.index(end, i + 1)]


def split(lines: list[str], preamble_from: int) -> list[dict]:
    """'preambula' (lines[preamble_from:] up to the first article heading) and the articles, each from its
    heading line 'Član N.' / 'ČLAN N.' to the next."""
    entries: list[dict] = []
    current = {"article": "preambula", "paragraphs": []}
    for line in lines[preamble_from:]:
        m = SECTION.match(line)
        if m:
            entries.append(current)
            current = {"article": f"čl. {m.group(2)}", "paragraphs": []}
        else:
            current["paragraphs"].append(line)
    entries.append(current)
    return entries


def with_titles(entries: list[dict]) -> list[dict]:
    """Moves each article's first line, its title, into 'heading' (both Council of Europe protocols title their articles)."""
    out = []
    for e in entries:
        if e["article"].startswith("čl. "):
            e = {"article": e["article"], "heading": e["paragraphs"][0], "paragraphs": e["paragraphs"][1:]}
        out.append(e)
    return out


def protocol13(raw: bytes) -> tuple[list[dict], list[str]]:
    pages = pdf_text.page_lines(raw, 0.08)[114:116]
    for _, _, lines in pages:
        for line in lines:
            line.text = line.text.translate(YU)
        lines[:] = [ln for ln in lines if not re.search(r"SLUŽBENI GLASNIK BiH|MEĐUNARODNI UGOVORI", ln.text)]
    paras: list[str] = []
    for text, centred in yu_font.paragraphs([lines for _, _, lines in pages], ARTICLE):
        # List items ("b/ deponiranju …") continue on lines with a hanging indent that yu_font takes for titles.
        if centred and text[:1].islower() and paras and re.match(r"^[a-d][/)] ", paras[-1]):
            paras[-1] = pdf_text.join(paras[-1], text)
        else:
            paras.append(text)
    # A hyphen at a line end that is part of the word, as in "zemlje-članice" elsewhere in the text (join drops it).
    paras = [p.replace("zemljamačlanicama", "zemljama-članicama") for p in paras]
    decision = cut(paras, "41", "42")[1:]
    start = decision.index("Član 2.")
    text_from = decision.index("Tekst Protokola u prijevodu glasi") + 1
    end = next(i for i in range(text_from, len(decision) - 1)
               if decision[i] == "Član 3." and decision[i + 1].startswith("Ova odluka"))
    head = decision[:start]                                  # enacting sentence, title, Član 1. + its text
    tail = decision[end:]                                    # Član 3., its text, signature
    protocol = decision[text_from:end]
    title_lines = protocol[:3]
    assert " ".join(title_lines) == ("PROTOKOL 13. EVROPSKE KONVENCIJE O ZAŠTITI LJUDSKIH PRAVA I OSNOVNIH SLOBODA, "
                                    "KOJI SE ODNOSI NA UKIDANJE SMRTNE KAZNE U SVIM OKOLNOSTIMA"), title_lines
    body = protocol[3:]
    closing = next(i for i, p in enumerate(body) if p.startswith("Potvrđujući ovo"))
    entries = with_titles(split(body[:closing], 0))
    odluka_paras = [head[0], " ".join(head[1:4]), "Član 1.\n" + head[5],
                    "Član 2.\n" + decision[start + 1], "Član 3.\n" + tail[1]]
    assert head[4] == "Član 1." and tail[0] == "Član 3.", (head, tail)
    odluka = {"article": "odluka", "heading": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-1205-17/03, "
              "28. maja 2003. godine)", "paragraphs": odluka_paras}
    notes = [f"Left out: the closing formula ({' / '.join(body[closing:])[:60]}…, {len(body) - closing} paragraphs) "
             f"and the decision's signature ({' / '.join(tail[2:])})."]
    return [odluka] + entries, notes


def protocol6(raw: bytes) -> tuple[list[dict], list[str]]:
    lines = pdf_text.pdf_lines(raw, ARTICLE)
    part = cut(lines, "Protokol broj 6.", "Protokol broj 7.")
    assert part[1].startswith("uz Konvenciju o zaštiti ljudskih prava i osnovnih sloboda koji se odnosi na ukidanje"), part[1]
    assert part[2] == "Strasbourg, 28. IV. 1983", part[2]
    closing = next(i for i, p in enumerate(part) if p.startswith("U potvrdu čega"))
    entries = with_titles(split(part[:closing], 3))
    return entries, [f"Left out: the closing formula ({len(part) - closing} paragraphs, 'U potvrdu čega …', "
                     "'Sačinjeno u Strasbourg-u dana 28. aprila 1983. godine …')."]


def op2(raw: bytes) -> tuple[list[dict], list[str]]:
    pages = pdf_text.page_lines(raw)
    paras: list[str] = []
    last_y = None
    for _, _, lines in pages:
        last_y = None
        for line in lines:
            # Paragraphs are separated by a blank line (about 27 pt), lines inside one by about 13.4 pt.
            if paras and last_y is not None and 0 < last_y - line.y < 16 and not SECTION.match(line.text) \
                    and not SECTION.match(paras[-1]):
                paras[-1] = pdf_text.join(paras[-1], line.text)
            else:
                paras.append(line.text)
            last_y = line.y
    paras = [p for p in paras if not re.fullmatch(r"\d+", p)]
    assert paras[0] == "Drugi fakultativni protokol uz Međunarodni pakt o građanskim i političkim pravima čiji je cilj ukidanje smrtne kazne", paras[0]
    entries = split(paras, 2)
    return entries, [f"Left out: the title and the line under it ('{paras[1]}')."]


def write(key: str, entries: list[dict], notes: list[str]) -> None:
    act = ACTS[key]
    out = folder(key)
    out.mkdir(parents=True, exist_ok=True)
    with (out / "articles.jsonl").open("w", encoding="utf8") as f:
        for e in entries:
            f.write(json.dumps(e, ensure_ascii=False) + "\n")
    meta_path = out / "meta.json"
    old = json.loads(meta_path.read_text(encoding="utf8")) if meta_path.exists() else {}
    meta = {
        "title": act["title"],
        "jurisdiction": "state",
        "rank": "law",
        "gazette": act["gazette"],
        "source_urls": [act["url"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": sum(1 for e in entries if e["article"].startswith("čl. ")),
        "notes": old.get("notes", []) or notes,
    }
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{out.relative_to(ROOT)}: {len(entries)} entries, {meta['articles']} articles; generated notes: {notes}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()
    for key, build in (("p13", protocol13), ("p6", protocol6), ("op2", op2)):
        entries, notes = build(source(key, args.offline))
        write(key, entries, notes)
    return 0


if __name__ == "__main__":
    sys.exit(main())
