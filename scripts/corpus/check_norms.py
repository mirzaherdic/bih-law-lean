#!/usr/bin/env python3
"""Checks corpus/<jurisdiction>/<act>/norms.jsonl against the act's articles.jsonl.

  check_norms.py                          every act in corpus/ that has a norms.jsonl
  check_norms.py ACT_DIR [ACT_DIR ...]    these acts (their norms.jsonl must exist)
  check_norms.py ACT_DIR --norms FILE [--range "čl. 1" "čl. 75"]
                                          a partial norms file; coverage only for the range

Prints one line per problem and exits 1 if there is any. Checks (corpus/README.md, "norms.jsonl"):

- each line is a JSON object with the required fields and allowed values;
- `article` reads "čl. N", "čl. N st. P" or "čl. N st. P tač. T" and names an article
  (and paragraph "(P)", or the P-th paragraph where the article numbers none, and list
  item "T)" or "(T)") of the act;
- `id` is "<jurisdiction>/<act>#cl-N[-P][-tT]" for that article, with ".2", ".3", ...
  for further norms on the same provision; ids are unique;
- `quote` is verbatim from that provision (whitespace may differ; " … " joins
  pieces that appear in this order);
- every article of the act (in the range) has at least one norm, except articles whose
  whole text is "(brisan)" / "(brisano)" / "Član brisan …" (MH-79) or that meta.json lists under `repealed`
  (annulled by a Constitutional Court, text left empty; MH-131), and except acts whose meta.json has a
  `norms_partial` note (only some provisions extracted, MH-63);
- norms follow the act's article order.
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
CORPUS = ROOT / "corpus"
MODALITIES = {"obligation", "prohibition", "permission", "definition", "competence"}
FIELDS = ["id", "article", "modality", "addressee", "action", "conditions", "values", "refs", "quote"]
# Arabic article numbers (laws, RS Constitution, Brčko Statute), numbers per chapter ("čl. 1.5", "čl. 9.12a":
# Izborni zakon BiH, MH-243) or constitution ids: "čl. IV" (BiH), "čl. IV.B.7", "čl. IX.11f" (FBiH); list items
# "1)" or lettered "d)" (MH-63); suffix letters follow the RS alphabet order of inserted articles ("čl. 271đ", MH-256),
# digraphs and letters with diacritics included ("čl. 30ž", "čl. 30lj", "čl. 30nj": RS Zakon o koncesijama, MH-112).
ARTICLE = re.compile(r"čl\. (?P<art>\d+(?:\.\d+)?(?:dž|lj|nj|[a-zčćđšž])?|[IVX]+(?:\.[A-Z])?(?:\.\d+[a-z]?)?)"
                     r"(?: st\. (?P<st>\d+))?(?: tač\. (?P<t>\d+|[a-z]))?")
VALUE_KEY = re.compile(r"[a-z][a-z0-9_]*")
# "Član brisan …" (Brčko, MH-79) and "Član 24 brisan Zakonom o izmjenama …" (Brčko ZZO 19/20, MH-125); "(брисано)" in an
# act kept in Cyrillic (RS Zakon o održavanju premjera i katastra zemljišta, MH-409)
REPEALED = re.compile(r"^(\(?(brisan[oa]?|брисан[оа]?|prestao da važi|prestaje da važi)\)?\.?|(član|članak|члан) (\d+[a-zčćđšž]? )?(brisan|брисан)\b.*)$", re.I)
ELLIPSIS = " … "


def norm_ws(text: str) -> str:
    return re.sub(r"\s+", " ", text).strip()


def strip_quotes(text: str) -> str:
    return text.strip().lstrip("„“\"").rstrip("“”\"")


def paragraph_index(paragraphs: list[str], st: str) -> int | None:
    """Position of paragraph "(P)"; else of one printed "P. Title" (BiH Constitution, MH-63); else, in an
    article with no numbered paragraph, P - 1 (RS, MH-60). Used by coverage.py too (MH-345)."""
    for i, p in enumerate(paragraphs):
        if re.match(rf"[„“\"]?\({st}\)", p):
            return i
    if any(re.match(r"[„“\"]?\(\d+\)", p) for p in paragraphs):
        return None
    for i, p in enumerate(paragraphs):
        if re.match(rf"{st}\.(\s|$)", p):
            return i
    if 1 <= int(st) <= len(paragraphs):
        return int(st) - 1
    return None


def paragraph(paragraphs: list[str], st: str) -> str | None:
    """The paragraph a norm's "st. P" names (paragraph_index)."""
    i = paragraph_index(paragraphs, st)
    return None if i is None else paragraphs[i]


