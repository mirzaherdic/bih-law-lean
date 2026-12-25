#!/usr/bin/env python3
"""The findings: one canonical file per finding, and findings/findings.json generated from them (MH-958).

  python3 scripts/findings_store.py reserve 5 --issue MH-123   five free ids, taken for that issue
  python3 scripts/findings_store.py add FILE                   new findings (an object or a list; `-`: stdin). One without
                                                               `id` gets the next free one
  python3 scripts/findings_store.py update BIH-0123 FILE       changes fields: a JSON object with only the changed fields;
                                                               null removes one, objects merge, lists are replaced
  python3 scripts/findings_store.py withdraw BIH-0123          removes a finding that is not on main yet
  python3 scripts/findings_store.py build [--check]            writes (checks) findings/findings.json
  python3 scripts/findings_store.py adopt REV                  takes over the finding changes of a commit from before MH-958
  python3 scripts/findings_store.py migrate                    splits findings.json into records (once; also to redo it)

`findings/records/BIH-0123.json` is the finding: change it with `add` and `update`, which validate it as
scripts/check_findings.py does and write nothing when there is a problem. `findings/findings.json` holds all of them in
id order for readers outside; never edit it: `build` refuses to overwrite an entry edited there by hand. Scripts read
with `load(root)`. Branches that began before MH-958, id reservation and rollback: documentation/findings-storage.md.

No command prints a finding's text, except what a failed check quotes.
"""
import argparse
import contextlib
import fcntl
import io
import json
import os
import re
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path
from typing import NamedTuple

ROOT = Path(__file__).resolve().parent.parent
RECORDS = "findings/records"
AGGREGATE = "findings/findings.json"
MAIN = "origin/main"
ID = re.compile(r"BIH-\d{4}")
FIELDS = {"id", "title", "kind", "scope", "status", "severity", "norms", "explanation", "explanation_bs", "lean", "defect",
          "open_terms", "quote_exceptions", "related", "rejected_reason", "legal_review", "found_in", "found_at"}
NORM_FIELDS = {"jurisdiction", "rank", "act", "gazette", "article", "url", "quote"}
FIXED = ("id", "found_in", "found_at")    # what makes a published id the same finding
HELP = "documentation/findings-storage.md"


class StoreError(ValueError):
    """One problem per line."""


# ---------------------------------------------------------------------------------------- format

def _object(pairs: list) -> dict:
    out = dict(pairs)
    if len(out) != len(pairs):
        keys = [k for k, _ in pairs]
        raise ValueError(f"repeated key {next(k for k in keys if keys.count(k) > 1)!r}")
    return out


def _constant(name: str):
    raise ValueError(f"{name} is not JSON")


def parse(text: str, name: str):
    try:
        return json.loads(text, object_pairs_hook=_object, parse_constant=_constant)
    except ValueError as e:
        raise StoreError(f"{name}: invalid JSON: {e}") from None


def dump(value) -> str:
    """The one way a record, and the list of all, is written."""
    return json.dumps(value, ensure_ascii=False, indent=2) + "\n"


def render(findings: dict[str, dict]) -> str:
    return dump([findings[i] for i in sorted(findings)])


def shape_problems(name: str, f) -> list[str]:
    """What a record must be before the rules of check_findings.py mean anything."""
    if not isinstance(f, dict):
        return [f"{name}: must be one JSON object"]
    out = []
    if not isinstance(f.get("id"), str) or not ID.fullmatch(f["id"]):
        out.append(f"{name}: id must look like BIH-0001")
    out += [f"{name}: unknown field {k!r}" for k in sorted(set(f) - FIELDS)]
    norms = f.get("norms")
    if not isinstance(norms, list) or not all(isinstance(n, dict) for n in norms):
        out.append(f"{name}: norms must be a list of objects")
    else:
        out += [f"{name}: norm {i} has the unknown field {k!r}" for i, n in enumerate(norms, 1)
                for k in sorted(set(n) - NORM_FIELDS)]
    return out


