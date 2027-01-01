#!/usr/bin/env python3
"""Amendment regression lint (MH-353, pilot): what an amendment does to an act's mechanical defects.

  python3 scripts/lint/amendment.py ACT_PATH [--pilot PILOT.json] [--json OUT.json]
  python3 scripts/lint/amendment.py --base ARTICLES.jsonl --meta META.json --edits EDITS.json [--rel REL]
                                    [--pilot PILOT.json] [--json OUT.json]

The first form looks back at an amendment already in corpus/: ACT_PATH (e.g. fbih/zakon-o-koncesijama) is an act
consolidated by scripts/corpus/amend.py from scripts/corpus/amendments/<jurisdiction>-<slug>.json. Its text before
the amendment is rebuilt by undoing the edits (amend.invert; only edits that record the text they replaced can be
undone), and the edits are applied again to that text to check that they give corpus/ back word for word. The second
form looks ahead, at a bill or a fixture: BASE is the act as it stands, EDITS the amendment written as amend.py edits,
and the text after is BASE with EDITS applied. Every edit must apply exactly as written (amend.apply: the article,
paragraph and words it names exist), or the run stops and names the edit: an instruction that misses its target is
the first defect reported.

Both texts are linted by scripts/lint/run.py, in this one run, with the same parser and the rest of corpus/ (so a
reference to another act resolves against that act as it is now), and the acts of the same legal order that cite
this act are linted too (their references into it). The defects are then compared by their identity (category,
citing act, citing article, target, quote; a defect whose quote changed but whose target did not is matched second):

- new: only after the amendment. "stale" when the citing article was not edited: an unedited reference the
  amendment broke (it deleted or renumbered what the reference names); "in edited text" otherwise. Besides the
  linter's categories, shifted_ref (probable): a reference printed alike before and after to "st. N" of an article
  whose st. N before is, word for word, st. M (M ≠ N) after: it still resolves, but probably to the wrong paragraph;
  and so for a point or indent ("st. 3 tačka l)", "alineja 2") of a paragraph whose lead-in the amendment kept, whose
  item text (its label and closing ";", "." or "i" aside) moved to another label (MH-365);
- persisting: in both texts;
- resolved: only before;
- unresolved: chains the linter could not resolve (not defects; compared the same way, listed by count).

Since both texts go through the same parser in one run, a difference is a difference of text, never of the parser.
In the first form, the defects found after are also compared with findings/lint.json: a difference there comes from
the parser or the corpus having changed since the entries were recorded, not from legislation, and is listed apart.
Nothing is written to corpus/ or findings/; --json writes the report there.

Renumbering clauses (MH-365): an amending act often states the shift itself ("Dosadašnji st. 3., 4. i 5. postaju
st. 4., 5. i 6.", "Dosadašnja tačka l) postaje tačka m)", "Dosadašnje alineje 3. i 4. postaju alineje 4. i 5."). Such a
clause is data, written on the edit that carries it out as a note amend.py does not apply:

  "renumber": {"clause": "Dosadašnji st. 3., 4. i 5. postaju st. 4., 5. i 6.", "article": "čl. 1",
               "unit": "paragraph", "from": [3, 4, 5], "to": [4, 5, 6]}
  "renumber": {"clause": "…", "article": "čl. 60", "unit": "point", "paragraph": 3, "from": ["l"], "to": ["m"]}

("unit": "paragraph", "point" or "indent"; "paragraph" is the paragraph's number before the amendment, and may be left
out for an article of one paragraph; "article" defaults to the edit's; a list of such notes is allowed; a clause kept
as a plain string is not compared.) The report
compares each with the shift the tool computes from the two texts: where the unit's text before the amendment is,
word for word (printed number or label aside), after it. A clause agrees, disagrees (the text is at another number),
or cannot be checked (the text is gone or changed). Shifts the tool computes in an edited article that no clause
states are listed apart, as facts, not as defects: whether an amending act must state a renumbering is a drafting
rule the report does not decide.

Dates: a defect list belongs to a text, not to a day. PILOT.json may give "dates": the base act's and the amendment's
publication, entry into force and start of application, each {"date": "YYYY-MM-DD", "evidence": "…"} or absent. An
absent date is printed as unknown and nothing is assumed about it (BihLaw/Temporal.lean: an unknown date is an open
term). The report says which text applied when, only as far as the known dates say.

This is mechanical: a reference that resolves can still be wrong in meaning, and a defect the amendment "resolves" is
only gone from the text. No legal conclusion follows from the report alone (docs/method/mechanical-errors.md, "Mechanical errors").
Python 3 standard library only.
"""
from __future__ import annotations

