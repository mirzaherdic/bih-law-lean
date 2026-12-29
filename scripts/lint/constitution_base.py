#!/usr/bin/env python3
"""The text of a cantonal constitution before its amendments, for the forward form of amendment.py (MH-2878):

  python3 scripts/lint/constitution_base.py k10|bpk|zdk|usk|tk|ks OUT_DIR

amendment.py ACT_PATH rebuilds the text before by undoing the edits, which these six acts do not allow: some edits do not record the
text they replaced. Their ingest recipes hold the first text anyway, so this runs the recipe up to the point where it applies the
edits and writes OUT_DIR/base.jsonl (the first text) and OUT_DIR/edits.json, after checking that the edits applied to the first text
give corpus/ word for word. It changes nothing in corpus/ but raw/ (not in git), where the recipe keeps the files it fetches. Then:

  python3 scripts/lint/amendment.py --base OUT_DIR/base.jsonl --meta corpus/ACT/meta.json --edits OUT_DIR/edits.json --rel ACT

Python 3 standard library (usk and tk: also pypdf, as their recipe).
"""
import copy
import importlib
import json
import logging
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts" / "corpus"))
import amend  # noqa: E402

RECIPES = {
    "k10": ("k10_zp_constitutions", "canton-10/ustav-hercegbosanske-zupanije"),
    "bpk": ("zdk_bpk_constitutions", "canton-bosansko-podrinjski/ustav-bosansko-podrinjskog-kantona-gorazde"),
    "zdk": ("zdk_bpk_constitutions", "canton-zenicko-dobojski/ustav-zenicko-dobojskog-kantona"),
    "usk": ("usk_tk_constitutions", "canton-unsko-sanski/ustav-unsko-sanskog-kantona"),
    "tk": ("usk_tk_constitutions", "canton-tuzlanski/ustav-tuzlanskog-kantona"),
    "ks": ("ks_constitution_government", "canton-sarajevo/ustav-kantona-sarajevo"),
}


class Reached(Exception):
    """The recipe has come to amend.apply."""


def before_and_edits(key: str) -> tuple[list[dict], list[dict]]:
    recipe = importlib.import_module(RECIPES[key][0])
    if key in ("k10", "bpk"):               # their first text and edits are in git (scripts/corpus/transcribed/): nothing to fetch
        act = recipe.ACTS[key]
        path = ROOT / "scripts" / "corpus" / "amendments" / (RECIPES[key][1].replace("/", "-") + ".json")
        base = recipe.split(recipe.base_lines(act, b""), act["titles"]) if key == "k10" else recipe.base_articles(act, {})
        return base, json.loads(path.read_text(encoding="utf8"))
    apply = amend.apply

    def stop(articles, edits):
        raise Reached(copy.deepcopy(articles), edits)
    amend.apply = stop
    try:
        if key == "ks":
            recipe.build("constitution", False, True)
        else:
            recipe.build(recipe.ACTS[key], False, True)
    except Reached as r:
        return r.args
    finally:
        amend.apply = apply
    raise SystemExit(f"{key}: the recipe applied no edits")


def main() -> int:
    if len(sys.argv) != 3 or sys.argv[1] not in RECIPES:
        raise SystemExit(__doc__)
    logging.getLogger("pypdf").setLevel(logging.CRITICAL)      # it warns of every CFF font; only the text is used
    key, out = sys.argv[1], Path(sys.argv[2])
    base, edits = before_and_edits(key)
    after = copy.deepcopy(base)
    amend.apply(after, edits)
    stored = [json.loads(t) for t in (ROOT / "corpus" / RECIPES[key][1] / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    words = [[(a["article"], a["paragraphs"]) for a in side] for side in (after, stored)]
    if words[0] != words[1]:
        raise SystemExit(f"{key}: the edits applied to the first text do not give corpus/")
    out.mkdir(parents=True, exist_ok=True)
    (out / "base.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in base), encoding="utf8")
    (out / "edits.json").write_text(json.dumps(edits, ensure_ascii=False), encoding="utf8")
    print(f"{RECIPES[key][1]}: {len(base)} entries before, {len(edits)} edits; applied they give corpus/ word for word")
    return 0


if __name__ == "__main__":
    sys.exit(main())
