#!/usr/bin/env python3
"""Ingests the ŽZH laws on social protection, families with children and veterans' supplementary rights, with bylaws (MH-3052).

  python3 scripts/corpus/zzh_social_protection.py [--issues DIR]

Whole issues of Narodne novine Županije Zapadnohercegovačke from the Assembly's archive, open to guests (button 'Gost') when older
than 365 days (corpus/SOURCES.md), checked by SHA-256 and kept in raw/; 8/26 in two files: pp. 562-563 as uip-zzh.com posts them with
the budgets law, and the Government's bill (a scan, read by eye) for the rest. zzh_social_reader.py assembles the base texts, amend.py
applies the edit lists of amendments/, and every text an edit inserts is looked for in the pages of the act it names, but for the
provisions read in the bill (BILL). The notes are in zzh_social_protection_notes.py.
"""
import argparse
import datetime as dt
import hashlib
import html
import http.cookiejar
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import zzh_gazette  # noqa: E402
import zzh_social_reader as reader  # noqa: E402
from zzh_social_protection_notes import ACTS, BILL_URL, GAZETTE, PAGE_8_26_URL  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
ARCHIVE = "https://www.skupstina-zzh.ba/NarodneNovineApp/nn.aspx"
AGENT = {"User-Agent": "Mozilla/5.0 (X11; Linux x86_64) corpus-fetcher"}
# date of the issue (masthead), SHA-256
ISSUES = {
    "16/01": ("2001-12-28", "8c0c2a5ea8f96ae5cf45716b862843d3e0e18478026e895931dffe5f7f88b02d"),
    "11/02": ("2002-10-10", "815b7fd6e3ae7fd1d58498f6c81de6ad09d1fa41d4c9e64ce89089a7bba335d8"),
    "4/04": ("2004-03-26", "71d3880a0a4d52afb8fe2b488f95eb58d09aa4cb03d26bc6dfc2c4b522bda97a"),
    "9/05": ("2005-08-05", "6b77dcd6db2937a62bed2c4c67e04c2cf0c1fd4561822e34859f4d7b77e7b8d1"),
    "21/12": ("2012-12-31", "1107aec18634ef32521893fc1eab41a315863b6a6f980c62f2f72579a468a4f4"),
    "13/14": ("2014-07-04", "842af26940611470865b074f6b17a6b8294a57680bf253364a4563a4e16c4466"),
    "14/16": ("2016-07-14", "9db689571efd8e8419703bd43bd0b20f674275eafa6a16fa95a1232f3353a8e1"),
    "3/20": ("2020-02-14", "b0259623da42a89ab8e8a4be13542f8b62d9bbeaf1216e36a14406acccb5408e"),
    "17/20": ("2020-06-30", "3cf0656c6a2b0c5bb4db521a8d4d3759789f0f36cce2bdbbeaa7131e24d5e83c"),
    "9/22": ("2022-03-30", "0c4ac9c0c51d7946f22beb7249391984d17ca981097021e1ab0cccfcced6c9be"),
    "22/22": ("2022-08-02", "c39cf15eb81c48f73b4a3f423f3ead8af470867944b1fa9a3320d1f15b7cff06"),
    "24/22": ("2022-08-25", "9da1ffb4c76f96236ed7cea548864798ef07dc09609a7bb369f57beeca6bf1fc"),
    "12/23": ("2023-04-03", "aa0c6c370449505c82656dc2bccf831439048c938718cb250850b12e817004be"),
    "14/23": ("2023-04-28", "90469c46109ea5b819d333286710b5aedcc62725908ba342d474c5bef4331a1e"),
    "16/23": ("2023-05-09", "4a663ea340a47af99cd2fcb5896708e4fc6176d196e5cc0b47d89db8452baf6e"),
    "2/25": ("2025-01-23", "d98286e2199ecb9c28ba5510a4a471b51ceac004883e91a0db2b9841cb78d25d"),
    "3/25": ("2025-02-11", "d557e2c00d6c9805b6e83816479495799287b48f08b149327e512be972e23cff"),
    "8/26": ("2026-04-09", "fc4c900205db43e0a0e09dafa3fea90ac7a42c1c31df35fee11286b187c7277a"),
}
BILL_SHA = "7217ca03920a372eb14e49089d6bff41033a637cb88132b852ccf413dda35ccb"
BILL = {"8/26 čl. 4", "8/26 čl. 5", "8/26 čl. 6", "8/26 čl. 7"}   # read in the bill only, with čl. 3 from st. (5) item b) on
BILL_FROM = "b) Zemljišnoknjižni izvadak"
_rows: dict[str, list] = {}
_session: dict = {}


def archive(year: str, number: str) -> bytes:
    """One issue, entered as the login page invites everyone to: by the button 'Gost', without a name or password."""
    if not _session:
        opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
        opener.addheaders = list(AGENT.items())
        with opener.open(ARCHIVE, timeout=60) as r:
            url, page = r.geturl(), r.read().decode("utf8")
        form = {k: html.unescape(v) for k, v in re.findall(r'<input type="hidden" name="([^"]+)"[^>]*? value="([^"]*)"', page)}
        form.update(txtName="", txtPassword="", cmdQuest="Gost")
        with opener.open(url, urllib.parse.urlencode(form).encode(), timeout=120) as r:
            _session.update(opener=opener, page=r.read().decode("utf8"))
    link = re.search(rf'"Href":"(Pregledaj\.ashx\?pdf=[^"]*/pdf/{year}/{number}\.pdf[^"]*)"', _session["page"])
    if not link:
        raise SystemExit(f"{number}/{year}: not in the guests' list of the archive")
    href = json.loads(f'"{link[1]}"').replace(" ", "%20")
    with _session["opener"].open(urllib.parse.urljoin(ARCHIVE, href), timeout=120) as r:
        return r.read()


