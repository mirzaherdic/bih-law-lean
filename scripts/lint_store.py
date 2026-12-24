#!/usr/bin/env python3
"""The mechanical-error entries: one canonical file per act, and findings/lint.json generated from them (MH-1035).

  python3 scripts/lint_store.py build [--check]          writes (checks) findings/lint.json
  python3 scripts/lint_store.py adopt REV [--renumber]   takes over the lint entries of a commit from before MH-1035;
                                                         --renumber: its new ones whose id is taken here get a free one
  python3 scripts/lint_store.py migrate                  splits lint.json into files (once; also to redo it)

`findings/lint/<jurisdiction>/<act>.json` lists the entries of the act that prints the error, in id order; an act without
entries has no file. Only scripts/lint/run.py writes them (`save`), with ids from `take`. `findings/lint.json` holds all of
them in id order; never edit it. Counterpart of findings_store.py, whose git and merge helpers it uses; ids, conflicts and
branches from before the split: documentation/findings-storage.md, "Lint entries".
"""
import argparse
import io
import json
import os
import re
import sys
import tarfile
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parent))
import findings_store as fs  # noqa: E402
from findings_store import MAIN, StoreError, git, merge_base, rev  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
FILES = "findings/lint"
AGGREGATE = "findings/lint.json"
ID = re.compile(r"LINT-\d{5}")
FIXED = ("act", "category", "found_in")    # what makes a published id the same entry
LEDGER = "lint-taken.jsonl"                # beside the finding ids
HELP = 'documentation/findings-storage.md, "Lint entries"'


# ---------------------------------------------------------------------------------------- format

def dump(value) -> str:
    return json.dumps(value, ensure_ascii=False, indent=1) + "\n"


def number(e: dict) -> str:
    return e["id"]


def render(acts: dict[str, list[dict]]) -> str:
    return dump(sorted((e for es in acts.values() for e in es), key=number))


def by_id(acts: dict[str, list[dict]]) -> dict[str, dict]:
    return {e["id"]: e for es in acts.values() for e in es}


def file_of(act: str) -> str:
    return f"{FILES}/{act}.json"


def parse_list(text: str, name: str) -> list[dict]:
    entries = fs.parse(text, name)
    if not isinstance(entries, list) or not all(isinstance(e, dict) and ID.fullmatch(str(e.get("id")))
                                                and re.fullmatch(r"[^/]+/[^/]+", str(e.get("act"))) for e in entries):
        raise StoreError(f"{name}: must be a JSON array of entries, each with id (LINT-00001) and act")
    ids = [e["id"] for e in entries]
    repeated = sorted({i for i in ids if ids.count(i) > 1})
    if repeated:
        raise StoreError(f"{name}: duplicate id {', '.join(repeated)}")
    return entries


def split(entries: list[dict]) -> dict[str, list[dict]]:
    acts: dict[str, list[dict]] = {}
    for e in sorted(entries, key=number):
        acts.setdefault(e["act"], []).append(e)
    return acts


def read_files(texts: dict[str, str]) -> tuple[dict[str, list[dict]], list[str]]:
    """(entries by act, problems) of the act files, given by path under findings/lint/."""
    acts, problems, where = {}, [], {}
    for name, text in sorted(texts.items()):
        path, act = f"{FILES}/{name}", name.removesuffix(".json")
        try:
            entries = parse_list(text, path)
        except StoreError as e:
            problems.append(str(e))
            continue
        wrong = sorted({e["act"] for e in entries} - {act})
        if wrong or not name.endswith(".json"):
            problems.append(f"{path}: holds entries of {', '.join(wrong) or act}: the file is named after the act")
        elif not entries:
            problems.append(f"{path}: holds no entry: delete the file")
        elif text != dump(sorted(entries, key=number)):
            problems.append(f"{path}: not in the stored format (id order, one space of indent): run scripts/lint/run.py on the act")
        for e in entries:
            if e["id"] in where:
                problems.append(f"{e['id']}: is in {where[e['id']]} and in {path}: the entry that is not on main needs a new id: "
                                f"delete it from its file and run scripts/lint/run.py --issue MH-… on that act ({HELP})")
            where.setdefault(e["id"], path)
        acts[act] = entries
    return acts, problems


