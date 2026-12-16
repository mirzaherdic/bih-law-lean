# Definition dependency and circularity pilot (MH-349)

Pilot of a scope-aware definition graph on one domain: **public procurement and concessions** (27 acts: the
state Zakon o javnim nabavkama and its 19 bylaws; the concession laws of the state, FBiH, RS and Brčko District
and four concession bylaws). Tool: `scripts/corpus/definitions.py` (read-only, standard library; its docstring
gives every rule). Generated snapshot: [`procurement-graph.md`](procurement-graph.md) (re-run
`python3 scripts/corpus/definitions.py > documentation/definitions/procurement-graph.md`; ids `D001` … are
positions in that run, not stable ids). This file is the reader's review of that snapshot against the corpus text.

**Nothing here is a finding and nothing is certified.** The triage classes end in `?` because they are questions.
A cycle in the graph is not a defect; a definition defect (`definition_defect`, `docs/method.md` "Defects other
than conflicts") needs a reading of the whole act (its proof predicate and cross-check contract came after this
pilot, in MH-363: `BihLaw/Definitions.lean`).

## What the tool does

1. **Reads definitions** (83 in the 27 acts: 61 glossary items, 8 "u smislu ovog …", 7 article headings, 6
   sentence-initial "znači / podrazumijeva / odnosi se na / obuhvata", 1 "Pod … smatra se") and 83 aliases
   "(u daljnjem tekstu: …)", listed but not used as nodes.
2. **Keys** each by legal order, act, article (paragraph, item), scope and version (the gazette numbers in
   `meta.json`). Scope comes from the lead-in or a "u smislu ovog zakona / člana / stava / tačke" phrase; with
   none, `act` marked *inferred*.
3. **Normalises terms cautiously**: Cyrillic transliterated, case, quotes and parentheticals dropped. Nothing is
   folded across B/C/S variants (uslov/uvjet, ijekavian/ekavian stay apart; an `ije`→`e` coincidence would only be
   flagged, and none occurs). Inflected uses are matched word by word with any case ending ("ugovornih organa").
