#!/usr/bin/env python3
"""Targeted reads of the large files (MH-637, MH-639): findings, provisions, articles, an act's contents.

`findings/findings.json`, generated from the files of `findings/records/`, is about 8 MB and an act's `articles.jsonl` can
be hundreds of kilobytes; reading
them whole costs a session most of its context. This prints only what was asked for.

  show.py finding BIH-0123 [BIH-0124 …]          the whole finding, as JSON (several ids: a JSON list)
  show.py finding BIH-0123 --fields title,norms  some fields
  show.py finding BIH-0123 --blind               only what a cross-check session may see before its own
                                                 module is committed (docs/method/cross-check.md): id, title,
                                                 kind, scope, status, the cited provisions without quotes,
                                                 and a defect kind's claim (`defect`)
  show.py findings --act corpus/fbih/zakon-o-radu [--status candidate] [--kind dead_rule]
                                                 one line per finding: id, status, kind, title
  show.py article corpus/fbih/zakon-o-radu "čl. 12 st. 1" [--norms]
                                                 the provision as the quote check reads it (a point with its
                                                 paragraph's lead-in); --norms adds the norms.jsonl entries
                                                 of the article
  show.py article corpus/fbih/zakon-o-radu "čl. 12" --whole
                                                 the whole article, every paragraph
  show.py articles corpus/fbih/zakon-o-radu 12 13 "Prilog 1"
                                                 whole entries ("12" means "čl. 12"), in the order given
  show.py articles corpus/fbih/zakon-o-radu [--from 12] [--to 40]
                                                 whole entries in file order (all of them without --from/--to)
  show.py toc corpus/fbih/zakon-o-radu           one line per entry: name, paragraphs, characters, heading;
                                                 each part once, on a "# " line above its entries
  show.py search "otkaz|otkaže" corpus/fbih/zakon-o-radu [more act dirs] [--case] [--width 400]
                                                 the paragraphs matching a regular expression (case-insensitive
                                                 unless --case), each with its act, entry and paragraph number

`articles` and `search` print at most --max-bytes bytes (default 27,000: the CLI saves a tool result over about
30,000 bytes, only some 17,000 characters of a Cyrillic act, to a file and shows a 2,000-character preview, which then
has to be read again). When more is left they end with the command that prints the next page; nothing is cut inside an
entry, so an entry longer than the page is printed whole on a page of its own.
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import findings_store  # noqa: E402

# What a cross-check session may read of a finding before its own module is committed: the claim (title,
# kind, a defect kind's `defect`, as scripts/cross_check_issue.py prints it) and where the articles are. Never
# the explanation, the Lean modules, open terms (the first formalization's) or the quotes the first session chose.
BLIND_FIELDS = ("id", "title", "kind", "scope", "status", "defect")
BLIND_NORM_FIELDS = ("jurisdiction", "rank", "act", "gazette", "article", "url")


def load_findings() -> list[dict]:
    return findings_store.load(ROOT)


def blind(f: dict) -> dict:
    out = {k: f[k] for k in BLIND_FIELDS if k in f}
    out["norms"] = [{k: n[k] for k in BLIND_NORM_FIELDS if k in n} for n in f.get("norms", [])]
    return out


def act_dir(arg: str) -> Path:
    p = Path(arg)
    if not p.is_absolute():
        p = (Path.cwd() / p) if (Path.cwd() / p).exists() else ROOT / p
    if not (p / "articles.jsonl").exists():
        raise SystemExit(f"{arg}: no articles.jsonl there (give corpus/<jurisdiction>/<slug>)")
    return p.resolve()


def article_name(citation: str) -> str:
    """The entry a citation names: "čl. 12" of "čl. 12 st. 1 tač. 2"; other entries ("Amandman CXXIII") as given."""
    return " ".join(citation.split()[:2]) if citation.startswith("čl.") else citation


def cmd_finding(args) -> int:
    wanted = [x.strip() for x in args.fields.split(",") if x.strip()] if args.fields else None
    if wanted and args.blind and any(w not in BLIND_FIELDS + ("norms",) for w in wanted):
        print("--blind shows only: " + ", ".join(BLIND_FIELDS + ("norms",)), file=sys.stderr)
        return 2
    by_id = {f.get("id"): f for f in load_findings()}
    missing = [i for i in args.id if i not in by_id]
    if missing:
        print(f"{', '.join(missing)}: no such finding", file=sys.stderr)
        return 1
    out = []
    for i in args.id:
        f = blind(by_id[i]) if args.blind else by_id[i]
        if wanted:
            f = {k: f[k] for k in ["id"] + wanted if k in f}
        out.append(f)
    print(json.dumps(out[0] if len(out) == 1 else out, ensure_ascii=False, indent=1))
    return 0


def cmd_findings(args) -> int:
    from check_findings import Corpus
    corpus = Corpus(ROOT / "corpus") if args.act else None
    target = act_dir(args.act) if args.act else None
    n = 0
    for f in load_findings():
        if args.status and f.get("status") != args.status:
            continue
        if args.kind and f.get("kind") != args.kind:
            continue
        if target and not any(corpus.act(norm)[0] and corpus.act(norm)[0].resolve() == target
                              for norm in f.get("norms", [])):
            continue
        n += 1
        print(f"{f['id']}  {f.get('status', ''):9}  {f.get('kind', ''):19}  {f.get('title', '')}")
    print(f"({n} findings)", file=sys.stderr)
    return 0


def cmd_article(args) -> int:
    from check_findings import provision_texts
    act = act_dir(args.act)
    articles = [json.loads(line) for line in (act / "articles.jsonl").read_text(encoding="utf8").splitlines()
                if line.strip()]
    if args.whole:
        name = article_name(args.citation)
        entries = [a for a in articles if a["article"] == name]
        if not entries:
            print(f"{name}: not an entry of {act.relative_to(ROOT)}", file=sys.stderr)
            return 1
        for a in entries:
            head = " · ".join(x for x in (a.get("part"), a.get("heading")) if x)
            print(f"{a['article']}" + (f"  ({head})" if head else ""))
            for i, p in enumerate(a["paragraphs"], 1):
                print(f"[{i}] {p}")
    else:
        texts, _, why = provision_texts(articles, args.citation)
        if not texts:
            print(f"{args.citation}: {why}", file=sys.stderr)
            return 1
        for t in texts:
            print(t)
            print()
    if args.norms:
        path = act / "norms.jsonl"
        if not path.exists():
            print("(no norms.jsonl)", file=sys.stderr)
            return 0
        art = article_name(args.citation)
        for line in path.read_text(encoding="utf8").splitlines():
            if not line.strip():
                continue
            norm = json.loads(line)
            cited = str(norm.get("article", ""))
            if cited == art or cited.startswith(art + " "):
                print(json.dumps(norm, ensure_ascii=False))
    return 0


PAGE_BYTES = 27000


def load_articles(act: Path) -> list[dict]:
    return [json.loads(line) for line in (act / "articles.jsonl").read_text(encoding="utf8").splitlines()
            if line.strip()]


def entry_name(arg: str) -> str:
    """"12" and "12a" mean "čl. 12" and "čl. 12a"; a citation names its article; other names as given."""
    arg = arg.strip()
    if arg[:1].isdigit():
        return "čl. " + arg
    return article_name(arg)


def render_entry(a: dict) -> str:
    head = " · ".join(x for x in (a.get("part"), a.get("heading")) if x)
    lines = [f"== {a['article']}" + (f"  ({head})" if head else "")]
    lines += [f"[{i}] {p}" for i, p in enumerate(a.get("paragraphs", []), 1)]
    return "\n".join(lines) + "\n"


def shell_quote(arg: str) -> str:
    return arg if all(c.isalnum() or c in "/._-" for c in arg) else "'" + arg.replace("'", "'\\''") + "'"


def print_paged(blocks: list[tuple[str, str]], max_bytes: int, next_cmd) -> None:
    """Print blocks until the next would pass max_bytes (the first is always printed); then the next command."""
    used = 0
    for i, (key, text) in enumerate(blocks):
        if i and used + len(text.encode("utf8")) > max_bytes:
            print(f"… {len(blocks) - i} more; next page: {next_cmd(key)}")
            return
        sys.stdout.write(text)
        used += len(text.encode("utf8"))


def rel(act: Path) -> str:
    try:
        return str(act.relative_to(ROOT))
    except ValueError:
        return str(act)


def cmd_articles(args) -> int:
    act = act_dir(args.act)
    articles = load_articles(act)
    names = [a["article"] for a in articles]
    if args.entries and (args.start or args.end):
        print("give entries or --from/--to, not both", file=sys.stderr)
        return 2
    if args.entries:
        chosen = []
        for e in args.entries:
            name = entry_name(e)
            hits = [a for a in articles if a["article"] == name]
            if not hits:
                print(f"{name}: not an entry of {rel(act)}", file=sys.stderr)
                return 1
            chosen += hits
    else:
        lo, hi = 0, len(articles) - 1
        for flag, value in (("--from", args.start), ("--to", args.end)):
            if value and entry_name(value) not in names:
                print(f"{flag} {entry_name(value)}: not an entry of {rel(act)}", file=sys.stderr)
                return 1
        if args.start:
            lo = names.index(entry_name(args.start))
        if args.end:
            hi = len(names) - 1 - names[::-1].index(entry_name(args.end))
        chosen = articles[lo:hi + 1]
    blocks = [(a["article"], render_entry(a)) for a in chosen]

    def next_cmd(key):
        base = f"python3 scripts/show.py articles {rel(act)} "
        if args.entries:
            rest = [shell_quote(e) for e in args.entries[[entry_name(e) for e in args.entries].index(key):]]
            return base + " ".join(rest)
        return base + f"--from {shell_quote(key)}" + (f" --to {shell_quote(entry_name(args.end))}" if args.end else "")
    print_paged(blocks, args.max_bytes, next_cmd)
    return 0


def cmd_toc(args) -> int:
    act = act_dir(args.act)
    part = None
    for a in load_articles(act):
        if a.get("part") != part:   # once, above its entries: on every line it doubled a long act's list
            part = a.get("part")
            print(f"# {part or '(no part)'}")
        paras = a.get("paragraphs", [])
        print(f"{a['article']:12} {len(paras):>3} ¶ {sum(map(len, paras)):>6} ch  {a.get('heading') or ''}".rstrip())
    return 0


def cmd_search(args) -> int:
    try:
        rx = re.compile(args.pattern, 0 if args.case else re.IGNORECASE)
    except re.error as e:
        print(f"bad pattern: {e}", file=sys.stderr)
        return 2
    blocks = []
    for arg in args.acts:
        act = act_dir(arg)
        for a in load_articles(act):
            for i, p in enumerate(a.get("paragraphs", []), 1):
                m = rx.search(p)
                if not m:
                    continue
                text = p
                if len(p) > args.width:
                    lo = max(0, min(m.start() - args.width // 3, len(p) - args.width))
                    text = ("…" if lo else "") + p[lo:lo + args.width] + ("…" if lo + args.width < len(p) else "")
                blocks.append((len(blocks), f"{rel(act)} {a['article']} [{i}] {text}\n"))
    if not blocks:
        print("(no match)", file=sys.stderr)
        return 1

    def next_cmd(key):
        return f"(narrow the pattern or the acts; {len(blocks) - key} of {len(blocks)} matches not shown)"
    print_paged(blocks, args.max_bytes, next_cmd)
    return 0


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0],
                                 formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("finding", help="one finding by id")
    p.add_argument("id", nargs="+")
    p.add_argument("--fields", help="comma-separated top-level fields (id is always shown)")
    p.add_argument("--blind", action="store_true", help="only what a cross-check may see before its module")
    p.set_defaults(run=cmd_finding)
    p = sub.add_parser("findings", help="list findings: id, status, kind, title")
    p.add_argument("--act", help="only findings citing this act directory")
    p.add_argument("--status")
    p.add_argument("--kind")
    p.set_defaults(run=cmd_findings)
    p = sub.add_parser("article", help="one provision of an act")
    p.add_argument("act", help="corpus/<jurisdiction>/<slug>")
    p.add_argument("citation", help='as findings cite it: "čl. 12 st. 1 tač. 2"')
    p.add_argument("--whole", action="store_true", help="the whole article")
    p.add_argument("--norms", action="store_true", help="also the article's norms")
    p.set_defaults(run=cmd_article)
    p = sub.add_parser("articles", help="whole entries of an act, paged")
    p.add_argument("act", help="corpus/<jurisdiction>/<slug>")
    p.add_argument("entries", nargs="*", help='"12" (= "čl. 12"), "čl. 12a", "Prilog 1", …')
    p.add_argument("--from", dest="start", help="first entry, in file order")
    p.add_argument("--to", dest="end", help="last entry, in file order")
    p.add_argument("--max-bytes", "--max-chars", type=int, default=PAGE_BYTES)
    p.set_defaults(run=cmd_articles)
    p = sub.add_parser("toc", help="an act's entries: name, paragraphs, characters, part and heading")
    p.add_argument("act", help="corpus/<jurisdiction>/<slug>")
    p.set_defaults(run=cmd_toc)
    p = sub.add_parser("search", help="paragraphs matching a regular expression")
    p.add_argument("pattern")
    p.add_argument("acts", nargs="+", help="corpus/<jurisdiction>/<slug> …")
    p.add_argument("--case", action="store_true", help="case-sensitive")
    p.add_argument("--width", type=int, default=400, help="characters of each paragraph shown around the match")
    p.add_argument("--max-bytes", "--max-chars", type=int, default=PAGE_BYTES)
    p.set_defaults(run=cmd_search)
    args = ap.parse_args(argv)
    return args.run(args)


if __name__ == "__main__":
    sys.exit(main())
