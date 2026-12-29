#!/usr/bin/env python3
"""Ingests the RS laws on veterans, civilian war victims and victims of war torture (MH-3040).

  python3 scripts/corpus/rs_veterans.py [--offline] [--compare]

  zakon-o-pravima-boraca-…                134/11 with 9/12, 40/12, 18/15, 13/24, 31/25, 49/26 and 67/26 applied
  zakon-o-zastiti-civilnih-zrtava-rata    24/10, the consolidated text of the Assembly's Legislative Committee
  zakon-o-zastiti-zrtava-ratne-torture    90/18

The words are those of the gazette pages the Ministry of Labour and Veterans posts (vladars.net, read in the Wayback Machine),
whose text layer spaces words into syllables (pdf_text's syllable_spaces). 31/25, 49/26 and 67/26 are the National Assembly's
adopted texts, from the ZIPs of the RS Council of Peoples. Edits: scripts/corpus/amendments/rs-<slug>.json; every inserted text
is looked up in the amending act. --compare prints the word differences from the Latin copies of udas.rs.ba.
Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import contextlib
import datetime as dt
import difflib
import hashlib
import io
import json
import re
import sys
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import doc_text  # noqa: E402
from fetch_act import ARTICLE, lines_of, split_articles  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402
from rs_education import cyrillic  # noqa: E402
from rs_research import cyrillic_words  # noqa: E402
from rs_veterans_notes import META, TORTURE, VETERANS, VICTIMS  # noqa: E402
from rs_zoup import latin  # noqa: E402

USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
MINISTRY = "https://web.archive.org/web/2026id_/https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/"
COUNCIL = "https://www.vijecenarodars.net/images/"
UDAS = "https://www.udas.rs.ba/wp-content/uploads/2023/09/"
COURT = "https://www.ustavnisud.org/database/pdf/"
SOURCES = {
    VETERANS: {
        "134-11.pdf": MINISTRY + "DJEL/Documents/broj 134-11.pdf",
        "40-12.pdf": MINISTRY + "DJEL/Documents/broj 040-12.pdf",
        "31-25.zip": COUNCIL + "Акта_усвојена_на_13._редовној_сједници_НСРС_одржаној_26._марта_2025._године_ћирилица.zip",
        "49-26.zip": COUNCIL + "Акти_усвојени_на_19._редовној_сједници_НСРС_одржаној_20._маја_2026._године_ћирилица.zip",
        "67-26.zip": COUNCIL + "Akti_usvojeni_na_39._posebnoj_sjednici_NSRS_održanoj_9._jula_2026._godine_latinica.zip",
        "U-3_14.pdf": COURT + "U-3_14.pdf",
        "U-19_23.pdf": COURT + "U-19_23.pdf",
        "copy.pdf": UDAS + "zakon-o-pravima-boraca-republike-srpske.pdf",
        "copy-9-12.pdf": "https://advokatvukajlovic.ba/wp-content/uploads/2019/07/ZAKON-O-PRAVIMA-BORACA-RS.pdf",
    },
    VICTIMS: {
        "24-10.pdf": MINISTRY + "DJEL/Documents/broj 024-10.pdf",
        "copy.pdf": UDAS + "zakon_o_zastiti_civilnih_zrtava_rata.pdf",
    },
    TORTURE: {"90-18.pdf": MINISTRY + "PAO/Documents/broj 90 -18.pdf"},
}
SHA256 = {
    VETERANS + "/134-11.pdf": "4e0d85254401bf53a6ed0f4e0282333d664eebd83b200558a0e77b8eb48133b2",
    VETERANS + "/31-25.zip": "0a9852703d786a592d4ce66551b9bf723d3b19996a3caab7f64e456da5b02354",
    VETERANS + "/40-12.pdf": "c887f3e82ab0ed9a8528b357c5c6c314654e34fe7fddb9f45f0a28f7fd10a27c",
    VETERANS + "/49-26.zip": "8e932238b94b74d9ae2d9d3a2ad81ed67e7c60983884d7e4c3bd70686c29aebb",
    VETERANS + "/67-26.zip": "d972119ba84787e5b76445a7b5ec4a5593ace6456f071c2beb931d0a2e320984",
    VETERANS + "/U-19_23.pdf": "64a731895b282f719f346745eb1fd564addceeb8f9915b58b3dc58c1f3a83c52",
    VETERANS + "/U-3_14.pdf": "091f4dbb97d5128f95aa4c9a38fca8e67c8fb755ac3e7c4a12ad49cbc5b73a7f",
    VETERANS + "/copy-9-12.pdf": "cc8577b0959502d011fb86156ad72a928f91b4158fe1836bf4b233989daf4f40",
    VETERANS + "/copy.pdf": "a7f3e6e7d5c205a7399a036ba59f9bc4d39d0b62e74bebec7a108fdccbd63312",
    VICTIMS + "/24-10.pdf": "7cebf3d0de15aa34a2ac8fbdbc27f747ed093b36f790bed20e87ce4754c3863c",
    VICTIMS + "/copy.pdf": "05541f0f61249b58ca3796ed214f9c345f9487e9b47d93e809e6cc92ceef931e",
    TORTURE + "/90-18.pdf": "d05d68de693bbe4287471f83b4806e0813b9cf2ecc8783bd1b22df18259fe075",
}


def raw(slug: str, name: str) -> bytes:
    data = (ROOT / "corpus/rs" / slug / "raw" / name).read_bytes()
    if hashlib.sha256(data).hexdigest() != SHA256[f"{slug}/{name}"]:
        raise SystemExit(f"{slug}/{name}: not the file that was read")
    return data


def download(offline: bool) -> None:
    for slug, files in SOURCES.items():
        for name, url in files.items():
            path = ROOT / "corpus/rs" / slug / "raw" / name
            if offline or path.exists():
                continue
            path.parent.mkdir(parents=True, exist_ok=True)
            request = urllib.request.Request(urllib.parse.quote(url, safe=":/%"), headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(request, timeout=60) as response:
                path.write_bytes(response.read())


def page(slug: str, name: str, start: str, end: str, spaced: bool = True) -> str:
    """The act's text on its gazette page, from start to end."""
    with contextlib.redirect_stderr(io.StringIO()):
        text = "\n".join(pdf_lines(raw(slug, name), ARTICLE, spaced)) + "\n"
    text = text[text.index(start):]
    return text[:text.index(end)]