# ---------------------------------------------------------------------------------------- reading

def disk_files(root: Path) -> dict[str, str]:
    folder = root / FILES
    return {p.relative_to(folder).as_posix(): p.read_bytes().decode("utf8", "replace")
            for p in folder.rglob("*") if p.is_file()} if folder.is_dir() else {}


def load(root: Path = ROOT) -> list[dict]:
    """Every entry in id order, from the act files."""
    acts, problems = read_files(disk_files(Path(root)))
    if problems:
        raise StoreError("\n".join(problems))
    return sorted(by_id(acts).values(), key=number)


def raw_at(root: Path, commit: str) -> str | None:
    if not git(root, "ls-tree", commit, AGGREGATE):
        return None
    return git(root, "show", f"{commit}:{AGGREGATE}").decode("utf8", "replace")


def is_old(root: Path, commit: str) -> bool:
    """From before the split: entries in lint.json and no act files."""
    if git(root, "ls-tree", commit, FILES):
        return False
    raw = raw_at(root, commit)
    return raw is not None and raw.strip() not in ("", "[]")


def acts_at(root: Path, commit: str) -> dict[str, list[dict]]:
    """The entries of a commit by act, from whichever file was its source."""
    if is_old(root, commit):
        return split(parse_list(raw_at(root, commit), f"{commit[:10]}:{AGGREGATE}"))
    texts = {}
    if git(root, "ls-tree", commit, FILES):
        with tarfile.open(fileobj=io.BytesIO(git(root, "archive", "--format=tar", commit, FILES))) as tar:
            texts = {m.name.removeprefix(FILES + "/"): tar.extractfile(m).read().decode("utf8", "replace")
                     for m in tar if m.isfile()}
    acts, problems = read_files(texts)
    if problems:
        raise StoreError("\n".join(f"{commit[:10]}: {p}" for p in problems))
    return acts


# ---------------------------------------------------------------------------------------- checks

def published_problems(root: Path, acts: dict[str, list[dict]]) -> list[str]:
    """An id on main is not given to another entry. (An entry may go: its error was corrected.)"""
    base = rev(root, "HEAD") and rev(root, MAIN) and merge_base(root, "HEAD", MAIN)
    if not base:
        return []
    now = by_id(acts)
    return [f"{i}: {k} was {old.get(k)!r} on main: a published id keeps its entry; take a new id"
            for i, old in by_id(acts_at(root, base)).items() if i in now for k in FIXED if now[i].get(k) != old.get(k)]


def adopted_file(root: Path) -> Path:
    return root / git(root, "rev-parse", "--git-path", "lint-adopted").decode().strip()


def open_merge_problems(root: Path) -> list[str]:
    """An open merge with a side from before MH-1035 whose entries nobody took over."""
    other = rev(root, "MERGE_HEAD") if (root / ".git").exists() else None
    old = [c for c in (rev(root, "HEAD"), other) if is_old(root, c)] if other else []
    if len(old) != 1:
        return []
    marker = adopted_file(root)
    if marker.exists() and marker.read_text().strip() == old[0]:
        return []
    return [f"the merge has a side from before MH-1035 ({old[0][:10]}); take over its lint entries first: "
            f"python3 scripts/lint_store.py adopt {old[0][:10]}"]


