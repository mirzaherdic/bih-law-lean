#!/usr/bin/env python3
"""Review packets for an independent lawyer's review of selected findings (MH-658).

The selection is `documentation/legal-review/selection.json` (ids, why each was chosen, a Bosnian statement of the
claim and a question for that finding). For each finding this writes `documentation/legal-review/packets/<id>.md`:

- the claim (the finding's title, and the Bosnian statement), its kind, scope, proof status and the agent's severity;
- every article the finding cites, whole and verbatim from `corpus/` (`articles.jsonl`), with the quotes the finding
  rests on, the gazette numbers of the version read, the official source URLs and how the text was consolidated;
- temporal applicability: what `meta.json` records about each act (publication, entry into force, application,
  end, repealed provisions, the day the text was fetched);
- the priority analysis each Lean proof uses (`unsettled_of_rank_ne`, ...), in words, in English and Bosnian;
- links to both Lean modules at a pinned commit, and the issues that proved and cross-checked the finding;
- the finding's own explanation (agent-written), general and finding-specific review questions in English and
  Bosnian, and a response form whose verdict maps onto `legal_review` (docs/method/findings.md, "Four separate axes").

It also writes `packets/README.md`, the index. The packets say on every page that no lawyer has reviewed the finding:
`legal_review` is set only from a lawyer's response, never by an agent (docs/method.md, "Rules for every session").

    python3 scripts/legal_review/packets.py           # write the packets
    python3 scripts/legal_review/packets.py --check   # verify; exit 1 on a problem

`--check` fails when a selected finding no longer meets the selection criteria, a phrase the selection quotes
('…' in `claim_bs` or a question) is not verbatim in the articles the finding cites, the pinned commit lacks a Lean
module, or a packet is missing. A packet that differs from what the generator would write now is reported as stale
without failing: a packet is a snapshot; regenerate it (and say so to the reviewer) before sending it.
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
sys.path.insert(0, str(ROOT / "scripts"))
import check_findings as cf  # noqa: E402

REVIEW = ROOT / "documentation" / "legal-review"
REPO_URL = "https://github.com/mirzaherdic/bih-law-lean"
CONFLICT_KINDS = {"duty_conflict", "permission_conflict"}

# The lemma a GenuineConflict proof uses to show that no reconciling rule decides the collision
# (BihLaw/Defeasible.lean; docs/method/formalizing.md, "Exceptions, priority rules and open terms").
PRIORITY = {
    "unsettled_of_rank_ne": (
        "The two provisions have different ranks (a law and a bylaw). Lex specialis and lex posterior compare only "
        "provisions of the same rank, and neither text contains a clause by which it gives way to the other. Lex "
        "superior says which provision is to be applied (the law), but it does not make the collision lawful: the "
        "bylaw provision is inconsistent with the law, and the project records that inconsistency as the defect.",
        "Dvije odredbe su različitog ranga (zakon i podzakonski akt). Lex specialis i lex posterior porede samo "
        "odredbe istog ranga, a nijedan tekst ne sadrži odredbu kojom ustupa pred drugim. Pravilo lex superior "
        "određuje koja se odredba primjenjuje (zakon), ali time sukob ne postaje zakonit: odredba podzakonskog akta "
        "nije u skladu sa zakonom, i projekt tu nesaglasnost bilježi kao nedostatak."),
    "unsettled_of_order_ne": (
        "The provisions belong to different legal orders (a state law and an entity or Brčko District law). Lex "
        "specialis, lex posterior and clauses of precedence work only within one legal order, and neither text yields "
        "to the other. The proof takes the state law as binding on its own terms; whether the State was competent to "
        "bind the entity in this matter is a constitutional question the proof does not decide.",
        "Odredbe pripadaju različitim pravnim poretcima (državni zakon i zakon entiteta ili Brčko distrikta). Lex "
        "specialis, lex posterior i klauzule o prednosti djeluju samo unutar jednog pravnog poretka, a nijedan tekst "
        "ne ustupa pred drugim. Dokaz uzima državni zakon kao obavezujući prema njegovom vlastitom tekstu; da li je "
        "država bila nadležna da u ovoj materiji obaveže entitet ustavno je pitanje koje dokaz ne rješava."),
    "unsettled_within_act": (
        "Both provisions are in one act and have the same conditions: lex specialis needs one of them to be narrower, "
        "lex posterior needs two acts, and neither provision contains a clause giving the other priority.",
        "Obje odredbe su u istom aktu i imaju iste uslove: lex specialis zahtijeva da jedna od njih bude uža, lex "
        "posterior zahtijeva dva akta, a nijedna odredba ne sadrži klauzulu kojom drugoj daje prednost."),
    "unsettled_within_act_of_incomparable": (
        "Both provisions are in one act and their conditions cross (each covers cases the other does not), so neither "
        "is the special rule; lex posterior needs two acts, and no clause gives either priority.",
        "Obje odredbe su u istom aktu, a njihovi uslovi se ukrštaju (svaka obuhvata slučajeve koje druga ne "
        "obuhvata), pa nijedna nije posebno pravilo; lex posterior zahtijeva dva akta, a nijedna klauzula ne daje "
        "prednost nijednoj od njih."),
    "unsettled_specialis_posterior": (
        "Two laws of the same legal order and rank: the earlier one is the more special, the later one the more "
        "general. Lex specialis points to the earlier law and lex posterior to the later one; the rules point in "
        "opposite directions and neither decides.",
        "Dva zakona istog pravnog poretka i ranga: raniji je posebniji, a kasniji općenitiji. Lex specialis upućuje "
        "na raniji, a lex posterior na kasniji zakon; pravila upućuju u suprotnim smjerovima i nijedno ne odlučuje."),
}

GENERAL_QUESTIONS = [
    ("Text and version", "Tekst i verzija",
     "Are the articles in section 2 reproduced accurately, and is the version read (the gazette numbers given) the one in "
     "force today? Name any amendment, official consolidated text, repeal or Constitutional Court decision that "
     "changes them.",
     "Da li su članovi u odjeljku 2 tačno preneseni i da li je pročitana verzija (navedeni brojevi službenog glasila) "
     "ona koja je danas na snazi? Navedite svaku izmjenu, službeni prečišćeni tekst, prestanak važenja ili odluku "
     "Ustavnog suda koja ih mijenja."),
    ("Time", "Vremensko važenje",
     "Do both provisions apply at the same time to the situation described (entry into force, start of application, "
     "transitional provisions)?",
     "Da li se obje odredbe primjenjuju u isto vrijeme na opisanu situaciju (stupanje na snagu, početak primjene, "
     "prijelazne odredbe)?"),
    ("Reading", "Tumačenje",
     "Is each provision read correctly in the claim: its addressee, its conditions ('i' against 'ili'), the defined "
     "terms it uses?",
     "Da li je svaka odredba u tvrdnji pravilno protumačena: adresat, uslovi ('i' naspram 'ili'), definisani pojmovi "
     "koje koristi?"),
    ("Overlap", "Preklapanje",
     "Does the example situation in the explanation fall under both provisions? Is there a definition, scope "
     "provision, exception or transitional provision, here or in another act, that takes it out of either?",
     "Da li primjer situacije iz obrazloženja potpada pod obje odredbe? Postoji li definicija, odredba o području "
     "primjene, izuzetak ili prijelazna odredba, u ovom ili drugom aktu, koja ga isključuje iz jedne od njih?"),
    ("Priority", "Prednost",
     "Does a rule of priority settle the collision, so that the legal order already says which provision governs and "
     "the other gives way (lex specialis, lex posterior, an express clause, or another rule of interpretation used in "
     "BiH)? Where a law and a bylaw collide, do you agree that the bylaw's inconsistency is a defect even though the "
     "law prevails?",
     "Da li neko pravilo o prednosti rješava sukob, tako da pravni poredak već određuje koja odredba važi, a druga "
     "ustupa (lex specialis, lex posterior, izričita klauzula ili drugo pravilo tumačenja koje se primjenjuje u BiH)? "
     "Kada su zakon i podzakonski akt u sukobu, da li se slažete da je nesaglasnost podzakonskog akta nedostatak "
     "iako prevladava zakon?"),
    ("Practice", "Praksa",
     "Do you know case law, administrative practice, official opinions or an authentic interpretation that decide "
     "the question?",
     "Da li Vam je poznata sudska praksa, upravna praksa, službena mišljenja ili autentično tumačenje koje rješava "
     "ovo pitanje?"),
    ("Significance", "Značaj",
     "How significant is the conflict in practice (who is affected, how often)?",
     "Koliki je praktični značaj sukoba (koga pogađa, koliko često)?"),
]

VERDICTS = [("agrees", "slaže se", "it is a genuine conflict as described", "radi se o stvarnom sukobu kako je opisan"),
            ("disagrees", "ne slaže se", "it is not a conflict, or not as described",
             "ne radi se o sukobu, ili ne onakvom kako je opisan"),
            ("unsure", "nije siguran/sigurna", "the question cannot be answered with confidence",
             "na pitanje se ne može pouzdano odgovoriti")]

CYRILLIC = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
                    ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p",
                     "r", "s", "t", "ć", "u", "f", "h", "c", "č", "dž", "š",
                     "A", "B", "V", "G", "D", "Đ", "E", "Ž", "Z", "I", "J", "K", "L", "Lj", "M", "N", "Nj", "O", "P",
                     "R", "S", "T", "Ć", "U", "F", "H", "C", "Č", "Dž", "Š"]))


def latin(text: str) -> str:
    return "".join(CYRILLIC.get(ch, ch) for ch in text)


def load_selection() -> dict:
    return json.loads((REVIEW / "selection.json").read_text(encoding="utf8"))


def load_findings() -> dict[str, dict]:
    return {f["id"]: f for f in findings_store.load(ROOT)}


def criteria_problems(f: dict) -> list[str]:
    """Why a finding does not meet the selection criteria of selection.json (empty when it does)."""
    out = []
    if f.get("status") != "certified" or not (f.get("lean") or {}).get("cross_check"):
        out.append(f"status is {f.get('status')!r}, not certified with a cross-check")
    if f.get("kind") not in CONFLICT_KINDS:
        out.append(f"kind {f.get('kind')!r} is not a conflict between norms")
    if f.get("scope") == "amendment":
        out.append("scope is amendment")
    if f.get("severity") not in {"high", "medium"}:
        out.append(f"severity is {f.get('severity')!r}")
    if f.get("open_terms"):
        out.append("rests on open terms")
    if f.get("quote_exceptions"):
        out.append("has quote_exceptions")
    if f.get("legal_review"):
        out.append("already has a legal_review")
    return out


def module_path(module: str) -> str:
    return module.replace(".", "/") + ".lean"


def theorem_block(text: str, short: str) -> str:
    """The source of `theorem <short>` up to the next declaration."""
    m = re.search(rf"^(?:private )?theorem {re.escape(short)}\b", text, re.M)
    if not m:
        return ""
    end = re.search(r"^(?:/--|theorem |lemma |def |structure |abbrev |instance |end |namespace |section )",
                    text[m.end():], re.M)
    return text[m.start(): m.end() + (end.start() if end else len(text))]


def priority_lemmas(module: str, theorem: str) -> list[str]:
    path = ROOT / module_path(module)
    if not path.exists():
        return []
    text = path.read_text(encoding="utf8")
    local = set(re.findall(r"^(?:private )?theorem (\w+)", text, re.M))
    todo, seen, block = [theorem.rsplit(".", 1)[-1]], set(), ""
    while todo:    # the proof and the theorems of its own module that it uses, which may hold the priority step
        name = todo.pop()
        seen.add(name)
        part = re.sub(r"--.*", "", theorem_block(text, name))
        block += part
        todo += (set(re.findall(r"\w+", part)) & local) - seen - set(todo)
    return [name for name in PRIORITY if re.search(rf"\b{name}\b", block)]


def proves_prevails(module: str) -> bool:
    path = ROOT / module_path(module)
    return path.exists() and re.search(r"^theorem \w+\s*:[^:=]*Prevails", path.read_text(encoding="utf8"), re.M | re.S) is not None


def cited_articles(f: dict, corpus: cf.Corpus) -> list[dict]:
    """The whole articles a finding cites, in order of first citation, each with its act and the norms citing it."""
    out: dict[tuple, dict] = {}
    for i, norm in enumerate(f["norms"], 1):
        act, why = corpus.act(norm)
        if act is None:
            raise SystemExit(f"{f['id']} norm {i}: {why}")
        match = cf.FINDING_REF.fullmatch(norm["article"])
        name = f"čl. {match['art']}" if match else re.sub(r"\s*\(.*\)$", "", norm["article"])
        key = (act, name)
        if key not in out:
            _, whole, failure = cf.provision_texts(corpus.articles(act), norm["article"])
            if not whole:
                raise SystemExit(f"{f['id']} norm {i}: {failure}")
            meta = json.loads((act / "meta.json").read_text(encoding="utf8"))
            out[key] = {"act": act, "meta": meta, "name": name, "texts": whole, "norms": []}
        out[key]["norms"].append((i, norm))
    return list(out.values())


def quoted_phrases(text: str) -> list[str]:
    return [p for p in re.findall(r"(?<!\w)'([^']+?)'(?!\w)", text) if p.strip()]


def phrase_problems(fid: str, sel: dict, articles: list[dict]) -> list[str]:
    """Every phrase the selection quotes for a finding must be verbatim in an article it cites (Cyrillic acts may be
    quoted in Latin script)."""
    texts = [t for a in articles for t in a["texts"]]
    out = []
    for field in ("claim_bs", "question_en", "question_bs"):
        for phrase in quoted_phrases(sel.get(field, "")):
            if not any(cf.check_norms.quote_in(phrase, t) or cf.check_norms.quote_in(latin(phrase), latin(t))
                       for t in texts):
                out.append(f"{fid}: {field} quotes {phrase!r}, which is not verbatim in the articles it cites")
    return out


def md_escape(line: str) -> str:
    line = line.replace("\\", "\\\\")
    for ch in "*_`[]<>|":
        line = line.replace(ch, "\\" + ch)
    line = re.sub(r"^(\s*)(\d+)([.)])", r"\1\2\\\3", line)
    line = re.sub(r"^(\s*)([-+#])", r"\1\\\2", line)
    return line


def blockquote(text: str) -> str:
    return "\n>\n".join("> " + md_escape(p.strip()) for p in text.split("\n") if p.strip())


def rel(path: Path) -> str:
    return path.relative_to(ROOT).as_posix()


def consolidation_line(meta: dict) -> str:
    """The packet line on a text the corpus takes as consolidated by its source, from `meta.json` `consolidation`
    (MH-673): official only where the act's notes show that the competent body established it."""
    c = meta.get("consolidation") or {}
    by, by_bs, status = c.get("by", "?"), c.get("by_bs", "?"), c.get("status")
    label = f" ('{c['label']}')" if c.get("label") else ""
    if status == "official":
        return (f"- Text / Tekst: an official consolidated text, established by the {by} / službeni prečišćeni tekst, "
                f"utvrdilo ga je nadležno tijelo: {by_bs}")
    if status == "unofficial":
        return (f"- Text / Tekst: a consolidated text published by the {by}{label}, not an official consolidated text "
                f"(see the act's notes) / prečišćeni tekst, izvor: {by_bs}{label}; nije službeni prečišćeni "
                "tekst (vidjeti napomene uz akt)")
    if status == "as_published":
        return (f"- Text / Tekst: as published ({by}); the corpus records no amendment / kako je objavljen "
                f"({by_bs}); korpus ne bilježi izmjene")
    if status == "not_stated":
        return (f"- Text / Tekst: a consolidated text published by the {by}{label}; the corpus does not record whether "
                "it is official (see the act's notes; question 1) / prečišćeni tekst, izvor: "
                f"{by_bs}{label}; korpus ne bilježi da li je službeni (vidjeti napomene uz akt; pitanje 1)")
    raise ValueError(f"{meta.get('title')}: consolidated act without a valid 'consolidation' record "
                     "(scripts/corpus/test_consolidation.py)")