import argparse
import copy
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent / "corpus"))
import amend  # noqa: E402
import run as lint  # noqa: E402

DATE_KEYS = ["base_published", "base_in_force", "amendment_published", "amendment_in_force", "amendment_applied_from"]


def read_jsonl(path: Path) -> list[dict]:
    return [json.loads(line) for line in path.read_text(encoding="utf8").splitlines() if line.strip()]


def identity(d: dict) -> tuple:
    return (d["category"], d["act"], d["article"], d["target"], d["quote"])


def loose(d: dict) -> tuple:
    return (d["category"], d["act"], d["article"], d["target"])


def compare(before: list[dict], after: list[dict]) -> tuple[list, list, list]:
    """(new, persisting as (before, after), resolved): exact identity first, then without the quote."""
    left, right = list(before), list(after)
    persisting = []
    for match in (identity, loose):
        for b in list(left):
            for a in right:
                if match(a) == match(b):
                    persisting.append((b, a))
                    left.remove(b)
                    right.remove(a)
                    break
    return right, persisting, left


def snapshots(args) -> tuple[str, dict, list[dict], list[dict], list[dict], list[str]]:
    """(rel, meta, entries before, entries after, edits, log)."""
    if args.act:
        rel = args.act.strip("/").removeprefix("corpus/")
        folder = lint.ROOT / "corpus" / rel
        path = lint.AMENDMENTS / (rel.replace("/", "-", 1) + ".json")
        if not path.exists():
            raise SystemExit(f"{rel}: no edit list {path.relative_to(lint.ROOT)}; nothing to undo")
        edits = json.loads(path.read_text(encoding="utf8"))
        after = read_jsonl(folder / "articles.jsonl")
        meta = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        before = copy.deepcopy(after)
        try:
            log = amend.invert(before, edits)
            again = copy.deepcopy(before)
            amend.apply(again, edits)
        except amend.EditError as e:
            raise SystemExit(f"{rel}: {e}")
        if again != after:
            raise SystemExit(f"{rel}: the edits applied to the rebuilt text do not give corpus/{rel}/articles.jsonl")
        log.append(f"round trip: the {len(edits)} edits applied to the rebuilt text give corpus/{rel}/articles.jsonl "
                   f"word for word")
        return rel, meta, before, after, edits, log
    if not (args.base and args.meta and args.edits):
        raise SystemExit("give ACT_PATH, or --base, --meta and --edits")
    meta = json.loads(Path(args.meta).read_text(encoding="utf8"))
    before = read_jsonl(Path(args.base))
    edits = json.loads(Path(args.edits).read_text(encoding="utf8"))
    after = copy.deepcopy(before)
    try:
        log = amend.apply(after, edits)
    except amend.EditError as e:
        raise SystemExit(f"amendment instruction misses its target: {e}")
    rel = args.rel or f"{meta['jurisdiction']}/{Path(args.base).parent.name}"
    return rel, meta, before, after, edits, log


def meta_before(meta: dict, before: list[dict]) -> dict:
    """meta.json as it fits the text before: an article it calls repealed that still has text there, or is not there yet, is not."""
    if "repealed" not in meta:
        return meta
    empty = {e["article"] for e in before if not e["paragraphs"]}
    return meta | {"repealed": {a: why for a, why in meta["repealed"].items() if a in empty}}


