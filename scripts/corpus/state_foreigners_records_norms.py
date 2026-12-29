#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state rulebook on the official records on foreigners (46/25;
state_foreigners_data_bylaws.py; MH-2973).

  python3 scripts/corpus/state_foreigners_records_norms.py

Čl. 12-62 repeat one pattern, so the norms come from three hand-written files in state_foreigners_records_norms/, made after reading
every article: items.txt (each item of the lists of data, in English), repeated.txt (the paragraphs on form, purpose, data subject,
source and collection, each written once and put on every paragraph with the same words) and provisions.txt (everything else, one line
per norm). Each lettered item of a list of data is one norm whose action names every item inside it; the data of čl. 9 it cites are
written out. The script stops on an item or paragraph it has no English for. It overwrites both files: run it again after a rebuild
of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402

ACT = HERE.parents[1] / "corpus" / "state" / "pravilnik-o-sadrzaju-nacinu-vodjenja-i-koristenja-sluzbenih-evidencija-o-strancima"
SRC = HERE / "state_foreigners_records_norms"
ISSUE = "MH-2973"
PREFIX = f"state/{ACT.name}#"
LAW, ASYLUM = "Zakon o strancima", "Zakon o azilu"
MODALITY = {"O": "obligation", "X": "prohibition", "P": "permission", "D": "definition", "C": "competence"}
WHO = {
    "RB": "this Rulebook", "CA": "competent authority",
    "MVP": "Ministry of Foreign Affairs (Ministarstvo vanjskih poslova BiH, MVP)",
    "DKP": "diplomatic or consular mission of BiH (diplomatsko-konzularno predstavništvo, DKP BiH)",
    "MIN": "Ministry (Ministarstvo sigurnosti BiH)", "MS": "Minister of Security (ministar sigurnosti)",
    "GP": "Border Police (Granična policija BiH)", "SL": "Service for Foreigners' Affairs (Služba za poslove sa strancima)",
    "SLU": "organisational unit of the Service for Foreigners' Affairs (organizaciona jedinica Službe)",
    "SI": "Immigration Sector of the Ministry (Sektor za imigraciju)", "SA": "Asylum Sector of the Ministry (Sektor za azil)",
    "OR": "Border Police, Service, Immigration Sector and Asylum Sector",
    "OU": "Intelligence and Security Agency (OSA), police bodies in BiH and other institutions in BiH",
}
VISA = "visa applicants and visas issued, extended or issued on a special form"
REVOKED, ANNULLED = "foreigners whose visa was revoked", "foreigners whose visa was annulled"
TRAVEL, MISSING = "travel documents for foreigners issued under the Law", "reported missing travel documents of foreigners"
VOLUNTARY, FORCED = "foreigners who left BiH voluntarily", "foreigners forcibly removed from BiH"
INTENTION = "foreigners who expressed the intention to apply for asylum"
SECOND = "decisions in second-instance procedure and in administrative disputes"
DISPUTE = "foreigners who appealed against decisions of {} and who started an administrative dispute"
# article: (who keeps the record, controller, record)
RECORDS = {
    12: ("MVP", "MVP", VISA), 13: ("MVP", "MVP", REVOKED), 14: ("MVP", "MVP", ANNULLED),
    15: ("DKP", "MVP", TRAVEL + " (travel paper for a foreigner)"), 16: ("DKP", "MVP", MISSING),
    17: ("DKP", "MVP", "foreigners who applied for residence through a DKP BiH"), 18: ("DKP", "MVP", DISPUTE.format("a DKP BiH")),
    19: ("MVP", "MVP", SECOND), 20: ("GP", "GP", "international carriers who broke the Law"), 21: ("GP", "GP", "foreigners refused entry"),
    22: ("GP", "GP", VISA + " (applications at the border)"), 23: ("GP", "GP", REVOKED + " at the border"),
    24: ("GP", "GP", ANNULLED + " at the border"), 25: ("GP", "GP", VOLUNTARY), 26: ("GP", "GP", FORCED), 27: ("GP", "GP", INTENTION),
    28: ("GP", "GP", DISPUTE.format("the Border Police")), 30: ("SLU", "SL", "foreigners whom the Service banned from leaving BiH"),
    31: ("SLU", "SL", "foreigners whose identity was being established"), 32: ("SLU", "SL", VISA + " (extension of visas)"),
    33: ("SLU", "SL", "legal and natural persons who issued invitation letters for the entry of foreigners into BiH"),
    34: ("SLU", "SL", REVOKED), 35: ("SLU", "SL", ANNULLED), 36: ("SLU", "SL", REVOKED + " or annulled with an expulsion measure"),
    37: ("SLU", "SL", TRAVEL + " (travel document for a stateless person and travel paper for a foreigner)"), 38: ("SLU", "SL", MISSING),
    39: ("SLU", "SL", "personal documents issued to foreigners"),
    40: ("SLU", "SL", "foreigners who applied for residence or have temporary or permanent residence"),
    41: ("SLU", "SL", "certificates of registration of work of foreigners during a visa, visa-free or approved stay"),
    42: ("SLU", "SL", "registrations and deregistrations of residence and changes of address of foreigners"),
    43: ("SLU", "SL", "foreigners whose residence in BiH ended"), 44: ("SLU", "SL", "foreigners whose residence in BiH was cancelled"),
    45: ("SLU", "SL", "foreigners whose residence was cancelled with an expulsion measure"),
    46: ("SLU", "SL", "foreigners given an order to leave voluntarily"), 47: ("SLU", "SL", "foreigners given an expulsion measure"),
    48: ("SLU", "SL", "foreigners granted a postponement of enforcement of the expulsion measure"),
    49: ("SLU", "SL", "foreigners whose ban on entry and residence was extended"),
    50: ("SL", "SL", "foreigners whose ban on entry and residence was shortened or lifted (kept at the headquarters of the Service)"),
    51: ("SLU", "SL", VOLUNTARY), 52: ("SLU", "SL", FORCED), 53: ("SLU", "SL", "foreigners ordered or placed under supervision"),
    54: ("SLU", "SL", DISPUTE.format("the Service")), 55: ("SLU", "SL", INTENTION),
    56: ("SLU", "SL", "foreigners given a certificate on remaining (potvrda o ostanku)"),
    57: ("SI", "SI", DISPUTE.format("the Service and the Border Police")), 58: ("SI", "SI", SECOND), 59: ("SA", "SA", "asylum seekers"),
    60: ("SA", "SA", "persons with recognised refugee status, subsidiary protection or temporary protection"),
    61: ("SA", "SA", "refugee travel documents"), 62: ("SA", "SA", "identification documents"),
}
# A paragraph with a list of its own: which data of the article's record it holds.
PART = {
    (17, 2): "applicants for temporary residence", (17, 3): "applicants for permanent residence",
    (32, 2): "foreigners whose earlier visa is extended by a new one", (32, 3): "details of the application",
    (40, 2): "foreigners whose temporary residence was approved/extended, or whose application for it was refused, rejected or discontinued",
    (40, 3): "foreigners whose permanent residence was approved, or whose application for it was refused, rejected or discontinued",
    (42, 2): "data on registrations and deregistrations delivered electronically by legal and natural persons providing accommodation, who keep "
             "them in the book of foreigners, and data delivered by the police",
    (47, 2): "data on foreigners admitted under international agreements or removed from BiH",
    (60, 2): "persons with recognised refugee status", (60, 3): "foreigners with subsidiary protection",
    (60, 4): "foreigners with temporary protection", (62, 2): "refugee cards issued", (62, 3): "subsidiary protection cards issued",
}
BASIC = {1: {"a": "first name", "b": "surname", "c": "date of birth", "d": "sex", "e": "state of birth", "f": "citizenship"},
         2: {"a": "new identities", "b": "other names", "c": "alias", "d": "father's name", "e": "mother's name", "f": "place of birth",
             "g": "travel document (kind, type, number, date, place, state and body of issue, expiry)", "h": "photograph",
             "i": "other citizenships", "j": "state of previous residence (from/to)"},
         3: {"a": "photograph", "b": "fingerprints", "c": "signature"}}