def record_problems(name: str, text: str) -> tuple[dict | None, list[str]]:
    """(the finding, its problems) for the record file `name` (BIH-0123.json)."""
    path = f"{RECORDS}/{name}"
    try:
        f = parse(text, path)
    except StoreError as e:
        return None, [str(e)]
    out = shape_problems(path, f)
    if not out and name != f["id"] + ".json":
        out.append(f"{path}: holds {f['id']}: the file is named after its id")
    if not out and text != dump(f):
        out.append(f"{path}: not in the stored format: python3 scripts/findings_store.py update {f['id']} - <<< '{{}}'")
    return f, out


def from_list(text: str, name: str) -> dict[str, dict]:
    """The findings of an aggregate, by id; refuses a repeated id."""
    entries = parse(text, name)
    if not isinstance(entries, list) or not all(isinstance(f, dict) and ID.fullmatch(str(f.get("id"))) for f in entries):
        raise StoreError(f"{name}: must be a JSON array of findings with ids")
    out: dict[str, dict] = {}
    for f in entries:
        if f["id"] in out:
            raise StoreError(f"{name}: duplicate id {f['id']}")
        out[f["id"]] = f
    return out


# ---------------------------------------------------------------------------------------- reading

def read_records(root: Path) -> tuple[dict[str, dict], list[str]]:
    findings, problems = {}, []
    for p in sorted((root / RECORDS).iterdir()):
        try:
            f, errs = record_problems(p.name, p.read_bytes().decode("utf8"))
        except (OSError, UnicodeDecodeError) as e:
            f, errs = None, [f"{RECORDS}/{p.name}: {e}"]
        problems += errs
        if not errs:
            findings[f["id"]] = f
    return findings, problems


def load(root: Path = ROOT, default=None) -> list[dict]:
    """Every finding in id order, from the records. A tree without records (from before MH-958, or a fixture) is read
    from its findings.json; one without either gives `default`, or fails when that is None."""
    root = Path(root)
    if (root / RECORDS).is_dir():
        findings, problems = read_records(root)
        if problems:
            raise StoreError("\n".join(problems))
        return [findings[i] for i in sorted(findings)]
    if not (root / AGGREGATE).exists() and default is not None:
        return default
    return parse((root / AGGREGATE).read_text(encoding="utf8"), AGGREGATE)


def git(root: Path, *args: str, ok: tuple[int, ...] = (0,), data: bytes | None = None) -> bytes:
    r = subprocess.run(["git", *args], cwd=root, input=data, capture_output=True)
    if r.returncode not in ok:
        raise StoreError(f"git {' '.join(args[:3])}: {r.stderr.decode(errors='replace').strip()}")
    return r.stdout


def rev(root: Path, name: str) -> str | None:
    r = subprocess.run(["git", "rev-parse", "--verify", "-q", name + "^{commit}"], cwd=root, capture_output=True, text=True)
    return r.stdout.strip() or None


def merge_base(root: Path, a: str, b: str) -> str | None:
    return git(root, "merge-base", a, b, ok=(0, 1)).decode().strip() or None


class Side(NamedTuple):
    """The findings of one commit."""
    records: dict[str, str] | None    # file name -> text; None before MH-958
    raw: str | None                   # findings.json

    def findings(self, name: str) -> dict[str, dict]:
        if self.records is None:
            return from_list(self.raw, f"{name}:{AGGREGATE}") if self.raw is not None else {}
        out, problems = {}, []
        for file, text in self.records.items():
            f, errs = record_problems(file, text)
            problems += [f"{name}:{e}" for e in errs]
            if not errs:
                out[f["id"]] = f
        if problems:
            raise StoreError("\n".join(problems))
        return out


def side(root: Path, commit: str) -> Side:
    shown = subprocess.run(["git", "show", f"{commit}:{AGGREGATE}"], cwd=root, capture_output=True)
    raw = shown.stdout.decode("utf8", "replace") if shown.returncode == 0 else None
    if not git(root, "ls-tree", commit, RECORDS):
        return Side(None, raw)
    with tarfile.open(fileobj=io.BytesIO(git(root, "archive", "--format=tar", commit, RECORDS))) as tar:
        return Side({Path(m.name).name: tar.extractfile(m).read().decode("utf8", "replace") for m in tar if m.isfile()}, raw)


