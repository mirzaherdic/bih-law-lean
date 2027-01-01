#!/usr/bin/env python3
"""Applies an amending act's edits to an act's articles (corpus/README.md format).

  amend.py ARTICLES.jsonl EDITS.json [--out OUT.jsonl]

Some acts have no official consolidated text (e.g. RS Zakon o opštem upravnom postupku, MH-57): the base text
is ingested from its gazette and each amending act is applied here, edit by edit, in the order of the file.
EDITS.json is a list of objects; each names the provision of the amending act it carries out ("by") and one
operation. Paragraph numbers are 1-based and refer to the text as it stands when the edit runs (after the
edits before it), so write them in the order the amending article states its changes.

  {"op": "replace", "by": "50/10 čl. 9", "article": "čl. 52", "paragraph": 2,
   "old": "telegrafski, odnosno ", "new": "", "count": 1}
      Replaces every occurrence of old by new and checks that there were exactly `count` (default 1).
      Without "paragraph" all paragraphs of the article; "article": "*" means the whole act, and then the
      article titles ("heading"), section titles ("section") and division titles ("part") too. "word": true
      matches old only as whole words. "field": "section" (or "heading", "part") replaces in that title of
      the article instead of its paragraphs (with "article": "*", in that title of every article that has one); a
      title replaced by nothing is removed ("Naslovi članova … brišu se", RS Zakon o stvarnim pravima, MH-389).
  {"op": "replace_paragraph", "by": …, "article": …, "paragraph": 1, "expect": "Punomoćnik može", "text": "…"}
  {"op": "delete_paragraph", "by": …, "article": …, "paragraph": 4, "expect": "Ako se pozivu"}
  {"op": "not_applied", "by": …, "article": …, "paragraph": 1, "expect": "Službeni jezici"}
      A court found the paragraph unconstitutional, so it is no longer applied, in an act that cites paragraphs by position:
      the text becomes NOT_APPLIED, and the paragraphs after it keep their numbers (MH-1152). Where paragraphs carry
      printed numbers use delete_paragraph; for a whole article, repeal.
  {"op": "insert_paragraph", "by": …, "article": …, "after": 2, "text": "…"}        (after 0: first paragraph)
  {"op": "replace_article", "by": …, "article": "čl. 45", "expect": "(1) Izvođenje", "paragraphs": ["(1) …", "(2) …"]}
      Replaces all paragraphs of the article ("Član 45. mijenja se i glasi"); its titles stay. "drop_heading": true removes
      the article's own title too ("Član 243a. briše se.", kept as "paragraphs": ["(brisano)"], RS company law, MH-303).
  {"op": "insert_article", "by": …, "after": "čl. 31",
   "article": {"article": "čl. 31a", "section": "5a. …", "heading": "…", "paragraphs": ["…"]}}
      The new article takes the "part" and the "section" of the article before it, unless it gives its own
      ("part": "" for an annex after the last division, which belongs to none, MH-3131).
      An article id may appear only once, unless the edit says "duplicate": true: an amending act that numbers
      a new article like an existing one (RS Zakon o srednjem obrazovanju i vaspitanju, two "Član 173a.", MH-249).
      Later edits that name such an article reach its first entry.
  {"op": "set_title", "by": …, "article": "čl. 29", "through": "čl. 31", "field": "section", "text": "1. …"}
      An amending act adds a title ("dodaje se naslov novog odjeljka"): sets the field of every article from
      "article" through "through" (default: that article alone), replacing a title they had. All must be in one
      "part" (MH-306, RS Zakon o koncesijama).
  {"op": "repeal", "by": …, "article": "čl. 161", "through": "čl. 224", "expect": ["(1) Katastarski premjer", …]}
      Another act repeals the articles ("stavljaju se van snage članovi od 161 do 224 Zakona o …", MH-392): their
      paragraphs are emptied and their titles stay; "expect" (optional) gives the start of each article's first
      paragraph. Record each repealed article in meta.json "repealed" (corpus/README.md), so the linter and
      coverage read it as deleted.
  {"op": "delete_title", "by": …, "article": "čl. 152", "through": "čl. 153", "field": "section", "expect": "1. …"}
      An amending act deletes a title ("naziv odjeljka: … briše se"): removes the field from every article from
      "article" through "through" (default: that article alone); each must carry exactly the title "expect" (MH-393,
      RS Zakon o penzijskom i invalidskom osiguranju 103/15).
  {"op": "delete_article", "by": …, "article": "čl. 95", "expect": "Postupci započeti"}
      An amending act deletes an article and renumbers the ones after it ("Članak 95. briše se, a dosadašnji članci
      96., 97. i 98. postaju članci 95., 96. i 97.", Županija Posavska Zakon o osnovnom školstvu 14/22, MH-157): the
      entry is removed, since the next article takes its number (renumber_article). An article deleted without
      renumbering keeps its entry: use repeal. "expect" (optional) is the start of its first paragraph.
  {"op": "renumber_article", "by": …, "article": "čl. 96", "to": "čl. 95"}
      Gives the article the new number of a renumbering clause; titles and text stay. The new number must be free
      (delete or renumber the article holding it first) and the order of the articles must stay as it was.
  {"op": "absent", "by": …, "pattern": "(?i)\\bdržavn\\w* organ", "allow": ["čl. 1"]}
      A check, not a change: fails if the regular expression matches anywhere outside the allowed articles.

"expect" (optional on any paragraph operation) must be the start of the paragraph addressed: it catches a
wrong paragraph number. "renumber" (optional on any edit) records the amending act's own renumbering clause
("Dosadašnji st. 3. i 4. postaju st. 4. i 5.") as data; it is not applied here (the printed numbers are changed by
edits of their own) but compared by scripts/lint/amendment.py with the shift the edits make (MH-365). Every edit that does not apply exactly as written stops the run with an error.
invert() undoes an edit list where every edit records the text it replaced (scripts/lint/amendment.py, MH-353).
Python 3 standard library only.
"""
import argparse
import json
import re
import sys
from pathlib import Path