LIST3 = ("foreigners whom the Service banned from leaving BiH|foreigners whose identity was being established|international carriers who broke the "
         f"Law|foreigners refused entry|{VISA}|legal and natural persons who issued invitation letters for the entry of foreigners into BiH|"
         f"{REVOKED}|{ANNULLED}|{REVOKED} or annulled with an expulsion measure|{TRAVEL}|{MISSING}|personal documents issued to foreigners|"
         "foreigners who applied for residence, have permanent or temporary residence or a certificate on remaining|certificates of registration of "
         "work of foreigners|registrations and deregistrations of residence and changes of address|foreigners whose residence ended|foreigners "
         "whose residence was cancelled|foreigners whose residence was cancelled with an expulsion measure|foreigners given an order to leave|"
         "foreigners given an expulsion measure|foreigners granted a postponement of enforcement of the expulsion measure|foreigners whose ban on "
         f"entry and residence was extended|foreigners whose ban on entry and residence was shortened or lifted|{VOLUNTARY}|{FORCED}|measures "
         f"carried out concerning foreigners|foreigners ordered or placed under supervision|{DISPUTE.format('the Service, the Border Police or a DKP BiH')}"
         f"|{SECOND}|{INTENTION}|foreigners given a certificate on remaining (potvrda o ostanku)|asylum seekers|persons with recognised refugee status, "
         "subsidiary protection or temporary protection|refugee travel documents|identification documents issued in asylum procedures").split("|")
