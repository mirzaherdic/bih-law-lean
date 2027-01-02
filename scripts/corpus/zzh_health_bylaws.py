#!/usr/bin/env python3
"""Ingests the ŽZH bylaws on health insurance, pharmacies, choice of doctor and the examination of the dead (MH-3396).

  python3 scripts/corpus/zzh_health_bylaws.py [--files DIR]

Whole issues of Narodne novine Županije Zapadnohercegovačke from the Assembly's archive (button 'Gost'), and for the acts no gazette holds
the files of the insurance institute (zzozzh.com); each checked by SHA-256 and kept in raw/. zzh_health_reader.py assembles the texts,
amend.py applies the edit lists of amendments/, and every text an edit inserts is looked for in the pages of the act it names.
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
import zzh_health_reader as reader  # noqa: E402
import zzh_social_protection as archive  # noqa: E402
from zzh_health_bylaws_notes import ACTS, FORM, GAZETTE, SITE  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
# date of the issue (masthead), SHA-256
ISSUES = {
    "6/08": ("2008-04-30", "4be5ee26271f4e38b353bea9c573636ce8c1397ea5e7e6627f4c0e35b70f808a"),
    "1/17": ("2017-01-16", "d0286efe438218d197a08880b41280b43a20ec524ed916ac9cd73a1f9f3488cc"),
    "3/19": ("2019-02-14", "811e86f08fbc00130f5d87793d618488ff91df3445a324036ae71d9006c74703"),
    "13/21": ("2021-06-14", "4b9068b4ff2d096403569129d1c9e7870a279c0152ea5f013abe55a1ea12edad"),
    "23/21": ("2021-10-12", "c8975d76559b535b9c4f588a4fabded9fbf755905a6d1f6d359cf787eef1a182"),
    "24/22": ("2022-08-25", "9da1ffb4c76f96236ed7cea548864798ef07dc09609a7bb369f57beeca6bf1fc"),
    "33/23": ("2023-10-05", "1f565bec4181423b3f42e5beb5204f7aaf1267569c3e6928f6da22ad1919f11f"),
    "38/23": ("2023-11-22", "8f4c7e3075870d0b91d693cd2236e769ff128c1c865dcb70ae09df988cb1615c"),
    "15/24": ("2024-07-08", "e7c056c436884e7553cf3795e79a2b5e6080dd0c9683b9d7fb854da5212bc24b"),
    "2/25": ("2025-01-23", "d98286e2199ecb9c28ba5510a4a471b51ceac004883e91a0db2b9841cb78d25d"),
    "27/25": ("2025-12-11", "cf2a12656d4d21276cef6c920ffecd27af2850af153935dba1ab05ba09afec89"),
}
# the institute's files: date of the act, path under SITE, SHA-256
FILES = {
    "U-V-12-48-9-II/20": ("2020-08-31", "2021/05/odluka-o-naknadi-place-2020.pdf",
                          "5d572fa6ce6cc8fe85cfef02e9bec5ed9e305cc0b00d14e62723957132f8d191"),
    "U-V-12-16-3/22": ("2022-05-14", "2025/03/Odluka-o-izmjeni-Odluke-o-naknadi-place-za-vrijeme-privremene-sprijecenosti-za-rad.pdf",
                       "e2e6ff337359b84d54b88733eeffb029f69a2ce4f3c5db2d925d05c50429972c"),
    "U-V-12-23-4/23": ("2023-01-31", "2023/02/Odluka-o-naknadi-za-putne-troskove.pdf",
                       "6534ce51c367f421cf0e6f5169ae4e2ea11834ee0ee1a050e6fe973a447206df"),
    "U-V-12-23-3/23": ("2023-01-31", "2023/02/Odluka-o-naknadi-za-pogrebne-troskove.pdf",
                       "8a60560c901d551fcb286a27f2e1540646f7138aea4128a9e9d18e7fc0203d62"),
}
_rows: dict[str, list] = {}


def cached(folder: Path, name: str, sha: str, given: "Path | None", fetch) -> bytes:
    path = folder / "raw" / name
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes((given / name).read_bytes() if given else fetch())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{path}: not the file read in MH-3396 (SHA-256)")
    return raw


def issue(number: str, folder: Path, given: "Path | None") -> bytes:
    n, yy = number.split("/")
    return cached(folder, f"zzh-20{yy}-{n}.pdf", ISSUES[number][1], given, lambda: archive.archive("20" + yy, n))


def rows(number: str, raw: bytes) -> list:
    if number not in _rows:
        _rows[number] = zzh_gazette.rows(raw)
    return [zzh_gazette.Row(**vars(r)) for r in _rows[number]]


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-–¬_.…\ue000\ue001]+", "", text)


def check_edits(edits: list[dict], printed: dict[str, str]) -> None:
    """Every line an edit inserts stands in the pages of the act it names, in one piece or in two where the column changes."""
    for e in edits:
        article = e["article"].get("paragraphs", []) if isinstance(e["article"], dict) else []
        old = e.get("old", "").split("\n")
        pieces = [*article, *e.get("paragraphs", []), e.get("text", "")]
        pieces += [x for x in e.get("new", "").split("\n") if "\n" in e.get("old", "") and len(x) > 12 and x not in old]
        for line in "\n".join(pieces).split("\n"):
            words = squeeze(re.sub(r"^- ", "", line))
            page = printed[e["by"].split(" čl.")[0]]
            if words and words not in page and not any(words[:k] in page and words[k:] in page for k in range(12, len(words) - 12)):
                raise SystemExit(f"{e['by']}: not on the page: {line}")


def clean(articles: list[dict]) -> None:
    """The marks pdf_text puts around raised characters and the stray '¬' go; the raised 0 of a temperature is a degree sign."""
    for a in articles:
        for i, p in enumerate(a["paragraphs"]):
            p = re.sub(r"(?<= )¬ |¬", "", p.replace("\ue000", "").replace("\ue001", ""))
            a["paragraphs"][i] = re.sub(r"4-80 C|4-8 0 C", "4-8 °C", p)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--files", type=Path, help="folder with the files already downloaded (zzh-YYYY-N.pdf and the institute's names)")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        folder = ROOT / "corpus" / JURISDICTION / slug
        folder.mkdir(parents=True, exist_ok=True)
        issues = {n: issue(n, folder, args.files) for n in act.get("issues", [])}
        files = {n: cached(folder, FILES[n][1].split("/")[-1], FILES[n][2], args.files,
                           lambda n=n: archive.download(SITE + FILES[n][1])) for n in act.get("files", [])}
        printed = {n: squeeze("".join(r.full for r in rows(n, raw))) for n, raw in issues.items()}
        if "transcribed" in act:
            texts = [(HERE / "transcribed" / name).read_text(encoding="utf8") for name in act["transcribed"]]
            printed = {n: squeeze(t) for n, t in zip(files, texts)}
            articles = reader.transcribed(texts[0])
        elif issues:
            base = act["issues"][0]
            articles = reader.assemble(reader.cut(rows(base, issues[base]), **act["cut"]), emphasis=act.get("emphasis", ()))
        else:
            header, zzh_gazette.HEADER_Y = zzh_gazette.HEADER_Y, 9999.0   # the institute's pages have no running header
            articles = reader.assemble(reader.cut(zzh_gazette.rows(next(iter(files.values()))), **act["cut"]), indented=False)
            zzh_gazette.HEADER_Y = header
        clean(articles)
        if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["count"] + 1)]:
            raise SystemExit(f"{slug}: articles {[a['article'] for a in articles]}")
        edit_list = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
        log = []
        if edit_list.exists():
            edits = json.loads(edit_list.read_text(encoding="utf8"))
            check_edits(edits, printed)
            log = amend.apply(articles, edits)
        if "list" in act:
            number, first, last = act["list"]
            articles.append({"article": "Lista", "paragraphs": reader.device_list(issues[number], first, last)})
            log.append(f"Lista: {number} čl. 1")
        if "form" in act:
            page = squeeze("".join(r.full for r in rows(base, issues[base]) if r.page == act["form"][1]))
            for line in re.split(r"___|\n", "\n".join(FORM)):   # the codes stand in a column of their own
                words = re.sub(r"^\W+", "", squeeze(re.sub(r"^\d\d ", "", line)))
                if words not in page:
                    raise SystemExit(f"form: not on the page: {line}")
            articles.append({"article": "Obrazac", "heading": act["form"][0], "paragraphs": FORM})
        sources = {**{n: ISSUES[n] for n in issues}, **{n: (FILES[n][0], FILES[n][2]) for n in files}}
        first = next(iter(sources))
        meta = {
            "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw",
            "gazette": act.get("gazette") or f"{GAZETTE} " + ", ".join(issues),
            "source_urls": [archive.ARCHIVE] if issues else [SITE + FILES[n][1] for n in files],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False, "articles": len(articles),
        }
        if issues:
            meta["published"] = {"issue": first, "date": ISSUES[first][0], "source": "the issue's masthead"}
        meta["source_files"] = {n: {"date": date, "sha256": sha} for n, (date, sha) in sources.items()}
        if act.get("position"):
            meta["paragraphs_by_position"] = True
        meta["notes"] = act["notes"] + ([f"Edits applied: {'; '.join(log)}."] if log else [])
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