def lint_snapshot(rel: str, meta: dict, entries: list[dict], edits: list[dict] | None,
                  corpus: list) -> tuple[list[dict], list[str], list[tuple], list[tuple]]:
    """The defects of the act as these entries, and of the acts of its legal order that cite it; its unresolved
    chains; the references into it that resolved; and the points and indents they name."""
    act = lint.Act.from_data(rel, meta, entries, edits)
    acts = [a for a in corpus if a.rel != rel] + [act]
    linter = lint.Linter(acts)
    hits = linter.lint_act(act)
    for other in acts:
        if other is not act and other.meta["jurisdiction"] == meta["jurisdiction"]:
            hits += [h for h in linter.lint_act(other) if h.get("target_act") == rel]
    seen, out = set(), []
    for h in hits:
        if identity(h) not in seen:
            seen.add(identity(h))
            out.append(h)
    unresolved = [u for u in linter.unresolved if u.startswith(rel + " ")]
    refs = [r for r in linter.refs if r[3] == rel]
    items = [r for r in linter.item_refs if r[3] == rel]
    return out, unresolved, refs, items


LABEL = re.compile(r"^(?:\(\d+\)|\d+\.)\s*")
ITEM_LABEL = {"indent": re.compile(r"^\s*[„“\"]?[-–—•]\s*"), "number": re.compile(r"^\s*[„“\"]?\(?\d+[).]\s*"),
              "letter": re.compile(r"^\s*[„“\"]?\(?[^\W\d_]{1,2}[).]\s*")}


def item_end(text: str) -> str:
    """An item's text without its closing ";", "." or "," and a trailing "i" / "ili" / "te" ("b) adresu; i")."""
    while True:
        text = text.rstrip(" \n\t;.,")
        words = text.rsplit(" ", 1)
        if len(words) == 2 and words[1] in ("i", "ili", "te"):
            text = words[0]
        else:
            return text


def paragraphs(entries: list[dict]) -> dict[str, list[str]]:
    """Each article's paragraphs, without a printed number "(3)" or "3.", which an amendment renumbers."""
    return {e["article"]: [LABEL.sub("", p) for p in e["paragraphs"]] for e in entries}


def item_texts(paragraph: str) -> tuple[str, str | None, dict[str, str]]:
    """(lead-in, kind, {label: text}) of a paragraph's top-level list items as the linter reads them (run.items_of:
    regularly labelled, "number", "letter" or "indent" by position "1", "2", …); the lead-in is the first line without
    its printed number; an item's text is its line(s) without the label and without the closing ";", ".", "," or a
    trailing "i" / "ili" / "te", which an amendment adding an item after it changes. kind None: no usable list."""
    lines = [ln for ln in paragraph.split("\n") if ln.strip()]
    lead = LABEL.sub("", lines[0]).strip() if lines else ""
    its = lint.items_of(paragraph)
    if its.kind is None:
        return lead, None, {}
    top, out = None, []
    for ln in lines[1:]:
        st = lint.item_style(ln)
        top = top or (st[0] if st else None)
        if st and st[0] == top:
            out.append(ITEM_LABEL[its.kind].sub("", ln, count=1))
        elif out:
            out[-1] += "\n" + ln   # a sub-item, or a line of the item above
    if len(out) != len(its.labels):
        return lead, None, {}
    return lead, its.kind, {lab: item_end(" ".join(t.split())) for lab, t in zip(its.labels, out)}


def same_paragraph(old: list[str], new: list[str], n: int) -> int | None:
    """The paragraph after the amendment that is st. n before it, for its list items: st. n itself when its lead-in
    is unchanged, else the one paragraph with that lead-in (None: none or several)."""
    lead = item_texts(old[n - 1])[0]
    if n <= len(new) and item_texts(new[n - 1])[0] == lead:
        return n
    found = [k for k, p in enumerate(new, 1) if item_texts(p)[0] == lead]
    return found[0] if len(found) == 1 else None


def moves(old: dict[str, str], new: dict[str, str]) -> dict[str, str | None]:
    """For each label before, the label whose text after is word for word its text before (None: gone or changed;
    texts printed twice are left out)."""
    out = {}
    for lab, text in old.items():
        if list(old.values()).count(text) != 1:
            continue
        found = [k for k, t in new.items() if t == text]
        out[lab] = found[0] if len(found) == 1 else None
    return out