LIST5 = [VISA, REVOKED, ANNULLED, TRAVEL, MISSING, "foreigners who applied for residence, have permanent or temporary residence or a certificate on "
         "remaining", DISPUTE.format("a DKP BiH"), SECOND]


def key(text):
    """An item's words with the slips of spacing around '/' and '-' and the end mark taken off, as in items.txt."""
    text = re.sub(r"\s*/\s*", "/", text.strip().rstrip(",;.:").strip())
    text = re.sub(r"\s+-\s*|\s*-\s+", "-", text)
    return re.sub(r"\s*\((da/ne|DA/NE)\)", " (da/ne)", text)


def same(paragraph):
    """A paragraph's words without its number, for repeated.txt; three slips of 'osiguranja' are read as the word meant."""
    text = re.sub(r"^\(\d+\) ", "", paragraph)
    text = re.sub(r"os(?:gur|iguar|igar)anja", "osiguranja", text).replace("obezbjeđenja", "osiguranja").replace("od značaja", "značajne")
    return re.sub(r"\s+|(?<=Zakona),(?= radi)", " ", text).replace("Zakona  radi", "Zakona radi").strip()


def read(name):
    return [l for l in (SRC / name).read_text(encoding="utf-8").splitlines() if l and not l.startswith("#")]


def tree(lines):
    """[(label, text, children)] of a list's lines. The shape of a label tells its level ('a)', '1)', '(a)', '(1)')."""
    root, stack = [], []
    for line in lines:
        mark = line.strip().split(")")[0] + ")"
        node = (mark, line.strip()[len(mark):].strip(), [])
        shape = (mark[0] == "(", mark.strip("()").isdigit())
        shapes = [s for s, _ in stack]
        if shape in shapes:
            del stack[shapes.index(shape) + 1:]
        else:
            stack.append((shape, stack[-1][1][-1][2] if stack else root))
        stack[-1][1].append(node)
    return [(mark.strip("()"), t, c) for mark, t, c in root]