4. **Resolves each use** of a defined term in a definition's body: to the definition an explicit reference names
   ("ugovorni organ iz člana 4. ovog zakona", "definiran u tač. a) i b) ovog stava", "iz člana 4. Zakona" in a
   bylaw, resolved in its parent law), else to every definition of that term visible from the citing one (same act,
   act scope or the same provision; for a bylaw also its parent law, found by the law's title in the bylaw's text).
   **Never across legal orders.** 187 uses: 7 explicit, 118 by name, 62 by name with more than one target
   (`ambiguous`). Article references that name no definition are listed: 41 resolved to an existing article, 4
   external and not resolvable ("u smislu propisa kojim se uređuju javne nabavke", "u smislu Zakona o
   javno-privatnom partnerstvu u Brčko distriktu …", which is not in `corpus/`, and two "posebnim zakonima").
5. **Finds circles** (Tarjan's strongly connected components; simple cycles of length ≤ 4) and sorts each cycle by
   the position of its uses (`genus` / `negated` / `mention`) into `no_meaning?`, `multiple_meanings?`,
   `harmless_recursion?`, `needs_interpretation`, after Lexifina's schemes (`Logic/Schemes/Definitions.lean`).
6. **Sorts pairs of definitions of one term**: same act and scope (`same_scope`, a candidate), one scope inside
   the other (`narrower_special`, control), a bylaw's own definition of a term of its law (`bylaw_own_scope`,
   control), two acts (`other_act`, control); across legal orders only listed (`other_legal_order`, control).

Tests: `scripts/corpus/test_definitions.py` (fictional acts, one per class and control; in CI with the corpus
tests).

## Circles: the reader's review

7 strongly connected components, 16 cycles.

| Circle | Tool's class | Reading | Verdict |
|---|---|---|---|
| C1 RS Zakon o koncesijama čl. 2, čl. 5 tač. b, đ (koncesija, koncesionar, koncesiona naknada) | `harmless_recursion?` | The concession is a right; the concessionaire is a company to which a concession "može biti dodijeljena"; the fee is what the concessionaire pays. Each term names another kind of thing (a right, a person, a payment); the uses are relational. The circle fixes nothing by itself, but none of the three terms needs the others to say what it is. | harmless |
| C2 ZJN čl. 4 st. 1 (ugovorni organ) | `needs_interpretation` (self-use, explicit) | Tač. b) 2) "nadzor nad upravljanjem vrši ugovorni organ definiran u tač. a) i b) ovog stavа" and 3) "predstavnici ugovornih organa iz tač. a) i b) ovog stava": a legal person is a contracting authority if one of tač. a) or b) supervises it. Read inductively (the chain ends in an institution of tač. a) or a publicly financed legal person) it fixes one meaning. Read as a fixed point it does not: two legal persons, neither publicly financed, each supervising the other satisfy both "both are contracting authorities" and "neither is". This is Lexifina's `self` shape, the demo's `supervision_circular`. | harmless on the inductive reading (the usual reading of such chains); a `multiple_meanings` candidate only if a real case of mutual supervision without a public root were found |
| C3 ZJN čl. 1 st. 2, čl. 2 st. 1 tač. b, čl. 5 (postupak javne nabavke, ugovorni organ, sektorski ugovorni organ) | `no_meaning?` | See below. | **needs interpretation**: the lead of this pilot |
| C4 ZJN čl. 2 st. 1 tač. a, tač. c 4) (ugovor o javnoj nabavci, dobavljač) | `harmless_recursion?` | A contract is concluded with suppliers; a supplier is the one awarded a contract. Relational. | harmless |
| C5 ZJN čl. 2 st. 1 tač. c 1), tač. l (ponuđač, ponuda) | `harmless_recursion?` | A tenderer "je dostavio ponudu"; a tender is "dokument koji podnosi ponuđač". Formally the least meaning is empty, but the text describes one event (submitting a tender) from two sides. | harmless |
| C6 ZJN čl. 2 st. 1 tač. c, c 2), f (privredni subjekat, kandidat, zahtjev za učešće) | `needs_interpretation` | The `genus` use is the list "mogu učestvovati u postupku javne nabavke, kao: … 2) kandidat …": roles an economic operator may take, not a restriction of the operator. The rest is relational (a request for participation is a document an economic operator submits). | harmless |
| C7 Zakon o koncesijama BiH čl. 3 (koncedent, koncesija, koncesionar) | `harmless_recursion?` | As C1: the koncedent is the body the Council of Ministers designates "da dodjeljuje koncesiju"; the concession is the right the koncedent grants. The designation fixes the koncedent independently. | harmless |

### C3: "ugovorni organ" defined twice, and the sector-company circle

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24, as in `corpus/`):

- čl. 2 st. 1 tač. b: "ugovorni organ u smislu ovog zakona je: 1) ugovorni organ iz člana 4. ovog zakona koji
  provodi postupak javne nabavke robe, usluga i/ili radova; 2) sektorski ugovorni organ iz člana 5. ovog zakona
  koji obavlja djelatnost u oblasti vodosnabdijevanja ili energetike ili prometa ili poštanskih usluga i koji
  provodi postupak javne nabavke robe, usluga i/ili radova;"
- čl. 4 st. 1: "Ugovorni organ, u smislu ovog zakona, je:" and the list a) to c).
- čl. 5 (heading "(Sektorski ugovorni organ)") st. 2: "Privredno društvo koje na osnovu posebnog ili isključivog
  prava obavlja jednu ili više djelatnosti navedenih u čl. 78. do 83. ovog zakona i kada nabavlja robu, usluge ili
  radove za potrebe obavljanja tih djelatnosti, a nije ugovorni organ u smislu ovog zakona ili privredno društvo u
  smislu stava (1) tačka b) ovog člana, obveznik je primjene ovog zakona."