# ---------------------------------------------------------------------------------------- checks

def published_problems(root: Path, findings: dict[str, dict]) -> list[str]:
    """An id on main stays, and stays the same finding. Compared with the commit the branch has from main; nothing is
    compared where that is not known (CI's shallow checkout; the merge queue's integrate.py --merge knows it)."""
    if not (rev(root, "HEAD") and rev(root, MAIN)):
        return []
    base = merge_base(root, "HEAD", MAIN)
    if not base:
        return []
    out = []
    for i, old in side(root, base).findings(base[:10]).items():
        if i not in findings:
            out.append(f"{i}: is on main and has no record here: a published finding is rejected, never removed or renumbered")
        else:
            out += [f"{i}: {k} was {old.get(k)!r} on main: a published id keeps its finding; take a new id"
                    for k in FIXED if findings[i].get(k) != old.get(k)]
    return out


def hand_edits(root: Path, findings: dict[str, dict]) -> list[str]:
    """Entries of the findings.json on disk that building would lose: neither a record nor just an older version."""
    path = root / AGGREGATE
    if not path.exists() or path.read_text(encoding="utf8", errors="replace") == render(findings):
        return []
    try:
        disk = from_list(path.read_text(encoding="utf8"), AGGREGATE)
    except (StoreError, UnicodeDecodeError) as e:
        return [f"{e}\n  it is generated: restore it with git checkout HEAD -- {AGGREGATE}, or adopt what was edited ({HELP})"]
    left = {i for i, f in disk.items() if f != findings.get(i)}
    head = rev(root, "HEAD") if (root / ".git").exists() else None
    if left and head:
        main = rev(root, MAIN)
        for commit in dict.fromkeys(filter(None, (head, rev(root, "MERGE_HEAD"), main, main and merge_base(root, head, main)))):
            s = side(root, commit)
            try:
                known = s.findings(commit[:10])
            except StoreError:
                continue
            if commit == head:      # a record changed since HEAD: its entry is an older build
                left -= {i for i in left if i in findings and findings[i] != known.get(i) and s.records is not None}
            if s.raw == render(known) and (s.records is not None or commit != head):
                left -= {i for i in left if disk[i] == known.get(i)}
            if not left:
                return []
    if not left:
        return []
    names = ", ".join(sorted(left)[:20]) + (f" and {len(left) - 20} more" if len(left) > 20 else "")
    return [f"{AGGREGATE} has entries that are not in {RECORDS}/ and would be lost: {names}\n"
            "  edited by hand: make the change with findings_store.py add or update, then git checkout HEAD -- "
            f"{AGGREGATE}\n  after merging main into a branch begun before MH-958: python3 scripts/findings_store.py adopt "
            f"HEAD (merge still open) or HEAD^1 (merge committed)\n  the records are right: git checkout {MAIN} -- {AGGREGATE}, "
            f"then build again ({HELP})"]


def adopted_file(root: Path) -> Path:
    return root / git(root, "rev-parse", "--git-path", "findings-adopted").decode().strip()


def open_merge_problems(root: Path) -> list[str]:
    """An open merge with a side from before MH-958 whose finding changes nobody took over."""
    other = rev(root, "MERGE_HEAD") if (root / ".git").exists() else None
    if not other:
        return []
    old = [c for c in (rev(root, "HEAD"), other) if not git(root, "ls-tree", c, RECORDS)]
    if len(old) != 1:
        return []
    marker = adopted_file(root)
    if marker.exists() and marker.read_text().strip() == old[0]:
        return []
    return [f"the merge has a side from before MH-958 ({old[0][:10]}); take over its finding changes first: "
            f"python3 scripts/findings_store.py adopt {old[0][:10]}"]


def input_problems(root: Path, writing: bool) -> list[str]:
    """Why findings.json cannot be built. `writing`: also what building it would lose."""
    if not (root / RECORDS).is_dir():
        return [f"{RECORDS}/ is missing: it holds the findings ({HELP})"]
    findings, problems = read_records(root)
    if problems:
        return problems
    problems = published_problems(root, findings)
    return problems or (writing and (open_merge_problems(root) or hand_edits(root, findings))) or []