def shifted(refs_before: list[tuple], refs_after: list[tuple], before: list[dict], after: list[dict],
            items_before: list[tuple] = (), items_after: list[tuple] = ()) -> list[dict]:
    """References printed alike before and after (the amendment did not touch them) to a paragraph whose text the
    amendment moved: before, st. N of the article was this text; after, st. N is other text and this text is st. M.
    Such a reference still resolves, so the existence lint cannot see it; it probably should now read st. M."""
    pb, pa = paragraphs(before), paragraphs(after)
    out, seen = [], set()
    kept = Counter(refs_after)
    for r in refs_before:
        cact, cart, quote, tact, tart, n = r
        if n is None or not kept[r] or r in seen:
            continue
        seen.add(r)
        old, new = pb.get(tart, []), pa.get(tart, [])
        if not 1 <= n <= len(old) or n > len(new) or new[n - 1] == old[n - 1]:
            continue   # beyond the paragraphs after: the existence lint reports it (broken_internal_ref)
        moved = [k for k, text in enumerate(new, 1) if text == old[n - 1]]
        if len(moved) == 1:
            out.append({"category": "shifted_ref", "act": cact, "article": cart, "quote": quote,
                        "target": f"{tart} st. {n}", "target_act": tact, "target_article": tart,
                        "target_paragraph": n, "now": moved[0], "certainty": "probable",
                        "evidence": f"{tart} st. {n} before the amendment is st. {moved[0]} after it; the reference, "
                                    f"printed alike before and after, still names st. {n}, which now reads "
                                    f"{new[n - 1][:60]!r}."})
    raw_b = {e["article"]: e["paragraphs"] for e in before}
    raw_a = {e["article"]: e["paragraphs"] for e in after}
    kept, seen = Counter(items_after), set()
    for r in items_before:
        cact, cart, quote, tact, tart, n, kind, label = r
        if not kept[r] or r in seen:
            continue
        seen.add(r)
        old, new = raw_b.get(tart, []), raw_a.get(tart, [])
        if not 1 <= n <= len(old) or same_paragraph(old, new, n) != n:
            continue   # the paragraph itself moved or lost its lead-in: the paragraph comparison above covers it
        _, kb, ib = item_texts(old[n - 1])
        _, ka, ia = item_texts(new[n - 1])
        if kb != kind or ka != kind or label not in ib or ia.get(label) == ib[label]:
            continue
        now = moves(ib, ia).get(label)
        if now is None or now == label:
            continue
        word = "al." if kind == "indent" else "tač."
        out.append({"category": "shifted_ref", "act": cact, "article": cart, "quote": quote,
                    "target": f"{tart} st. {n} {word} {label}", "target_act": tact, "target_article": tart,
                    "target_paragraph": n, "target_item": [kind, label], "now": now, "certainty": "probable",
                    "evidence": f"{tart} st. {n} {word} {label} before the amendment is {word} {now} after it; the "
                                f"reference, printed alike before and after, still names {word} {label}, which now "
                                f"reads {ia.get(label, '(nothing)')[:60]!r}."})
    return out


UNITS = ("paragraph", "point", "indent")


def renumber_notes(edits: list[dict]) -> list[dict]:
    """The renumbering clauses written on the edits ("renumber"), checked for form; each with the edit's "by". A
    clause kept only in words (a string, or a list not made of objects) states no numbers to compare: it is passed
    over, and its shift is listed among the unstated ones."""
    out = []
    for number, e in enumerate(edits, 1):
        notes = e.get("renumber", [])
        for note in notes if isinstance(notes, list) else [notes]:
            if not isinstance(note, dict):
                continue
            art = e.get("article")
            art = note.get("article", art["article"] if isinstance(art, dict) else art)
            frm, to = note.get("from"), note.get("to")
            if note.get("unit") not in UNITS or not art or art == "*" or not isinstance(frm, list) or \
                    not isinstance(to, list) or len(frm) != len(to) or not frm:
                raise SystemExit(f"edit {number} ({e.get('by', '?')}): a renumber note needs 'unit' "
                                 f"({', '.join(UNITS)}), an 'article', and 'from' and 'to' lists of one length")
            out.append({"by": e.get("by", "?"), "clause": note.get("clause", ""), "article": art, "unit": note["unit"],
                        "paragraph": note.get("paragraph"), "from": [str(x) for x in frm], "to": [str(x) for x in to]})
    return out


