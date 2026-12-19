#!/usr/bin/env python3
"""Targeted reads of the large files (MH-637): one finding, one provision, a list of findings.

`findings/findings.json` is about 4 MB and an act's `articles.jsonl` can be hundreds of kilobytes; reading
them whole costs a session most of its context. This prints only what was asked for.

  show.py finding BIH-0123                       the whole finding, as JSON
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
"""
import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

# What a cross-check session may read of a finding before its own module is committed: the claim (title,
# kind, a defect kind's `defect`, as scripts/cross_check_issue.py prints it) and where the articles are. Never
# the explanation, the Lean modules, open terms (the first formalization's) or the quotes the first session chose.
BLIND_FIELDS = ("id", "title", "kind", "scope", "status", "defect")
BLIND_NORM_FIELDS = ("jurisdiction", "rank", "act", "gazette", "article", "url")


def load_findings() -> list[dict]:
    return json.loads((ROOT / "findings/findings.json").read_text(encoding="utf8"))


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
    found = [f for f in load_findings() if f.get("id") == args.id]
    if not found:
        print(f"{args.id}: no such finding", file=sys.stderr)
        return 1
    f = blind(found[0]) if args.blind else found[0]
    if args.fields:
        wanted = [x.strip() for x in args.fields.split(",") if x.strip()]
        if args.blind and any(w not in BLIND_FIELDS + ("norms",) for w in wanted):
            print("--blind shows only: " + ", ".join(BLIND_FIELDS + ("norms",)), file=sys.stderr)
            return 2
        f = {k: f[k] for k in wanted if k in f}
    print(json.dumps(f, ensure_ascii=False, indent=1))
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


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0],
                                 formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("finding", help="one finding by id")
    p.add_argument("id")
    p.add_argument("--fields", help="comma-separated top-level fields")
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
    args = ap.parse_args(argv)
    return args.run(args)


if __name__ == "__main__":
    sys.exit(main())