# ---------------------------------------------------------------------------------------- writing

def write(path: Path, text: str, new: bool = False) -> None:
    if new:
        with open(path, "x", encoding="utf8", newline="\n") as f:     # never over a file that is there
            f.write(text)
        return
    tmp = path.with_name(f".{path.name}.{os.getpid()}.tmp")
    tmp.write_text(text, encoding="utf8", newline="\n")
    tmp.replace(path)


def build(root: Path, check: bool = False) -> int:
    problems = input_problems(root, writing=not check)
    if problems:
        print("\n".join(problems))
        return 1
    findings, _ = read_records(root)
    text, path = render(findings), root / AGGREGATE
    current = path.exists() and path.read_bytes() == text.encode("utf8")
    if check and not current:
        print(f"{AGGREGATE} is stale: run python3 scripts/findings_store.py build")
        return 1
    if not current:
        write(path, text)
    print(f"{len(findings)} findings, {AGGREGATE} is current")
    return 0


def require(problems: list[str]) -> None:
    if problems:
        raise StoreError("\n".join(problems) + "\nnothing was written")


def validate(root: Path, findings: list[dict]) -> None:
    """The rules of check_findings.py on these findings, with the modules that exist (the import index is generated)."""
    require([p for f in findings for p in shape_problems(str(f.get("id") if isinstance(f, dict) else "finding"), f)])
    import check_findings as rules
    imports = {f"BihLaw.Findings.{p.stem}" for p in (root / "BihLaw/Findings").glob("*.lean")}
    corpus, problems = rules.Corpus(root / "corpus"), []
    for f in findings:
        rules.check_finding(f["id"], f, imports, problems)
        rules.check_quotes(f["id"], f, corpus, problems)
    require(problems)


def add(root: Path, value) -> list[str]:
    new = value if isinstance(value, list) else [value]
    if not new or not all(isinstance(f, dict) and re.fullmatch(r"MH-\d+", str(f.get("found_in"))) for f in new):
        raise StoreError("each finding needs found_in (MH-123)")
    require(input_problems(root, writing=True))
    have, _ = read_records(root)
    given = [f["id"] for f in new if "id" in f]
    require([f"{i}: is in {RECORDS}/ already; a finding is never overwritten: update it, or take a new id"
             for i in sorted(set(given) & set(have))]
            + [f"{i}: given twice" for i in sorted({i for i in given if given.count(i) > 1})]
            + [f"{i}: id must look like BIH-0001" for i in given if not ID.fullmatch(str(i))])
    validate(root, [f if "id" in f else {"id": "BIH-0000", **f} for f in new])    # before an id is taken
    ready = []
    with ledger() as taken:
        for f in new:
            if "id" in f:
                claim(root, taken, f["id"], f["found_in"])
        missing = [f for f in new if "id" not in f]
        # one take for all: each scans every worktree and unmerged branch, with the ledger locked
        free = iter(take(root, taken, len(missing), "") if missing else [])
        for f in new:
            if "id" not in f:
                f = {"id": next(free), **f}
                taken[f["id"]] = f["found_in"]
            ready.append(f)
    for f in ready:
        write(root / RECORDS / f"{f['id']}.json", dump(f), new=True)
    return [f["id"] for f in ready]


def patched(old, patch):
    """RFC 7386: objects merge, null removes, anything else replaces."""
    if not isinstance(patch, dict):
        return patch
    out = dict(old) if isinstance(old, dict) else {}
    for k, v in patch.items():
        if v is None:
            out.pop(k, None)
        else:
            out[k] = patched(out.get(k), v)
    return out


def update(root: Path, fid: str, patch) -> list[str]:
    """The names of the changed fields."""
    path = root / RECORDS / f"{fid}.json"
    if not ID.fullmatch(fid) or not path.exists():
        raise StoreError(f"{fid}: no such finding")
    if not isinstance(patch, dict):
        raise StoreError("the change must be a JSON object of fields")
    old = parse(path.read_text(encoding="utf8"), str(path.relative_to(root)))
    new = patched(old, patch)
    require([f"{fid}: {k} cannot be changed" for k in FIXED if new.get(k) != old.get(k)])
    validate(root, [new])
    write(path, dump(new))
    return sorted(k for k in {*old, *new} if old.get(k) != new.get(k))


