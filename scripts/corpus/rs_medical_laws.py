#!/usr/bin/env python3
"""Ingests the RS laws on infectious diseases, infertility, transplantation, transfusion and abortion (MH-3098), in Cyrillic.

  python3 scripts/corpus/rs_medical_laws.py [--offline] [--only SLUG]        --offline: use the originals in raw/

- Infectious diseases 90/17: the Assembly's adopted text, with the edits of amendments/rs-zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti.json
  (decree with the force of law 42/20, laws 98/20 and 63/22). Every text an edit puts in must stand in its amending act. The decree was found
  only in the gazette's Bosnian-language edition, so its words are compared in Latin letters; an edit marked "attested" takes the Serbian
  wording from another official text instead: "court" (RS Constitutional Court, 29 June 2022) or "draft" (the bill of 63/22, which reprints čl. 50).
- Infertility 68/20, organs 14/10, tissues and cells 14/10, abortion 34/08: the Assembly's adopted Cyrillic texts.
- Transfusion 44/15: gazette pages.
Each act is compared word for word with a second copy; a difference not in known_differences (rs_medical_laws.json) stops the run.
The Word files number their lists with Word's own numbering, so they are read with doc_paragraphs, which writes the numbers out.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import difflib
import html
import io
import json
import re
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import doc_text  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
from rs_education import lookalikes  # noqa: E402
from rs_health_laws import joined, original, words  # noqa: E402
from rs_zoup import latin  # noqa: E402

INFECTIOUS = "zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti"
SPECS = json.loads((HERE / "rs_medical_laws.json").read_text(encoding="utf8"))
LISTS = "act list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, MH-3098)"
CHECKED = ("Issues of 2008 to 2026 that list no act and are not conclusive: 2008/050, 058, 082, 109, 119, 2010/045, 048, 051, 130, 2012/050, 080, 108, "
           "2014/039, 105, 2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104.")


def lines_of(raw: bytes, name: str) -> list[str]:
    """The lines of a PDF, a Word file or the Word file in a ZIP, with Word's list numbers written out."""
    if name.endswith(".zip"):
        with zipfile.ZipFile(io.BytesIO(raw)) as archive:
            inner = [n for n in archive.namelist() if n.lower().endswith((".doc", ".docx"))]
            if len(inner) != 1:
                raise SystemExit(f"{name}: {len(inner)} Word files")
            raw, name = archive.read(inner[0]), inner[0].lower()
    if name.endswith(".pdf"):
        found = pdf_text.pdf_lines(raw, fetch_act.ARTICLE)
    elif name.endswith(".docx"):
        found = fetch_act.docx_lines(raw, True)
    else:
        found = doc_text.doc_paragraphs(raw)
    return fetch_act.normalise("\n".join(found))


def law_lines(lines: list[str], spec: dict) -> list[str]:
    """The act's own lines: from its title (`starts_after`) to the signature, page furniture taken out, look-alike letters read as Cyrillic."""
    if spec.get("starts_after"):
        start = max(i for i, line in enumerate(lines[:60]) if line == spec["starts_after"])
        end = next(i for i in range(start, len(lines)) if re.match(r"Број: ", lines[i]) and "Год" not in lines[i])
        lines = lines[start + 1:end]
    return lines


def tidy(slug: str, lines: list[str], spec: dict) -> list[str]:
    if spec.get("masthead"):
        first, last = (next(i for i, line in enumerate(lines) if line.startswith(text)) for text in spec["masthead"])
        lines = lines[:first] + lines[last + 1:]
    lines = joined(slug, lines, spec.get("continuations", []))
    for old, new in spec.get("line_fixes", []):
        if sum(line.count(old) for line in lines) != 1:
            raise SystemExit(f"{slug}: {old!r} is not in the text once")
        lines = [line.replace(old, new) for line in lines]
    lines = [lookalikes(line)[0] for line in lines]
    return [re.sub(r"(?<=[Ѐ-ӿ] )[aeo](?= [Ѐ-ӿ])", lambda m: {"a": "а", "e": "е", "o": "о"}[m[0]], line) for line in lines]