FIELDS = ("part", "section", "heading")
NOT_APPLIED = "(ne primjenjuje se)"   # the words of the FBiH Constitution čl. IV.C.12 b), 'neće se primjenjivati'


class EditError(Exception):
    pass


def find(articles: list[dict], ident: str) -> int:
    for i, a in enumerate(articles):
        if a["article"] == ident:
            return i
    raise EditError(f"no article {ident!r}")


def paragraph_index(article: dict, edit: dict, key: str = "paragraph") -> int:
    n = edit[key]
    if not 1 <= n <= len(article["paragraphs"]):
        raise EditError(f"{article['article']} has {len(article['paragraphs'])} paragraphs, not {n}")
    expect = edit.get("expect")
    text = article["paragraphs"][n - 1]
    if expect is not None and not text.startswith(expect):
        raise EditError(f"{article['article']} paragraph {n} starts {text[:40]!r}, expected {expect!r}")
    return n - 1


def substitute(text: str, edit: dict) -> tuple[str, int]:
    pattern = re.escape(edit["old"])
    if edit.get("word"):
        pattern = rf"(?<!\w){pattern}(?!\w)"
    return re.subn(pattern, lambda m: edit["new"], text)


def replace(articles: list[dict], edit: dict) -> None:
    total = 0
    if edit["article"] == "*":
        targets = articles
    else:
        targets = [articles[find(articles, edit["article"])]]
    for a in targets:
        if "field" in edit:   # one title field ("section", "heading", "part") of one article, or of all that have it
            if edit["field"] not in FIELDS:
                raise EditError(f"no field {edit['field']!r}")
            if edit["field"] not in a:
                if edit["article"] == "*":
                    continue
                raise EditError(f"{a['article']} has no {edit['field']!r}")
            a[edit["field"]], n = substitute(a[edit["field"]], edit)
            if not a[edit["field"]]:   # the whole title replaced by nothing: "Naslov člana … briše se" (MH-389)
                del a[edit["field"]]
            total += n
            continue
        indices = [paragraph_index(a, edit)] if "paragraph" in edit else range(len(a["paragraphs"]))
        for i in indices:
            a["paragraphs"][i], n = substitute(a["paragraphs"][i], edit)
            total += n
        if edit["article"] == "*":
            for field in FIELDS:
                if field in a:
                    a[field], n = substitute(a[field], edit)
                    total += n
    if total != edit.get("count", 1):
        raise EditError(f"{edit['old']!r} found {total} times, expected {edit.get('count', 1)}")


def insert_article(articles: list[dict], edit: dict) -> None:
    i = find(articles, edit["after"])
    new = dict(edit["article"])
    exists = any(a["article"] == new["article"] for a in articles)
    if exists != bool(edit.get("duplicate")):
        raise EditError(f"{new['article']} exists already" if exists else f"{new['article']} is not a duplicate")
    before = articles[i]
    out = {"article": new["article"]}
    if new.get("part") or ("part" in before and new.get("part") != ""):   # a new chapter gives its own title (RS Krivični zakonik GLAVA XVIIa, MH-2314)
        out["part"] = new.get("part") or before["part"]
    section = new.get("section", before.get("section"))
    if section:
        out["section"] = section
    if new.get("heading"):
        out["heading"] = new["heading"]
    out["paragraphs"] = list(new["paragraphs"])
    articles.insert(i + 1, out)