def without(text: str, start: str, end: str) -> str:
    """The issue's masthead, which the text layer puts inside the act, left out."""
    i = text.index(start)
    return text[:i] + text[text.index("\n", text.index(end, i)) + 1:]


def joined(text: str, starts: list[str]) -> str:
    """The lines that begin so continue the line above (a column's end, a date at a line's start)."""
    for start in starts:
        if text.count("\n" + start) != 1:
            raise SystemExit(f"line {start!r} found {text.count(chr(10) + start)} times")
        text = re.sub(r"(?<=\w)-\n" + re.escape(start), lambda _: start, text)
        text = text.replace("\n" + start, " " + start)
    return text


def split(text: str, **options) -> list[dict]:
    text = re.sub(r"^([IVX]+) (?:[-–] )?(?=[А-ЯЂЈЉЊЋЏ]{3})", r"\1 - ", text, flags=re.M)
    text = re.sub(r"(?<= )a(?= [а-я])", "а", text)      # the conjunction, typed with the Latin letter
    return split_articles(cyrillic_words(text).splitlines(), **options)


def veterans() -> list[dict]:
    text = page(VETERANS, "134-11.pdf", "I - ОСНОВНЕ ОДРЕДБЕ", "Број: 01-2079/11")
    return split(joined(text, [
        "ставу оружаних снага", "17. августа 1990. до 18. маја", "овом закону, у складу са прописима који регулишу",
        "18. године, односно 26.", "- увјерењем војне јединице/установе или Министарства одбране",
        "1990. до 19. јуна 1996. године, као и о захтјеву", "сне и Херцеговине или у некој", "БОРЦА И ЧЛАНОВА ПОРОДИЦЕ УМРЛОГ",
        "ВОЈНОГ ИНВАЛИДА\n", "ОСТВАРИВАЊЕ И КОРИШЋЕЊЕ ПРАВА"]))


def victims() -> list[dict]:
    text = page(VICTIMS, "24-10.pdf", "I - ОПШТЕ ОДРЕДБЕ", "\n419\n")
    text = without(text, "ЈУ Службени гласник", "српског народа")
    text = without(text, "23.03.2010. SLU", "Broj 24")
    text = joined(text, ["17. августа 1990. до 9. јануара", "НА ЗАШТИТУ", "овог закона – кориснику додатне",
                         "1994. године, односно од дана"])
    # the groups of čl. 9, each printed on its own line
    text = re.sub(r"(?<=[;,]) (?=(?:II|III|IV|V|VI) група –)", "\n", text)
    return split(text.replace("“Службени лист СРБиХ”", "“Службени лист СР БиХ”"), line_paragraphs=True, list_item=re.compile("[IVX]+ група"))


def torture() -> list[dict]:
    text = page(TORTURE, "90-18.pdf", "Члан 1.\nОвим законом", "Број: 02/1-021-675/18", False)
    text = without(text, "СЛУЖБЕНИ ГЛАСНИК\n", "Жиро рачуни:")
    return split(joined(text, ["Центар), у року од 30 дана"]))