def temporal_lines(meta: dict, article_names: list[str]) -> list[str]:
    lines = [f"- Version read / Pročitana verzija: {meta.get('gazette', '?')}"]
    if meta.get("consolidated"):
        lines.append(consolidation_line(meta))
    elif "," not in str(meta.get("gazette", "")):
        lines.append("- Text / Tekst: as published; the corpus records no amendment / kako je objavljen; korpus ne "
                     "bilježi izmjene")
    else:
        lines.append("- Text / Tekst: no official consolidated text; the amendments listed were applied to the original "
                     "by the project (see the explanation) / nije službeni prečišćeni tekst; navedene izmjene je na "
                     "osnovni tekst primijenio projekt (vidjeti obrazloženje)")
    pub = meta.get("published")
    if isinstance(pub, dict) and pub.get("date"):
        lines.append(f"- Published / Objavljeno: {pub.get('issue', '')} on {pub['date']}")
    validity = meta.get("validity") or {}
    for key, label in (("in_force", "Entry into force / Stupanje na snagu"),
                       ("applies_from", "Applies from / Primjenjuje se od")):
        v = validity.get(key)
        if isinstance(v, dict) and v.get("date"):
            lines.append(f"- {label}: {v['date']} ({v.get('evidence', '')}; {v.get('article', '')})")
    ends = validity.get("ends")
    if isinstance(ends, dict):
        if ends.get("date"):
            lines.append(f"- Ceases to apply / Prestaje se primjenjivati: {ends['date']}")
        elif ends.get("unrepealed"):
            lines.append(f"- Ends / Prestanak: no repealing act found ({ends['unrepealed']})")
    if not validity:
        lines.append("- Dates of entry into force and application: not recorded in the corpus for this act; the "
                     "reviewer is asked to confirm them (question 2) / datumi stupanja na snagu i primjene nisu "
                     "evidentirani u korpusu za ovaj akt; molimo recenzenta da ih potvrdi (pitanje 2)")
    repealed = meta.get("repealed") or {}
    for name in article_names:
        for key, value in repealed.items():
            if key == name or key.startswith(name + " "):
                lines.append(f"- Repealed provision / Prestala odredba: {key} ({value})")
    if meta.get("fetched_at"):
        lines.append(f"- Text fetched / Tekst preuzet: {meta['fetched_at'][:10]}")
    return lines


