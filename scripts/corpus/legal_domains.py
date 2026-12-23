#!/usr/bin/env python3
"""The legal domains of the acts: canonical metadata, not derived from titles (MH-955).

    python3 scripts/corpus/legal_domains.py check [ACT ...]        every act, or these, and every act a finding cites
    python3 scripts/corpus/legal_domains.py suggest ACT ...        what the title rules propose, and the first articles
    python3 scripts/corpus/legal_domains.py set ACT --issue MH-123 --domain "Labour" [--domain ...] [--note WHY]
    python3 scripts/corpus/legal_domains.py list                   the vocabulary

ACT is an act's directory: `rs/zakon-o-radu` (`corpus/` before it is accepted). Three kinds of file:

- `corpus/legal-domains.json`: the vocabulary, in the order the website lists it: `name` and `covers`.
- `corpus/<jurisdiction>/<slug>/domains.json`: `domains` (names of the vocabulary, the main one first, then every other
  the act also belongs to), `reviewed_in` (the issue that assigned them), `note` (optional: why, where it is not plain).
  The key is the act's directory, so a title in another script, language or wording changes nothing. It is a file of its
  own because ingest scripts rewrite `meta.json`.
- `corpus/external-acts.json`: acts a finding cites that are not in corpus/ yet: `jurisdiction` (as a corpus folder),
  `title` and `gazette` as the finding cites them, `domains`, `reviewed_in`, `reason`. An entry goes when its act is
  ingested or no longer cited; `check` says so.

Nothing falls back to a default: an act without metadata is an error that says how to add it. The website files a finding
under the main domain of each act it cites (`Registry.main_domain`); the other domains are for searches by domain.
"""
import argparse
import json
import re
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
sys.path.insert(0, str(ROOT / "scripts"))

HOW = ("read the act, then run: python3 scripts/corpus/legal_domains.py suggest {act}  and  "
       "python3 scripts/corpus/legal_domains.py set {act} --issue <ISSUE-ID> --domain \"<name>\" "
       "(names: legal_domains.py list)")
HOW_EXTERNAL = ("ingest the act or correct the citation; if it cannot be ingested yet, add an entry to "
                "corpus/external-acts.json (scripts/corpus/legal_domains.py --help)")
ISSUE = re.compile(r"MH-\d+")
ACT_FIELDS = {"domains", "reviewed_in", "note"}
EXTERNAL_FIELDS = {"jurisdiction", "title", "gazette", "domains", "reviewed_in", "reason"}

# Serbian Cyrillic to Bosnian Latin, then the Latin letters NFD cannot split
_CYR = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
                ["a", "b", "v", "g", "d", "dj", "e", "z", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p",
                 "r", "s", "t", "c", "u", "f", "h", "c", "c", "dz", "s"] * 2))
_LAT = {"đ": "dj", "Đ": "dj"}


def fold(text: str) -> str:
    """Lower-case Latin without diacritics: 'Закон о раду' and 'Zakon o radu' both give 'zakon o radu'."""
    text = "".join(_CYR.get(ch, _LAT.get(ch, ch)) for ch in text)
    text = unicodedata.normalize("NFD", text)
    return "".join(ch for ch in text if not unicodedata.combining(ch)).lower()