def list_item_match(text: str, t: str) -> re.Match | None:
    """List item "T)", or "(T)" where the act numbers its points so (RS čl. 234, 237); lettered
    items "d)" run to the next lettered item (constitutions, MH-63), also past "z)" ("mm)", "aaa)": Brčko
    and FBiH definition and penalty lists, MH-371); else an item "T." on a line of its own after the first
    (CBBiH čl. 2 st. 3 "g.", FBiH Constitution čl. V.11 "2.", MH-371)."""
    nxt = r"[a-z]{1,4}" if t.isalpha() else r"\d+"
    match = re.search(rf"(?:^|\n){t}\)(.*?)(?=\n{nxt}\)|\Z)", text, re.S)
    if not match:
        match = re.search(rf"\n\({t}\)(.*?)(?=\n\(\d+\)|\Z)", text, re.S)
    if not match:
        match = re.search(rf"\n{t}\.\s(.*?)(?=\n{nxt}\.\s|\Z)", text, re.S)
    return match


def list_item(text: str, t: str) -> str | None:
    match = list_item_match(text, t)
    return match.group(0) if match else None


def quote_in(quote: str, text: str) -> bool:
    text = norm_ws(text)
    pos = 0
    for piece in norm_ws(quote).split(norm_ws(ELLIPSIS)):
        piece = piece.strip()
        if not piece:
            return False
        found = text.find(piece, pos)
        if found < 0:
            return False
        pos = found + len(piece)
    return True


def provision(paragraphs: list[str], match: re.Match) -> tuple[str | None, str | None]:
    """The text a norm's article reference names (whole article, paragraph, list item), or a reason it has none."""
    name = f"čl. {match['art']}"
    text = "\n".join(paragraphs)
    if match["st"]:
        text = paragraph(paragraphs, match["st"])
        if text is None:
            return None, f"{name} has no paragraph ({match['st']})"
    if match["t"]:
        text = list_item(text, match["t"])
        if text is None:
            return None, f"{match.group(0)} has no list item {match['t']})"
    return text, None


def article_key(article: str) -> str:
    return "cl-" + article.removeprefix("čl. ")


