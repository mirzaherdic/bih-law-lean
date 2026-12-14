#!/usr/bin/env python3
"""Compares the text an amending act inserts with an act's articles.jsonl and proposes amend.py edits (MH-246).

  gazette_diff.py ARTICLES.jsonl AMENDING_ACT --by "24/24" [--out EDITS.json]

AMENDING_ACT is either a sluzbenilist.ba act page saved as HTML (/page/akt/…) or a text file with one line per
paragraph or list item (e.g. pdf_text.py output of a gazette page). Lines are grouped by the amending act's own
articles ("Član 12."). Every line that is not an instruction ("mijenja se i glasi", "dodaje se", …), and every
quoted passage of 25 characters or more inside an instruction ("… mijenja se i glasi: "(2) …"."), is matched to the
closest line of the articles (articles cited in the same amending article are preferred) and compared word by word.
Differences are proposed as "replace" edits (amend.py) whose "old" text is unique in its paragraph and whose "new"
text is copied from the amending act. The comparison ignores quotation-mark style and Cyrillic look-alike letters
inside Latin words, and a final full stop the amending act leaves outside its closing quotation mark.

The output is a proposal, never to be applied unread: an amending act's line also differs where a LATER act changed
the provision again, where the consolidated text numbers paragraphs or list items differently, and where the line
was matched to the wrong article. Lines with no close match (< 0.8) are listed on standard error; check them by hand
(a whole new sentence, a provision missing from the corpus). Python 3 standard library only.
"""
import argparse
import difflib
import html
import json
import math
import re
import sys
from collections import Counter
from pathlib import Path

LOOKALIKE = str.maketrans("асеорхуіјАВСЕНКМОРТХ", "aceopxyijABCEHKMOPTX")
QUOTES = str.maketrans({c: '"' for c in "„“”«»‟″"} | {"’": "'", "‘": "'"})
INSTRUCTION = re.compile(r"(mijenja se i glasi|mijenjaju se i glase|dodaj[eu] se|briš[eu] se|postaj[eu]|zamjenjuj|"
                         r"glasi:|glase:|glasi$|u cijelom tekstu|^Ispred |^Iza )")
OWN_ARTICLE = re.compile(r"^Član \d+\.$")
CITED = re.compile(r"\b(\d{1,2})\.(\d{1,2})\.?([a-z]?)\b")   # "9.2a", "1.3a."; not the "u" of "4.19 u stavu" (MH-247)
INLINE = re.compile(r'(?:glasi|glase|riječima|riječi|tekst|rečenica)\s*:?\s*"(.{25,}?)"\s*(?=[.,;]?\s*(?:$|,?\s*a\s|,\s*mijenja))')
TOKEN = re.compile(r"\w+|[^\w\s]")


def norm(text: str) -> str:
    """Same length as text: look-alike letters and quotation marks mapped one to one."""
    return text.translate(LOOKALIKE).translate(QUOTES)


def html_lines(page: str) -> list[str]:
    """The act's text from a sluzbenilist.ba act page, one line per paragraph."""
    page = page.replace("\x1f", "-")   # the site's control character for a hyphen
    page = re.sub(r"<script.*?</script>", "", page, flags=re.S)
    page = re.sub(r"(?i)<br\s*/?>|</p>|<p[^>]*>|</div>", "\n", page)
    text = html.unescape(re.sub(r"<[^>]+>", "", page))
    lines = [re.sub(r"\s+", " ", line).strip() for line in text.split("\n")]
    lines = [line for line in lines if line]
    start = next((i for i, line in enumerate(lines) if line.startswith("Službeni glasnik BiH, broj")), 0)
    end = next((i for i, line in enumerate(lines) if "Pretplatnici" in line), len(lines))
    return [re.sub(r"(\w)- (\w)", r"\1-\2", line) for line in lines[start:end]]


def passages(lines: list[str]) -> list[tuple[int, str, str, bool]]:
    """(line number, own article "Član 12.", text, full stop outside the quotation) for each passage to compare."""
    out, own = [], ""
    try:
        start = lines.index("Član 1.")
    except ValueError:
        start = 0
    for k in range(start, len(lines)):
        line = lines[k]
        if OWN_ARTICLE.match(line):
            own = line
            continue
        if line.startswith('"') or not INSTRUCTION.search(line):
            text = line[1:] if line.startswith('"') else line
            m = re.search(r'["”“]\s*([.;,]?)\s*$', text)
            outside = False
            if m and (sum(text.count(c) for c in '"“”„') % 2 == 1 or text.rstrip().endswith('".')):
                outside, text = m.group(1) == ".", text[:m.start()]
            if not re.fullmatch(r"Član \d+\.\d+\.?\s?[a-z]?\.?", norm(text.strip())):
                out.append((k, own, text.strip(), outside))
        elif '"' in line:
            out.extend((k, own, quoted, False) for quoted in INLINE.findall(line))
    return out