def hand_edits(root: Path, acts: dict[str, list[dict]]) -> list[str]:
    """Entries of the lint.json on disk that building would lose: neither in the act files nor just an older version."""
    path = root / AGGREGATE
    if not path.exists() or path.read_bytes() == render(acts).encode("utf8"):
        return []
    try:
        disk = parse_list(path.read_bytes().decode("utf8", "replace"), AGGREGATE)
    except StoreError as e:
        return [f"{e}\n  it is generated: restore it with git checkout HEAD -- {AGGREGATE} ({HELP})"]
    now = by_id(acts)
    left = {e["id"]: e for e in disk if e != now.get(e["id"])}
    head = rev(root, "HEAD") if left and (root / ".git").exists() else None
    if head:
        main = rev(root, MAIN)
        for c in dict.fromkeys(filter(None, (head, rev(root, "MERGE_HEAD"), main, main and merge_base(root, head, main)))):
            if is_old(root, c):
                continue
            try:
                known = acts_at(root, c)
            except StoreError:
                continue
            ids = by_id(known)
            # an act file changed since HEAD: the entry on disk is an older build of it
            left = {i: e for i, e in left.items() if e != ids.get(i)
                    and not (c == head and known.get(e["act"]) != acts.get(e["act"]))}
    if not left:
        return []
    return [f"{AGGREGATE} has entries that are not in {FILES}/ and would be lost: {', '.join(sorted(left)[:20])}\n"
            f"  after merging main into a branch begun before MH-1035: python3 scripts/lint_store.py adopt HEAD (merge still "
            f"open) or HEAD^1 (merge committed)\n  the act files are right: git checkout {MAIN} -- {AGGREGATE}, then build again ({HELP})"]


def input_problems(root: Path, writing: bool) -> list[str]:
    """Why lint.json cannot be built. `writing`: also what building it would lose."""
    acts, problems = read_files(disk_files(root))
    problems = problems or published_problems(root, acts)
    return problems or (writing and (open_merge_problems(root) or hand_edits(root, acts))) or []


def merge_side_problems(root: Path, commit: str) -> list[str]:
    """A side of a merge must have built its lint.json, or a hand edit there would be lost without a word."""
    if is_old(root, commit):
        return []
    try:
        if (raw_at(root, commit) or dump([])) == render(acts_at(root, commit)):
            return []
    except StoreError as e:
        return str(e).splitlines()
    return [f"{commit[:10]}: {AGGREGATE} is not what its act files give: on that branch run python3 scripts/integrate.py and "
            "commit, then merge"]


# ---------------------------------------------------------------------------------------- writing

def build(root: Path, check: bool = False) -> int:
    problems = input_problems(root, writing=not check)
    if problems:
        print("\n".join(problems))
        return 1
    acts, _ = read_files(disk_files(root))
    text, path = render(acts), root / AGGREGATE
    if not path.exists() or path.read_bytes() != text.encode("utf8"):
        if check:
            print(f"{AGGREGATE} is stale: run python3 scripts/lint_store.py build")
            return 1
        fs.write(path, text)
    print(f"{len(by_id(acts))} lint entries, {AGGREGATE} is current")
    return 0


def write_act(root: Path, act: str, text: str | None) -> None:
    path = root / file_of(act)
    if text is None:
        path.unlink(missing_ok=True)
    elif not path.exists() or path.read_bytes() != text.encode("utf8"):
        path.parent.mkdir(parents=True, exist_ok=True)
        fs.write(path, text)


def save(root: Path, entries: list[dict], relinted: set[str]) -> None:
    """Writes the files of the acts linted, and lint.json. `input_problems` was asked before."""
    acts = split(entries)
    for act in sorted(relinted):
        write_act(root, act, dump(acts[act]) if act in acts else None)
    fs.write(root / AGGREGATE, render(read_files(disk_files(root))[0]))


def migrate(root: Path) -> int:
    if (root / FILES).exists():
        raise StoreError(f"{FILES}/ exists already")
    raw = (root / AGGREGATE).read_text(encoding="utf8")
    acts = split(parse_list(raw, AGGREGATE))
    if render(acts) != raw:
        raise StoreError(f"{AGGREGATE} is not in the generated format: the build would not give it back byte for byte")
    for act, entries in acts.items():
        write_act(root, act, dump(entries))
    return len(acts)