def computed_shifts(before: list[dict], after: list[dict], arts: set[str]) -> dict[tuple, dict[str, str | None]]:
    """{(article, unit, paragraph before or None): {number or label before: number or label after, or None}} for
    the paragraphs of these articles and the list items of their paragraphs: where each unit's text before the
    amendment is, word for word, after it (run on the edited articles)."""
    pb, pa = paragraphs(before), paragraphs(after)
    raw_b = {e["article"]: e["paragraphs"] for e in before}
    raw_a = {e["article"]: e["paragraphs"] for e in after}
    out = {}
    for art in sorted(arts):
        if art not in pb or art not in pa:
            continue
        out[(art, "paragraph", None)] = moves({str(k): t for k, t in enumerate(pb[art], 1)},
                                              {str(k): t for k, t in enumerate(pa[art], 1)})
        for n in range(1, len(raw_b[art]) + 1):
            m = same_paragraph(raw_b[art], raw_a[art], n)
            _, kb, ib = item_texts(raw_b[art][n - 1])
            if m is None or kb is None:
                continue
            _, ka, ia = item_texts(raw_a[art][m - 1])
            if ka == kb:
                out[(art, "indent" if kb == "indent" else "point", n)] = moves(ib, ia)
    return out


def renumbering(before: list[dict], after: list[dict], edits: list[dict]) -> tuple[list[dict], list[dict]]:
    """(each renumbering clause compared with the computed shift, the computed shifts no clause states)."""
    notes = renumber_notes(edits)
    arts = {a for a in lint.edited_articles(edits) if a != "*"} | {n["article"] for n in notes}
    shifts = computed_shifts(before, after, arts)
    stated = set()
    for note in notes:
        par = note["paragraph"]
        if note["unit"] != "paragraph" and par is None:
            paras = next((e["paragraphs"] for e in before if e["article"] == note["article"]), [])
            par = 1 if len(paras) == 1 else None
        key = (note["article"], note["unit"], None if note["unit"] == "paragraph" else par)
        got = shifts.get(key)
        problems = []
        if got is None:
            problems.append(f"{note['article']}" + (f" st. {par}" if par else "") + f" has no {note['unit']}s the "
                            "tool can follow on both sides (no such article or paragraph, or no regular list)")
            got = {}
        for f, t in zip(note["from"], note["to"]):
            stated.add(key + (f,))
            if f not in got:
                problems.append(f"{f} → {t}: no {note['unit']} {f} before, or its text is printed twice")
            elif got[f] is None:
                problems.append(f"{f} → {t}: cannot be checked, the text of {f} before is not found word for word "
                                f"after (changed or deleted)")
            elif got[f] != t:
                problems.append(f"{f} → {t}: the text of {f} before is {got[f]} after, not {t}")
        note["computed"] = {f: got.get(f) for f in note["from"]}
        note["agrees"] = not problems
        note["problems"] = problems
    unstated = []
    for (art, unit, par), got in sorted(shifts.items(), key=lambda kv: (kv[0][0], kv[0][1], kv[0][2] or 0)):
        moved = [(f, t) for f, t in got.items() if t is not None and t != f and (art, unit, par, f) not in stated]
        if moved:
            unstated.append({"article": art, "unit": unit, "paragraph": par, "from": [f for f, _ in moved],
                             "to": [t for _, t in moved]})
    return notes, unstated


def causes(d: dict, rel: str, edits: list[dict]) -> list[str]:
    """The edits that changed the citing article (when it is in the amended act) or the article it names."""
    arts = {d.get("target_article")}
    if d["act"] == rel:
        arts.add(d["article"])
    out = []
    for e in edits:
        art = e.get("article")
        art = art["article"] if isinstance(art, dict) else art
        if art in arts or art == "*" and e.get("op") != "absent":
            out.append(f"{e.get('by', '?')} {e['op']} {art}")
    return sorted(set(out))