def set_title(articles: list[dict], edit: dict) -> None:
    if edit["field"] not in FIELDS or not edit["text"]:
        raise EditError(f"no field {edit['field']!r}" if edit["field"] not in FIELDS else "empty title")
    i = find(articles, edit["article"])
    j = find(articles, edit.get("through", edit["article"]))
    if j < i:
        raise EditError(f"{edit['through']} comes before {edit['article']}")
    if len({articles[k].get("part") for k in range(i, j + 1)}) != 1:
        raise EditError(f"{edit['article']} to {edit.get('through')} cross a division title")
    for k in range(i, j + 1):
        articles[k][edit["field"]] = edit["text"]
    # keep the key order of the other entries (part, section, heading, paragraphs)
    for k in range(i, j + 1):
        a = articles[k]
        articles[k] = {key: a[key] for key in ("article", *FIELDS, "paragraphs") if key in a} | a


def repeal(articles: list[dict], edit: dict) -> None:
    i = find(articles, edit["article"])
    j = find(articles, edit.get("through", edit["article"]))
    if j < i:
        raise EditError(f"{edit['through']} comes before {edit['article']}")
    expect = edit.get("expect")
    if expect is not None and len(expect) != j - i + 1:
        raise EditError(f"{len(expect)} expected starts for {j - i + 1} articles")
    for k in range(i, j + 1):
        if not articles[k]["paragraphs"]:
            raise EditError(f"{articles[k]['article']} has no text to repeal")
        if expect is not None:
            paragraph_index(articles[k], {"paragraph": 1, "expect": expect[k - i]})
    for k in range(i, j + 1):
        articles[k]["paragraphs"] = []


def delete_title(articles: list[dict], edit: dict) -> None:
    if edit["field"] not in FIELDS:
        raise EditError(f"no field {edit['field']!r}")
    i = find(articles, edit["article"])
    j = find(articles, edit.get("through", edit["article"]))
    if j < i:
        raise EditError(f"{edit['through']} comes before {edit['article']}")
    for k in range(i, j + 1):
        if articles[k].get(edit["field"]) != edit["expect"]:
            raise EditError(f"{articles[k]['article']} has {edit['field']} {articles[k].get(edit['field'])!r}, "
                            f"expected {edit['expect']!r}")
    for k in range(i, j + 1):
        del articles[k][edit["field"]]


def delete_article(articles: list[dict], edit: dict) -> None:
    i = find(articles, edit["article"])
    if edit.get("expect") is not None:
        paragraph_index(articles[i], {"paragraph": 1, "expect": edit["expect"]})
    del articles[i]


def renumber_article(articles: list[dict], edit: dict) -> None:
    i = find(articles, edit["article"])
    new = edit["to"]
    if any(a["article"] == new for a in articles):
        raise EditError(f"{new} exists already")
    articles[i]["article"] = new


def absent(articles: list[dict], edit: dict) -> None:
    allowed = set(edit.get("allow", []))
    for a in articles:
        if a["article"] in allowed:
            continue
        for text in [a.get(f, "") for f in FIELDS] + a["paragraphs"]:
            m = re.search(edit["pattern"], text)
            if m:
                raise EditError(f"{a['article']} still has {m.group(0)!r}")