class Corpus:
    def __init__(self, articles: list[dict]):
        self.articles = {a["article"]: a for a in articles}
        self.units = [(a["article"], i, line) for a in articles for i, p in enumerate(a["paragraphs"]) for line in p.split("\n")]
        self.normed = [norm(u[2]) for u in self.units]
        self.index: dict[str, list[int]] = {}
        for i, text in enumerate(self.normed):
            for word in set(re.findall(r"\w+", text.lower())):
                self.index.setdefault(word, []).append(i)

    def best(self, text: str, prefer: set[str]) -> tuple[float, int | None]:
        score: Counter = Counter()
        for word in set(re.findall(r"\w+", text.lower())):
            hits = self.index.get(word, [])
            if hits and len(hits) < 800:
                for i in hits:
                    score[i] += 1 / (1 + math.log(len(hits)))
        ranked = sorted(((difflib.SequenceMatcher(None, text, self.normed[i], autojunk=False).ratio(), i)
                         for i, _ in score.most_common(16)), reverse=True)
        if not ranked:
            return 0.0, None
        top = ranked[0][0]
        for ratio, i in ranked:
            if self.units[i][0] in prefer and ratio >= top - 0.05:
                return ratio, i
        return ranked[0]


def propose(corpus: Corpus, lines: list[str], by: str) -> tuple[list[dict], list[str]]:
    edits, unmatched = [], []
    cited: dict[str, set[str]] = {}
    own = ""
    for line in lines:
        if OWN_ARTICLE.match(line):
            own = line
        cited.setdefault(own, set()).update(f"čl. {int(c)}.{int(n)}{s}" for c, n, s in CITED.findall(norm(line)))
    for k, own, raw, outside in passages(lines):
        text = norm(raw)
        ratio, i = corpus.best(text, cited.get(own, set()))
        if i is None or ratio < 0.8:
            unmatched.append(f"line {k + 1} ({own}) best {ratio:.2f}: {raw[:150]}")
            continue
        article, pi, unit = corpus.units[i]
        if text == corpus.normed[i] or (outside and corpus.normed[i] == text + "."):
            continue
        if outside and corpus.normed[i].endswith(".") and not text.endswith("."):
            text, raw = text + ".", raw + "."
        paragraph = corpus.articles[article]["paragraphs"][pi]
        g = [(m.start(), m.end()) for m in TOKEN.finditer(text)]
        c = [(m.start(), m.end()) for m in TOKEN.finditer(unit)]
        matcher = difflib.SequenceMatcher(None, [text[s:e] for s, e in g], [norm(unit[s:e]) for s, e in c], autojunk=False)
        regions: list[list[int]] = []
        for op, a1, a2, b1, b2 in matcher.get_opcodes():
            if op == "equal":
                continue
            if regions and b1 - regions[-1][3] <= 2:
                regions[-1][1], regions[-1][3] = a2, b2
            else:
                regions.append([a1, a2, b1, b2])
        for a1, a2, b1, b2 in regions:
            for context in range(1, 16):   # widen by whole words until "old" is unique in the paragraph
                x1, x2 = max(0, b1 - context), min(len(c), b2 + context)
                old = unit[c[x1][0]:c[x2 - 1][1]] if x2 > x1 else ""
                if old and paragraph.count(old) == 1:
                    break
            y1, y2 = a1 - (b1 - x1), a2 + (x2 - b2)
            new = raw[g[y1][0]:g[y2 - 1][1]] if y2 > y1 else ""
            edits.append({"op": "replace", "by": f"{by} {own.lower().rstrip('.').replace('član', 'čl.')} ({article} st. {pi + 1})",
                          "article": article, "paragraph": pi + 1, "old": old, "new": new, "line": k + 1})
    return edits, unmatched


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("articles")
    parser.add_argument("amending_act", help="sluzbenilist.ba act page (.html) or a text file, one line per paragraph")
    parser.add_argument("--by", required=True, help='the amending act\'s gazette number, e.g. "24/24"')
    parser.add_argument("--out", help="write the proposed edits here (JSON) instead of standard output")
    args = parser.parse_args()
    articles = [json.loads(line) for line in Path(args.articles).read_text(encoding="utf8").splitlines() if line.strip()]
    source = Path(args.amending_act).read_text(encoding="utf8", errors="replace")
    lines = html_lines(source) if "<html" in source[:2000].lower() else [l.strip() for l in source.splitlines() if l.strip()]
    edits, unmatched = propose(Corpus(articles), lines, args.by)
    for line in unmatched:
        print("unmatched:", line, file=sys.stderr)
    text = json.dumps(edits, ensure_ascii=False, indent=1) + "\n"
    if args.out:
        Path(args.out).write_text(text, encoding="utf8")
    else:
        sys.stdout.write(text)
    print(f"{len(edits)} proposed edits, {len(unmatched)} unmatched lines", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