def withdraw(root: Path, fid: str) -> None:
    path = root / RECORDS / f"{fid}.json"
    if not ID.fullmatch(fid) or not path.exists():
        raise StoreError(f"{fid}: no such finding")
    main = rev(root, MAIN)
    if not main:
        raise StoreError(f"{MAIN} is not known here, so nobody can say that {fid} is unpublished")
    if any(fid in side(root, c).findings(c[:10]) for c in {main, merge_base(root, "HEAD", main) or main}):
        raise StoreError(f"{fid}: is on main: set status rejected with rejected_reason; it keeps its id")
    require(input_problems(root, writing=True))
    path.unlink()
    write(root / AGGREGATE, render(read_records(root)[0]))


def migrate(root: Path) -> int:
    if (root / RECORDS).exists():
        raise StoreError(f"{RECORDS}/ exists already")
    raw = (root / AGGREGATE).read_text(encoding="utf8")
    findings = from_list(raw, AGGREGATE)
    require([p for i, f in findings.items() for p in shape_problems(i, f)])
    if render(findings) != raw:
        raise StoreError(f"{AGGREGATE} is not in the generated format: the build would not give it back byte for byte")
    (root / RECORDS).mkdir()
    for i, f in findings.items():
        write(root / RECORDS / f"{i}.json", dump(f), new=True)
    if render(read_records(root)[0]) != raw:
        raise StoreError("the records do not give the same findings.json")
    return len(findings)


# ---------------------------------------------------------------------------------------- branches from before MH-958

def merge_texts(ours: str, base: str, theirs: str, dump=dump) -> tuple[str, bool]:
    """(the three-way merge as git makes it, whether it is clean)."""
    with tempfile.TemporaryDirectory() as tmp:
        files = []
        for name, text in (("ours", ours), ("base", base), ("theirs", theirs)):
            files.append(Path(tmp, name))
            files[-1].write_text(text, encoding="utf8")
        r = subprocess.run(["git", "merge-file", "-p", "-L", "ours", "-L", "base", "-L", "theirs", *map(str, files)],
                           capture_output=True)
    text = r.stdout.decode("utf8")
    try:
        return text, r.returncode == 0 and dump(parse(text, "merge")) == text
    except StoreError:
        return text, False


def adopt(root: Path, commit: str, base: str | None = None) -> tuple[list[str], list[str]]:
    """Merges what `commit`, whose findings.json is still the source, changed since `base` into the records, as git would
    if it had records too. (ids taken, ids in conflict: left unmerged in the index, to settle and git add.)"""
    old = rev(root, commit)
    if not old:
        raise StoreError(f"{commit} is not a commit here")
    theirs = side(root, old)
    if theirs.records is not None:
        raise StoreError(f"{commit} has {RECORDS}/ already: nothing to take over")
    if not base:
        other = rev(root, "MERGE_HEAD")
        other = {old: rev(root, "HEAD")}.get(other, other) or rev(root, MAIN)
        base = other and merge_base(root, old, other)
    if not base:
        raise StoreError(f"no common ancestor of {commit} and {MAIN}")
    before, after = side(root, base).findings(base[:10]), theirs.findings(old[:10])
    ours, problems = read_records(root)
    problems += [f"{i}: {commit} removed a finding that was on main; it stays: restore it there" for i in sorted(set(before) - set(after))]
    problems += [p for i, f in after.items() if f != before.get(i) for p in shape_problems(i, f)]
    require(problems)
    taken, conflicts, writes = [], [], {}
    for i, f in after.items():
        mine, was = ours.get(i), before.get(i)
        if f == was or f == mine:
            continue
        if mine == was:
            writes[i], ours[i] = dump(f), f
            taken.append(i)
            continue
        if mine is None:
            raise StoreError(f"{i}: has no record here but was on main\nnothing was written")
        text, clean = merge_texts(dump(mine), dump(was) if was else "", dump(f))
        writes[i] = text
        if clean and was:
            ours[i] = parse(text, i)
            taken.append(i)
        else:
            conflicts.append(i)
    for i, text in writes.items():
        write(root / RECORDS / f"{i}.json", text)
    write(root / AGGREGATE, render(ours))        # a finding in conflict: as the records had it
    git(root, "add", "--", AGGREGATE, *(f"{RECORDS}/{i}.json" for i in taken))
    index = ""
    for i in conflicts:
        path = f"{RECORDS}/{i}.json"
        index += f"0 {'0' * 40}\t{path}\n"
        for stage, f in ((1, before.get(i)), (2, ours[i]), (3, after[i])):
            if f is not None:
                blob = git(root, "hash-object", "-w", "--stdin", data=dump(f).encode("utf8")).decode().strip()
                index += f"100644 {blob} {stage}\t{path}\n"
    if index:
        git(root, "update-index", "--index-info", data=index.encode("utf8"))
    adopted_file(root).write_text(old + "\n")
    return taken, conflicts