def check(act_dir: Path, norms_path: Path, first: str | None = None, last: str | None = None) -> list[str]:
    problems: list[str] = []
    rel = act_dir.resolve().relative_to(CORPUS.resolve()).as_posix()
    articles = [json.loads(line) for line in (act_dir / "articles.jsonl").read_text(encoding="utf8").splitlines() if line.strip()]
    order = {}
    for i, a in enumerate(articles):
        order.setdefault(a["article"], i)
    # An amending act may number a new article like an existing one (two "čl. 173a" in the RS Zakon o srednjem
    # obrazovanju i vaspitanju, MH-249): a norm citing that number may come from either entry.
    same_name: dict[str, list[int]] = {}
    for i, a in enumerate(articles):
        same_name.setdefault(a["article"], []).append(i)
    by_name = {a["article"]: a for a in articles}
    lo = order[first] if first else 0
    hi = order[last] if last else len(articles) - 1
    if first and first not in order or last and last not in order:
        return [f"{rel}: range article not in the act"]
    meta_path = act_dir / "meta.json"
    meta = json.loads(meta_path.read_text(encoding="utf8")) if meta_path.exists() else {}
    partial = bool(meta.get("norms_partial"))
    repealed = set(meta.get("repealed", {}))   # annulled articles (MH-131)
    covered: set[int] = set()   # positions of the articles that have a norm
    seen: set[str] = set()
    last_index = -1
    label = norms_path.name if norms_path.name != "norms.jsonl" else f"{rel}/norms.jsonl"
    for n, line in enumerate(norms_path.read_text(encoding="utf8").splitlines(), 1):
        if not line.strip():
            continue
        where = f"{label}:{n}"
        try:
            norm = json.loads(line)
        except json.JSONDecodeError as error:
            problems.append(f"{where}: not JSON ({error})")
            continue
        if not isinstance(norm, dict):
            problems.append(f"{where}: not a JSON object")
            continue
        for key in FIELDS:
            if key not in norm:
                problems.append(f"{where}: missing {key}")
        extra = set(norm) - set(FIELDS)
        if extra:
            problems.append(f"{where}: unknown fields {sorted(extra)}")
        for key in ("id", "article", "addressee", "action", "quote"):
            if not isinstance(norm.get(key), str) or not norm.get(key, "").strip():
                problems.append(f"{where}: {key} must be a non-empty string")
        if norm.get("modality") not in MODALITIES:
            problems.append(f"{where}: modality must be one of {sorted(MODALITIES)}")
        for key in ("conditions", "refs"):
            value = norm.get(key)
            if not isinstance(value, list) or not all(isinstance(v, str) and v.strip() for v in value):
                problems.append(f"{where}: {key} must be a list of non-empty strings")
        values = norm.get("values")
        if not isinstance(values, dict):
            problems.append(f"{where}: values must be an object")
        else:
            for key, value in values.items():
                if not VALUE_KEY.fullmatch(key):
                    problems.append(f"{where}: values key {key!r} must be snake_case")
                if isinstance(value, bool) or not isinstance(value, (int, float, str)):
                    problems.append(f"{where}: values[{key!r}] must be a number or a string")
        article = norm.get("article")
        if not isinstance(article, str):
            continue
        match = ARTICLE.fullmatch(article)
        if not match:
            problems.append(f"{where}: article {article!r} must read 'čl. N', 'čl. N st. P' or 'čl. N st. P tač. T'")
            continue
        name = f"čl. {match['art']}"
        if name not in by_name:
            problems.append(f"{where}: {name} is not an article of {rel}")
            continue
        index, text, failure = None, None, None
        for candidate in same_name[name]:
            text, failure = provision(articles[candidate]["paragraphs"], match)
            if failure is None and not (isinstance(norm.get("quote"), str) and norm["quote"].strip()
                                        and not quote_in(norm["quote"], text)):
                index = candidate
                break
        if index is None:
            index = same_name[name][0]
            text, failure = provision(articles[index]["paragraphs"], match)
        if not lo <= index <= hi:
            problems.append(f"{where}: {name} is outside the range checked")
        if index < last_index:
            problems.append(f"{where}: {name} is out of article order")
        last_index = max(last_index, index)
        covered.add(index)
        if failure:
            problems.append(f"{where}: {failure}")
            continue
        base = article_key(name) + (f"-{match['st']}" if match["st"] else "") + (f"-t{match['t']}" if match["t"] else "")
        norm_id = norm.get("id")
        if isinstance(norm_id, str):
            id_match = re.fullmatch(rf"{re.escape(rel)}#{re.escape(base)}(?:\.(\d+))?", norm_id)
            if not id_match or (id_match[1] is not None and int(id_match[1]) < 2):
                problems.append(f"{where}: id {norm_id!r} must be '{rel}#{base}' (or '.2', '.3', … for further norms)")
            if norm_id in seen:
                problems.append(f"{where}: duplicate id {norm_id}")
            seen.add(norm_id)
        quote = norm.get("quote")
        if isinstance(quote, str) and quote.strip() and not quote_in(quote, text):
            problems.append(f"{where}: quote is not verbatim in {article}: {quote[:70]!r}")
    # Only numbered articles need a norm: entries such as "preambula", "odluka" or "Aneks I" have no norm id form.
    for i, a in enumerate(articles[lo:hi + 1] if not partial else [], lo):
        if a["article"].startswith("čl. ") and i not in covered and a["article"] not in repealed and not REPEALED.match(strip_quotes(norm_ws(" ".join(a["paragraphs"])))):
            problems.append(f"{label}: no norm for {a['article']}")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", type=Path, help="act directories (default: all with norms.jsonl)")
    parser.add_argument("--norms", type=Path, help="norms file to check instead of ACT_DIR/norms.jsonl (one act only)")
    parser.add_argument("--range", nargs=2, metavar=("FIRST", "LAST"), help="articles the norms file must cover")
    args = parser.parse_args()
    if args.norms or args.range:
        if len(args.acts) != 1:
            parser.error("--norms and --range take exactly one ACT_DIR")
    acts = args.acts or sorted(p.parent for p in CORPUS.glob("*/*/norms.jsonl"))
    problems: list[str] = []
    for act in acts:
        norms = args.norms or act / "norms.jsonl"
        if not norms.exists():
            problems.append(f"{act}: no norms.jsonl")
            continue
        first, last = args.range or (None, None)
        problems += check(act, norms, first, last)
    for problem in problems:
        print(problem)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