# (domain, patterns on the folded title): the title rules the website used before MH-955, now only an aid to `suggest`.
# An act's domains are those of its domains.json, whatever these rules say.
TITLE_RULES = [
    ("Constitutional law and elections", [r"\bustav", r"\bstatut brcko", r"izborni zakon", r"smrtne kazne"]),
    ("Personal data", [r"licnih podataka", r"osobnih podataka"]),
    ("Misdemeanours", [r"prekrsaj"]),
    ("Criminal law and procedure", [r"krivicn", r"kazneno", r"kaznenom"]),
    ("Pensions and social security", [r"penzij", r"mirovinsk", r"staz osiguranja", r"profesionalnih bolesti",
                                      r"socijalnom osiguranju"]),
    ("Education", [r"obrazovanj", r"obrazovnih isprava", r"obrazovnih kvalifikacij", r"vaspitanj", r"odgoj", r"skol", r"univerzitet", r"akreditacij", r"ucenik",
                   r"maturs", r"zvanja", r"pedagos", r"studij", r"istrazivack"]),
    ("Health care and health insurance", [r"zdravstv", r"lijek", r"apotek", r"ljekarn", r"medicinsk", r"bolnic",
                                          r"participacij", r"sprijecenosti za rad", r"osiguranog lica"]),
    ("Banking and anti-money laundering", [r"\bban(k|c|ak)", r"pranja novca", r"kreditn", r"izlozenost"]),
    ("Taxes", [r"pore[zs]", r"doprinos", r"akciz", r"dodatu vrijednost", r"indirektn", r"amortizacij", r"transfern",
               r"javnih prihoda"]),
    ("Public procurement and concessions", [r"\bnabav", r"e-aukcij", r"direktnog sporazuma",
                                            r"ozbiljnost ponude", r"tendersk", r"koncesi"]),
    ("Inheritance", [r"nasljed", r"testamen", r"ostavinsk"]),
    ("Spatial planning and construction", [r"prostorn", r"uredjenju prostora", r"gradjenj", r"\bgradnj", r"gradjevinar",
                                            r"legalizacij"]),
    ("Property, land registers and cadastre", [r"stvarn\w* prav", r"vlasnistv", r"zemljisn", r"zemljist",
                                               r"katast", r"premjer", r"nepokretnost"]),
    ("Company law and accounting", [r"privredn\w* drustv", r"gospodarsk\w* drustv", r"racunovodstv",
                                     r"revizij", r"registracij\w* poslovnih subjekata", r"\bpreduzecima\b", r"\bobrtu\b"]),
    ("Labour", [r"\bradu\b", r"radn\w* odnos", r"radnoj knjizic", r"prisustvu radnika", r"kolektivn",
                r"porodiljsk", r"premjestaj", r"zaposlenik", r"zaposljavanj", r"\bplacama\b", r"\bplat[ae]\b"]),
    ("Police and internal affairs", [r"unutrasnj\w* poslov", r"unutarnj\w* poslov", r"policij"]),
    ("Administrative procedure", [r"upravn\w* postup"]),
    ("Civil and non-contentious procedure", [r"parnic", r"izvrsn\w* postup"]),
    ("Public administration, citizenship and asylum", [r"organa uprave", r"ministarstv", r"inspekcij",
                                                       r"imenovanj", r"drzavn\w* sluzb", r"drzavljanstv", r"\bazil"]),
    ("Forests", [r"\bsum(am)?a\b", r"\bsumsk", r"\bsumarstv"]),
    ("Sport", [r"\bsport"]),
    ("Games of chance", [r"\bigr\w* na srec"]),
    ("Road traffic", [r"\bsaobracaj", r"\bpromet\w* na cest"]),
    ("Agriculture and veterinary affairs", [r"veterinar", r"zivotinj", r"poljoprivred"]),
    ("Civil protection", [r"spasavanj", r"civiln\w* zastit"]),
]


def rule_matches(title: str) -> list[str]:
    """The domains whose title rules match, in rule order: a proposal for a reader, never an assignment."""
    folded = fold(title)
    return [name for name, patterns in TITLE_RULES if any(re.search(p, folded) for p in patterns)]


class MissingDomain(Exception):
    """An act has no valid domain metadata; the message says how to add it."""


def read(path: Path):
    try:
        return json.loads(path.read_text(encoding="utf8"))
    except ValueError as e:
        raise MissingDomain(f"{path}: invalid JSON: {e}") from None


def act_name(arg: str) -> str:
    return arg.strip("/").removeprefix("corpus/")


