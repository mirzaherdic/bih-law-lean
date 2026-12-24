#!/usr/bin/env python3
"""Ingests the own provisions of the FBiH law 14/09 amending the law on the basics of social protection (MH-1569).

  python3 scripts/corpus/fbih_social_protection_14_09.py [--offline]

Čl. 13 and 20-28 of 14/09 change no word of the law of 1999, so its text (fbih_social_protection.py) does not hold them;
they are an act of their own here, an excerpt (corpus/README.md, "Excerpts"). The text comes from the same gazette pages,
read by the same function. Python 3 standard library only.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_social_protection as base  # noqa: E402
import labour_bylaws  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
SLUG = "zakon-o-izmjenama-i-dopunama-zakona-o-osnovama-socijalne-zastite-zastite-civilnih-zrtava-rata-i-zastite-porodice-sa-djecom-14-09"
SHA256 = "001c510326e1e90ee80822b8a8eb463dd3cbd013d3ed3bbbda227a3a58584786"
KEEP = [13, *range(20, 29)]
LEFT_OUT = [[1, 12], [14, 19]]
# The running head of p. 3, inside čl. 20; and a line break of the page after the hyphen of a compound the same article prints whole.
RUNNING_HEAD = re.compile(r"\n\w+, [\d.]+ SLUŽBENE NOVINE FEDERACIJE BiH Broj 14 – Strana 3(?=\n)")
FIX = [("Zakonodavno- pravna", "Zakonodavno-pravna")]
NOTES = [
    "An excerpt: the provisions of the amending law 14/09 that are its own (čl. 13 and 20-28; MH-1569). Čl. 1-12 and 14-19 "
    "only change the law of 1999 and are applied in the text of fbih/" + base.SLUG + ".",
    "Law of the Parliament of the Federation of BiH, adopted on 5 and 24 February 2009, Službene novine Federacije BiH 14/09 "
    "(11. 3. 2009), in force on the day after publication (čl. 28), 12. 3. 2009.",
    "Source: the gazette pages (pp. 1-3 of the issue, Bosnian text) in a PDF on the site of the municipality Centar Sarajevo, "
    "the file used for the law of 1999. Text layer in a YU font, decoded; 'stu pa' (čl. 28) and 'Zakonodavno- pravna' (čl. 27) are "
    "breaks of the layer and are joined.",
    "'Ovaj Zakon' is used in two senses. In čl. 13, 24 and 25 'prava prema ovom Zakonu' are the rights of the amended law of 1999: "
    "14/09 itself gives none. In čl. 20-23 and 28 'stupanje na snagu ovog Zakona' is that of 14/09; 'člana 20. ovog Zakona' (čl. 21) "
    "and 'člana 4. stav 1. ovog Zakona' (čl. 26, the rulebook named in the new čl. 18c) are its articles.",
    "What still applies (read 2026-12-24): čl. 24 and 25 for the rights left in the law of 1999, social protection (čl. 19-30, 41-48). "
    "For the parts later laws ended, these have rules of their own: 13/25 čl. 35, 42, 44 (persons with disabilities) and 60/23 "
    "čl. 45, 48 (civilian victims of war). Čl. 13 stands in 14/09 between the new čl. 18o and 18p, both on persons with disabilities, but "
    "speaks of a beneficiary without that limit; 13/25 čl. 35 now has the rule for them. No later amending law (45/16, 40/18, 16/23) "
    "names an own provision of 14/09, and the ending clauses of 19/17, 52/22, 60/23 and 13/25 name none either. Čl. 20-23 and 26 "
    "are transitional and spent.",
    "The fine of čl. 98a of the law of 1999 (100 to 400 KM), inserted by čl. 19 of 14/09 for breach of 'člana 24. ovog Zakona', fits "
    "čl. 24 here; čl. 24 of the law of 1999 is on medical commissions.",
    "Paragraphs are not numbered and are cited by position; čl. 25 lists its cases as '1.' to '3.'.",
]


def articles(text: str) -> list[dict]:
    for old, new in FIX:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} is not on the page once")
        text = text.replace(old, new)
    text, heads = RUNNING_HEAD.subn("", text)
    if heads != 1:
        raise SystemExit(f"{heads} running heads of p. 3 found")
    # An article's number ends its line, sometimes after the previous article's last words; 'Član 26. mijenja se' does not.
    parts = re.split(r"(?:^|\s)Član (\d+)\.(?=\n)", text)
    numbers = [int(n) for n in parts[1::2]]
    if numbers != list(range(1, 29)):
        raise SystemExit(f"articles read: {numbers}")
    out = []
    for n, body in zip(numbers, parts[2::2]):
        if n not in KEEP:
            continue
        paragraphs: list[str] = []
        for line in filter(None, (re.sub(r"\s+", " ", x).strip() for x in body.split("\n"))):
            if re.match(r"\d\. ", line):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
        out.append({"article": f"čl. {n}", "paragraphs": paragraphs})
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read raw/gazette.pdf instead of downloading")
    folder = ROOT / "corpus" / "fbih" / SLUG
    pdf = folder / "raw" / "gazette.pdf"
    if not parser.parse_args().offline:
        pdf.parent.mkdir(parents=True, exist_ok=True)
        pdf.write_bytes(labour_bylaws.fetch(base.GAZETTE))
    data = pdf.read_bytes()
    if hashlib.sha256(data).hexdigest() != SHA256:
        raise SystemExit(f"{pdf}: not the file that was read (SHA-256)")
    kept = articles(base.gazette_laws(data)["14/09"])
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in kept), encoding="utf8")
    meta = {
        "title": "Zakon o izmjenama i dopunama Zakona o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite "
                 "porodice sa djecom",
        "jurisdiction": "fbih", "rank": "law", "gazette": "Službene novine Federacije BiH 14/09",
        "source_urls": [base.GAZETTE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(kept), "notes": NOTES,
        "published": {"issue": "14/09", "date": "2009-03-11", "source": "the gazette page itself (Broj 14, Srijeda, 11. 3. 2009.)"},
        "excerpt": {"chapters": [], "left_out": LEFT_OUT,
                    "note": "The law has no chapters. The articles numbered in 'left_out' only amend the law of 1999 and are applied in its text."},
        "paragraphs_by_position": True,
    }
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {len(kept)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