def dates_section(dates: dict) -> list[str]:
    lines = []
    for k in DATE_KEYS:
        d = dates.get(k)
        name = k.replace("_", " ")
        lines.append(f"  {name}: {d['date']} ({d['evidence']})" if d else f"  {name}: unknown (open; nothing assumed)")
    start = dates.get("amendment_applied_from") or dates.get("amendment_in_force")
    if start:
        lines.append(f"  The text before applies until the day before {start['date']} and the text after from that day "
                     f"on, as far as these dates go; the comparison itself is between the two texts.")
    else:
        lines.append("  When the text after starts to apply is unknown: the comparison is between the two texts only, "
                     "not between dated legal states.")
    return lines


def show(d: dict) -> str:
    where = d["act"] + " " + d["article"]
    return f"{d['category']} ({d['certainty']}) {where}: {d['quote']!r} -> {d['target']}"


def report(rel: str, log: list[str], edits: list[dict], texts: tuple, before: tuple, after: tuple,
           recorded: list[dict] | None, pilot: dict) -> tuple[str, dict]:
    (hits_b, unres_b, refs_b, items_b), (hits_a, unres_a, refs_a, items_a) = before, after
    new, persisting, resolved = compare(hits_b, hits_a)
    new += shifted(refs_b, refs_a, *texts, items_b, items_a)
    clauses, unstated = renumbering(*texts, edits)
    touched = lint.edited_articles(edits)
    for d in new:
        edited = d["act"] == rel and (d["article"] in touched or "*" in touched)
        d["kind"] = "in edited text" if edited and d["category"] != "shifted_ref" else "stale"
        d["caused_by"] = causes(d, rel, edits)
    for d in resolved:
        d["caused_by"] = causes(d, rel, edits)
    ub, ua = Counter(unres_b), Counter(unres_a)
    unresolved = {"before": len(unres_b), "after": len(unres_a), "new": sorted((ua - ub).elements()),
                  "gone": sorted((ub - ua).elements())}
    data = {"act": rel, "title": pilot.get("title", ""), "amendment": pilot.get("amendment", ""),
            "edits": log, "dates": {k: pilot.get("dates", {}).get(k) for k in DATE_KEYS},
            "new": new, "persisting": [a for _, a in persisting], "resolved": resolved, "unresolved": unresolved,
            "renumbering": clauses, "unstated_shifts": unstated,
            "followed": {}}
    into = lambda rs: [r for r in rs if r[4] in touched or "*" in touched]  # noqa: E731 (refs are into this act)
    for side, refs, items in (("before", refs_b, items_b), ("after", refs_a, items_a)):
        data["followed"][side] = len(into(refs))
        data["followed"]["paragraph_" + side] = len([r for r in into(refs) if r[5] is not None])
        data["followed"]["item_" + side] = len(into(items))
    lines = [f"Amendment regression lint: {rel}" + (f" ({pilot['amendment']})" if pilot.get("amendment") else ""), "",
             "Edits (each applied exactly as written; an instruction that missed its target would have stopped the run):"]
    lines += [f"  {x}" for x in log]
    lines += ["", "Dates:"] + dates_section(data["dates"])
    lines += ["", f"Defects: {len(hits_b)} before, {len(hits_a)} after; new {len(new)} "
                  f"(stale {sum(d['kind'] == 'stale' for d in new)}), persisting {len(persisting)}, resolved {len(resolved)}."]
    for title, items in (("New", new), ("Persisting", [a for _, a in persisting]), ("Resolved", resolved)):
        lines.append(f"{title}:" + ("" if items else " none"))
        for d in items:
            extra = f" [{d['kind']}; edits: {', '.join(d['caused_by']) or 'none'}]" if "kind" in d else \
                    f" [edits: {', '.join(d['caused_by']) or 'none'}]" if "caused_by" in d else ""
            lines.append(f"  {show(d)}{extra}")
    lines += [f"References into the edited articles that resolved: {data['followed']['before']} before, "
              f"{data['followed']['after']} after (to a paragraph: {data['followed']['paragraph_before']} before, "
              f"{data['followed']['paragraph_after']} after; to a point or indent: {data['followed']['item_before']} "
              f"before, {data['followed']['item_after']} after). A reference into an article the amendment did not "
              f"edit cannot shift."]
    lines += [f"Unresolved chains (not defects): {unresolved['before']} before, {unresolved['after']} after; "
              f"{len(unresolved['new'])} new, {len(unresolved['gone'])} gone."]
    lines += [f"  new: {u}" for u in unresolved["new"]] + [f"  gone: {u}" for u in unresolved["gone"]]
    lines += ["", f"Renumbering clauses: {len(clauses)}; {sum(c['agrees'] for c in clauses)} agree with the computed "
                  f"shift, {sum(not c['agrees'] for c in clauses)} do not."]
    for c in clauses:
        where = c["article"] + (f" st. {c['paragraph']}" if c["paragraph"] else "")
        pairs = ", ".join(f"{f} → {t}" for f, t in zip(c["from"], c["to"]))
        lines.append(f"  {c['by']}: {where} {c['unit']}s {pairs}" + (f" ({c['clause']!r})" if c["clause"] else "")
                     + (": agrees" if c["agrees"] else ": DOES NOT AGREE"))
        lines += [f"    {p}" for p in c["problems"]]
    lines.append("Shifts in edited articles that no clause states (facts, not defects):" + ("" if unstated else " none"))
    for u in unstated:
        where = u["article"] + (f" st. {u['paragraph']}" if u["paragraph"] else "")
        lines.append(f"  {where} {u['unit']}s " + ", ".join(f"{f} → {t}" for f, t in zip(u["from"], u["to"])))
    if recorded is not None:
        rec = [r for r in recorded if r["act"] == rel or r.get("target_act") == rel]
        only_now, _, only_recorded = compare(rec, hits_a)
        data["parser_drift"] = {"recorded": len(rec), "only_now": only_now, "only_recorded": only_recorded}
        lines += ["", f"Against findings/lint.json ({len(rec)} recorded entries on this act): "
                      f"{len(only_now)} found now and not recorded, {len(only_recorded)} recorded and not found now."
                      + (" Differences here come from the parser or the corpus, not from the amendment."
                         if only_now or only_recorded else "")]
        lines += [f"  only now: {show(d)}" for d in only_now] + [f"  only recorded: {r['id']} {show(r)}" for r in only_recorded]
    lines += ["", "Mechanical comparison only: no legal conclusion follows from it (docs/method/mechanical-errors.md, 'Mechanical errors')."]
    return "\n".join(lines) + "\n", data


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("act", nargs="?", help="corpus path of an act consolidated by amend.py (looks back)")
    ap.add_argument("--base", help="articles.jsonl of the act as it stands (looks ahead)")
    ap.add_argument("--meta", help="meta.json of that act")
    ap.add_argument("--edits", help="the amendment as amend.py edits")
    ap.add_argument("--rel", help="the act's corpus path in the report (default: <jurisdiction>/<base's folder>)")
    ap.add_argument("--pilot", help="JSON with title, amendment and dates for the report")
    ap.add_argument("--json", help="also write the report as JSON here")
    args = ap.parse_args(argv)
    text, data = run(args, lint.load_acts())
    sys.stdout.write(text)
    if args.json:
        Path(args.json).write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


def run(args, corpus: list) -> tuple[str, dict]:
    """The report on the parsed arguments, against these corpus acts (tests pass none)."""
    pilot = json.loads(Path(args.pilot).read_text(encoding="utf8")) if args.pilot else {}
    rel, meta, before, after, edits, log = snapshots(args)
    linted_before = lint_snapshot(rel, meta_before(meta, before), before, None, corpus)
    linted_after = lint_snapshot(rel, meta, after, edits, corpus)
    recorded = json.loads(lint.LINT.read_text(encoding="utf8")) if args.act and lint.LINT.exists() else None
    return report(rel, log, edits, (before, after), linted_before, linted_after, recorded, pilot)


if __name__ == "__main__":
    sys.exit(main())
