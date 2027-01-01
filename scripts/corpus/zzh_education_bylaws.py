#!/usr/bin/env python3
"""Ingests the ŽZH rulebooks on school workload, registers, textbooks, adult, higher and vocational education (MH-3189).

  python3 scripts/corpus/zzh_education_bylaws.py [--issues DIR] [--log] [SLUG ...]

Whole issues of Narodne novine Županije Zapadnohercegovačke come from the Assembly's guest archive (zzh_social_protection.archive) and
are checked by SHA-256. Issues of 2026 need a subscription: 12/26 and 15/26 are read from the Ministry's files, whose letters are
traced outlines; their texts are the transcriptions in transcribed/, read from renderings (render_outlines.py --scale 2). The titles,
notes and layout facts of each act are in zzh_education_bylaws_notes.py. 12/26 is applied to 23/20 with amend.py.

assemble() reads a cut of zzh_gazette rows. A label '(5)' starts a paragraph only as the next number in turn, so a citation that a line
break puts at the start of a line stays in its sentence. --log prints every joined hyphen and every unnumbered paragraph break.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import zzh_gazette  # noqa: E402
from zzh_education_bylaws_notes import ACTS, GAZETTE, ISSUES, MINISTRY, SCANS  # noqa: E402
from zzh_social_protection import ARCHIVE, archive, download  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
ARTICLE = re.compile(r"^Član(?:ak)? ?(\d+)\.?$")
DIVISION = re.compile(r"^(POGLAVLJE [IVX]+\.?|[IVX]+\. ?[A-ZČĆŠŽĐ]{2})")
ITEM = re.compile(r"^(\d{1,2}\)|[a-zčćšžđ]{1,2}\)|\d\.\d\.?|\d{1,2}\.|-|–)\s+(\S.*)$")
COMPOUND = re.compile(r"(?:odgojno|stručno|administrativno|pedagoško|psihološko|nastavno|edukacijsko|znanstveno|operativno|kulturno"
                      r"|dijagnostičko|savjetodavno|analitičko|materijalno|općeobrazovno|i/ili|su)-$")
_rows: dict[str, list] = {}


def raw_file(folder: Path, name: str, sha: str, given: "Path | None", fetch) -> bytes:
    path = folder / "raw" / name
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes((given / name).read_bytes() if given else fetch())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{path}: not the file read in MH-3189 (SHA-256)")
    return raw


def cut(rows: list, item: str, page: int) -> list:
    """The rows between the item number (a bold line of its own) and the signature, from the first division or article on."""
    start = next((i for i, r in enumerate(rows) if r.page == page and r.bold and r.full.strip() == item), None)
    if start is None:
        raise SystemExit(f"item {item} not on page {page}")
    first = next(i for i in range(start, len(rows)) if (rows[i].bold and (ARTICLE.match(rows[i].full) or DIVISION.match(rows[i].full)))
                 or rows[i].full.startswith("I. Opća"))
    end = next(i for i in range(first, len(rows)) if re.match(r"Bosna i Hercegovina$|Broj ?:|Županija Zapadnohercegovačka$", rows[i].full)
               or rows[i].full == "BOSNA I HERCEGOVINA")
    return rows[first:end]


def join(line: str, text: str, log: list[str]) -> str:
    if re.search(r"\w-$", line) and text[:1].isalpha() and text[:1].islower():
        kept = bool(COMPOUND.search(line))
        log.append(f"{'kept' if kept else 'joined'} {line.split()[-1]}{text.split()[0]}")
        return (line if kept else line[:-1]) + text
    return f"{line}{'' if line.endswith('/') else ' '}{text}"


def assemble(rows: list, act: dict, log: list[str]) -> list[dict]:
    edges = zzh_gazette.column_edges(rows)
    titles = act.get("divisions", ())
    joined, starts = act.get("joined", ()), act.get("starts", ())
    articles: list[dict] = []
    part, state, number, previous = "", "division", 0, None
    for r in rows:
        text = re.sub(r"\s+", " ", r.full).strip()
        found = ARTICLE.match(text) if r.bold else None
        if found:
            articles.append({"article": f"čl. {found[1]}", **({"part": part} if part else {}), "paragraphs": []})
            state, number, previous = "heading", 0, None
            continue
        if (r.bold and DIVISION.match(text)) or text in titles:
            part, state = text, "division"
            continue
        if state == "division":
            part = join(part, text, log) if not part.endswith("-") else part[:-1] + text
            continue
        article = articles[-1]
        if state == "heading" and (r.bold or r.italic) and not article["paragraphs"] and not ITEM.match(text):
            title = article.get("heading")
            if title is None and (text.startswith("(") or r.italic) or title is not None and not title.endswith(")"):
                article["heading"] = text if title is None else join(title, text, log)
                continue
        state = "body"
        paragraphs = article["paragraphs"]
        label = re.match(r"^\((\d{1,2})\)", text)
        left, right = edges.get((r.page, 0 if (r.label_x or r.x0) < 290 else 1), (r.x0, r.x1))
        cited = previous is not None and re.search(r"\bčlan[a-z]+$", previous.text) and re.match(r"\d", text)   # 'iz članka | 18. ovog'
        if (cited or any(text.startswith(j) for j in joined)) and paragraphs:
            paragraphs[-1] = join(paragraphs[-1], text, log)
        elif label and int(label[1]) == number + 1 and (number or not paragraphs):
            paragraphs.append(text)
            number += 1
        elif not label and paragraphs and (ITEM.match(text) or any(text.startswith(s) for s in starts)):
            paragraphs[-1] += "\n" + text
        elif not paragraphs:
            paragraphs.append(text)
        else:
            ended = re.search(r"[.:;“”]$", previous.text) and previous.x1 < right - 15
            if ended and not label and r.x0 > left + 8 and abs(r.x0 - previous.x0) > 3:
                log.append(f"{article['article']}: new paragraph: {text[:70]}")
                paragraphs.append(text)
            else:
                paragraphs[-1] = join(paragraphs[-1], text, log)
        previous = r
    return articles


def transcribed(name: str) -> list[dict]:
    """The articles of a transcription: one line per heading, paragraph or item; an unlabelled line is a paragraph."""
    articles: list[dict] = []
    for line in (HERE / "transcribed" / f"{JURISDICTION}-{name}.txt").read_text(encoding="utf8").splitlines():
        if not line.strip() or line.startswith(("#", "===")):
            continue
        found = ARTICLE.match(line)
        if found:
            articles.append({"article": f"čl. {found[1]}", "paragraphs": []})
            continue
        article = articles[-1]
        if line.startswith("(") and not re.match(r"\(\d", line) and not article["paragraphs"]:
            article["heading"] = line
        elif ITEM.match(line) and article["paragraphs"]:
            article["paragraphs"][-1] += "\n" + line
        else:
            article["paragraphs"].append(line)
    return articles


def check_edits(edits: list[dict], name: str) -> None:
    """Every text an edit inserts stands in the transcription of the amending act."""
    lines = {line.strip(" „“") for line in (HERE / "transcribed" / f"{JURISDICTION}-{name}.txt").read_text(encoding="utf8").splitlines()}
    for e in edits:
        for line in "\n".join([e.get("text") or "", *e.get("paragraphs", [])]).split("\n"):
            if line and line not in lines:
                raise SystemExit(f"{e['by']}: not in the transcription: {line}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("slugs", nargs="*", help="only these acts")
    parser.add_argument("--issues", type=Path, help="folder with the files already downloaded")
    parser.add_argument("--log", action="store_true", help="print the joins and paragraph breaks")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        if args.slugs and slug not in args.slugs:
            continue
        folder, log = ROOT / "corpus" / JURISDICTION / slug, []
        folder.mkdir(parents=True, exist_ok=True)
        issues, files, urls = act["issues"], {}, []
        for n in issues:
            number, yy = n.split("/")
            date, sha = ISSUES[n]
            if n in SCANS:
                file, sha = SCANS[n] if n == issues[0] else SCANS[f"{n} {slug}"]
                raw = raw_file(folder, file.split("/")[-1], sha, args.issues, lambda f=file: download(MINISTRY + f))
                urls.append(MINISTRY + file)
            else:
                raw = raw_file(folder, f"zzh-20{yy}-{number}.pdf", sha, args.issues, lambda y=yy, k=number: archive("20" + y, k))
                urls.append(ARCHIVE)
                if n not in _rows:
                    _rows[n] = zzh_gazette.rows(raw)
            files[n] = {"date": date, "pages": act["pages"][issues.index(n)], "sha256": hashlib.sha256(raw).hexdigest()}
        if "transcript" in act:
            articles = transcribed(act["transcript"])
        else:
            articles = assemble(cut(_rows[issues[0]], *act["cut"]), act, log)
        if "inner_hyphens" in act:   # hyphens of an earlier setting inside words; the words listed have one of their own
            keep = act["inner_hyphens"]
            for a in articles:
                a["paragraphs"] = [re.sub(r"[^\W\d_]+-[^\W\d_]+", lambda m: m[0] if m[0] in keep else m[0].replace("-", ""), p)
                                   for p in a["paragraphs"]]
        for old, new in act.get("fixes", ()):
            hits = [(a, i) for a in articles for i, p in enumerate(a["paragraphs"]) if old in p]
            if not hits:
                raise SystemExit(f"{slug}: no {old!r}")
            for a, i in hits:
                a["paragraphs"][i] = a["paragraphs"][i].replace(old, new)
        numbers = [int(a["article"][4:]) for a in articles]
        if numbers != [n for n in range(1, act["last"] + 1) if n not in act.get("missing", ())]:
            raise SystemExit(f"{slug}: articles {numbers}")
        applied = []
        if "edits" in act:
            edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
            check_edits(edits, act["edits"])
            applied = amend.apply(articles, edits)
        meta = {
            "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"{GAZETTE} " + ", ".join(issues),
            "source_urls": urls, "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": len(articles),
            "published": {"issue": issues[0], "date": ISSUES[issues[0]][0], "source": "the issue's masthead"},
            "source_files": files,
            "notes": act["notes"] + ([f"Edits applied: {'; '.join(applied)}."] if applied else []),
        }
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(applied)} edits")
        if args.log:
            print("\n".join(f"    {line}" for line in log))
    return 0


if __name__ == "__main__":
    sys.exit(main())