def render(f: dict, sel: dict, corpus: cf.Corpus, commit: str, number: int) -> str:
    lean = f["lean"]
    cross = lean["cross_check"]
    articles = cited_articles(f, corpus)
    out = [f"# Review packet {number}/20: {f['id']}", "",
           "> **Not reviewed by a lawyer. / Nalaz nije pregledao pravnik.** This packet asks for an independent "
           "legal review. Until a qualified lawyer's written response is received, nothing in this project may claim "
           "that this finding was externally reviewed. / Ovaj paket traži nezavisnu pravnu ocjenu. Dok se ne primi "
           "pisani odgovor kvalifikovanog pravnika, ništa u ovom projektu ne smije tvrditi da je nalaz vanjski "
           "pregledan.", "",
           "## 1. Claim / Tvrdnja", "",
           f"**English:** {f['title']}", "",
           f"**Bosanski:** {sel['claim_bs']}", "",
           "| | |", "|---|---|",
           f"| Kind / Vrsta | {f['kind']} |",
           f"| Scope / Odnos | {f['scope']} |",
           f"| Severity (the agent's estimate) / Težina (procjena agenta) | {f['severity']} |",
           f"| Domain / Oblast | {sel['domain']} |",
           "| Proof status / Status dokaza | certified: proved twice in Lean 4, the second time by a session that had "
           "not seen the first / certifikovano: dokazano dva puta u Lean 4, drugi put u sesiji koja nije vidjela prvi "
           "dokaz |",
           "| Legal review / Pravna ocjena | none / nema |",
           f"| Why selected / Zašto je odabran | {sel['reason']} |", "",
           "## 2. Provisions, verbatim / Odredbe, doslovno", "",
           "Whole articles as held in the project's corpus (from the official sources listed). The quotes the finding "
           "rests on are given under each article. / Cijeli članovi kako su sačuvani u korpusu projekta (iz navedenih "
           "službenih izvora). Citati na kojima nalaz počiva navedeni su ispod svakog člana.", ""]
    acts_seen: dict[Path, dict] = {}
    for n, a in enumerate(articles, 1):
        meta = a["meta"]
        acts_seen.setdefault(a["act"], {"meta": meta, "names": []})["names"].append(a["name"])
        out += [f"### 2.{n} {meta['title']}, {a['name']}", "",
                f"{meta.get('jurisdiction', '')} · {meta.get('rank', '')} · {meta.get('gazette', '')} · "
                f"corpus: `{rel(a['act'])}`", ""]
        for text in a["texts"]:
            out += [blockquote(text), ""]
        out.append("Cited by the finding / Nalaz citira:")
        out.append("")
        for i, norm in a["norms"]:
            out.append(f"- norm {i}, {norm['article']}: “{norm['quote']}”")
        urls = sorted({norm["url"] for _, norm in a["norms"] if norm.get("url")})
        if urls:
            out.append(f"- source / izvor: {', '.join(urls)}")
        out.append("")
    out += ["## 3. Temporal applicability / Vremensko važenje", "",
            "The finding was read on the version of each act held in the corpus at the time of reading, as listed "
            "here; certified findings are not re-dated unless their norms' dates are in question "
            "(docs/method/temporal.md). / Nalaz je pročitan na verziji svakog akta koja je u to vrijeme bila u "
            "korpusu, kako je ovdje navedeno.", ""]
    for act, info in acts_seen.items():
        meta = info["meta"]
        out += [f"**{meta['title']}** ({', '.join(info['names'])})", ""]
        out += temporal_lines(meta, info["names"])
        sources = meta.get("source_urls") or []
        if sources:
            out.append(f"- Official sources / Službeni izvori: {', '.join(sources)}")
        out += [f"- Metadata / Metapodaci: {REPO_URL}/blob/{commit}/{rel(act)}/meta.json", ""]
    out += ["## 4. Priority rules / Pravila o prednosti", "",
            "The project tests four rules: lex specialis, lex posterior, lex superior and express clauses ('ako zakonom "
            "nije drugačije određeno', 'bez obzira na'). A collision one of the first, second or fourth decides is "
            "rejected as settled; lex superior names the provision to apply but does not settle the collision. / "
            "Projekt ispituje četiri pravila: lex specialis, lex posterior, lex superior i izričite klauzule. Sukob "
            "koji rješava prvo, drugo ili četvrto pravilo odbacuje se kao riješen; lex superior određuje odredbu koja "
            "se primjenjuje, ali ne rješava sukob.", ""]
    lemmas = []
    for module, theorem in ((lean["module"], lean["theorem"]), (cross["module"], cross["theorem"])):
        for name in priority_lemmas(module, theorem):
            if name not in lemmas:
                lemmas.append(name)
    own = (sel.get("priority_en"), sel.get("priority_bs"))    # a proof that settles the priority without a shared lemma
    if not lemmas and all(own):
        out += [f"- {own[0]}", f"- {own[1]}"]
    elif not lemmas:
        raise SystemExit(f"{f['id']}: no priority lemma found in the proofs of {lean['theorem']} and {cross['theorem']}")
    for name in lemmas:
        en, bs = PRIORITY[name]
        out += [f"- **{name}**", f"  - {en}", f"  - {bs}"]
    if proves_prevails(lean["module"]) or proves_prevails(cross["module"]):
        out.append("- The modules also prove which provision is to be applied (`Prevails`, lex superior). / Moduli "
                   "dokazuju i koja se odredba primjenjuje (lex superior).")
    out += ["", "The explanation in section 6 states the clauses the proofs encode and the readings they rest on. / "
            "Obrazloženje u odjeljku 6 navodi klauzule koje dokazi kodiraju i tumačenja na kojima počivaju.", "",
            "## 5. Proofs / Dokazi", "",
            f"- First proof / Prvi dokaz: `{lean['theorem']}` in "
            f"[{module_path(lean['module'])}]({REPO_URL}/blob/{commit}/{module_path(lean['module'])}) "
            f"(finding found in {f['found_in']}, {f['found_at']})",
            f"- Blind cross-check / Nezavisna provjera: `{cross['theorem']}` in "
            f"[{module_path(cross['module'])}]({REPO_URL}/blob/{commit}/{module_path(cross['module'])}) ({cross['issue']})",
            f"- Commit: `{commit}`; rebuild with `lake build` (Lean 4, no Mathlib); `python3 scripts/audit/run.py` "
            "checks that no proof uses `sorry` or an axiom beyond Lean's standard three.",
            "- A proof shows that the conflict follows from the formal versions of the provisions; it does not show that "
            "the formal versions say what the articles say. That is what this review asks. / Dokaz pokazuje da sukob "
            "slijedi iz formalnih verzija odredbi; ne pokazuje da formalne verzije kažu ono što kažu članovi. To je "
            "predmet ove ocjene.", "",
            "## 6. The project's explanation (agent-written, English" + (" and Bosnian" if f.get("explanation_bs") else "")
            + ") / Obrazloženje projekta (napisao agent, na engleskom"
            + (" i bosanskom" if f.get("explanation_bs") else "") + ")", "", f['explanation'], ""]
    if f.get("explanation_bs"):
        out += ["*Na bosanskom / In Bosnian:*", "", f["explanation_bs"], ""]
    out += ["## 7. Questions / Pitanja", ""]
    for n, (en_t, bs_t, en, bs) in enumerate(GENERAL_QUESTIONS, 1):
        out += [f"**Q{n}. {en_t} / {bs_t}.** {en}", "", f"*{bs}*", ""]
    k = len(GENERAL_QUESTIONS) + 1
    out += [f"**Q{k}. This finding / Ovaj nalaz.** {sel['question_en']}", "", f"*{sel['question_bs']}*", "",
            "## 8. Response / Odgovor", "",
            "Please answer in writing, in Bosnian, Croatian, Serbian or English, and sign. The verdict is recorded "
            "unchanged in the finding's `legal_review` (reviewer, date, verdict, note). / Molimo da odgovorite "
            "pisano, na bosanskom, hrvatskom, srpskom ili engleskom jeziku, i potpišete. Ocjena se bez izmjena unosi u "
            "polje `legal_review` nalaza.", "",
            "- Reviewer (name, qualification, bar membership) / Recenzent (ime, kvalifikacija, članstvo u komori):",
            "- Date / Datum:",
            "- Conflicts of interest, if any / Sukob interesa, ako postoji:"]
    for n in range(1, k + 1):
        out.append(f"- Q{n}:")
    out.append("- Verdict / Ocjena (one / jedno):")
    for en, bs, en_d, bs_d in VERDICTS:
        out.append(f"  - [ ] `{en}` / {bs}: {en_d} / {bs_d}")
    out += ["- Note (the main reason, two or three sentences) / Napomena (glavni razlog, dvije ili tri rečenice):",
            "- Signature / Potpis:", ""]
    return "\n".join(out)


