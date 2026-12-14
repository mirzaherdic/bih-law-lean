#!/usr/bin/env python3
"""Mechanical-error linter over corpus/*/*/articles.jsonl (MH-258, MH-259).

  python3 scripts/lint/run.py [--issue MH-123] [--dry-run] [--show unresolved|hits|future|deadlines] [ACT_PATH ...]

Reports cross-references that cannot be right, read from the text alone:

- broken_internal_ref: "člana 312 ovog zakona" where the act has no čl. 312; "stav 4. ovog člana" where the article
  has three paragraphs;
- ref_to_deleted: a reference to an article whose whole text is "(brisano)" / "(brisan …)";
- broken_external_ref: "člana 12. Zakona o …" where that act is in corpus/ (same legal order, title matched
  exactly) and has no čl. 12.

In the same pass, scripts/lint/text.py (MH-259) reports impossible_date, expired_at_publication and repeated_word,
and lists future_break candidates for review (--show future; not recorded).

A reference is only resolved when its chain ends in an anchor: "ovog člana", "ovog zakona" (the noun must name the
act's own kind: zakona, statuta, pravilnika, uredbe, …) or the exact title of another corpus act. Everything else is
counted as unresolved and not reported. Points (tačka) and indents (alineja) are parsed so that chains read
correctly, but only articles and paragraphs are checked.

Writes findings/lint.json (ids kept for entries already there; new ones numbered after the highest) and then
regenerates the Lean certificates with gen_lean.py. With ACT_PATH arguments only those acts are re-linted; the
entries of other acts are kept as they are.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter
from dataclasses import dataclass
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from refs import Parser, act_nouns, latin  # noqa: E402
import text as textchecks  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
LINT = ROOT / "findings" / "lint.json"
AMENDMENTS = ROOT / "scripts" / "corpus" / "amendments"
DELETED = re.compile(r"^\(?\s*(brisan|brisano|брисан|брисано)\b.*\)?\.?$", re.I)


@dataclass
class Article:
    id: str
    paragraphs: list[str]
    count: int           # paragraphs as the act numbers them
    numbered: bool       # every paragraph carries its number, 1..n in order
    deleted: str | None  # the deletion note when the whole text is "(brisano)" / "(brisan …)"


class Act:
    def __init__(self, path: Path):
        self.dir = path.parent
        self.rel = str(self.dir.relative_to(ROOT / "corpus"))
        self.meta = json.loads((self.dir / "meta.json").read_text(encoding="utf8"))
        self.entries = [json.loads(line) for line in path.read_text(encoding="utf8").splitlines() if line.strip()]
        self.articles: dict[str, Article] = {}
        for e in self.entries:
            if not e["article"].startswith("čl. ") or e["article"] in self.articles:
                continue
            self.articles[e["article"]] = article_facts(e)
        self.touched = touched_articles(self.rel)

    @property
    def amended_by_us(self) -> bool:
        return self.touched is not None


def article_facts(e: dict) -> Article:
    paras = e["paragraphs"]
    text = " ".join(paras).strip()
    deleted = text if len(paras) == 1 and DELETED.match(text) else None
    labels = [re.match(r"\((\d+)\)", p) for p in paras]
    if paras and all(labels) and [int(m.group(1)) for m in labels] == list(range(1, len(paras) + 1)):
        return Article(e["article"], paras, len(paras), True, deleted)
    dots = [re.match(r"(\d+)\.\s", p) for p in paras]
    if len(paras) > 1 and all(dots) and [int(m.group(1)) for m in dots] == list(range(1, len(paras) + 1)):
        return Article(e["article"], paras, len(paras), True, deleted)
    # Not numbered (or not all): take the largest count any reading of the printed text gives, so that only a
    # reference beyond every reading is reported: entries, "(N)" labels, lines that are not list items, and
    # top-level items printed "N)" or "N." (some acts number paragraphs so, e.g. FBiH Constitution čl. V.7a).
    lines = [ln for p in paras for ln in p.split("\n") if ln.strip()]
    plain = [ln for ln in lines if not re.match(r"\s*(\(?\d+[).]|\(?[a-zčćžšđ]\)|[-–•]|\d+\.)", ln)]
    nums = [int(m.group(1)) for m in labels if m]
    items = [int(m.group(1)) for ln in lines if (m := re.match(r"\s*\(?(\d+)[).]\s", ln))]
    run = 0
    for n in items:  # only a run 1, 2, 3, … counts (a line may start with a year: "2006. godine")
        if n == run + 1:
            run = n
    nums.append(run)
    count = max([len(paras), len(plain)] + nums)
    if count == 1:
        # one paragraph by every reading (a sentence, perhaps with lettered items): nothing to number
        return Article(e["article"], paras, 1, True, deleted)
    return Article(e["article"], paras, count, False, deleted)


def touched_articles(rel: str) -> set[str] | None:
    """Articles our own consolidation (amend.py) changed, or None when the act has no edit list."""
    path = AMENDMENTS / (rel.replace("/", "-", 1) + ".json")
    if not path.exists():
        return None
    out: set[str] = set()
    for e in json.loads(path.read_text(encoding="utf8")):
        art = e.get("article")
        if isinstance(art, dict):
            out.add(art["article"])
        elif art == "*":
            if re.search(r"\d", json.dumps([e.get("old"), e.get("new")], ensure_ascii=False)):
                out.add("*")
        elif art:
            out.add(art)
    return out


def norm_title(t: str) -> str:
    return re.sub(r"\s+", " ", latin(t).lower()).strip()


GEN = [("zakona o", "zakon o"), ("pravilnika o", "pravilnik o"), ("uredbe o", "uredba o"), ("odluke o", "odluka o"),
       ("statuta", "statut"), ("ustava", "ustav"), ("okvirnog zakona o", "okvirni zakon o"),
       ("izbornog zakona", "izborni zakon")]


class Linter:
    def __init__(self, acts: list[Act]):
        self.acts = acts
        self.by_title: dict[tuple[str, str], list[Act]] = {}
        for a in acts:
            self.by_title.setdefault((a.meta["jurisdiction"], norm_title(a.meta["title"])), []).append(a)
        self.stats: Counter = Counter()
        self.unresolved: list[str] = []
        self.future: list[str] = []
        self.deadline_log: list[str] = []

    def external(self, act: Act, lat: str, end: int) -> tuple[Act, int] | None:
        """The corpus act whose title follows a chain, in the same legal order, matched exactly up to the end of
        a title (a gazette parenthesis, punctuation or end of sentence)."""
        rest = lat[end:]
        m = re.match(r"\s*,?\s*", rest)
        rest_l = rest[m.end():].lower()
        for gen, nom in GEN:
            if not rest_l.startswith(gen):
                continue
            for (jur, title), found in self.by_title.items():
                if jur != act.meta["jurisdiction"] or not title.startswith(nom):
                    continue
                tail = title[len(nom):]
                cand = rest_l[len(gen):len(gen) + len(tail)]
                after = rest_l[len(gen) + len(tail):len(gen) + len(tail) + 3]
                if cand == tail and (after == "" or re.match(r"[\s(\"„“,.;:)]", after)):
                    if after.strip().startswith(("u ", "i ")) or re.match(r"\s+[a-zčćžšđ]", after) and not re.match(r"\s+\(", after):
                        # the title may go on ("Zakona o radu u institucijama …"): only accept a clean end
                        nxt = re.match(r"\s+([a-zčćžšđ]+)", rest_l[len(gen) + len(tail):])
                        if nxt and nxt.group(1) not in ("i", "ili", "kojim", "koji", "koja", "kojom", "a", "te"):
                            continue
                    if len(found) == 1 and found[0] is not act:
                        return found[0], end + m.end() + len(gen) + len(tail)
        return None

    def lint_act(self, act: Act) -> list[dict]:
        nouns = act_nouns(act.meta["title"])
        parser = Parser(list(act.articles), nouns)
        out = []
        for e in act.entries:
            if not e["article"].startswith("čl. "):
                continue
            here = act.articles.get(e["article"])
            if here is None or here.deleted:
                continue
            for para in e["paragraphs"]:
                lat = latin(para)
                for ch in parser.chains(para):
                    self.stats["chains"] += 1
                    out += self.check(act, e["article"], para, lat, ch)
        out += self.text_checks(act, parser)
        return out

    def text_checks(self, act: Act, parser: Parser) -> list[dict]:
        """impossible_date, expired_at_publication, repeated_word (MH-259); future_break listed for review."""
        out = []
        pub = textchecks.publication(act.meta)
        edited = act.touched or set()
        sunset: dict[str, tuple[str, date]] = {}
        for e in act.entries:
            art = e["article"]
            for n, para in enumerate(e["paragraphs"], 1):
                for d in textchecks.dates(para):
                    self.stats["dates"] += 1
                    if not textchecks.exists(d.day, d.month, d.year):
                        out.append(self.date_entry(act, art, para, d))
                for dl in textchecks.deadlines(para):
                    self.stats["deadlines"] += 1
                    quote = textchecks.strip_end(para, dl.start, dl.end)
                    if pub is None:
                        self.stats["unresolved: deadline in an act with no publication date"] += 1
                        self.unresolved.append(f"{act.rel} {art}: deadline, no publication date: {quote!r}")
                        continue
                    self.stats["deadlines dated"] += 1
                    self.deadline_log.append(f"{act.rel} {art}: {quote!r} -> {dl.due} (published {pub[0]} {pub[1]})")
                    if dl.due < pub[1]:
                        out.append(self.deadline_entry(act, art, quote, dl, pub, art in edited or "*" in edited))
                found, skipped = textchecks.repeats(para)
                for why in skipped:
                    self.stats["repetitions left out"] += 1
                    self.unresolved.append(f"{act.rel} {art}: repetition left out: {why}")
                for r in found:
                    out.append(self.repeat_entry(act, art, para, n, r))
                if art.startswith("čl. "):
                    for off, when in textchecks.sunsets(para):
                        ends = [m.end() for m in re.finditer(r"[.;:]\s+(?=[A-ZČĆŽŠĐЀ-Я(])", para[:off])]
                        sentence = para[(ends[-1] if ends else 0):off]
                        for ch in parser.chains(sentence):
                            if ch.anchor == "act":
                                for g in ch.subs:
                                    nums = [x for x in g.get("art").items] if "art" in g else []
                                    if len(nums) == 2 and nums[0].isdigit() and nums[1].isdigit() and \
                                            re.search(r"\d\.?\s*(-|–|do)\s*" + nums[1], sentence):
                                        nums = [str(k) for k in range(int(nums[0]), int(nums[1]) + 1)]
                                    for x in nums:
                                        sunset["čl. " + x] = (art, when)
        for e in act.entries:  # future_break: who cites a provision with a sunset date (review only)
            if not e["article"].startswith("čl. ") or e["article"] in sunset:
                continue
            for para in e["paragraphs"]:
                for ch in parser.chains(para):
                    if ch.anchor != "act" and not (ch.anchor == "paren"):
                        continue
                    for g in ch.subs:
                        for x in (g["art"].items if "art" in g else []):
                            if "čl. " + x in sunset and sunset["čl. " + x][0] != e["article"]:
                                by, when = sunset["čl. " + x]
                                self.stats["future_break candidates (review only, not recorded)"] += 1
                                self.future.append(f"{act.rel} {e['article']} cites čl. {x}, which {by} says stops "
                                                   f"applying on {when}: {para[ch.start:ch.end]!r}")
        return out

    def date_entry(self, act: Act, art: str, para: str, d) -> dict:
        quote = textchecks.strip_end(para, d.start, d.end)
        year = f" {d.year}." if d.year is not None else ""
        if not 1 <= d.month <= 12:
            why = f"there is no month {d.month}"
        elif d.year is None and d.month == 2:
            why = "February never has more than 29 days"
        else:
            why = f"{textchecks.days_in(d.year, d.month)} days in month {d.month}" + (f" of {d.year}" if d.year else "")
        return {"category": "impossible_date", "act": act.rel, "article": art, "quote": quote,
                "target": f"{d.day}. {d.month}.{year}", "date": {"day": d.day, "month": d.month, "year": d.year},
                "evidence": f"{quote!r} reads as day {d.day} of month {d.month}{' of ' + str(d.year) if d.year else ''}; "
                            f"{why}.", "certainty": "certain" if d.form == "named" else "probable"}

    def deadline_entry(self, act: Act, art: str, quote: str, dl, pub, edited: bool) -> dict:
        issue, when, where = pub
        evidence = (f"The deadline is {dl.due.isoformat()} ({dl.reading}); the act was first published in issue {issue} "
                    f"of {when.isoformat()} ({where}), after the deadline.")
        if edited or act.meta.get("consolidated"):
            evidence += (" The provision may come from a later amendment; that issue is later still, so the deadline "
                         "was past then too.")
        return {"category": "expired_at_publication", "act": act.rel, "article": art, "quote": quote,
                "target": f"deadline {dl.due.isoformat()} before publication {when.isoformat()}",
                "deadline": dl.due.isoformat(), "published": {"issue": issue, "date": when.isoformat()},
                "evidence": evidence, "certainty": "certain"}

    def repeat_entry(self, act: Act, art: str, para: str, n: int, r) -> dict:
        quote = f"{r.word} {r.word}"
        where = textchecks.GAZETTE_CHECKED.get((act.rel, art, quote))
        evidence = f"{quote!r} in {art}" + (f" st. {n}" if n > 1 else "") + ", the same word twice in a row."
        evidence += f" Checked: {where}." if where else " Not checked against the gazette page."
        return {"category": "repeated_word", "act": act.rel, "article": art, "quote": quote,
                "target": f"{r.word!r} twice", "word": r.word, "paragraph": n, "offset": r.start,
                "evidence": evidence, "certainty": "certain" if where else "probable"}

    def check(self, act: Act, citing: str, para: str, lat: str, ch) -> list[dict]:
        quote_end = ch.end
        target_act = act
        category = "broken_internal_ref"
        if ch.ambiguous:
            return self.skip(act, citing, para, ch, "ambiguous chain")
        if ch.anchor is None or ch.anchor == "other":
            ext = self.external(act, lat, ch.end) if all("art" in g for g in ch.subs) else None
            if not ext:
                return self.skip(act, citing, para, ch, "no anchor" if ch.anchor is None else "other anchor")
            target_act, quote_end = ext
            category = "broken_external_ref"
            self.stats["external"] += 1
            target_parser = Parser(list(target_act.articles), set())
            if not all(re.fullmatch(target_parser.art_num, x) for g in ch.subs for x in g["art"].items):
                return self.skip(act, citing, para, ch, "numbering style of the other act")
        quote = para[ch.start:quote_end]
        if ch.anchor == "paren":
            quote = para[ch.start - 1:para.index(")", ch.end) + 1]
        hits = []
        if ch.anchor == "article":
            if any("art" in g for g in ch.subs):
                return self.skip(act, citing, para, ch, "article group with 'ovog člana'")
            if not all("par" in g for g in ch.subs):
                return self.skip(act, citing, para, ch, "points of this article (not checked)")
            self.stats["resolved"] += 1
            art = act.articles[citing]
            for g in ch.subs:
                for p in g["par"].items:
                    if not 1 <= int(p) <= art.count:
                        hits.append(self.entry(act, citing, quote, "broken_internal_ref", target_act, citing, int(p)))
            return hits
        if not all("art" in g for g in ch.subs):
            return self.skip(act, citing, para, ch, "paragraphs with an act anchor")
        self.stats["resolved"] += 1
        for g in ch.subs:
            arts = g["art"].items
            for a in arts:
                ident = "čl. " + a
                t = target_act.articles.get(ident)
                if t is None:
                    hits.append(self.entry(act, citing, quote, category, target_act, ident, None, ch.anchor))
                elif t.deleted:
                    hits.append(self.entry(act, citing, quote, "ref_to_deleted", target_act, ident, None, ch.anchor))
                elif "par" in g and len(arts) == 1:
                    for p in g["par"].items:
                        if not 1 <= int(p) <= t.count:
                            hits.append(self.entry(act, citing, quote, category, target_act, ident, int(p), ch.anchor))
        return hits

    def skip(self, act, citing, para, ch, why) -> list:
        self.stats["unresolved"] += 1
        self.stats["unresolved: " + why] += 1
        self.unresolved.append(f"{act.rel} {citing}: {why}: {para[ch.start:ch.end + 40]!r}")
        return []

    def entry(self, act: Act, citing: str, quote: str, category: str, target_act: Act, art: str, par: int | None,
              anchor: str | None = None) -> dict:
        t = target_act.articles.get(art)
        tname = art + (f" st. {par}" if par is not None else "")
        if category == "broken_external_ref":
            tname = f"{target_act.rel} {tname}"
        ids = list(target_act.articles)
        certainty = "certain"
        if t is None:
            evidence = (f"{target_act.rel} has {len(ids)} numbered articles, {ids[0]} to {ids[-1]}, and no {art} "
                        f"(article list: {target_act.rel}/articles.jsonl).")
        elif t.deleted:
            evidence = f"{target_act.rel} {art} reads only {t.deleted!r}."
            by = deleting_edit(target_act, art)
            if by:
                evidence += f" Deleted by {by}."
        else:
            if t.count == 1 and t.numbered:
                how = "a single paragraph, unnumbered"
            elif t.numbered:
                how = f"numbered 1 to {t.count}"
            else:
                how = "not all numbered; the largest count any reading of the printed text gives"
            evidence = f"{target_act.rel} {art} has {t.count} paragraph(s) ({how})."
            if not t.numbered:
                certainty = "probable"
        if anchor == "paren":
            certainty = "probable"
            evidence += " The reference names no act (a parenthesis in a penal provision); read as this act."
        touched = target_act.touched or set()
        if target_act.amended_by_us and ("*" in touched or art in touched or citing in (act.touched or set())):
            certainty = "probable"
            evidence += " Text consolidated by scripts/corpus/amend.py; the provision was edited there."
        return {"category": category, "act": act.rel, "article": citing, "quote": quote, "target": tname,
                "target_act": target_act.rel, "target_article": art, "target_paragraph": par,
                "evidence": evidence, "certainty": certainty}


def deleting_edit(act: Act, art: str) -> str | None:
    path = AMENDMENTS / (act.rel.replace("/", "-", 1) + ".json")
    if path.exists():
        for e in json.loads(path.read_text(encoding="utf8")):
            if e.get("article") == art and e.get("op") in ("replace_article", "replace_paragraph") and \
                    DELETED.match(" ".join(e.get("paragraphs") or [e.get("text", "")])):
                return f"{e['by']} ({act.meta.get('gazette', '')})"
    if act.meta.get("consolidated"):
        return f"shown so in the consolidated text ({act.meta.get('gazette', '')})"
    return None


def load_acts() -> list[Act]:
    return [Act(p) for p in sorted((ROOT / "corpus").glob("*/*/articles.jsonl"))]


REF_FIELDS = ["target_act", "target_article", "target_paragraph"]
FIELDS = {"broken_internal_ref": REF_FIELDS, "ref_to_deleted": REF_FIELDS, "broken_external_ref": REF_FIELDS,
          "impossible_date": ["date"], "expired_at_publication": ["deadline", "published"],
          "repeated_word": ["word", "paragraph", "offset"]}


def key(e: dict) -> tuple:
    return (e["category"], e["act"], e["article"], e["quote"], e["target"])


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("acts", nargs="*", help="corpus paths (e.g. rs/zakon-o-radu) to re-lint; default all")
    ap.add_argument("--issue", default="", help="issue id recorded as found_in for new entries")
    ap.add_argument("--dry-run", action="store_true", help="print counts, write nothing")
    ap.add_argument("--show", choices=["unresolved", "hits", "future", "deadlines"],
                    help="print unresolved chains, hits, future_break candidates or every dated deadline")
    args = ap.parse_args()
    acts = load_acts()
    linter = Linter(acts)
    chosen = [a for a in acts if not args.acts or a.rel in [x.strip("/").removeprefix("corpus/") for x in args.acts]]
    hits: list[dict] = []
    for act in chosen:
        hits += linter.lint_act(act)
    # one entry per (citing provision, quote, target)
    seen, uniq = set(), []
    for h in hits:
        if key(h) not in seen:
            seen.add(key(h))
            uniq.append(h)
    old = json.loads(LINT.read_text(encoding="utf8")) if LINT.exists() else []
    relinted = {a.rel for a in chosen}
    kept = [e for e in old if e["act"] not in relinted]
    by_key = {key(e): e for e in old}
    top = max([int(e["id"].split("-")[1]) for e in old] or [0])
    result = list(kept)
    for h in uniq:
        prev = by_key.get(key(h))
        if prev:
            h = {**h, "id": prev["id"], "found_in": prev["found_in"]}
        else:
            top += 1
            h = {**h, "id": f"LINT-{top:05d}", "found_in": args.issue or "unknown"}
        result.append(h)
    result.sort(key=lambda e: e["id"])
    for e in result:
        e["lean"] = lean_name(e)
    result = [{k: e[k] for k in ["id", "category", "act", "article", "quote", "target"] + FIELDS[e["category"]]
               + ["evidence", "certainty", "lean", "found_in"]} for e in result]
    if args.show == "unresolved":
        print("\n".join(linter.unresolved))
    if args.show == "future":
        print("\n".join(linter.future))
    if args.show == "deadlines":
        print("\n".join(linter.deadline_log))
    if args.show == "hits":
        for e in result:
            if e["act"] in relinted:
                print(f"{e['id']} {e['category']} {e['certainty']} {e['act']} {e['article']}: {e['quote']!r} -> {e['target']}")
    s = linter.stats
    print(f"acts {len(chosen)}, chains {s['chains']}, resolved {s['resolved']} (to another act {s['external']}), "
          f"unresolved {s['unresolved']}; dates {s['dates']}, deadlines {s['deadlines']} (dated {s['deadlines dated']}); "
          f"errors {len(uniq)} ({', '.join(f'{k} {v}' for k, v in sorted(Counter(h['category'] for h in uniq).items()))})")
    for k, v in sorted(s.items()):
        if k.startswith(("unresolved: ", "future_break", "repetitions")):
            print(f"  {k} {v}")
    if args.dry_run:
        return 0
    LINT.write_text(json.dumps(result, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    import gen_lean
    gen_lean.main([])
    return 0


def lean_name(e: dict) -> str:
    from gen_lean import module_name
    return f"BihLaw.Lint.Generated.{module_name(e['act'])}.lint_{e['id'].split('-')[1]}"


if __name__ == "__main__":
    sys.exit(main())