def amending_texts() -> dict[str, str]:
    """The amending acts, in Cyrillic; 67/26 is posted in Latin."""
    texts = {"40/12": page(VETERANS, "40-12.pdf", "Члан 1.\nУ Закону о правима бораца", "Број: 01-578/12")}
    for act, name, end in (("31/25", "31-25.zip", "Број: 02/1-021-442/25"), ("49/26", "49-26.zip", "Број: 02/1-021-624/26"),
                           ("67/26", "67-26.zip", "Broj: 02/1-021-")):
        with zipfile.ZipFile(io.BytesIO(raw(VETERANS, name))) as archive:
            member, = [n for n in archive.namelist() if re.search(r"prav\w* boraca", n)]
            data = archive.read(member)
        lines = lines_of(data, member, "", word_numbering=True) if member.endswith("x") else doc_text.doc_paragraphs(data)
        text = "\n".join(" ".join(line.split()) for line in lines if line.strip())
        texts[act] = text[:text.index(end)]
    texts["67/26"] = re.sub(r"\bИ, ИИ и ИИИ реда", "I, II и III реда", cyrillic(texts["67/26"]))
    return texts


def loose(text: str) -> str:
    return re.sub(r"[\W_]", "", cyrillic_words(text)).lower()


def check_insertions(edits: list[dict]) -> None:
    texts = {act: loose(text) for act, text in amending_texts().items()}
    for edit in edits:
        act = edit["by"].split()[0]
        if act not in texts:        # the correction and the two court decisions insert nothing of their own
            continue
        if edit["op"] == "replace":
            old, new = (re.findall(r"\w+|\W", edit[k]) for k in ("old", "new"))
            pieces = ["".join(new[c:d]) for op, _, _, c, d in
                      difflib.SequenceMatcher(None, old, new, autojunk=False).get_opcodes() if op in ("insert", "replace")]
        else:
            pieces = [edit.get("text", "")] + edit.get("paragraphs", []) + edit.get("article", {}).get("paragraphs", []) \
                if edit["op"] == "insert_article" else [edit.get("text", "")] + edit.get("paragraphs", [])
        for line in "\n".join(pieces).replace("(брисано)", "").split("\n"):
            if loose(line) and loose(line) not in texts[act]:
                raise SystemExit(f"{edit['by']}: not in {act}: {line[:90]!r}")


def compare(slug: str, articles: list[dict]) -> None:
    with contextlib.redirect_stderr(io.StringIO()):
        parts = re.split(r"^Član (\d+)\.\s*$", "\n".join(pdf_lines(raw(slug, "copy.pdf"), ARTICLE)), flags=re.M)
    for article, theirs in zip(articles, parts[2::2]):
        ours, other = ([w.lower() for w in re.findall(r"\w+", latin(t))] for t in ("\n".join(article["paragraphs"]), theirs))
        for op, a, b, c, d in difflib.SequenceMatcher(None, ours, other, autojunk=False).get_opcodes():
            if op != "equal" and "".join(ours[a:b]) != "".join(other[c:d]):
                print(slug, article["article"], "gazette:", " ".join(ours[a:b])[:80], "| copy:", " ".join(other[c:d])[:80])


def write(slug: str, articles: list[dict]) -> None:
    base = ROOT / "corpus/rs" / slug
    old = json.loads((base / "meta.json").read_text(encoding="utf8")) if (base / "meta.json").exists() else {}
    meta = {"jurisdiction": "rs", "rank": "law", "source_urls": list(SOURCES[slug].values()),
            "fetched_at": old.get("fetched_at") or dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "articles": len(articles)} | META[slug]
    order = ["title", "jurisdiction", "rank", "gazette", "published", "source_urls", "fetched_at", "consolidated", "consolidation",
             "articles", "paragraphs_by_position", "notes"]
    (base / "meta.json").write_text(json.dumps({k: meta[k] for k in order if k in meta}, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (base / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"rs/{slug}: {len(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/ only")
    parser.add_argument("--compare", action="store_true", help="compare the gazette pages with the copies of udas.rs.ba")
    args = parser.parse_args()
    download(args.offline)
    for slug, build in ((VETERANS, veterans), (VICTIMS, victims), (TORTURE, torture)):
        articles = build()
        if args.compare and "copy.pdf" in SOURCES[slug]:
            compare(slug, articles)
        if slug == VETERANS:
            edits = json.loads((HERE / "amendments" / f"rs-{slug}.json").read_text(encoding="utf8"))
            check_insertions(edits)
            amend.apply(articles, edits)
        write(slug, articles)
    return 0


if __name__ == "__main__":
    sys.exit(main())