def nested(lines):
    """Čl. 41 prints 'a)' again under its items 3) and 4): there it is read as '(a)'."""
    start = next(i for i, l in enumerate(lines) if l.startswith("3) poslodavac"))
    return [("(" + l if i > start and re.match(r"[a-z]\)", l) else l) for i, l in enumerate(lines)]


def basics(text):
    """The data of čl. 9 an item cites, written out, and the refs."""
    m = re.search(r"iz člana 9\. (.*)", text)
    if not m:
        return "", []
    tail = m[1]
    parts, refs = [], []
    one = "(1)" in tail
    two = "(2)" in tail or "stav 2." in tail
    three = "(3)" in tail
    if not (one or two or three):
        return "all of čl. 9: " + "; ".join(f"st. {s} " + ", ".join(v.values()) for s, v in BASIC.items()), ["čl. 9"]
    if one:
        parts.append(("čl. 9 st. 1", ", ".join(BASIC[1].values())))
        refs.append("čl. 9 st. 1")
    if two:
        letters = sorted(set(re.findall(r"\b([a-j])\)", tail)))
        assert letters, text
        parts.append(("čl. 9 st. 2", "; ".join(f"{x}) {BASIC[2][x]}" for x in letters)))
        refs += [f"čl. 9 st. 2 tač. {x}" for x in letters]
    if three:
        parts.append(("čl. 9 st. 3", ", ".join(BASIC[3].values())))
        refs.append("čl. 9 st. 3")
    return " and ".join(f"{c}: {d}" for c, d in parts), refs


ITEMS = dict(line.rsplit(" = ", 1) for line in read("items.txt"))
USED = set()


def english(node):
    label, text, children = node
    k = key(text)
    USED.add(k)
    data, refs = basics(text)
    out = ITEMS[k] + (f" of {data}" if data else "")
    if children:
        bits = []
        for c in children:
            e, r = english(c)
            bits.append(f"{c[0]} {e}")
            refs += [x for x in r if x not in refs]
        out += ": " + "; ".join(bits)
    return out, refs



