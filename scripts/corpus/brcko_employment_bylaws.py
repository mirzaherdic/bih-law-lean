#!/usr/bin/env python3
"""Ingests the bylaws of the Employment Institute of Brčko District (MH-3263): contributions, purchase of pension insurance, records,
incentives, Statute, use of funds, public interest programmes.

  python3 scripts/corpus/brcko_employment_bylaws.py [--offline] [--only SLUG]

Source: the PDFs on the Institute's pages (zzzbrcko.org). Six acts are scans, transcribed by hand from the Latin copy and read
against the Cyrillic one; two have a text layer that types Latin text with Cyrillic look-alike letters. All are kept as
transcribed/brcko-<name>.txt: "=== str. N" the page, "@ " a part, "@@ " a chapter in it, "# Član N. | (title)" or "# Aneks I", four
spaces a paragraph, other lines go on with the paragraph on a line of their own (list items, rows of a form); the preamble stands
before the first "# ". Where there is a text layer, every letter and digit of the transcription is checked against both copies.
The amendment 04-649/20 is applied by amend.py (amendments/brcko-<slug>.json).
--offline reads the originals in the acts' raw/ folders. Python 3 standard library only, with the vendored pypdf.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402,F401  (puts the vendored pypdf on the path)
import pypdf  # noqa: E402
from brcko_employment_bylaws_acts import ACTS, SITE  # noqa: E402
from fetch_act import count_articles  # noqa: E402

# Cyrillic letters typed for the Latin ones they look like
LOOK_ALIKE = str.maketrans("АВЕКМНОРСТХаеорсухјЈіЅѕІ", "ABEKMHOPCTXaeopcyxjJiSsI")
CYRILLIC = {**dict(zip("абвгдђежзијклмнопрстћуфхцчш", "abvgdđežzijklmnoprstćufhcčš")), "љ": "lj", "њ": "nj", "џ": "dž"}


def fetch(name: str, url: str, sha256: str, folder: Path, offline: bool) -> bytes:
    path = folder / "raw" / name
    if not offline:
        request = urllib.request.Request(SITE + urllib.parse.quote(url), headers={"User-Agent": "Mozilla/5.0 (X11; Linux x86_64)"})
        with urllib.request.urlopen(request, timeout=120) as response:
            data = response.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
        time.sleep(3)  # the server refuses connections after a burst
    raw = path.read_bytes()
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha256:
        raise SystemExit(f"{name}: SHA-256 {digest}, expected {sha256}")
    return raw


def parse(text: str, title: str) -> tuple[str, list[dict]]:
    """The preamble and the articles of a transcription."""
    preamble, articles, part, chapter = "", [], "", ""
    for line in text.splitlines():
        if line.startswith("===") or not line.strip():
            continue
        if line.startswith("@@ "):
            chapter = line[3:]
        elif line.startswith("@ "):
            part, chapter = line[2:], ""
        elif line.startswith("# "):
            name, _, heading = line[2:].partition(" | ")
            m = re.fullmatch(r"Član (\d+)\.", name)
            if not m and not re.fullmatch(r"Aneks [IVX]+", name):
                raise SystemExit(f"{title}: {line!r}")
            entry = {"article": f"čl. {m.group(1)}" if m else name}
            if m and part:
                entry["part"] = f"{part} / {chapter}" if chapter else part
            if heading:
                entry["heading"] = heading
            articles.append({**entry, "paragraphs": []})
        elif line.startswith("    ") and articles:
            paragraphs = articles[-1]["paragraphs"]
            if articles[-1]["article"].startswith("Aneks") and not paragraphs and "heading" not in articles[-1]:
                articles[-1]["heading"] = line.strip()
            else:
                paragraphs.append(line.strip())
        elif line.startswith("    "):
            preamble = line.strip()
        elif articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + line.strip()
        else:
            articles[-1]["paragraphs"].append(line.strip())
    numbers = [int(a["article"][4:]) for a in articles if a["article"].startswith("čl.")]
    if numbers != list(range(1, len(numbers) + 1)) or not all(a["paragraphs"] for a in articles):
        raise SystemExit(f"{title}: articles {numbers}, or one without text")
    return preamble, articles


def letters(text: str) -> str:
    return re.sub(r"[\W_]+", "", text).lower()


def check_layer(raw: bytes, text: str, act: dict, cyrillic: bool) -> None:
    """Every letter and digit of the PDF's text, less the cover pages and the lines act["drop"]
    names, is in the transcription: in the same order for the Latin copy, as many of each for the Cyrillic one, whose layer gives a table row in another order."""
    layer = []
    for page in pypdf.PdfReader(io.BytesIO(raw)).pages[act.get("cover", 0):]:
        lines = page.extract_text().split("\n")
        for line in lines:
            folded = ("".join(CYRILLIC.get(c, c) for c in line.lower()) if cyrillic else line.translate(LOOK_ALIKE)).lower()
            if not re.search(act["drop"], re.sub(r"\s+", " ", folded).strip()):
                layer.append(folded)
    own = re.sub(r"(?m)^(===.*|[@#]+)", "", text)
    a, b = letters("".join(layer)), letters(own)
    if (sorted(a) != sorted(b)) if cyrillic else a != b:
        at = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
        raise SystemExit(f"{act['title']}: text layer {a[at - 40:at + 60]!r}, transcription {b[at - 40:at + 60]!r}")


def build(slug: str, act: dict, offline: bool) -> None:
    folder = ROOT / "corpus" / "brcko" / slug
    files = {name: fetch(name, url, sha, folder, offline) for name, url, sha in act["files"]}
    text = (HERE / "transcribed" / act["transcribed"]).read_text(encoding="utf8")
    if "drop" in act:
        check_layer(files["latinica.pdf"], text, act, False)
        check_layer(files["cirilica.pdf"], text, act, True)
    preamble, articles = parse(text, act["title"])
    notes = [*act["notes"], f"Enacting clause: {preamble}"]
    edits_path = HERE / "amendments" / f"brcko-{slug}.json"
    if edits_path.exists():
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        amend.apply(articles, edits)
        notes.append(f"Amendments applied (amend.py, edits in scripts/corpus/amendments/{edits_path.name}): "
                     + "; ".join(f"{e['by']}: {e['op']} {e['article']}" for e in edits) + ".")
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    meta_path = folder / "meta.json"
    old = json.loads(meta_path.read_text(encoding="utf8")) if meta_path.exists() else {}
    read_at = dt.datetime.fromtimestamp((folder / "raw" / act["files"][0][0]).stat().st_mtime, dt.timezone.utc)
    fetched = old.get("fetched_at") if offline else None
    meta = {
        "title": act["title"], "jurisdiction": "brcko", "rank": "bylaw", "gazette": act["gazette"],
        "source_urls": [SITE + urllib.parse.quote(url) for _, url, _ in act["files"]] + [SITE + act["page"]],
        "fetched_at": fetched or read_at.strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": notes,
    }
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{slug}: {meta['articles']} articles, {len(articles)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for slug in [args.only] if args.only else ACTS:
        build(slug, ACTS[slug], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