# ---------------------------------------------------------------------------------------- branches from before MH-1035

def adopt(root: Path, commit: str, base: str | None = None, renumber: bool = False) -> tuple[list[str], list[str], dict[str, str]]:
    """Merges what `commit`, whose lint.json is still the source, changed since `base` into the act files, as git would if
    it had them too. (acts taken over; acts in conflict, left unmerged in the index; ids changed, old -> new.)"""
    old = rev(root, commit)
    if not old:
        raise StoreError(f"{commit} is not a commit here")
    if not is_old(root, old):
        raise StoreError(f"{commit} has {FILES}/ already: nothing to take over")
    main = rev(root, MAIN)
    if not base:
        other = rev(root, "MERGE_HEAD")
        other = {old: rev(root, "HEAD")}.get(other, other) or main
        base = other and merge_base(root, old, other)
    if not base:
        raise StoreError(f"no common ancestor of {commit} and {MAIN}")
    before, after = acts_at(root, base), acts_at(root, old)
    ours, problems = read_files(disk_files(root))
    if problems:
        raise StoreError("\n".join(problems) + "\nnothing was written")

    here, was = by_id(ours), by_id(before)
    clash = [i for i, e in by_id(after).items() if i not in was and i in here and here[i]["act"] != e["act"]]
    new_ids: dict[str, str] = {}
    if clash:
        if main and merge_base(root, old, main) == old:
            raise StoreError(f"{', '.join(clash)}: taken by this branch and by main: delete yours from its act file, run "
                             f"scripts/lint/run.py --issue MH-… on that act and commit, then merge ({HELP})")
        if not renumber:
            raise StoreError(f"{', '.join(clash)}: taken by another entry on main: python3 scripts/lint_store.py adopt "
                             f"{commit[:10]} --renumber gives the entries of {commit[:10]} free ids\nnothing was written")
        with fs.ledger(LEDGER) as taken:
            new_ids = dict(zip(clash, take(root, taken, len(clash), "renumbered")))
        moved = [{**e, "id": new_ids[i], "lean": re.sub(r"lint_\d+$", "lint_" + new_ids[i][5:], str(e.get("lean", "")))}
                 if i in new_ids else e for i, e in by_id(after).items()]
        after = split(moved)

    def text(acts: dict[str, list[dict]], act: str) -> str | None:
        return dump(acts[act]) if act in acts else None

    done, conflicts, result = [], [], dict(ours)
    writes: dict[str, str | None] = {}
    for act in sorted({*before, *after}):
        a, b, c = text(ours, act), text(before, act), text(after, act)
        if c in (a, b):
            continue
        merged, clean = (c, True) if a == b else fs.merge_texts(a or "", b or "", c or "", dump) if a and c else (a or c, False)
        if clean and merged:
            clean = not read_files({f"{act}.json": merged})[1]
        writes[act] = merged
        (done if clean else conflicts).append(act)
        if clean:
            result.pop(act, None)
            if merged:
                result[act] = json.loads(merged)
    problems = read_files({f"{a}.json": dump(es) for a, es in result.items()})[1]
    if problems:
        raise StoreError("\n".join(problems) + "\nnothing was written")
    for act, t in writes.items():
        write_act(root, act, t)
    fs.write(root / AGGREGATE, render(result))        # an act in conflict: as its file had it
    git(root, "add", "-A", "--", AGGREGATE)
    index = ""
    for act in done + conflicts:
        path, sides = file_of(act), ((0, writes[act]),)
        if act in conflicts:
            sides = ((1, text(before, act)), (2, text(ours, act)), (3, text(after, act)))
        index += f"0 {'0' * 40}\t{path}\n"
        for stage, t in sides:
            if t is not None:
                blob = git(root, "hash-object", "-w", "--stdin", data=t.encode("utf8")).decode().strip()
                index += f"100644 {blob} {stage}\t{path}\n"
    if index:
        git(root, "update-index", "--index-info", data=index.encode("utf8"))
    adopted_file(root).write_text(old + "\n")
    return done, conflicts, new_ids