def merge_side_problems(root: Path, commit: str) -> list[str]:
    """A side of a merge must have built its findings.json, or a hand edit there would be lost without a word."""
    s = side(root, commit)
    if s.records is None:
        return []
    try:
        if s.raw == render(s.findings(commit[:10])):
            return []
    except StoreError as e:
        return str(e).splitlines()
    return [f"{commit[:10]}: {AGGREGATE} is not what its records give: on that branch run python3 scripts/integrate.py and "
            "commit, then merge"]


def settle_merge(root: Path, head: str, other: str, base: str | None) -> tuple[list[str], list[str]]:
    """After `git merge --no-commit`: findings.json from a side that has records, then `adopt` for a side without."""
    old = [c for c in (head, other) if not git(root, "ls-tree", c, RECORDS)]
    if len(old) == 2:
        return [], []
    git(root, "checkout", "-f", other if head in old else head, "--", AGGREGATE)
    return adopt(root, old[0], base) if old else ([], [])


# ---------------------------------------------------------------------------------------- ids

def state_dir() -> Path:
    return Path(os.environ.get("BIH_FINDING_IDS_DIR") or Path.home() / ".local/state/bih-law-finding-ids")


@contextlib.contextmanager
def ledger(name: str = "taken.jsonl"):
    """The ids taken on this host (id -> issue), under a lock. What the block adds is kept."""
    folder = state_dir()
    folder.mkdir(parents=True, exist_ok=True, mode=0o700)
    with open(folder / name, "a+", encoding="utf8") as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        f.seek(0)
        taken = {e["id"]: e["issue"] for e in map(json.loads, filter(str.strip, f))}
        before = set(taken)
        yield taken
        f.write("".join(json.dumps({"id": i, "issue": taken[i]}) + "\n" for i in taken if i not in before))


def trees_and_refs(root: Path) -> tuple[list[Path], list[str]]:
    """Every worktree of this repository; origin/main and every branch not merged into it, local or fetched."""
    if not rev(root, "HEAD"):
        return [root], []
    lines = git(root, "worktree", "list", "--porcelain").decode().splitlines()
    trees = list({root, *(Path(x[9:]) for x in lines if x.startswith("worktree "))})
    merged = ["--no-merged", MAIN] if rev(root, MAIN) else []
    refs = git(root, "for-each-ref", "--format=%(refname)", *merged, "refs/heads", "refs/remotes").decode().split()
    return trees, refs + ([MAIN] if merged else [])


def used_ids(root: Path) -> set[str]:
    """Ids in any worktree of this repository and on any branch not merged yet, local or fetched."""
    found: set[str] = set()
    in_list = r'"id": "(BIH-[0-9]{4})"'

    def of(names: list[str], text) -> None:
        records = {Path(n).stem for n in names if ID.fullmatch(Path(n).stem)}
        found.update(records or re.findall(in_list, text()))
    trees, refs = trees_and_refs(root)
    for t in trees:
        of([p.name for p in (t / RECORDS).glob("*.json")],
           lambda: (t / AGGREGATE).read_text(encoding="utf8", errors="replace") if (t / AGGREGATE).exists() else "")
    for r in refs:
        of(git(root, "ls-tree", "--name-only", r, RECORDS + "/").decode().splitlines(),
           lambda: git(root, "grep", "-hE", in_list, r, "--", AGGREGATE, ok=(0, 1)).decode("utf8", "replace"))
    return found