def write_domains(folder: Path, domains: list[str], issue: str, note: str = "") -> None:
    record = {"domains": domains, "reviewed_in": issue, **({"note": note} if note else {})}
    (folder / "domains.json").write_text(json.dumps(record, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def record_problems(record: dict, names: list[str]) -> list[str]:
    """What is wrong with a record's `domains` and `reviewed_in`; `names` is the vocabulary."""
    out, domains = [], record.get("domains")
    if not isinstance(domains, list) or not domains or not all(isinstance(d, str) for d in domains):
        out.append("domains must be a non-empty list of names")
    else:
        out += [f"{d!r} is not in corpus/legal-domains.json" for d in domains if d not in names]
        if len(set(domains)) != len(domains):
            out.append("a domain is named twice")
    if not ISSUE.fullmatch(str(record.get("reviewed_in", ""))):
        out.append("reviewed_in must be an issue id (MH-123)")
    return out


def ingest_problems(folder: Path, domains: list[str], issue: str) -> list[str]:
    """For fetch_act.py: an act is ingested with its domains, given now or recorded before."""
    if domains:
        names = [d["name"] for d in read(ROOT / "corpus/legal-domains.json")]
        return record_problems({"domains": domains, "reviewed_in": issue}, names)
    if not (folder / "domains.json").exists():
        return ["a new act needs --domain NAME (repeatable, the main one first) and --issue MH-123; names: "
                "python3 scripts/corpus/legal_domains.py list"]
    return []


class Registry:
    """The vocabulary and the metadata of every act of a corpus folder."""

    def __init__(self, corpus: Path = ROOT / "corpus"):
        from check_findings import Corpus   # how a finding's norm names an act: one definition for both checks
        self.root = corpus
        self.vocabulary = read(corpus / "legal-domains.json")
        self.order = [d["name"] for d in self.vocabulary]
        self.external = read(corpus / "external-acts.json")
        self.corpus = Corpus(corpus)
        self._known: dict[str, list[str]] = {}

    def acts(self) -> list[str]:
        return sorted(p.parent.relative_to(self.root).as_posix() for p in self.root.glob("*/*/meta.json"))

    def act_problems(self, act: str) -> list[str]:
        if not (self.root / act / "meta.json").exists():
            return [f"corpus/{act} is not an act (no meta.json)"]
        path = self.root / act / "domains.json"
        if not path.exists():
            return [f"corpus/{act} has no legal domain (no domains.json): {HOW.format(act=act)}"]
        try:
            record = read(path)
        except MissingDomain as e:
            return [str(e)]
        if not isinstance(record, dict):
            return [f"corpus/{act}/domains.json: must be an object with domains and reviewed_in"]
        out = record_problems(record, self.order) + [f"unknown field {k!r}" for k in sorted(set(record) - ACT_FIELDS)]
        if "note" in record and not (isinstance(record["note"], str) and record["note"].strip()):
            out.append("note must be a non-empty text (or absent)")
        return [f"corpus/{act}/domains.json: {p}: {HOW.format(act=act)}" for p in out]

    def domains(self, act: str) -> list[str]:
        """The act's domains, the main one first. Raises MissingDomain."""
        if act not in self._known:
            problems = self.act_problems(act)
            if problems:
                raise MissingDomain("; ".join(problems))
            self._known[act] = read(self.root / act / "domains.json")["domains"]
        return self._known[act]

    def of_norm(self, norm: dict) -> list[str]:
        """The domains of the act a finding's norm cites, ingested or listed in external-acts.json."""
        folder, why = self.corpus.act(norm)
        if folder is not None:
            return self.domains(folder.relative_to(self.root).as_posix())
        for e in self.external:
            if self.cites(norm, e):
                problems = record_problems(e, self.order)
                if problems:
                    raise MissingDomain(f"corpus/external-acts.json, {e.get('title')!r}: {'; '.join(problems)}")
                return e["domains"]
        raise MissingDomain(f"{why}, so it has no legal domain: {HOW_EXTERNAL}")

    def main_domain(self, norm: dict) -> str:
        return self.of_norm(norm)[0]

    def cites(self, norm: dict, entry: dict) -> bool:
        return (self.corpus.folder(norm.get("jurisdiction", "")), norm.get("act"), norm.get("gazette")) == \
            (entry.get("jurisdiction"), entry.get("title"), entry.get("gazette"))

    def vocabulary_problems(self) -> list[str]:
        out = []
        for i, d in enumerate(self.vocabulary, 1):
            if set(d) != {"name", "covers"} or not all(isinstance(v, str) and v.strip() for v in d.values()):
                out.append(f"corpus/legal-domains.json: entry {i} must have name and covers, both texts")
            elif "|" in d["name"]:   # the website joins a finding's domains with it
                out.append(f"corpus/legal-domains.json: {d['name']!r} must not contain '|'")
        if len(set(self.order)) != len(self.order):
            out.append("corpus/legal-domains.json: a name is listed twice")
        return out

    def external_problems(self, norms: list[dict]) -> list[str]:
        out, seen = [], set()
        for i, e in enumerate(self.external, 1):
            label = f"corpus/external-acts.json: entry {i} ({e.get('title')!r})"
            if set(e) != EXTERNAL_FIELDS:
                out.append(f"{label} must have exactly {', '.join(sorted(EXTERNAL_FIELDS))}")
                continue
            out += [f"{label}: {f} must be a non-empty text" for f in ("jurisdiction", "title", "gazette", "reason")
                    if not (isinstance(e[f], str) and e[f].strip())]
            out += [f"{label}: {p}" for p in record_problems(e, self.order)]
            key = (e["jurisdiction"], e["title"], e["gazette"])
            if key in seen:
                out.append(f"{label} is listed twice")
            seen.add(key)
            if key[:2] in self.corpus.acts:
                out.append(f"{label} is in corpus/ now: remove the entry (the act's own domains.json counts)")
            elif not any(self.cites(n, e) for n in norms):
                out.append(f"{label} is cited by no finding: remove the entry")
        return out

    def problems(self, findings: list[dict]) -> list[str]:
        """Everything wrong with the vocabulary, the acts, the external acts and the acts the findings cite."""
        out = self.vocabulary_problems()
        for act in self.acts():
            out += self.act_problems(act)
        for path in sorted(self.root.glob("*/*/domains.json")):
            if not (path.parent / "meta.json").exists():
                out.append(f"{path.relative_to(self.root.parent)}: no meta.json beside it, so it describes no act")
        out += self.external_problems([n for f in findings for n in f["norms"]])
        told = set()
        for f in findings:
            for n in f["norms"]:
                if self.corpus.act(n)[0] is None:   # an ingested act was checked above
                    try:
                        self.of_norm(n)
                    except MissingDomain as e:
                        if str(e) not in told:
                            out.append(f"{f['id']}: {e}")
                        told.add(str(e))
        return out


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="command", required=True)
    sub.add_parser("check").add_argument("acts", nargs="*")
    sub.add_parser("suggest").add_argument("acts", nargs="+")
    sub.add_parser("list")
    st = sub.add_parser("set")
    st.add_argument("act")
    st.add_argument("--domain", action="append", required=True, help="repeatable, the main domain first")
    st.add_argument("--issue", required=True)
    st.add_argument("--note", default="", help="why, where the choice is not plain from the title")
    args = ap.parse_args(argv)
    reg = Registry()
    if args.command == "list":
        for d in reg.vocabulary:
            print(f"{d['name']}: {d['covers']}")
        return 0
    if args.command == "set":
        act = act_name(args.act)
        problems = record_problems({"domains": args.domain, "reviewed_in": args.issue}, reg.order)
        if not (reg.root / act / "meta.json").exists():
            problems.append(f"corpus/{act} is not an act (no meta.json)")
        if problems:
            print("\n".join(problems))
            return 1
        write_domains(reg.root / act, args.domain, args.issue, args.note.strip())
        print(f"corpus/{act}/domains.json: {', '.join(args.domain)}")
        return 0
    if args.command == "suggest":
        for act in map(act_name, args.acts):
            title = read(reg.root / act / "meta.json")["title"]
            print(f"{act}: {title}\n  title rules: {', '.join(rule_matches(title)) or 'no match'} (check against the text)")
            articles = reg.root / act / "articles.jsonl"
            for line in articles.read_text(encoding="utf8").splitlines()[:2] if articles.exists() else []:
                a = json.loads(line)
                print(f"  {a['article']}: {' '.join(a['paragraphs'])[:400]}")
        return 0
    if args.acts:
        problems = [p for act in map(act_name, args.acts) for p in reg.act_problems(act)]
        done = f"{len(args.acts)} act(s) have valid domains"
    else:
        findings = findings_store.load(ROOT)
        problems = reg.problems(findings)
        done = f"{len(reg.acts())} acts and the acts of {len(findings)} findings have valid domains"
    print("\n".join(problems) if problems else done)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