def render_index(selection: dict, findings: dict[str, dict], commit: str) -> str:
    out = ["# Review packets", "",
           f"Generated by `scripts/legal_review/packets.py` from `documentation/legal-review/selection.json` "
           f"({selection['issue']}); proof links pinned to commit `{commit}`. **None of these findings has been "
           "reviewed by a lawyer.** See `../README.md`.", "",
           "| # | Finding | Domain | Kind | Scope | Severity | Legal orders |", "|---|---|---|---|---|---|---|"]
    for n, sel in enumerate(selection["findings"], 1):
        f = findings[sel["id"]]
        orders = ", ".join(sorted({x["jurisdiction"] for x in f["norms"]}))
        out.append(f"| {n} | [{f['id']}]({f['id']}.md) | {sel['domain']} | {f['kind']} | {f['scope']} | "
                   f"{f['severity']} | {orders} |")
    return "\n".join(out) + "\n"


def commit_has(commit: str, path: str) -> bool:
    """`path` exists in `commit`; where the commit is not in the clone (a shallow CI checkout), in the working tree."""
    def git(ref: str) -> bool:
        return subprocess.run(["git", "-C", str(ROOT), "cat-file", "-e", ref], capture_output=True).returncode == 0
    if git(f"{commit}^{{commit}}"):
        return git(f"{commit}:{path}")
    return (ROOT / path).exists()