def settle_merge(root: Path, head: str, other: str, base: str | None) -> list[str]:
    """After `git merge --no-commit`: lint.json from a side that has act files, then `adopt` for a side without."""
    old = [c for c in (head, other) if is_old(root, c)]
    if len(old) == 2:
        return []
    source = other if head in old else head
    if raw_at(root, source) is not None:
        git(root, "checkout", "-f", source, "--", AGGREGATE)
    return adopt(root, old[0], base)[0] if old else []


# ---------------------------------------------------------------------------------------- ids

def used_ids(root: Path) -> set[str]:
    """Ids in any worktree of this repository and on any branch not merged yet, local or fetched."""
    trees, refs = fs.trees_and_refs(root)
    found: set[str] = set()
    for t in trees:
        files = [t / AGGREGATE, *(t / FILES).rglob("*.json")]
        for p in files:
            if p.is_file():
                found.update(re.findall(r'"id": "(LINT-\d{5})"', p.read_text(encoding="utf8", errors="replace")))
    if refs:
        out = git(root, "grep", "-hoE", '"id": "LINT-[0-9]{5}"', *refs, "--", AGGREGATE, FILES, ok=(0, 1)).decode()
        found.update(ID.findall(out))
    return found


def take(root: Path, taken: dict[str, str], n: int, issue: str) -> list[str]:
    """The next n ids after every id used or taken."""
    last = max((int(i[5:]) for i in used_ids(root) | set(taken)), default=0)
    if last + n > 99999:
        raise StoreError("no five-digit id is free: the id format must be extended first")
    ids = [f"LINT-{k:05}" for k in range(last + 1, last + n + 1)]
    taken.update(dict.fromkeys(ids, issue))
    return ids


def reserve(root: Path, n: int, issue: str, keep: bool = True) -> list[str]:
    """n free ids for the issue. `keep` False: the ids a run would get, for --dry-run; nothing is taken."""
    if not n:
        return []
    if not keep:
        return take(root, {}, n, issue)
    fs.fetch(root)
    with fs.ledger(LEDGER) as taken:
        return take(root, taken, n, issue)


# ---------------------------------------------------------------------------------------- command line

def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="command", required=True)
    sub.add_parser("build", help="write lint.json").add_argument("--check", action="store_true")
    p = sub.add_parser("adopt", help="take over the entries of a commit from before MH-1035")
    p.add_argument("rev")
    p.add_argument("--renumber", action="store_true", help="give its new entries free ids where theirs are taken")
    sub.add_parser("migrate", help="split lint.json into act files")
    args = ap.parse_args(argv)
    try:
        if args.command == "build":
            if not args.check and os.environ.get("GITHUB_ACTIONS") == "true":
                raise StoreError("refused in CI: rewriting would hide a stale file; use --check")
            return build(ROOT, args.check)
        if args.command == "migrate":
            print(f"{migrate(ROOT)} act files written; lint.json is unchanged")
            return build(ROOT)
        done, conflicts, new_ids = adopt(ROOT, args.rev, renumber=args.renumber)
        print(f"taken over: {', '.join(done) or 'nothing'}")
        for a, b in new_ids.items():
            files = git(ROOT, "grep", "-l", a, args.rev, "--", ".", ":!" + AGGREGATE, ":!FINDINGS.md",
                        ":!BihLaw/Lint/Generated", ok=(0, 1)).decode().split()
            print(f"{a} is now {b}" + (f"; change it in {', '.join(f.split(':', 1)[1] for f in files)}" if files else ""))
        if conflicts:
            print("changed on both sides; read both, settle and git add each:")
            print("\n".join(f"  {file_of(a)}" for a in conflicts))
        print("then: python3 scripts/integrate.py")
        return 1 if conflicts else 0
    except (StoreError, OSError) as e:
        print(e)
        return 1


if __name__ == "__main__":
    sys.exit(main())