def download(url: str) -> bytes:
    with urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=120) as r:
        return r.read()


def cached(folder: Path, name: str, sha: str, given: "Path | None", fetch) -> bytes:
    path = folder / "raw" / name
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes((given / name).read_bytes() if given else fetch())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{path}: not the file read in MH-3052 (SHA-256)")
    return raw


def rows(number: str, folder: Path, given: "Path | None") -> list:
    n, yy = number.split("/")
    fetch = (lambda: download(PAGE_8_26_URL)) if number == "8/26" else (lambda: archive("20" + yy, n))
    raw = cached(folder, f"zzh-20{yy}-{n}.pdf", ISSUES[number][1], given, fetch)
    if number not in _rows:
        _rows[number] = zzh_gazette.rows(raw)
    return [zzh_gazette.Row(**vars(r)) for r in _rows[number]]


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-–]+", "", text)


def on_page(words: str, page: str) -> bool:
    """In one piece, or in two where the text goes on in another column."""
    return words in page or any(words[:k] in page and words[k:] in page for k in range(12, len(words) - 12))


def check_edits(edits: list[dict], printed: dict[str, str]) -> None:
    for e in edits:
        pieces = [e.get("text") or "", *e.get("paragraphs", []), *e.get("article", {}).get("paragraphs", [])] if e["op"] != "replace" \
            and isinstance(e.get("article"), dict) else [e.get("text") or "", *e.get("paragraphs", [])]
        if e["op"] == "replace" and not re.match(r"\(\d\)", e["new"]) and "\n" not in e["new"] and len(e["new"]) > 2:
            number = re.match(r"\d+(?= (?:%|godina))", e["new"])   # an order that changes only the figure
            pieces.append(number[0] if number else e["new"].removeprefix("na području Županije, "))
        if e["by"] in BILL:
            continue
        for line in "\n".join(pieces).split("\n"):
            if e["by"] == "8/26 čl. 3" and line.startswith(BILL_FROM):
                break
            words = squeeze(re.sub(r"^\(\d\) ", "", line)).rstrip(".")
            if not on_page(words, printed[e["by"].split()[0]]):
                raise SystemExit(f"{e['by']}: not on the page: {line}")


def tables(slug: str, articles: list[dict]) -> None:
    """16/01 čl. 129 (six groups set as paragraphs) and čl. 136 (a table of two columns): one line per group."""
    if not slug.startswith("zakon-o-socijalnoj"):
        return
    by = {a["article"]: a for a in articles}
    p = by["čl. 129"]["paragraphs"]
    if len(p) != 8 or not all(re.match(r"[IV]+ grupa - ", x) for x in p[1:7]):
        raise SystemExit("čl. 129: groups")
    p[:7] = ["\n".join(p[:7])]
    p = by["čl. 136"]["paragraphs"]
    head, table = p[2].split(" GRUPA POSTOTAK ")
    cells = table.split()
    if cells != "I 100% II 75% III 55% IV 40% V 30% VI 20%".split():
        raise SystemExit(f"čl. 136: {cells}")
    p[2] = "\n".join([head, "GRUPA | POSTOTAK", *(" | ".join(cells[i:i + 2]) for i in range(0, 12, 2))])


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--issues", type=Path, help="folder with the files already downloaded (zzh-YYYY-N.pdf, bill-8-26.pdf)")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        folder = ROOT / "corpus" / JURISDICTION / slug
        folder.mkdir(parents=True, exist_ok=True)
        pages = {n: rows(n, folder, args.issues) for n in act["issues"]}
        base = act["issues"][0]
        articles = reader.assemble(reader.cut(pages[base], *act["cut"]), **act.get("layout", {}))
        numbers = [int(a["article"][4:]) for a in articles]
        if numbers != list(range(1, act["count"] + 1)):
            raise SystemExit(f"{slug}: articles {numbers}")
        tables(slug, articles)
        log = []
        if act.get("edits", len(act["issues"]) > 1):
            edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
            check_edits(edits, {n: squeeze("".join(r.full for r in p)) for n, p in pages.items()})
            log = amend.apply(articles, edits)
        urls = [ARCHIVE]
        if "8/26" in act["issues"]:
            cached(folder, "bill-8-26.pdf", BILL_SHA, args.issues, lambda: download(BILL_URL))
            urls += [PAGE_8_26_URL, BILL_URL]
        meta = {
            "title": act["title"], "jurisdiction": JURISDICTION, "rank": act["rank"], "gazette": f"{GAZETTE} " + ", ".join(act["issues"]),
            "source_urls": urls, "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": len(articles),
            "published": {"issue": base, "date": ISSUES[base][0], "source": "the issue's masthead"},
            "source_files": {n: {"date": ISSUES[n][0], "sha256": ISSUES[n][1]} for n in act["issues"]},
        }
        if act.get("repealed"):
            meta["paragraphs_by_position"] = True
            meta["repealed"] = {f"čl. {n}": {"by": by, "footnote": words} for low, high, by, words in act["repealed"] for n in range(low, high + 1)}
        meta["notes"] = act["notes"] + ([f"Edits applied: {'; '.join(log)}."] if log else [])
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