What the graph shows:

1. **Two definitions of one term in one scope** (the `same_scope` pair D046/D072). Both say "u smislu ovog
   zakona". They differ both ways: a company under čl. 5 st. 1 tač. b (a utility company a contracting authority
   controls) is a contracting authority under čl. 2 st. 1 tač. b 2) but is in none of čl. 4 st. 1 tač. a) to c)
   unless it also meets tač. b); and an institution under čl. 4 st. 1 tač. a) that conducts no procurement
   procedure is one under čl. 4 but not under čl. 2 st. 1 tač. b 1) ("koji provodi postupak"). Read as two
   exhaustive definitions of the same word for the whole act, no one meaning satisfies both (Lexifina's
   `DefinitionConflict`). The act itself uses "ugovorni organ iz člana 4." where it means the narrower class (čl. 2
   st. 1 tač. b 1), čl. 5 st. 1 tač. a), which suggests a reading: čl. 2 st. 1 tač. b is the general term, čl. 4
   the classic contracting authority, and "ugovorni organ" alone takes whichever meaning the provision's context
   needs.
2. **A circle through a negation** (`no_meaning?`). If (i) the companies of čl. 5 st. 2 are "sektorski ugovorni
   organ iz člana 5." (the article's heading says so; st. 2 itself does not use the term), and (ii) "ugovorni
   organ u smislu ovog zakona" in čl. 5 st. 2 takes the čl. 2 st. 1 tač. b meaning, which includes the sectoral
   ones, then for a company with a special or exclusive right that is neither in čl. 4 nor under čl. 5 st. 1 tač.
   b, being a sectoral contracting authority would mean not being a contracting authority, that is, not being
   one: no meaning satisfies the definitions (the shape of Lexifina's `excludingRestriction_paradox`; the demo's
   `paradox`). If "ugovorni organ" in čl. 5 st. 2 takes the čl. 4 meaning, the circle disappears and the meanings
   are fixed (the demo's `repaired_determined`): st. 2 then catches companies with special or exclusive rights
   that are neither an institution or public legal person of čl. 4 nor a controlled company of st. 1 tač. b, which
   is plainly what it is for.

**Reading taken here**: (ii) is not the reading of the act; "ugovorni organ u smislu ovog zakona" in čl. 5 st. 2
means a contracting authority of čl. 4, as in čl. 5 st. 1 tač. a. On that reading there is no defect with a
practical effect, and the double definition is a drafting homonymy. Not recorded in `findings/findings.json`: it
would be a `definition_defect` whose only support is a reading the text itself argues against. A lawyer's view on
whether the two definitions of "ugovorni organ" cause real doubt elsewhere in the act (every provision that says
"ugovorni organ" alone applies to sectoral contracting authorities only through čl. 2 st. 1 tač. b) would decide
whether it is worth a candidate.

## Same term, one legal order

| Pair | Tool's kind | Reading |
|---|---|---|
| ugovorni organ: ZJN čl. 2 st. 1 tač. b / čl. 4 st. 1 | `same_scope` | Above (C3). |
| alternativna ponuda: ZJN čl. 2 st. 1 tač. m / čl. 59 st. 1 | `same_scope` | Tač. m: "ponuda u kojoj se nude drugačije karakteristike predmeta ugovora u odnosu na one koje su navedene u tenderskoj dokumentaciji, pri čemu ta ponuda mora zadovoljiti minimalne uslove koje je postavio ugovorni organ"; čl. 59 st. 1: "ponuda kojom ponuđač daje alternativni prijedlog za predmet javne nabavke". Compatible if "mora zadovoljiti" is a requirement on the tender, not a condition of being one: čl. 59 st. 2 ("razmatra samo one alternativne ponude koje ispunjavaju minimum postavljenih zahtjeva") speaks of alternative tenders that fail the minimum, so it presupposes that reading. Not a defect. |
| davalac koncesije: Brčko Zakon o koncesijama čl. 2 tač. a / čl. 4 st. 1 | `same_scope` | "Vlada Brčko distrikta … nadležna za davanje koncesije" and "Davalac koncesije je Vlada.": the same body. Not a defect. |
| sektorski ugovorni organ: ZJN čl. 5 / Pravilnik sa popisom ugovornih organa po kategorijama čl. 2 | `bylaw_own_scope` (control) | The bylaw restates čl. 5 with a list of activities (and "ovog Zakona" for the law). Not compared: a bylaw that narrows or widens its law's definition is a law-vs-bylaw question for the conflict pipeline (`docs/method.md`), not a circle. |

## Controls across legal orders (never compared)

koncesija (FBiH, RS, state), koncesionar (Brčko, FBiH, RS, state), ponuđač (Brčko, RS, state), ugovor o
koncesiji (Brčko, RS): the tool keys each separately and draws no edge between orders; FBiH and RS defining a
concessionaire differently is a divergence (`docs/method.md`), not a contradiction.

## Limits seen in the run

- Recall: inline definitions inside a longer item are missed ("Pojam "radovi" podrazumijeva …", ZJN čl. 2 st. 1
  tač. a 3)); "Predmeti koncesije u smislu ovog zakona mogu biti:" (RS čl. 6) is not read ("mogu biti" is not a
  defining verb). Terms printed in the instrumental ("Predstavnikom ugovornog organa … smatra se", "Pod zauzetim
  zemljištem") keep that form, so later uses in the nominative do not match them.
- Precision: of the seven article headings read as definitions, one states a purpose rather than defining a term
  ("Cilj obuke je sticanje znanja …", Pravilnik o obuci službenika za javne nabavke čl. 3); it makes no circle.
  Everything sorted as `mention` vs `genus` is a heuristic of the body's word order.
- Name resolution is ambiguous wherever a term has two visible definitions (62 of 187 uses, nearly all
  "ugovorni organ"), which is the point of C3 but also blurs every cycle through it.
- The fixed-point reading of a relational circle (C1, C4, C5, C7) always has an empty least meaning; the tool calls
  such circles `harmless_recursion?` because the natural reading is the largest, and a reader confirms it.

## Proposed Lean proof shape (not applied to any finding)

`BihLaw/DefinitionsDemo.lean` (fictional, built by `lake build`, audited) shows the shape on the abstract form of
C3 and C2, with the vendored `Logic.Schemes.Definitions` (byte-identical, `docs/lexifina.md`):

- the definitions as a `Logic.Defs Term (Thing → Bool)`, one `meaning` per term, quoted in a BiH instance by a
  `Source` per definition;
- **no meaning**: a `Logic.Paradox` built from one thing (the witness situation, as for a conflict) for which every
  assignment that satisfies the definitions contradicts itself (`paradox`);
- **several meanings**: a `Logic.Circular` with two satisfying assignments that differ on the witness
  (`supervision_circular`);
- **the negative control**: the same definitions under the repaired reading, with `Defs.Determined` (any two
  satisfying assignments agree) and `Defs.Satisfiable` (`repaired_determined`, `repaired_satisfiable`,
  `supervision_financed_determined`).

For a BiH finding the theorem states the reading it rests on (as open terms do for conflicts): here, "if
'ugovorni organ' in čl. 5 st. 2 takes the čl. 2 st. 1 tač. b meaning". A cross-check would formalize the
definitions blind from the quotes and must reach the same `Paradox` / `Circular` / `Determined` result on the same
reading. That predicate, its cross-check contract and `PROOF_PREDICATE` entry for `definition_defect` were added in
MH-363 (`BihLaw/Definitions.lean`; `DefinitionsDemo.lean` now builds on it, with this circle as `sector .whole` /
`sector .listed`). MH-363 did not record the ZJN lead as a candidate, for the reason given above.
