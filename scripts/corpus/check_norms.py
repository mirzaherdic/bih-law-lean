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
- norms follow the act's article order;
- an annex entry printed after the articles ("Prilog 1") is cited by its name; where it is a table (rows of cells
  joined by " | ", corpus/README.md "Annexes printed as tables", MH-462) also by row, `Prilog 1 tač. 5.2.3` (row
  "3." under the group title "5.2."; `@2` for a row number printed again under the same title), or by note,
  `Prilog 1 napomena 1.1.2` (a paragraph printed over the table's width after the rows of 1.1.2); ids
  `#prilog-1`, `#prilog-1-t5.2.3`, `#prilog-1-n1.1.2`; a note under no numbered title is `Prilog napomena`, the next
  `Prilog napomena@2`, ids `#prilog-n`, `#prilog-n@2` (MH-1571); an examination programme without a number is `Program`, `#program` (MH-1093);
  the criteria annexed to a collective agreement are `Kriteriji`, `#kriteriji` (MH-1825), or `Kriterijumi`, `#kriterijumi` (MH-2225); the appendix of a treaty is
  `Dodatak`, `#dodatak` (MH-1970); the method annexed to a decision is `Metodologija`, `#metodologija` (MH-3135); the instructions for filling in a form are `Uputa`, `#uputa` (MH-3177); the instruction on keeping a register is `Naputak`, `#naputak` (MH-3520); a form annexed as 'Aneks I' is `Aneks I`, `#aneks-I` (MH-2228);
  an amendment to a constitution kept as an entry is `Amandman CX`, `#amandman-CX`, and the operative text of a decision without articles
  `odluka`, `#odluka` (MH-2327);
  a printed form of a rulebook is `Obrazac broj 3`, `#obrazac-broj-3` (MH-1739), or `Obrazac 1`, `#obrazac-1` (MH-1791), `Obrazac 5a`, `#obrazac-5a` (MH-2945), or `Obrazac N/E 1`, `#obrazac-N-E-1` (MH-3178), or `Obrazac ZOPP-I`, `#obrazac-ZOPP-I` (MH-2884), or `Obrazac UVUR-1`, `#obrazac-UVUR-1` (MH-3508), or `Obrazac R-SO`, `#obrazac-R-SO` (MH-3482), or `Obrazac OO1`, `#obrazac-OO1` (MH-3491; not `Obrazac OO-1`, `#obrazac-OO-1`), or `Obrazac`, `#obrazac`, the only form of an act (MH-2923);
  a form without a mark is named by its title, `Prijava i zapisnik o polaganju završnog ispita`, `#prijava-i-zapisnik-o-polaganju-zavrsnog-ispita` (MH-3491). A table annex any norm cites needs a norm on each
  row and note, in the annex's order.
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
# digraphs and letters with diacritics included ("čl. 30ž", "čl. 30lj", "čl. 30nj": RS Zakon o koncesijama, MH-112),
# and doubled letters ("čl. 19ee", "čl. 19gg": HNK Zakon o unutrašnjim poslovima, MH-206).
ARTICLE = re.compile(r"čl\. (?P<art>\d+(?:\.\d+)?(?:dž|lj|nj|(?P<dbl>[a-z])(?P=dbl)|[a-zčćđšž])?|[IVX]+(?:\.[A-Z])?(?:\.\d+[a-z]?)?)"
                     r"(?: st\. (?P<st>\d+))?(?: tač\. (?P<t>\d+|[a-z]))?")
# Annex entries after the articles (MH-462): "Prilog 1", "Prilog 1 tač. 5.2.3", "Prilog 1 napomena 1.1.2"; an annex the act
# calls a list: "Lista A" (diplomatic passports, MH-1024), "Lista" (state-capital companies, MH-80); the only annex, without a number: "Prilog", "Prilog tač. 1.3.1"
# (its printed point: Kanton Sarajevo accessibility decree 5/00, MH-1211); an amendment to a constitution kept as an entry, "Amandman CX", and the
# operative text of the decision that enacts it, "odluka" (MH-2327); a printed form of a rulebook: "Obrazac broj 3" (MH-1739), "Obrazac 1" (MH-1791), "Obrazac ZOPP-I" (MH-2884), "Obrazac UVUR-1" (MH-3508), "Obrazac R-SO" (MH-3482), "Obrazac 5a" (MH-2945), "Obrazac N/E 1" (MH-3178), "Obrazac OOI1" (MH-3491); forms without a mark
# named by their title: "Registar polaznika obrazovanja odraslih", "Prijava i zapisnik o polaganju ispita" and five more (adult education records of Kanton Sarajevo, MH-3491);
# chapter 4 of part I of an annex: "Prilog I.4" (school standards of Kanton Sarajevo, MH-3179); principle 7 of annex 1: "Prilog 1.7" (oversight of payment systems, MH-3411).
ANNEX = re.compile(r"(?P<name>(?:Prilog|Privitak|Aneks)(?: (?:\d+|[IVX]+)(?:\.\d+)?)?|Lista(?: [A-Z])?|Tabela [IVX]+(?:\.\d+)?|Program|Metodologija|Uputa|Naputak|Kriterij(?:i|umi)|Dodatak|Obrazac(?:(?: broj)? \d+[a-z]?| N/E \d+| [A-Z]+(?:-(?:[IVX]+|\d+|SO)|\d+)?)?|Registar polaznika (?:osnovnog )?obrazovanja odraslih|Dnevnik rada obrazovanja odraslih|Prijava za upis u program obrazovanja odraslih|Prijava i zapisnik o polaganju (?:(?:završnog|maturskog) )?ispita|Amandman [IVXLC]+|odluka)(?: (?P<kind>tač\.(?= )|napomena)(?: (?P<key>\d+(?:\.\d+)*(?:@\d+)?)|(?<=napomena)(?P<again>@\d+)?))?")
ANNEX_ROW = re.compile(r"(\d+)\.")                                     # first cell of a table row: "3."
ANNEX_TITLE = re.compile(r"(\d+(?:\.\d+)*)\.?\s*[^\W\d_]")             # "5.2. Ортодонски апарат", "1.4.1 Орт…", "1.3.2.1.1.Орт…"
ANNEX_POINT = re.compile(r"(\d+(?:\.\d+)+)\.?\s")                      # a point of an annex printed as text: "1.3.1. Rampom …"
VALUE_KEY = re.compile(r"[a-z][a-z0-9_]*")
# "Briše se." (a deleted article or paragraph kept in an official consolidated text: USK Zakon o prostornom uređenju
# i građenju 8/25 čl. 71a st. (2), čl. 112; MH-154), "Član brisan …" (Brčko, MH-79) and "Član 24 brisan Zakonom o izmjenama …" (Brčko ZZO 19/20, MH-125); "(брисано)" in an
# act kept in Cyrillic (RS Zakon o održavanju premjera i katastra zemljišta, MH-409); the source's marker naming the amendment, "(brisan Amandmanom C)" (RS Constitution, MH-2328)
REPEALED = re.compile(r"^(\(?(brisan[oa]?|брисан[оа]?|briše se|ne primjenjuje se|prestao da važi|prestaje da važi)\)?\.?|(član|članak|члан) (\d+[a-zčćđšž]? )?(brisan|брисан)\b.*|\(brisan[oa]? [^()]*\))$", re.I)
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
    if all(any(re.match(rf"{n} [^\W\d_]", p) for p in paragraphs) for n in (1, 2)):   # "1 predvide …", "2 smatra …" under a lead-in (Evropska socijalna povelja, MH-1970)
        for i, p in enumerate(paragraphs):
            if re.match(rf"{st} [^\W\d_]", p):
                return i
        return None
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
    (CBBiH čl. 2 st. 3 "g.", FBiH Constitution čl. V.11 "2.", MH-371). An item "T)" on a line after the first wins
    over the text's own first label, and so does an item "(T)": a paragraph printed "3)" may list items "1)" to "10)"
    (FBiH Zakon o inspekcijama čl. 90 st. 3, MH-540) or "(1)" to "(17)" (čl. 62 st. 1); the first line is the item only
    where no later line has the label (RS acts whose entries are items)."""
    nxt = r"[a-z]{1,4}" if t.isalpha() else r"\d+"
    match = re.search(rf"\n{t}\)(.*?)(?=\n{nxt}\)|\Z)", text, re.S)
    if not match:
        match = re.search(rf"\n\({t}\)(.*?)(?=\n\(\d+\)|\Z)", text, re.S)
    if not match:
        match = re.search(rf"^{t}\)(.*?)(?=\n{nxt}\)|\Z)", text, re.S)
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


def annex_units(paragraphs: list[str]) -> list[tuple[str, int]] | None:
    """The rows and notes of an annex printed as a table (paragraphs of cells joined by " | "), as (key, paragraph
    index) in order: "tač. G.R" for row "R." under the last title "G." (rows before any title "tač. R"), "napomena G"
    for another paragraph printed over the table's width; a key printed again gets "@2", "@3", … . Header rows
    (whose first cell is not a row number) and titles are no units. None if the annex is no table, or if none of its
    paragraphs is a numbered row: text with tables inside its paragraphs is cited by the annex's name (MH-1091)."""
    if not any(" | " in p and ANNEX_ROW.fullmatch(p.split(" | ", 1)[0].strip()) for p in paragraphs):
        return None
    units, seen, group = [], {}, None
    for i, p in enumerate(paragraphs):
        if " | " in p:
            m = ANNEX_ROW.fullmatch(p.split(" | ", 1)[0].strip())
            if not m:
                continue
            key = f"tač. {group}.{m[1]}" if group else f"tač. {m[1]}"
        elif m := ANNEX_TITLE.match(p):
            group = m[1]
            continue
        else:
            key = f"napomena {group}" if group else "napomena"
        seen[key] = seen.get(key, 0) + 1
        units.append((key if seen[key] == 1 else f"{key}@{seen[key]}", i))
    return units


def annex_points(paragraphs: list[str]) -> list[tuple[str, int]]:
    """The numbered points ("1.3.1. …") of an annex printed as text, as (key, paragraph index) in order (MH-1211). The
    titles over them ("1. …") are no points."""
    return [(f"tač. {m[1]}", i) for i, p in enumerate(paragraphs) if (m := ANNEX_POINT.match(p))]


def annex_provision(paragraphs: list[str], match: re.Match) -> tuple[str | None, int, str | None]:
    """The text an annex reference names (the whole entry, a row, a note or a numbered point), its position among the annex's units
    (-1 for the whole entry), or a reason it has none."""
    if not match["kind"]:
        return "\n".join(paragraphs), -1, None
    units = annex_units(paragraphs)
    if units is None:
        units = annex_points(paragraphs)
    if not units:
        return None, -1, f"{match['name']} is no table and has no numbered points: cite it by its name alone"
    key = match["kind"] + (f" {match['key']}" if match["key"] else match["again"] or "")
    for pos, (k, i) in enumerate(units):
        if k == key:
            return paragraphs[i], pos, None
    return None, -1, f"{match['name']} has no {key}"


def annex_id(match: re.Match, points: bool = False) -> str:
    """The id of an annex reference; the numbers of a point are joined by "-" ("prilog-t1-3-1"), so that the second norm
    of point 1.3 ("prilog-t1-3.2") is not read as point 1.3.2."""
    kind, _, name = match["name"].replace("Obrazac broj", "Obrazac-broj").partition(" ")   # "#obrazac-broj-3" (MH-1739)
    base = f"{kind.lower()}-{re.sub('[./ ]', '-', name)}" if name else kind.lower()   # "#tabela-I-1" (MH-3087), "#obrazac-N-E-1" (MH-3178)
    base = base.translate(str.maketrans("čćšž", "ccsz"))   # a form named by its title: "…-zavrsnog-ispita" (MH-3491)
    if match["kind"]:
        key = match["key"] or match["again"] or ""   # "Prilog napomena@2": a note under no numbered title (MH-1571)
        base += ("-t" if match["kind"] == "tač." else "-n") + (key.replace(".", "-") if points else key)
    return base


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
    annex_covered: dict[int, set[int]] = {}   # annex entry position -> positions of its units that have a norm
    seen: set[str] = set()
    last_index = -1
    last_unit = -1   # within an annex entry, the last unit cited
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
        annex = ANNEX.fullmatch(article)
        if annex:
            if annex["name"] not in by_name:
                problems.append(f"{where}: {annex['name']} is not an entry of {rel}")
                continue
            index = order[annex["name"]]
            text, pos, failure = annex_provision(articles[index]["paragraphs"], annex)
            if not lo <= index <= hi:
                problems.append(f"{where}: {annex['name']} is outside the range checked")
            if index < last_index or index == last_index and 0 <= pos < last_unit:
                problems.append(f"{where}: {article} is out of article order")
            if index != last_index:
                last_unit = -1
            last_index = max(last_index, index)
            last_unit = max(last_unit, pos)
            annex_covered.setdefault(index, set())
            if failure:
                problems.append(f"{where}: {failure}")
                continue
            if pos >= 0:
                annex_covered[index].add(pos)
            check_id_quote(norm, f"{rel}#{annex_id(annex, annex_units(articles[index]['paragraphs']) is None)}", text, article, where, seen, problems)
            continue
        match = ARTICLE.fullmatch(article)
        if not match:
            problems.append(f"{where}: article {article!r} must read 'čl. N', 'čl. N st. P' or 'čl. N st. P tač. T'"
                            " (or name an annex: 'Prilog 1', 'Prilog 1 tač. G.R', 'Prilog 1 napomena G', 'Obrazac broj 1')")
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
        if index != last_index:
            last_unit = -1
        last_index = max(last_index, index)
        covered.add(index)
        if failure:
            problems.append(f"{where}: {failure}")
            continue
        base = article_key(name) + (f"-{match['st']}" if match["st"] else "") + (f"-t{match['t']}" if match["t"] else "")
        check_id_quote(norm, f"{rel}#{base}", text, article, where, seen, problems)
    # Only numbered articles need a norm: entries such as "preambula", "odluka" or "Aneks I" have no norm id form.
    for i, a in enumerate(articles[lo:hi + 1] if not partial else [], lo):
        if a["article"].startswith("čl. ") and i not in covered and a["article"] not in repealed and not REPEALED.match(strip_quotes(norm_ws(" ".join(a["paragraphs"])))):
            problems.append(f"{label}: no norm for {a['article']}")
    # A table annex that norms cite needs a norm on each row and note (MH-462), a text annex whose points norms cite one on
    # each point (MH-1211).
    for index, done in annex_covered.items():
        units = annex_units(articles[index]["paragraphs"]) or (annex_points(articles[index]["paragraphs"]) if done else [])
        for pos, (key, _) in enumerate(units):
            if pos not in done:
                problems.append(f"{label}: no norm for {articles[index]['article']} {key}")
    return problems


def check_id_quote(norm: dict, full: str, text: str, article: str, where: str, seen: set[str], problems: list[str]) -> None:
    """The norm's id is `full` (or `full.2`, `full.3`, …), unique, and its quote is verbatim in `text`."""
    norm_id = norm.get("id")
    if isinstance(norm_id, str):
        id_match = re.fullmatch(rf"{re.escape(full)}(?:\.(\d+))?", norm_id)
        if not id_match or (id_match[1] is not None and int(id_match[1]) < 2):
            problems.append(f"{where}: id {norm_id!r} must be '{full}' (or '.2', '.3', … for further norms)")
        if norm_id in seen:
            problems.append(f"{where}: duplicate id {norm_id}")
        seen.add(norm_id)
    quote = norm.get("quote")
    if isinstance(quote, str) and quote.strip() and not quote_in(quote, text):
        problems.append(f"{where}: quote is not verbatim in {article}: {quote[:70]!r}")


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
