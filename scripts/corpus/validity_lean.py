#!/usr/bin/env python3
"""Generate Lean `Validity` values from meta.json `validity` (MH-368; corpus/README.md "Validity dates").

For every act in corpus/ with `validity` (checked first by validity.py; nothing is generated while it reports a
problem), writes `BihLaw/Validity/Generated/<Act>.lean` with

- `act S : Validity S`, the act's dates (every provision not listed in a group), and `groupN S : Validity S` for each
  `provisions` group (`groupNProvisions`, `groupNBy`), with the act's `ends`;
- `<v>_dates_valid`: every known date is a calendar day;
- `<v>_inForce_reckoned` / `<v>_appliesFrom_reckoned`: a date reckoned `published_plus_8` is the publication day plus
  eight (`Date.addDays 8`), one reckoned `from_in_force` is the entry into force;
- `<v>_wellFormed`: published ≤ in force, applied from < ends (known dates);
- `<v>_not_retroactive` where validity.py lists no review (application before entry into force), else
  `<v>_retroactive`, so that a review shows in Lean too;

and the index `BihLaw/Validity/Generated.lean`. The mapping follows `BihLaw/Temporal.lean`: `text` evidence is
`Evidence.text article words`, `reckoned` is `Evidence.reckoned rule article words`, a `published` record of the
gazette's act list is `Evidence.gazette issue source`, an unknown date is `Bound.unknown` (`Ends.unknown`) with an
`OpenTerm` (its `why` and `decidedBy`), and `unrepealed` is `Ends.unrepealed`.

  validity_lean.py            write the files (stale ones removed)
  validity_lean.py --check    fail if any generated file would change (run by CI)

Python 3 standard library only.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(1, str(Path(__file__).resolve().parents[1] / "lint"))
import gen_lean  # noqa: E402  (module names, MH-447)
import validity  # noqa: E402

ROOT = validity.ROOT
OUT = ROOT / "BihLaw" / "Validity" / "Generated"
INDEX = ROOT / "BihLaw" / "Validity" / "Generated.lean"
NAMESPACE = "BihLaw.Validity.Generated"
JURISDICTIONS = {"state", "fbih", "rs", "brcko"}
RANKS = {"constitution", "law", "bylaw"}
RULES = {
    "published_plus_8": "published_plus_8: the publication day plus eight, the day of publication not counted",
    "from_in_force": "from_in_force: the act names no other day of application, so it is applied from its entry "
                     "into force",
}
# The words an unknown bound's OpenTerm names: what is missing.
LABELS = {"published": "dan objavljivanja", "in_force": "dan stupanja na snagu",
          "applies_from": "dan početka primjene", "ends": "dan prestanka primjene"}


class GenerationError(Exception):
    pass


def module_name(rel: str) -> str:
    """`fbih/odluka-o-velikim-izlozenostima` -> `FbihOdlukaOVelikimIzlozenostima`, cut to 60 characters as
    scripts/lint/gen_lean.py cuts its module names (and told apart the same way where two acts cut alike, MH-447)."""
    return gen_lean.module_name(rel)


def lean_str(s: str) -> str:
    out = s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t").replace("\r", "\\r")
    return f'"{out}"'


def doc(s: str) -> str:
    """Text safe inside a Lean doc comment."""
    return " ".join(s.split()).replace("-/", "- /").replace("/-", "/ -")


def date_parts(value: str) -> tuple[int, int, int]:
    d = validity.day(value)
    if d is None:
        raise GenerationError(f"not a calendar day: {value!r}")
    return d.year, d.month, d.day


def date_term(value: str) -> str:
    y, m, d = date_parts(value)
    return f"(⟨{y}, {m}, {d}⟩ : Date)"


class Group:
    """One `Validity`: the act's dates, or a provisions group's (the act's `ends`)."""

    def __init__(self, name: str, published, in_force, applies_from, ends, article_of: str, label: str,
                 retroactive_review: bool, by: str | None = None, provisions: list[str] | None = None,
                 note: str | None = None):
        self.name = name
        self.published, self.in_force, self.applies_from, self.ends = published, in_force, applies_from, ends
        self.article_of = article_of        # ' of 70/26' for an amending act's article, else ''
        self.label = label                  # what the OpenTerm of an unknown bound names
        self.review = retroactive_review
        self.by, self.provisions, self.note = by, provisions, note

    def default_article(self) -> str:
        for b in (self.in_force, self.applies_from):
            if isinstance(b, dict) and isinstance(b.get("article"), str):
                return b["article"] + self.article_of
        return "final provisions"

    def known(self, key: str) -> str | None:
        b = {"published": self.published, "in_force": self.in_force, "applies_from": self.applies_from,
             "ends": self.ends}[key]
        if isinstance(b, dict) and "date" in b and "unknown" not in b:
            return b["date"]
        return None


def gap(group: Group, key: str, record: dict) -> str:
    """An unknown bound as an OpenTerm."""
    why, decided = record.get("unknown"), record.get("decided_by")
    if not isinstance(why, str) or not why.strip() or not isinstance(decided, str) or not decided.strip():
        raise GenerationError(f"{group.label}: unknown {key} needs 'unknown' (why) and 'decided_by'")
    return (f"\n      {{ term := {lean_str(LABELS[key] + ': ' + group.label)},\n"
            f"        source := src {lean_str(group.default_article())},\n"
            f"        decidedBy := {lean_str(decided)},\n"
            f"        why := {lean_str(why)} }}")


def evidence(group: Group, key: str, b: dict) -> str:
    kind = b.get("evidence")
    if kind == "text":
        return f".text {lean_str(b['article'] + group.article_of)} {lean_str(b['words'])}"
    if kind == "reckoned":
        rule = b.get("rule")
        if rule not in RULES:
            raise GenerationError(f"{group.label}: {key}: unknown rule {rule!r}")
        return (f".reckoned {lean_str(RULES[rule])} {lean_str(b['article'] + group.article_of)}\n"
                f"        {lean_str(b['words'])}")
    if kind == "gazette":
        return f".gazette {lean_str(b.get('issue') or b.get('article', ''))} {lean_str(b['source'])}"
    raise GenerationError(f"{group.label}: {key}: evidence {kind!r}")


def bound_term(group: Group, key: str, b) -> str:
    if not isinstance(b, dict):
        raise GenerationError(f"{group.label}: {key} is not an object")
    if "unknown" in b:
        return f".unknown{gap(group, key, b)}"
    return f".known {date_term(b['date'])}\n      ({evidence(group, key, b)})"


def published_term(group: Group) -> str:
    p = group.published
    if p is None:
        return f".unknown{gap(group, 'published', {'unknown': 'no publication record from the gazette act list', 'decided_by': 'the act list of the gazette issue (gazette_toc.py)'})}"
    if "unknown" in p:
        return f".unknown{gap(group, 'published', p)}"
    return (f".known {date_term(p['date'])}\n      (.gazette {lean_str(p['issue'])} {lean_str(p['source'])})")


def ends_term(group: Group) -> str:
    e = group.ends
    if isinstance(e, dict) and "unrepealed" in e:
        return f".unrepealed\n      {lean_str(e['unrepealed'])}"
    if isinstance(e, dict) and "unknown" in e:
        return f".unknown{gap(group, 'ends', e)}"
    if isinstance(e, dict) and "repealed_by" in e:   # the end's article is the repealing act's (MH-447)
        rb = e["repealed_by"]
        e = dict(e, article=f"{e['article']} of {rb['published']['issue']} ({rb['act']})")
    return bound_term(group, "ends", e)


def group_lean(group: Group) -> str:
    v = group.name
    parts = []
    if group.by is not None or group.provisions is not None:
        what = ", ".join(group.provisions or [])
        head = (f"The provisions {what}" + (f" as amended by {group.by}" if group.by else ", with their own date")
                + (f" ({group.note})" if group.note else ""))
        parts.append(f"/-- Provisions of `{v}`. -/\ndef {v}Provisions : List String :=\n  "
                     f"[{', '.join(lean_str(p) for p in group.provisions or [])}]\n")
        if group.by:
            parts.append(f"/-- The amending act whose final article gives `{v}`'s dates. -/\n"
                         f"def {v}By : String := {lean_str(group.by)}\n")
        comment = (f"/-- {doc(head)}: their dates (published and in force those of "
                   + ("the amending act" if group.by else "the act") + ", ends the act's). -/\n")
    else:
        comment = "/-- The act's dates: every provision not listed in a group below. -/\n"
    parts.append(f"{comment}def {v} (S : Type) : Validity S :=\n"
                 f"  {{ published := {published_term(group)},\n"
                 f"    inForce := {bound_term(group, 'in_force', group.in_force)},\n"
                 f"    appliesFrom := {bound_term(group, 'applies_from', group.applies_from)},\n"
                 f"    ends := {ends_term(group)} }}\n")
    known = []
    for key in ("published", "in_force", "applies_from", "ends"):
        d = group.known(key)
        if d and date_term(d) not in known:
            known.append(date_term(d))
    if known:
        parts.append(f"/-- The known dates of `{v}` are calendar days. -/\n"
                     f"theorem {v}_dates_valid : {' ∧ '.join(k + '.Valid' for k in known)} := by decide\n")
    if isinstance(group.in_force, dict) and group.in_force.get("rule") == "published_plus_8":
        if group.known("published") is None:
            raise GenerationError(f"{group.label}: in_force reckoned from an unknown publication day")
        parts.append(f"/-- 'Osmog dana od dana objavljivanja': entry into force is the publication day plus eight. -/\n"
                     f"theorem {v}_inForce_reckoned (S : Type) :\n"
                     f"    (({v} S).published.date?.map (·.addDays 8)) = ({v} S).inForce.date? := rfl\n")
    if isinstance(group.applies_from, dict) and group.applies_from.get("rule") == "from_in_force":
        parts.append(f"/-- No other day of application named: applied from the entry into force. -/\n"
                     f"theorem {v}_appliesFrom_reckoned (S : Type) :\n"
                     f"    ({v} S).appliesFrom.date? = ({v} S).inForce.date? := rfl\n")
    if isinstance(group.applies_from, dict) and group.applies_from.get("rule") == "published_plus_8":
        parts.append(f"/-- Applied from the publication day plus eight. -/\n"
                     f"theorem {v}_appliesFrom_reckoned (S : Type) :\n"
                     f"    (({v} S).published.date?.map (·.addDays 8)) = ({v} S).appliesFrom.date? := rfl\n")
    parts.append(f"/-- Published no later than in force; applied from a day before the end (known dates). -/\n"
                 f"theorem {v}_wellFormed (S : Type) : ({v} S).wellFormed = true := rfl\n")
    if group.review:
        parts.append(f"/-- Applied before its entry into force: listed for review by `scripts/corpus/validity.py`. -/\n"
                     f"theorem {v}_retroactive (S : Type) : ({v} S).retroactive = true := rfl\n")
    else:
        parts.append(f"/-- Not applied before its entry into force (`scripts/corpus/validity.py` lists no review). -/\n"
                     f"theorem {v}_not_retroactive (S : Type) : ({v} S).retroactive = false := rfl\n")
    return "\n".join(parts)


def groups_of(act: validity.Act) -> list[Group]:
    meta, v = act.meta, act.meta["validity"]
    problems, _, review = validity.check_act(act)
    if problems:
        raise GenerationError("; ".join(problems))
    title, gazette = meta.get("title", act.name), meta.get("gazette", "")
    label = f"{title} ({gazette})"
    act_review = any(r.startswith(f"{act.name}: applied from") for r in review)
    enacted = f" of {v['enacted_by']}" if v.get("enacted_by") else ""
    groups = [Group("act", meta.get("published"), v["in_force"], v["applies_from"], v["ends"], enacted, label,
                    act_review)]
    for i, p in enumerate(v.get("provisions", []), 1):
        by = p.get("by")
        g_review = any(r.startswith(f"{act.name}: provisions[{i - 1}] (") for r in review)
        what = ", ".join(p["provisions"])
        groups.append(Group(
            f"group{i}", p.get("published") if by else meta.get("published"), p.get("in_force", v["in_force"]),
            p["applies_from"], v["ends"], f" of {by}" if by else "",
            f"{label}, {what}" + (f" as amended by {by}" if by else ""), g_review, by=by,
            provisions=list(p["provisions"]), note=p.get("note")))
    # A group without `by` that inherits the act's in_force reads its article in this act.
    return groups


def act_module(act: validity.Act, rel: str) -> str:
    meta = act.meta
    jurisdiction, rank = meta.get("jurisdiction") or rel.split("/")[0], meta.get("rank")
    if jurisdiction.startswith("canton-"):
        # corpus/canton-unsko-sanski -> `.canton "Unsko-sanski"`, as the finding modules write it (MH-598)
        lean_jurisdiction = "canton " + lean_str(jurisdiction[len("canton-"):].capitalize())
    elif jurisdiction in JURISDICTIONS:
        lean_jurisdiction = jurisdiction
    else:
        raise GenerationError(f"{rel}: jurisdiction {jurisdiction!r} not supported")
    if rank not in RANKS:
        raise GenerationError(f"{rel}: rank {rank!r} not one of {sorted(RANKS)}")
    groups = groups_of(act)
    name = module_name(rel)
    body = "\n".join(group_lean(g) for g in groups)
    title, gazette = meta.get("title", rel), meta.get("gazette", "")
    n = len(groups) - 1
    return (f"import BihLaw.Temporal\n\n"
            f"/-! Generated by `scripts/corpus/validity_lean.py` from `corpus/{rel}/meta.json` `validity`. Do not edit.\n\n"
            f"{doc(title)} ({doc(gazette)}): the act's dates"
            + (f" and {n} provision group(s) with their own dates" if n else "") + ". -/\n\n"
            f"namespace {NAMESPACE}.{name}\n\nopen BihLaw\n\n"
            f"/-- Where the dates are written: an article of the act, or of an amending act ('čl. 5 of 103/26'). -/\n"
            f"def src (article : String) : Source :=\n"
            f"  {{ jurisdiction := .{lean_jurisdiction}, rank := .{rank}, act := {lean_str(title)},\n"
            f"    gazette := {lean_str(gazette)}, article }}\n\n"
            f"{body}\nend {NAMESPACE}.{name}\n")


def render(folders: list[Path] | None = None) -> dict[Path, str]:
    folders = validity.acts([]) if folders is None else folders
    files: dict[Path, str] = {}
    names: dict[str, str] = {}
    errors = []
    for folder in folders:
        act = validity.Act(folder)
        if "validity" not in act.meta:
            continue
        rel = act.name
        name = module_name(rel)
        if name in names:
            errors.append(f"{rel}: module name {name} also used by {names[name]}")
            continue
        names[name] = rel
        try:
            files[OUT / f"{name}.lean"] = act_module(act, rel)
        except GenerationError as e:
            errors.append(f"{rel}: {e}")
    if errors:
        raise GenerationError("\n".join(errors))
    files[INDEX] = ("".join(f"import {NAMESPACE}.{n}\n" for n in sorted(names))
                    + "\n/-! Generated by `scripts/corpus/validity_lean.py` from the `validity` of corpus/*/*/meta.json"
                    " (MH-368). Do not edit. -/\n")
    return files


def stale(files: dict[Path, str]) -> list[Path]:
    existing = set(OUT.glob("*.lean")) if OUT.exists() else set()
    out = [p for p, t in files.items() if not p.exists() or p.read_text(encoding="utf8") != t]
    return out + sorted(p for p in existing if p not in files)


def main(argv: list[str]) -> int:
    try:
        files = render()
    except GenerationError as e:
        print(f"ERROR {e}")
        return 1
    if "--check" in argv:
        bad = stale(files)
        for p in bad:
            print(f"{p.relative_to(ROOT)} is stale: run python3 scripts/corpus/validity_lean.py")
        print(f"{len(files) - 1} generated validity module(s): {len(bad)} stale")
        return 1 if bad else 0
    existing = set(OUT.glob("*.lean")) if OUT.exists() else set()
    for p in existing - set(files):
        p.unlink()
    for p, t in files.items():
        p.parent.mkdir(parents=True, exist_ok=True)
        if not p.exists() or p.read_text(encoding="utf8") != t:
            p.write_text(t, encoding="utf8")
    print(f"{len(files) - 1} validity module(s) written to {OUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