def main():
    entries = [json.loads(l) for l in (ACT / "articles.jsonl").read_text(encoding="utf-8").splitlines()]
    text = {int(e["article"][4:]): e["paragraphs"] for e in entries}
    norms = {}     # (article, paragraph, order) -> [norm]
    reviews = []

    def add(n, st, tac, modality, who, action, conditions=(), values=None, refs=(), quote=None, letters=""):
        single = len(text[n]) == 1
        cite = f"čl. {n}" + ("" if single else f" st. {st}") + (f" tač. {tac}" if tac else "")
        norms.setdefault((n, st), []).append({
            "article": cite, "modality": MODALITY[modality], "addressee": WHO[who], "action": (f"(tač. {letters}) " if letters else "") + action,
            "conditions": list(conditions), "values": values or {}, "refs": list(dict.fromkeys(refs)), "quote": re.sub(r"\s+", " ", quote).strip()})

    def items(n, st, make):
        """One norm for each top item; two-letter items have no tač. form and sit on the paragraph."""
        lines = text[n][st - 1].split("\n")[1:]
        nodes = tree(nested(lines) if n == 41 else lines)
        top, j = [], 0
        for a, t, _ in nodes:           # the first line of each top item, for the quote
            while not (lines[j].startswith(f"{a})") and lines[j].endswith(t)):
                j += 1
            top.append(j)
            j += 1
        for i, (node, a) in enumerate(zip(nodes, top)):
            b = top[i + 1] if i + 1 < len(top) else len(lines)
            two = len(node[0]) > 1 and node[0].isalpha() or (n, node[0]) == (41, "c")   # čl. 41: labels met twice
            make(i, node, "" if two else node[0], node[0] if two else "", " ".join(lines[a:b]))

    repeated, seen = {}, set()
    for line in read("repeated.txt"):
        cite, modality, who, action, conditions = [c.strip() for c in line.split("|")]
        n, st = map(int, cite.split("."))
        assert same(text[n][st - 1]) not in repeated, cite
        repeated[same(text[n][st - 1])] = (cite, modality, who, action, conditions)

    provisions = {}
    for line in read("provisions.txt"):
        cite, modality, who, action, conditions, values, refs, quote = [c.strip() for c in line.split("|")]
        m = re.fullmatch(r"(\d+)(?:\.(\d*))?(?:\.(\w+))?(\+)?", cite)
        n, st, tac = int(m[1]), int(m[2] or 1), m[3] or ""
        body = text[n][st - 1]
        if tac:
            lines = body.split("\n")
            nodes = tree(lines[1:])
            i = [x[0] for x in nodes].index(tac)
            whole = body[body.index(f"\n{tac}) ") + 1:]
            if i + 1 < len(nodes):
                whole = whole[:whole.index(f"\n{nodes[i + 1][0]}) ")]
        else:
            whole = body
        if "..." in quote:
            a, b = quote.split("...")
            i = body.index(a)
            q = body[i:body.index(b, i + len(a)) + len(b)]
        elif quote:
            assert quote in body, cite
            q = quote
        else:
            q = whole
        provisions.setdefault((n, st), []).append((tac, modality, who, action, [c.strip() for c in conditions.split(";;") if c.strip()],
                                                   json.loads(values) if values else {}, [r.strip() for r in refs.split(";;") if r.strip()], q))

    for n, paragraphs in text.items():
        for st, body in enumerate(paragraphs, 1):
            has_list = "\n" in body
            for tac, *rest in provisions.get((n, st), []):
                add(n, st, tac, *rest)
            if (n, st) in ((3, 2), (5, 1)):
                names = LIST3 if n == 3 else LIST5
                items(n, st, lambda i, node, tac, two, q: add(
                    n, st, tac, "O" if n == 3 else "C", "CA" if n == 3 else "MVP", ("keep" if n == 3 else "is competent for") +
                    " the record of " + names[i], quote=q, letters=two))
                assert len(names) == len(tree(body.split("\n")[1:]))
            elif n == 9:
                lead = {1: "compulsory basic data that the records on foreigners contain", 2: "other basic data on a foreigner that the records may "
                        "contain", 3: "personal data of a special category on a foreigner"}[st]
                items(n, st, lambda i, node, tac, two, q: add(n, st, tac, "D", "RB", f"{lead}: {BASIC[st][tac]}", refs=["čl. 3 st. 2"] if st < 3 else [],
                                                              quote=q))
            elif n in RECORDS:
                keeper, controller, record = RECORDS[n]
                if same(body) in repeated:
                    cite, modality, who, action, conditions = repeated[same(body)]
                    seen.add(cite)
                    refs = [f"čl. {n} st. {s}" for s in re.findall(r"stava \((\d)\)", body)]
                    if n == 62 and st == 4:
                        refs = ["čl. 62 st. 2", "čl. 62 st. 3"]
                    if body.split(") ", 1)[1].startswith("Svrha"):
                        refs = ([f"{LAW} čl. 128 st. 4", f"{LAW} čl. 129"] if "članom 128" in body else
                                [f"{ASYLUM} čl. 80 st. 3", f"{LAW} čl. 129 st. 2"] if "članom 80" in body else [])
                    if "Pravilnikom o azilu" in body:
                        refs.append("Pravilnik o azilu")
                    add(n, st, "", modality, keeper if who == "B" else who, action, [conditions] if conditions else [], refs=refs, quote=body)
                elif "Kontrolor podataka" in body[:25]:
                    what = f"the controller of the data of the record is the {WHO[controller]}"
                    if ", osim" in body:
                        head, tail = body.split(", osim")
                        add(n, st, "", "D", "RB", what, ["except for the item of st. 1 tač. d item 22 (status of the check and note on the checks in the ROS)"],
                            refs=[f"čl. {n} st. 1 tač. d"], quote=head)
                        odd = "the text cites 'stava (1) tačka 22)' without tač. d" if n == 12 else "the text calls the item 'alineja 22)'"
                        add(n, st, "", "D", "RB", f"the controller of the item of st. 1 tač. d item 22 (status of the check and note on the checks in the ROS) is "
                            f"the {WHO['SL']}", [odd], refs=[f"čl. {n} st. 1 tač. d"], quote="osim" + tail)
                    else:
                        add(n, st, "", "D", "RB", what, quote=body)
                elif "Pravni osnov" in body[:20]:
                    m = re.search(r"članom (\d+)\. stav (?:\((\d)\) )?tačka (\w+)\) (Zakona o azilu|Zakona)\.", body)
                    law = ASYLUM if m[1] == "80" else LAW
                    ref = f"{law} čl. {m[1]} st. 1 tač. {m[3]}"
                    add(n, st, "", "D", "RB", f"the legal basis for keeping the record is čl. {m[1]} st. 1 tač. {m[3]} of the {law}",
                        [] if m[2] else ["the text cites čl. 128 'stav' without the paragraph's number; st. 1 is read, whose tač. ee fits"], refs=[ref], quote=body)
                elif has_list and body.split(") ", 1)[1].startswith("Izvor"):
                    items(n, st, lambda i, node, tac, two, q: add(n, st, tac, "D", "RB", "source of the personal data and way of collecting them: " +
                                                                  english(node)[0], quote=q))
                elif has_list:
                    where = f"enter in the record of {record}, " + (PART[n, st] + ": " if (n, st) in PART else "")

                    def make(i, node, tac, two, q):
                        e, refs = english(node)
                        add(n, st, tac, "O", keeper, where + e, refs=refs, quote=q, letters=two)
                        if two and n != 41 and len(node[1]) < 40:
                            reviews.append((n, st, two, e))
                    items(n, st, make)
                else:
                    assert (n, st) in provisions, (n, st, body)
            else:
                assert (n, st) in provisions, (n, st, body)
    assert len(seen) == len(repeated), {v[0] for v in repeated.values()} - seen
    assert set(ITEMS) == USED, set(ITEMS) - USED

    out, count, by_text = [], {}, {}
    for group in norms.values():
        for norm in group:
            m = check_norms.ARTICLE.fullmatch(norm["article"])
            base = f"cl-{m['art']}" + (f"-{m['st']}" if m["st"] else "") + (f"-t{m['t']}" if m["t"] else "")
            count[base] = count.get(base, 0) + 1
            nid = PREFIX + base + (f".{count[base]}" if count[base] > 1 else "")
            out.append({"id": nid, **norm})
            m = re.match(r"\(tač\. (\w+)\)", norm["action"])
            if m:
                by_text[norm["article"], m[1]] = nid
    (ACT / "norms.jsonl").write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in out), encoding="utf-8")
    cover = [{"provision": "čl. 41 st. 1", "status": "covered", "norms": [x["id"] for x in out if x["article"].startswith("čl. 41 st. 1")],
              "note": f"Read in {ISSUE}: three items a) to c), one norm each; c) prints a) to i) again under its items 3) and 4), and its norm names all of them",
              "issue": ISSUE}]
    for n, st, two, e in reviews:
        cover.append({"provision": f"čl. {n} st. {st} tač. {two}", "status": "covered", "norms": [by_text[f"čl. {n} st. {st}", two]],
                      "note": f"Read in {ISSUE}: the norm on the paragraph is the item ({e}); its words are too short for the report to place them",
                      "issue": ISSUE})
    (ACT / "coverage.jsonl").write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in cover), encoding="utf-8")
    print(len(out), "norms,", len(cover), "review records")


if __name__ == "__main__":
    main()