def take(root: Path, taken: dict[str, str], n: int, issue: str) -> list[str]:
    """The next n ids after every id used or taken; gaps stay, since an old id may be cited somewhere."""
    last = max((int(i[4:]) for i in used_ids(root) | set(taken)), default=0)
    if last + n > 9999:
        raise StoreError("no four-digit id is free: the id format must be extended first")
    ids = [f"BIH-{k:04}" for k in range(last + 1, last + n + 1)]
    taken.update(dict.fromkeys(ids, issue))
    return ids


def claim(root: Path, taken: dict[str, str], fid: str, issue: str) -> None:
    """An id given by the session: its own reservation, or free."""
    if taken.get(fid, issue) != issue:
        raise StoreError(f"{fid}: is reserved for {taken[fid]}; leave `id` out to get a free one\nnothing was written")
    if fid not in taken:
        if fid in used_ids(root):
            raise StoreError(f"{fid}: is used on another branch; leave `id` out to get a free one\nnothing was written")
        taken[fid] = issue


# ---------------------------------------------------------------------------------------- command line

def fetch(root: Path) -> None:
    """Best effort: branches pushed from elsewhere. A missed one is caught when it is merged: same file, both added."""
    with contextlib.suppress(OSError, subprocess.TimeoutExpired):
        subprocess.run(["git", "fetch", "-q", "origin"], cwd=root, capture_output=True, timeout=60)


def read_input(name: str):
    return parse(sys.stdin.read() if name == "-" else Path(name).read_text(encoding="utf8"), name)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="command", required=True)
    p = sub.add_parser("reserve", help="take free ids for an issue")
    p.add_argument("count", type=int)
    p.add_argument("--issue", required=True)
    sub.add_parser("add", help="add new findings").add_argument("file")
    p = sub.add_parser("update", help="change fields of a finding")
    p.add_argument("id")
    p.add_argument("file")
    sub.add_parser("withdraw", help="remove a finding not on main yet").add_argument("id")
    sub.add_parser("build", help="write findings.json").add_argument("--check", action="store_true")
    sub.add_parser("adopt", help="take over the changes of a commit from before MH-958").add_argument("rev")
    sub.add_parser("migrate", help="split findings.json into records")
    args = ap.parse_args(argv)
    sys.path.insert(0, str(ROOT / "scripts"))
    try:
        if args.command == "build":
            if not args.check and os.environ.get("GITHUB_ACTIONS") == "true":
                raise StoreError("refused in CI: rewriting would hide a stale file; use --check")
            return build(ROOT, args.check)
        if args.command == "reserve":
            if not 1 <= args.count <= 100 or not re.fullmatch(r"MH-\d+", args.issue):
                raise StoreError("give a count from 1 to 100 and --issue MH-123")
            fetch(ROOT)
            with ledger() as taken:
                print("\n".join(take(ROOT, taken, args.count, args.issue)))
            return 0
        if args.command == "add":
            value = read_input(args.file)
            fetch(ROOT)
            print("added " + ", ".join(add(ROOT, value)))
        elif args.command == "update":
            print(f"{args.id}: changed " + (", ".join(update(ROOT, args.id, read_input(args.file))) or "nothing"))
        elif args.command == "withdraw":
            withdraw(ROOT, args.id)
            print(f"{args.id}: removed; its id is not used again")
        elif args.command == "migrate":
            print(f"{migrate(ROOT)} records written; findings.json is unchanged")
        elif args.command == "adopt":
            taken, conflicts = adopt(ROOT, args.rev)
            print(f"taken over: {', '.join(taken) or 'nothing'}")
            if conflicts:
                print("changed on both sides, or an id both took; read both, settle and git add each:")
                print("\n".join(f"  {RECORDS}/{i}.json" for i in conflicts))
            print("then: python3 scripts/integrate.py")
            return 1 if conflicts else 0
        return build(ROOT)
    except (StoreError, OSError) as e:
        print(e)
        return 1


if __name__ == "__main__":
    sys.exit(main())