def apply(articles: list[dict], edits: list[dict]) -> list[str]:
    """Applies the edits in place; returns one log line per edit. Raises EditError naming the failed edit."""
    log = []
    for number, edit in enumerate(edits, 1):
        op = edit.get("op")
        try:
            if op == "replace":
                replace(articles, edit)
            elif op == "replace_paragraph":
                a = articles[find(articles, edit["article"])]
                a["paragraphs"][paragraph_index(a, edit)] = edit["text"]
            elif op == "replace_article":
                a = articles[find(articles, edit["article"])]
                if edit.get("expect") is not None:
                    paragraph_index(a, {"paragraph": 1, "expect": edit["expect"]})
                if not edit["paragraphs"]:
                    raise EditError("no paragraphs")
                a["paragraphs"] = list(edit["paragraphs"])
                if edit.get("drop_heading"):
                    if "heading" not in a:
                        raise EditError(f"{a['article']} has no heading")
                    del a["heading"]
            elif op == "delete_paragraph":
                a = articles[find(articles, edit["article"])]
                del a["paragraphs"][paragraph_index(a, edit)]
            elif op == "not_applied":
                a = articles[find(articles, edit["article"])]
                a["paragraphs"][paragraph_index(a, edit)] = NOT_APPLIED
            elif op == "insert_paragraph":
                a = articles[find(articles, edit["article"])]
                after = edit["after"]
                if not 0 <= after <= len(a["paragraphs"]):
                    raise EditError(f"{a['article']} has {len(a['paragraphs'])} paragraphs; cannot insert after {after}")
                if after and edit.get("expect") is not None:
                    paragraph_index(a, {"paragraph": after, "expect": edit["expect"]})
                a["paragraphs"].insert(after, edit["text"])
            elif op == "insert_article":
                insert_article(articles, edit)
            elif op == "set_title":
                set_title(articles, edit)
            elif op == "repeal":
                repeal(articles, edit)
            elif op == "delete_title":
                delete_title(articles, edit)
            elif op == "delete_article":
                delete_article(articles, edit)
            elif op == "renumber_article":
                renumber_article(articles, edit)
            elif op == "absent":
                absent(articles, edit)
            else:
                raise EditError(f"unknown op {op!r}")
        except (EditError, KeyError) as e:
            raise EditError(f"edit {number} ({edit.get('by', '?')}, {op}): {e}") from None
        target = edit.get("article", edit.get("after", ""))
        if isinstance(target, dict):
            target = target.get("article", "")
        log.append(f"{edit.get('by', '?')}: {op} {target}".rstrip())
    return log


def invert(articles: list[dict], edits: list[dict]) -> list[str]:
    """Undoes the edits in place, last first, giving the text before them (MH-353); returns one log line per edit.

    Only edits that record the text they replaced can be undone: "replace" whose new text is not empty (its new text
    must occur exactly `count` times where the edit ran, so it cannot be confused with older text), "insert_paragraph"
    and "insert_article" (the paragraph or article must still read as inserted), and the check "absent". Others
    ("replace_paragraph", "replace_article", "delete_paragraph", "not_applied", "set_title", "repeal", "delete_title", "delete_article",
    a "replace" that deletes) raise
    EditError: the act's earlier text must then come from its gazette. Run apply on the result to check the round trip."""
    log = []
    for number in range(len(edits), 0, -1):
        edit = edits[number - 1]
        op = edit.get("op")
        try:
            if op == "replace":
                if not edit["new"]:
                    raise EditError("deletes text; what it deleted is known, but not where, once the text is gone")
                replace(articles, {**edit, "old": edit["new"], "new": edit["old"]})
            elif op == "insert_paragraph":
                a = articles[find(articles, edit["article"])]
                i = edit["after"]
                if i >= len(a["paragraphs"]) or a["paragraphs"][i] != edit["text"]:
                    raise EditError(f"{a['article']} paragraph {i + 1} is not the inserted text")
                del a["paragraphs"][i]
            elif op == "insert_article":
                ident = edit["article"]["article"]
                found = [k for k, a in enumerate(articles) if a["article"] == ident]
                if len(found) != 1 or edit.get("duplicate"):
                    raise EditError(f"{ident} appears {len(found)} times")
                if articles[found[0]]["paragraphs"] != edit["article"]["paragraphs"] or \
                        articles[found[0] - 1]["article"] != edit["after"]:
                    raise EditError(f"{ident} does not read as inserted after {edit['after']}")
                del articles[found[0]]
            elif op == "renumber_article":
                renumber_article(articles, {"article": edit["to"], "to": edit["article"]})
            elif op == "absent":
                pass
            else:
                raise EditError(f"{op!r} does not record the text it replaced")
        except (EditError, KeyError) as e:
            raise EditError(f"edit {number} ({edit.get('by', '?')}, {op}) cannot be undone: {e}") from None
        target = edit.get("article", edit.get("after", ""))
        if isinstance(target, dict):
            target = target.get("article", "")
        log.append(f"{edit.get('by', '?')}: undo {op} {target}".rstrip())
    return log


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("articles")
    parser.add_argument("edits")
    parser.add_argument("--out", help="write here instead of standard output")
    args = parser.parse_args()
    articles = [json.loads(line) for line in Path(args.articles).read_text(encoding="utf8").splitlines() if line.strip()]
    edits = json.loads(Path(args.edits).read_text(encoding="utf8"))
    try:
        log = apply(articles, edits)
    except EditError as e:
        raise SystemExit(str(e))
    text = "".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles)
    if args.out:
        Path(args.out).write_text(text, encoding="utf8")
    else:
        sys.stdout.write(text)
    print(f"{len(log)} edits applied", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
