#!/usr/bin/env python3
"""Check the structured validity dates in meta.json (MH-358; corpus/README.md "Validity dates").

`validity` keeps apart, as `BihLaw/Temporal.lean` does, when an act entered into force (`in_force`), when it is
applied from (`applies_from`) and when it ends (`ends`); `published` is the act's top-level `published` record (the
gazette's act list). `provisions` gives the dates of provisions that differ from the act's: the wording an amending
act put in, or an article with its own date of application. A date is either known, with its evidence, or unknown
with the reason; never guessed.

Checked for every meta.json that has `validity`, and for the acts in REQUIRED that it is there:
- each known date is a real calendar day; evidence `text` quotes `words` that occur in the named article (of the act's
  articles.jsonl, or of an amending act's final article in amending_acts.jsonl); `reckoned` dates follow their rule
  ('osmog dana od dana objavljivanja' is the publication day plus eight, from a `published` date of the gazette's act
  list; 'from_in_force' repeats the entry into force where the act names no other day of application);
- published <= in force, applies_from < ends (known dates only);
- an end set by a later act in corpus/ (`ends.repealed_by`: the act, the repealing article and words, its `published`
  record) is checked in that act: the words occur there, and the end is reckoned from its publication (MH-447);
- each provision names articles that exist.
Application before entry into force (retroactive) is not an error; it is listed for review.
A whole article ('čl. 46') in a group with `by` is warned about (MH-382) when that amending act's edits in
scripts/corpus/amendments/<jurisdiction>-<slug>.json all name a paragraph of a many-paragraph article: list the paragraphs
it wrote ('čl. 46 st. 11'), so that the paragraphs it left keep the act's dates.

  validity.py                 check, print the acts with unknown dates and those to review
  validity.py --list          one line per act: published, in force, applied from, ends

Python 3 standard library only.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CORPUS = ROOT / "corpus"
AMENDMENTS = ROOT / "scripts" / "corpus" / "amendments"

# The banking and AML bylaws (MH-118, MH-321 to MH-324, MH-1882, MH-3128,
# MH-3139, MH-3153): they must carry `validity` (MH-358).
REQUIRED = [
    "state/pravilnik-o-provodjenju-zakona-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti",
    "state/uputstvo-o-primjeni-ciljanih-i-proporcionalnih-mjera-prema-rizicnim-neprofitnim-organizacijama-s-ciljem-"
    "sprecavanja-zloupotrebe-neprofitnih-organizacija-za-finansiranje-teroristickih-aktivnosti",
    "fbih/metodologija-agencije-za-bankarstvo-federacije-bosne-i-hercegovine-za-odredjivanje-minimalnog-"
    "zahtjeva-za-kapitalom-i-prihvatljivim-obavezama-banke",
    "fbih/uredba-o-kriterijima-i-nacinu-vodjenja-nadzora-nad-poslovanjem-razvojne-banke-federacije-bosne-i-"
    "hercegovine",
    "fbih/odluka-o-minimalnim-zahtjevima-za-kapitalom-i-prihvatljivim-obavezama-banke",
    "fbih/odluka-o-osnivanju-banke-za-posebne-namjene",
    "fbih/odluka-o-osnivanju-uslovima-i-nacinu-davanja-saglasnosti-drustvu-za-upravljanje-imovinom",
    "fbih/odluka-o-planovima-reorganizacije-poslovanja-banke",
    "fbih/odluka-o-podacima-i-informacijama-koje-se-dostavljaju-agenciji-za-bankarstvo-federacije-bosne-i-"
    "hercegovine-za-potrebe-izrade-i-azuriranja-plana-restrukturiranja-banke-i-bankarske-grupe",
    "fbih/odluka-o-postupku-i-nacinu-vrsenja-otpisa-ili-konverzije-instrumenata-kapitala-i-obaveza-banke",
    "fbih/odluka-o-procjeni-mogucnosti-restrukturiranja-banke-i-bankarske-grupe",
    "fbih/odluka-o-prodaji-dionica-imovine-prava-i-obaveza-banke-u-restrukturiranju",
    "fbih/odluka-o-uslovima-i-nacinu-provodjenja-nadzora-i-nalaganja-mjera-u-cilju-izvrsavanja-ovlastenja-iz-"
    "nadleznosti-restrukturiranja-banaka",
    "fbih/odluka-o-uslovima-i-nacinu-vrsenja-nezavisne-procjene-vrijednosti-imovine-i-obaveza-banke-prije-i-u-"
    "toku-postupka-restrukturiranja-banke",
    "fbih/odluka-o-vrsti-ugovora-i-finansijskih-instrumenata-na-koje-se-primjenjuju-zastitne-mjere-za-druge-"
    "ugovorne-strane",
    "fbih/odluka-o-izracunavanju-kapitala-banke",
    "fbih/odluka-o-izvjestajima-koje-banka-dostavlja-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine-u-nadzorne-i-"
    "statisticke-svrhe",
    "fbih/odluka-o-sistemu-internog-upravljanja-u-banci",
    "fbih/odluka-o-superviziji-banaka-i-postupcima-agencije-za-bankarstvo-federacije-bosne-i-hercegovine",
    "fbih/odluka-o-upravljanju-kreditnim-rizikom-i-utvrdjivanju-ocekivanih-kreditnih-gubitaka",
    "fbih/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti",
    "fbih/odluka-o-uslovima-i-ogranicenjima-u-obavljanju-poslova-s-licima-u-posebnom-odnosu-s-bankom-i-obavezi-banke-"
    "o-obavjestavanju-agencije-za-bankarstvo-federacije-bosne-i-hercegovine",
    "fbih/odluka-o-uslovima-i-postupku-za-izdavanje-i-odbijanje-izdavanja-saglasnosti-za-izbor-odnosno-imenovanje-"
    "clanova-nadzornog-odbora-i-uprave-banke-i-ukidanje-izdatih-saglasnosti",
    "fbih/odluka-o-uslovima-i-postupku-za-izdavanje-odbijanje-izdavanja-i-ukidanje-dozvole-za-rad-banke",
    "fbih/odluka-o-velikim-izlozenostima",
    "fbih/odluka-o-upravljanju-rizikom-likvidnosti-banke",
    "fbih/odluka-o-upravljanju-kamatnim-rizikom-u-bankarskoj-knjizi",
    "fbih/odluka-o-upravljanju-deviznim-rizikom-banke",
    "fbih/odluka-o-internom-procesu-procjene-adekvatnosti-kapitala-i-internom-procesu-procjene-adekvatnos"
    "ti-likvidnosti-u-banci",
    "fbih/odluka-o-postupku-supervizorskog-pregleda-i-procjene-banke",
    "fbih/odluka-o-utvrdjivanju-dodatnih-kapitalnih-zahtjeva-i-mjera-za-ogranicavanje-sistemskih-rizika",
    "fbih/odluka-o-nacinu-utvrdjivanja-sistemski-znacajne-banke-i-zastitnog-sloja-kapitala-za-sistemski-z"
    "nacajnu-banku",
    "fbih/odluka-o-zahtjevima-za-konsolidovanu-bankarsku-grupu",
    # MH-3131
    "fbih/odluka-o-planovima-oporavka-banke-i-bankarske-grupe",
    "fbih/odluka-o-eksternoj-reviziji-i-sadrzaju-revizije-u-banci",
    "fbih/odluka-o-objavljivanju-podataka-i-informacija-banke",
    "fbih/odluka-o-upravljanju-eksternalizacijom-u-banci",
    "fbih/odluka-o-upravljanju-informaciono-komunikacionim-sistemom-i-ikt-rizikom-u-banci",
    "fbih/odluka-o-privremenim-mjerama-za-ogranicavanje-izlozenosti-banke",
    "fbih/odluka-o-privremenim-mjerama-za-ublazavanje-rizika-rasta-kamatnih-stopa",
    "rs/odluka-o-izracunavanju-kapitala-banaka",
    "rs/odluka-o-nacinu-provodjenja-nadzora-banaka-i-preduzimanju-mjera-nadzora",
    "rs/odluka-o-poslovanju-banaka-sa-licima-u-posebnom-odnosu-sa-bankom",
    "rs/odluka-o-sistemu-upravljanja-u-banci",
    "rs/odluka-o-upravljanju-kreditnim-rizikom-i-utvrdjivanju-ocekivanih-kreditnih-gubitaka",
    "rs/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti",
    "rs/odluka-o-uslovima-i-postupku-izdavanja-dozvola-odobrenja-i-saglasnosti-bankama-koje-obavljaju-djelatnost-u-"
    "republici-srpskoj",
    "rs/odluka-o-velikim-izlozenostima",
]

EVIDENCE = {"text", "gazette", "reckoned"}
RULES = {"published_plus_8", "from_in_force"}
# 'osmog dana od (dana) objavljivanja / objave', Latin or Cyrillic; also 'osmog dana nakon objavljivanja' (state
# Zakon o ministarstvima 26/04, 42/04, MH-479), the same day.
# The FBiH texts type 'lj' with the Cyrillic 'ј' in some words ('objavlјivanja'), kept as printed.
EIGHTH_DAY = re.compile(r"osmog dana (od (dana )?|nakon )(objavl[jј]ivanja|objave)|осмог дана од (дана )?(објављивања|објаве)")
# Cyrillic text layers that write some letters with their Latin twins ('Oвaj прaвилник ступa нa снaгу oсмoг дaнa', RS
# rulebook on election to academic titles 69/23 čl. 41, MH-484) are matched again with those letters folded.
LATIN_TWINS = str.maketrans("aejopcxyAEJOPCXY", "аејорсхуАЕЈОРСХУ")
ISO = re.compile(r"^\d{4}-\d{2}-\d{2}$")
WHOLE_ARTICLE = re.compile(r"^čl\. [0-9]+[a-zа-ш]?$")
# Edits that write a whole article (amend.py): a provisions group may list the article itself.
WHOLE_EDITS = {"replace_article", "insert_article"}


def squeeze(text: str) -> str:
    return " ".join(text.split())


def day(value) -> dt.date | None:
    if not isinstance(value, str) or not ISO.match(value):
        return None
    try:
        return dt.date.fromisoformat(value)
    except ValueError:
        return None


def read_jsonl(path: Path) -> list[dict]:
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text(encoding="utf8").splitlines() if line.strip()]


class Act:
    """An act directory: its meta.json, its articles and the final articles of its amending acts."""

    def __init__(self, folder: Path):
        self.folder = folder
        self.name = str(folder.relative_to(CORPUS)) if folder.is_relative_to(CORPUS) else folder.name
        self.meta = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        self.articles = read_jsonl(folder / "articles.jsonl")
        self.amending = read_jsonl(folder / "amending_acts.jsonl")
        edits = AMENDMENTS / (self.name.replace("/", "-", 1) + ".json")
        self.edits = json.loads(edits.read_text(encoding="utf8")) if edits.exists() else []

    def article_text(self, article: str, act: str | None = None) -> str | None:
        """The squeezed text of an article: of this act, or of the amending act `act` (amending_acts.jsonl)."""
        rows = [a for a in self.amending if a.get("act") == act] if act else self.articles
        hits = [a for a in rows if a.get("article") == article]
        if not hits:
            return None
        return squeeze(" ".join(" ".join([a.get("heading", "")] + a.get("paragraphs", [])) for a in hits))

    def has_provision(self, provision: str) -> bool:
        """'čl. 38', 'čl. 2 st. 1 tač. 2', 'Prilog 1': the article (or entry) part must exist."""
        m = re.match(r"^(čl\. [0-9]+[a-zа-ш]?|[A-Za-z]+ [0-9IVX]+)", provision)
        return bool(m) and any(a.get("article") == m.group(1) for a in self.articles)

    def partly_amended(self, article: str, by: str) -> bool:
        """True when the amending act `by` ('70/26') edited only some paragraphs of a many-paragraph article: each of
        its edits of the article names a paragraph and none writes the whole article (MH-382)."""
        mine = [e for e in self.edits if str(e.get("by", "")).split(" ")[0] == by
                and (e.get("article") if isinstance(e.get("article"), str) else (e.get("article") or {}).get("article"))
                == article]
        paragraphs = [a for a in self.articles if a.get("article") == article]
        if not mine or len(paragraphs) != 1 or len(paragraphs[0].get("paragraphs", [])) < 2:
            return False
        return all(e.get("op") not in WHOLE_EDITS and ("paragraph" in e or "after" in e) for e in mine)


def check_bound(act: Act, where: str, bound, published: dt.date | None, in_force: dt.date | None,
                amending: str | None, problems: list[str]) -> dt.date | None:
    """Checks one date record; returns its day when known."""
    if not isinstance(bound, dict):
        problems.append(f"{where}: not an object")
        return None
    if "unknown" in bound:
        if not isinstance(bound["unknown"], str) or not bound["unknown"].strip():
            problems.append(f"{where}: 'unknown' must say why")
        if not isinstance(bound.get("decided_by"), str) or not bound["decided_by"].strip():
            problems.append(f"{where}: an unknown date needs 'decided_by' (where it would be found)")
        if "date" in bound:
            problems.append(f"{where}: both 'unknown' and 'date'")
        return None
    date = day(bound.get("date"))
    if date is None:
        problems.append(f"{where}: date {bound.get('date')!r} is not a calendar day YYYY-MM-DD")
        return None
    evidence = bound.get("evidence")
    if evidence not in EVIDENCE:
        problems.append(f"{where}: evidence {evidence!r} is not one of {sorted(EVIDENCE)}")
        return date
    if evidence in ("text", "reckoned"):
        article, words = bound.get("article"), bound.get("words")
        if not isinstance(article, str) or not isinstance(words, str) or not words.strip():
            problems.append(f"{where}: evidence {evidence} needs 'article' and 'words'")
        else:
            text = act.article_text(article, amending)
            if text is None:
                problems.append(f"{where}: no article {article!r} in "
                                + (f"amending_acts.jsonl ({amending})" if amending else "articles.jsonl"))
            elif squeeze(words) not in text:
                problems.append(f"{where}: words not in {article}" + (f" of {amending}" if amending else "")
                                + f": {words[:80]!r}")
    if evidence == "reckoned":
        rule = bound.get("rule")
        if rule not in RULES:
            problems.append(f"{where}: rule {rule!r} is not one of {sorted(RULES)}")
        elif rule == "published_plus_8":
            if published is None:
                problems.append(f"{where}: reckoned from the publication day, but no published date is known")
            elif date != published + dt.timedelta(days=8):
                problems.append(f"{where}: {date} is not the publication day {published} plus eight")
            words = bound.get("words", "")
            if not (EIGHTH_DAY.search(words) or EIGHTH_DAY.search(words.translate(LATIN_TWINS))):
                problems.append(f"{where}: rule published_plus_8 but the words do not say 'osmog dana od … objavljivanja'")
        elif rule == "from_in_force":
            if in_force is None or date != in_force:
                problems.append(f"{where}: from_in_force but {date} is not the entry into force {in_force}")
    if evidence == "gazette" and not bound.get("source"):
        problems.append(f"{where}: evidence gazette needs 'source' (the act list read)")
    return date


def check_repealed_by(act: Act, where: str, ends: dict, problems: list[str]) -> dt.date | None:
    """An end set by a later act in corpus/ (MH-447): `repealed_by` names it ("act": "<jurisdiction>/<slug>"), the
    article and words that repeal this act, and the later act's `published` record; the end's own `article` and
    `words` (its day, reckoned or quoted) are read in that act, and 'published_plus_8' counts from its publication."""
    rb = ends["repealed_by"]
    if not isinstance(rb, dict) or not all(isinstance(rb.get(k), str) and rb[k].strip()
                                           for k in ("act", "article", "words")):
        problems.append(f"{where}: repealed_by needs 'act', 'article' and 'words'")
        return None
    folder = act.folder.parents[1] / rb["act"]
    if not (folder / "meta.json").exists() or not (folder / "articles.jsonl").exists():
        problems.append(f"{where}: repealed_by act {rb['act']!r} is not in corpus/")
        return None
    later = Act(folder)
    text = later.article_text(rb["article"])
    if text is None:
        problems.append(f"{where}: repealed_by: no article {rb['article']!r} in {rb['act']}")
    elif squeeze(rb["words"]) not in text:
        problems.append(f"{where}: repealed_by: words not in {rb['article']} of {rb['act']}: {rb['words'][:80]!r}")
    if not isinstance(rb.get("published"), dict):
        problems.append(f"{where}: repealed_by needs the later act's 'published' record")
        return None
    later_published = check_published(f"{where}: repealed_by.published", rb["published"], problems)
    bound = {k: v for k, v in ends.items() if k != "repealed_by"}
    if bound.get("rule") == "from_in_force":
        problems.append(f"{where}: an end set by a later act is its text or reckoned from its publication")
        return None
    return check_bound(later, f"{where} (in {rb['act']})", bound, later_published, None, None, problems)


def check_published(where: str, record, problems: list[str]) -> dt.date | None:
    if record is None:
        return None
    if not isinstance(record, dict):
        problems.append(f"{where}: not an object")
        return None
    if "unknown" in record:
        if not record.get("decided_by"):
            problems.append(f"{where}: an unknown date needs 'decided_by'")
        return None
    date = day(record.get("date"))
    if date is None:
        problems.append(f"{where}: date {record.get('date')!r} is not a calendar day YYYY-MM-DD")
    if not record.get("issue") or not record.get("source"):
        problems.append(f"{where}: needs 'issue' and 'source' (the gazette's act list)")
    return date


def check_window(where: str, published, in_force, applies_from, ends, problems: list[str], review: list[str]):
    if published and in_force and not published <= in_force:
        problems.append(f"{where}: in force {in_force} before published {published}")
    if applies_from and ends and not applies_from < ends:
        problems.append(f"{where}: applied from {applies_from}, not before its end {ends}")
    if applies_from and in_force and applies_from < in_force:
        review.append(f"{where}: applied from {applies_from}, before its entry into force {in_force} (retroactive)")


def check_act(act: Act, warnings: list[str] | None = None) -> tuple[list[str], list[str], list[str]]:
    """Returns (problems, unknown dates, retroactive applications to review); appends whole articles an amending act
    changed only in part to `warnings`."""
    problems, unknown, review = [], [], []
    warnings = [] if warnings is None else warnings
    v = act.meta.get("validity")
    name = act.name
    if not isinstance(v, dict):
        return [f"{name}: no validity object"], unknown, review
    for key in ("in_force", "applies_from", "ends"):
        if key not in v:
            problems.append(f"{name}: validity.{key} missing")
    extra = set(v) - {"in_force", "applies_from", "ends", "provisions", "issue", "note", "enacted_by"}
    if extra:
        problems.append(f"{name}: unknown validity keys {sorted(extra)}")
    # A consolidated text that keeps no final article of its own (USK spatial planning 8/25, MH-598): the act's
    # dates are read in the final article of its first publication, an entry of amending_acts.jsonl.
    enacted_by = v.get("enacted_by")
    if enacted_by is not None and not any(a.get("act") == enacted_by for a in act.amending):
        problems.append(f"{name}: enacted_by {enacted_by!r} has no entry in amending_acts.jsonl")
    published = check_published(f"{name}: published", act.meta.get("published"), problems)
    if published is None:
        unknown.append(f"{name}: published (no record from the gazette's act list)")
    elif enacted_by is not None and act.meta.get("published", {}).get("issue") != enacted_by:
        problems.append(f"{name}: enacted_by {enacted_by!r} is not the published issue")
    in_force = check_bound(act, f"{name}: in_force", v.get("in_force", {}), published, None, enacted_by, problems)
    applies = check_bound(act, f"{name}: applies_from", v.get("applies_from", {}), published, in_force, enacted_by,
                          problems)
    for key, date in (("in_force", in_force), ("applies_from", applies)):
        if date is None and isinstance(v.get(key), dict) and "unknown" in v[key]:
            unknown.append(f"{name}: {key}: {v[key]['unknown']}")
    ends = v.get("ends", {})
    end = None
    if isinstance(ends, dict) and "unrepealed" in ends:
        if not isinstance(ends["unrepealed"], str) or not ends["unrepealed"].strip():
            problems.append(f"{name}: ends.unrepealed must say which act lists were read, and when")
    elif isinstance(ends, dict) and "repealed_by" in ends:
        end = check_repealed_by(act, f"{name}: ends", ends, problems)
    else:
        end = check_bound(act, f"{name}: ends", ends, published, in_force, None, problems)
        if end is None and isinstance(ends, dict) and "unknown" in ends:
            unknown.append(f"{name}: ends: {ends['unknown']}")
    check_window(name, published, in_force, applies, end, problems, review)
    for i, p in enumerate(v.get("provisions", [])):
        where = f"{name}: provisions[{i}]"
        if not isinstance(p, dict) or not p.get("provisions"):
            problems.append(f"{where}: needs a non-empty 'provisions' list")
            continue
        for provision in p["provisions"]:
            if not act.has_provision(provision):
                problems.append(f"{where}: no article for {provision!r} in articles.jsonl")
        by = p.get("by")
        for provision in p["provisions"]:
            if by and WHOLE_ARTICLE.match(provision) and act.partly_amended(provision, by):
                warnings.append(f"{where}: {by} edited only some paragraphs of {provision}; list them ('{provision} st. N')")
        if by is not None and not any(a.get("act") == by for a in act.amending):
            problems.append(f"{where}: amending act {by!r} has no entry in amending_acts.jsonl")
        p_published = check_published(f"{where}.published", p.get("published"), problems) if by else published
        if by and p_published is None:
            unknown.append(f"{where} ({by}): published: "
                           + (p.get("published", {}).get("unknown", "no record") if isinstance(p.get("published"), dict)
                              else "no record"))
        p_in_force = in_force
        if "in_force" in p:
            p_in_force = check_bound(act, f"{where}.in_force", p["in_force"], p_published, None, by, problems)
            if p_in_force is None and "unknown" in p["in_force"]:
                unknown.append(f"{where} ({by or 'own date'}): in_force: {p['in_force']['unknown']}")
        elif by:
            problems.append(f"{where}: an amending act's provisions need 'in_force'")
        if "applies_from" not in p:
            problems.append(f"{where}: applies_from missing")
            continue
        p_applies = check_bound(act, f"{where}.applies_from", p["applies_from"], p_published, p_in_force, by, problems)
        if p_applies is None and "unknown" in p["applies_from"]:
            unknown.append(f"{where} ({by or 'own date'}): applies_from: {p['applies_from']['unknown']}")
        check_window(f"{where} ({by or 'own date'})", p_published, p_in_force, p_applies, end, problems, review)
    return problems, unknown, review


def acts(paths: list[str]) -> list[Path]:
    if paths:
        return [Path(p).resolve() for p in paths]
    return sorted(p.parent for p in CORPUS.glob("*/*/meta.json"))


def run(folders: list[Path], required: list[str],
        warnings: list[str] | None = None) -> tuple[list[str], list[str], list[str], int]:
    problems, unknown, review, checked = [], [], [], 0
    for folder in folders:
        act = Act(folder)
        if act.name in required and "validity" not in act.meta:
            problems.append(f"{act.name}: no validity (required, MH-358)")
            continue
        if "validity" not in act.meta:
            continue
        checked += 1
        p, u, r = check_act(act, warnings)
        problems += p
        unknown += u
        review += r
    return problems, unknown, review, checked


def show(bound) -> str:
    if not isinstance(bound, dict):
        return "?"
    if "unrepealed" in bound:
        return "unrepealed"
    return bound.get("date", "unknown")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", help="act directories (default: every act in corpus/)")
    parser.add_argument("--list", action="store_true", help="print the dates of every act with validity")
    args = parser.parse_args()
    folders = acts(args.acts)
    if args.list:
        for folder in folders:
            act = Act(folder)
            v = act.meta.get("validity")
            if v:
                print(f"{act.name}: published {act.meta.get('published', {}).get('date', 'unknown')}, in force "
                      f"{show(v.get('in_force'))}, applied from {show(v.get('applies_from'))}, ends {show(v.get('ends'))}"
                      + (f", {len(v.get('provisions', []))} provision group(s) with own dates" if v.get("provisions")
                         else ""))
        return 0
    warnings: list[str] = []
    problems, unknown, review, checked = run(folders, [] if args.acts else REQUIRED, warnings)
    for line in warnings:
        print(f"warning: {line}")
    for line in unknown:
        print(f"unknown: {line}")
    for line in review:
        print(f"review: {line}")
    for line in problems:
        print(f"ERROR {line}")
    print(f"{checked} acts with validity checked: {len(problems)} problem(s), {len(unknown)} unknown date(s), "
          f"{len(review)} to review, {len(warnings)} warning(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