def compare(slug: str, ours: list[dict], theirs: list[dict], known: list[str]) -> None:
    """Word differences 'čl. N: ours | theirs' from the second copy; anything but `known` stops the run."""
    a, b = words(ours), words(theirs)
    if list(a) != list(b):
        raise SystemExit(f"{slug}: articles differ from the second copy: {sorted(set(a) ^ set(b))}")
    found = []
    for name in a:
        for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a[name], b[name], autojunk=False).get_opcodes():
            if tag != "equal" and "".join(a[name][i1:i2]) != "".join(b[name][j1:j2]):
                found.append(f"{name}: {' '.join(a[name][i1:i2]) or '-'} | {' '.join(b[name][j1:j2]) or '-'}")
    if found != known:
        raise SystemExit(f"{slug}: differences from the second copy:\n  " + "\n  ".join(json.dumps(f, ensure_ascii=False) for f in found))


def squeeze(text: str) -> str:
    text = latin(lookalikes(text.replace("ﬁ ", "fi").replace("ﬁ", "fi"))[0]).casefold()
    return re.sub(r"[\s\-–“”„]", "", text)


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit puts in must stand in the amending act, or in the official text its "attested" names; 'inserts' names the new
    text where 'new' also repeats old words or only renumbers."""
    for edit in edits:
        new = [edit[k] for k in ("text", "new") if edit.get(k)] + edit.get("paragraphs", [])
        if edit["op"] == "insert_article":
            new += edit["article"]["paragraphs"]
        source = edit.get("attested") or edit["by"].split()[0]
        for line in "\n".join(edit.get("inserts", new)).split("\n"):
            # the Court quotes the point as 98/20 left it, with the working hours that law added
            text = squeeze(line) if source != "court" else squeeze(re.sub(r"^10\) |\.$", "", line).replace("групама,", "групама, ограничења радног времена,"))
            if text not in texts[source]:
                raise SystemExit(f"{edit['by']}: not in {source}: {line!r}")


def build(slug: str, offline: bool) -> None:
    spec = SPECS[slug]
    folder = fetch_act.ROOT / "corpus" / "rs" / slug
    raws = {name: original(folder, name, url, offline) for url, name in spec["files"]}
    (_, name), (_, second) = spec["files"][:2]
    options = {"title_above": spec.get("title_above", False)}
    articles = fetch_act.split_articles(tidy(slug, law_lines(lines_of(raws[name], name), spec), spec), **options)
    first = spec.get("first_part")
    if first:   # 'I ОСНОВНЕ ОДРЕДБЕ' right under the act's title is not read as a division
        for article in articles:
            if article.get("part"):
                break
            article["part"] = first
    second_lines = law_lines(lines_of(raws[second], second), {"starts_after": spec.get("second_starts_after")})
    second_lines = joined(slug, second_lines, spec.get("second_continuations", []))
    for old, new in spec.get("second_fixes", []):   # division titles typed in small capitals, which are not read as titles
        second_lines = [new if line == old else line for line in second_lines]
    compare(slug, articles, fetch_act.split_articles(second_lines, **options), spec["known_differences"])
    log: list[str] = []
    if slug == INFECTIOUS:
        texts = {key: squeeze(" ".join(lines_of(raws[file], file))) for key, file in spec["amending"].items() if key != "court"}
        page = html.unescape(re.sub(r"<[^>]+>", " ", raws[spec["amending"]["court"]].decode("utf8", "replace")))
        texts["court"] = squeeze(page).replace("pravnalicapreduzetnike", "pravnalica,preduzetnike")   # the Court leaves out a comma
        edits = json.loads((HERE / "amendments" / f"rs-{slug}.json").read_text(encoding="utf8"))
        check_edits(edits, texts)
        log = amend.apply(articles, edits)
    if fetch_act.count_articles(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {fetch_act.count_articles(articles)} articles")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    issue, date = spec["published"]
    meta = {
        "title": spec["title"], "jurisdiction": "rs", "rank": "law", "gazette": spec["gazette"],
        "source_urls": [url for url, _ in spec["files"]] + spec.get("more_urls", []),
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not log, "articles": spec["articles"],
        "published": {"issue": issue, "date": date, "source": LISTS.format(issue)},
        "notes": spec["notes"] + [CHECKED] + ([f"Amendments applied (scripts/corpus/amendments/rs-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    if not log:
        meta["consolidation"] = {"status": "as_published", "by": "National Assembly of Republika Srpska", "by_bs": "Narodna skupština Republike Srpske",
                                 "evidence": "one gazette issue, no amendment"}
    for key in ("norms_partial", "repealed"):
        if key in old:
            meta[key] = old[key]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    domains = {"domains": spec["domains"], "reviewed_in": "MH-3098"}
    (folder / "domains.json").write_text(json.dumps(domains, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/rs/{slug}: {len(articles)} entries, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(SPECS), action="append", help="build this act only")
    args = parser.parse_args()
    for slug in args.only or SPECS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