def build(selection: dict, findings: dict[str, dict]) -> tuple[dict[str, str], list[str]]:
    """The packet files to write (name -> text) and the problems that make --check fail."""
    commit = selection["source_commit"]
    corpus = cf.Corpus(ROOT / "corpus")
    files, problems = {}, []
    ids = [s["id"] for s in selection["findings"]]
    if len(ids) != 20 or len(set(ids)) != 20:
        problems.append(f"the selection must hold 20 different findings, not {len(set(ids))}")
    for n, sel in enumerate(selection["findings"], 1):
        f = findings.get(sel["id"])
        if f is None:
            problems.append(f"{sel['id']}: not in findings.json")
            continue
        problems += [f"{f['id']}: {p}" for p in criteria_problems(f)]
        for key in ("domain", "reason", "claim_bs", "question_en", "question_bs"):
            if not str(sel.get(key, "")).strip():
                problems.append(f"{f['id']}: selection entry lacks {key}")
        lean = f.get("lean") or {}
        for module in (lean.get("module"), (lean.get("cross_check") or {}).get("module")):
            if module and not commit_has(commit, module_path(module)):
                problems.append(f"{f['id']}: {module_path(module)} is not in commit {commit}")
        if criteria_problems(f):
            continue
        problems += phrase_problems(f["id"], sel, cited_articles(f, corpus))
        files[f"{f['id']}.md"] = render(f, sel, corpus, commit, n)
    files["README.md"] = render_index(selection, findings, commit)
    return files, problems


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--check", action="store_true", help="verify the selection and the packets; write nothing")
    args = ap.parse_args(argv)
    selection, findings = load_selection(), load_findings()
    files, problems = build(selection, findings)
    out_dir = REVIEW / "packets"
    if args.check:
        stale = []
        for name, text in files.items():
            path = out_dir / name
            if not path.exists():
                problems.append(f"packets/{name} is missing: run scripts/legal_review/packets.py")
            elif path.read_text(encoding="utf8") != text:
                stale.append(name)
        for p in problems:
            print(p)
        if stale:
            print(f"note: {len(stale)} packet(s) differ from the current findings and corpus (a snapshot; regenerate "
                  f"before sending): {', '.join(sorted(stale))}")
        if not problems:
            print(f"legal review packets: {len(files) - 1} findings meet the criteria; quoted phrases verbatim")
        return 1 if problems else 0
    if problems:
        for p in problems:
            print(p)
        return 1
    out_dir.mkdir(parents=True, exist_ok=True)
    for name, text in files.items():
        (out_dir / name).write_text(text, encoding="utf8")
    print(f"wrote {len(files)} files to {rel(out_dir)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
