# Definition defects: labour and indirect-tax pilot (MH-370)

Second run of the definition graph (`scripts/corpus/definitions.py`, MH-349) after `definition_defect` became
certifiable (MH-363, `BihLaw/Definitions.lean`). Two domains:

- **labour** (`--domain labour`, 14 acts): the four Zakon o radu (state institutions, FBiH, RS, Brčko) and their
  bylaws in `corpus/` (FBiH Uredba o postupku prijema u radni odnos u javnom sektoru; seven RS rulebooks; the state
  Pravilnik o internom premještaju and the Odluka on maternity-leave pay). Brčko has no labour bylaw in `corpus/`.
- **indirect-tax** (`--domain indirect-tax`, 11 acts): the state Zakon o porezu na dodatu vrijednost (ZPDV), Zakon o
  akcizama, Zakon o sistemu indirektnog oporezivanja (ZSIO), Zakon o postupku indirektnog oporezivanja (ZPIO), Zakon
  o postupku prinudne naplate indirektnih poreza and six bylaws of the Indirect Taxation Authority.

Snapshots: [`labour-graph.md`](labour-graph.md), [`indirect-tax-graph.md`](indirect-tax-graph.md) (re-run
`python3 scripts/corpus/definitions.py --domain <domain> > documentation/definitions/<domain>-graph.md`; ids `D001` …
are positions in that run). This file is the reader's review of both against the corpus text, as
[`mh-349-pilot.md`](mh-349-pilot.md) is for procurement.

**Result: one candidate, BIH-0147** (ZPDV, "poreski obveznik", `unsatisfiable`, proven once in
`BihLaw/Findings/Bih0147.lean` on a stated reading; cross-check issue filed). No candidate in labour: every circle
there is harmless and the only same-term pair is a control.

## Tool changes made for this run

The first run read 28 labour and 57 indirect-tax definitions and missed both glossary articles of the ZPDV
(čl. 12 "Definicije", čl. 71 "Tumačenje"), which have no lead-in, the 'pojam "indirektni porez" odnosi se na' form
of ZSIO čl. 1 and ZPIO čl. 6, and every RS Zakon o radu definition written with "jeste". Four recall rules were
added (docstring and `test_glossary_by_heading_pojam_and_jeste` in `scripts/corpus/test_definitions.py`):

1. an article headed "Definicije", "Pojmovi", "Izrazi", "Tumačenje" or "Značenje …" is a glossary from its first
   line;
2. 'pojam|izraz|termin "TERM" VERB …', with or after a scope phrase;
3. "jeste" is a defining verb (also in "TERM, u smislu ovog zakona, jeste …");
4. "ima značenje" / "imaju značenje" is a defining verb ('"Promet" ima značenje koje je dato čl. 4. i 8.').

`--domain labour` and `--domain indirect-tax` were added; the snapshot title names the domain. The procurement
snapshot is byte-identical after the change. Second run: labour 39 definitions, 61 uses, 5 circles, 1 same-term
pair; indirect tax 95 definitions, 125 uses, 9 circles, 3 `same_scope` pairs and 9 controls.

## Labour: circles

| Circle | Tool's class | Reading | Verdict |
|---|---|---|---|
| C1 Brčko ZoR čl. 2 tač. e (kolektivni ugovor) | `needs_interpretation` (self-use, mention) | "kolektivni ugovor je pisani sporazum kojim se … uređuju … postupak izmjena i dopuna kolektivnog ugovora": the self-use names one of the matters such an agreement regulates (how it is itself amended), not a condition of being one. The genus "pisani sporazum kojim se … uređuju prava, obaveze i odgovornosti iz radnog odnosa" fixes the meaning. | harmless |
| C2 Brčko ZoR čl. 2 tač. d, f (opći akt, pravilnik o radu) | `needs_interpretation` | "opći akt jeste kolektivni ugovor, pravilnik o radu, odnosno drugi akt poslodavca, kojim se regulišu prava …"; "pravilnik o radu je opći akt poslodavca koji zapošljava više od petnaest (15) radnika, a kojim se uređuju plate …". A rulebook of an employer regulating rights from employment is an "opći akt" already as "drugi akt poslodavca", whatever "pravilnik o radu" means, so the genus of tač. f is fixed without the circle, and tač. f then fixes "pravilnik o radu". | harmless |
| C3 RS ZoR čl. 7 st. 1 (kolektivni ugovor) | `needs_interpretation` | "Kolektivni ugovor … jeste opšti kolektivni ugovor, posebni kolektivni ugovor i kolektivni ugovor kod poslodavca, kojim se …": the self-use is the head of three longer names (the kinds of agreement); the rest of the body states the content. | harmless |
| C4 RS ZoR čl. 7 st. 3 (pravilnik o radu) | `multiple_meanings?` (genus self-use) | "Pravilnikom o radu, u smislu ovog zakona, smatra se pravilnik o radu koji je donio poslodavac, u skladu sa članom 3. ovog zakona.": the body's "pravilnik o radu" is the kind of document (a rulebook so titled, čl. 3 st. 2, 6), a fact, not the term; the definition restricts it to rulebooks adopted under čl. 3. As a fixed point it would have many meanings, but the act gives the word in the body its ordinary sense. | harmless |
| C5 state ZoR u institucijama čl. 2 tač. b, c (zaposlenik, ugovor o radu) | `harmless_recursion?` | A worker is employed under an employment contract; the contract is between employer and worker. Relational (one event from two sides), as MH-349 C4, C5. | harmless |

## Labour: same term, one legal order

| Pair | Tool's kind | Reading |
|---|---|---|
| udruženje poslodavaca: RS Pravilnik o upisu sindikalnih organizacija … čl. 3 st. 2 / RS ZoR čl. 6 st. 2 | `bylaw_own_scope` (control) | The bylaw defines the term "u smislu ovog pravilnika" for the register, wider ("svaki oblik organizovanja poslodavaca u skladu sa Zakonom o radu"); not compared (a law-vs-bylaw question, not a definition circle). |

Read by hand (definitions the tool cannot pair: different grammatical form, or "smatra se" after the term):

- **RS ZoR čl. 220 st. 1 and čl. 221** ("reprezentativno udruženje poslodavaca"). Čl. 220 st. 1: "Udruženje
  poslodavaca smatra se reprezentativnim: 1) ako je upisano u registar …; 2) ako ima potreban broj zaposlenih kod
  poslodavaca – članova udruženja poslodavaca u skladu sa članom 221."; čl. 221: "… smatra se udruženje poslodavaca
  koje ispunjava uslove iz člana 220. stav 1. ovog zakona i u koje je učlanjeno ne manje od 10% poslodavaca …". The
  circle (each article points to the other) fixes one meaning: čl. 221's numbers are what čl. 220 st. 1 t. 2 calls
  "potreban broj". Čl. 220 st. 2 (the only association at a level is representative "bez obzira na broj zaposlenih")
  departs from čl. 221 expressly ("bez obzira na"): an exception the act states, not two definitions in conflict.
  Harmless.
- **RS ZoR čl. 217–219** ("reprezentativni sindikat"). Čl. 217 st. 1 t. 4 requires "potreban broj članova … u
  skladu sa čl. 219. i 220. ovog zakona"; the union thresholds are in čl. 218 (at the employer, 20 %) and čl. 219
  (branch 10 %, Republic 5 %), and čl. 220 is about employers' associations. Read literally, t. 4 would demand branch
  figures from a union at one employer; read as the act plainly means it, t. 4 points to the threshold of the level
  concerned (čl. 218 or 219). Either way each of čl. 218 and čl. 219 is satisfiable and fixes one meaning, so this
  is no `definition_defect`; it looks like a cross-reference left one article off (the targets exist, so
  `scripts/lint` does not report it). Not recorded; noted for the owner.
- **FBiH ZoR čl. 122–136** (representativeness) no longer apply (Zakon o reprezentativnosti sindikata i udruženja
  poslodavaca 103/21, `corpus/INDEX.md`); not read as definitions.
- Other "smatra se" provisions of the four laws (noćni rad, nepuno radno vrijeme, član uže porodice "u smislu
  stava 1. ovog člana", javna funkcija …) are each defined once in their scope or in a narrower scope.

Controls across legal orders (never compared): direktna/neposredna diskriminacija, kolektivni ugovor, poslodavac,
radnik, radno mjesto, rad iste vrijednosti, sindikat (each defined in two to four of the orders).

## Indirect tax: circles

| Circle | Tool's class | Reading | Verdict |
|---|---|---|---|
| C1 ZPDV čl. 71 st. 11 ("Porez" znači porez na dodatu vrijednost) | `multiple_meanings?` | The body names another, longer thing (value added tax); "porez" is a short name for it. | harmless |
| C2 Pravilnik o kontroli i ograničenoj provjeri čl. 3 st. 5 (Obveznik) | `needs_interpretation` | "Obveznik je … subjekat, koji je upisan u Jedinstveni registar obveznika indirektnih poreza": the self-use is part of the register's proper name. | harmless |
| C3 same Pravilnik čl. 7 st. 1 (Kontrola) | `multiple_meanings?` | "Kontrola obuhvata kontrolu pravilnosti i pravovremenosti obračunavanja …": lists what the control covers; the body's "kontrolu" is the ordinary word. | harmless |
| C4 same Pravilnik čl. 3 st. 4 (Ovlašteno lice UIO) | `needs_interpretation` | "… porezni inspektor, lice ovlašteno za vršenje naknadne carinske kontrole kao i drugo ovlašteno lice UIO koju direktor UIO privremeno ovlasti …": the third case is fixed by the director's authorisation, not by the term. | harmless |
| C5, C6 ZPDV čl. 71 st. 8, 9 ("Propisan" znači propisan propisima; "Propisi" znači propisi koje donese UIO) | `multiple_meanings?` | Narrow the ordinary words to UIO's regulations; the body's word is the ordinary one. | harmless |
| C7 Zakon o akcizama čl. 3 tač. a (pravno lice) | `multiple_meanings?` | "pravno lice - svako pravno lice koje je … registrirano za proizvodnju, uvoz i/ili promet akciznih proizvoda": narrows the general legal-person concept (a fact of company law). One definition, determined. Observation, not recorded: with this narrowing, čl. 12 st. 1 ("Poreski obveznik je pravno lice ili preduzetnik koji akcizne proizvode … uvozi i/ili proizvodi") does not reach a legal person that imports excise goods without being registered for them; whether that leaves a case without an outcome is a `gap` question for the tax Find-candidates stage, not a definition defect. | harmless |
| C8 Zakon o akcizama čl. 3 tač. e (Upravni odbor) | `multiple_meanings?` | Names the board established by the ZSIO; a reference to another act's body. | harmless |
| C9 ZPDV čl. 71 st. 6 ("Faktura" obuhvata i svaki dokument koji je sličan fakturi) | `needs_interpretation` | Widens the ordinary word ("obuhvata i"); the body's "fakturi" is the ordinary word. | harmless |

## Indirect tax: same term, one legal order

| Pair | Tool's kind | Reading |
|---|---|---|
| kontrolirano lice: Pravilnik o kontroli čl. 3 st. 2 / čl. 43 | `same_scope` | St. 2: "registrirani obveznik indirektnih poreza i drugo lice određeno ovim Pravilnikom"; čl. 43: "registrirani obveznik … i drugo lice koje nije obveznik ako lice raspolaže sa informacijama, činjenicama ili dokazima koji su bitni …". Čl. 43 is the provision st. 2 points to ("određeno ovim Pravilnikom"); same meaning. Not a defect. |
| obveznik: ZPDV čl. 12 st. 4 / st. 5 | `same_scope` | "Obveznik je lice u čije ime i za čiji račun se vrši promet …" and "Obveznik je **i** lice koje vrši promet … u svoje ime, a za račun drugog lica": st. 5 adds a case. Read together with st. 1 below. |
| **poreski obveznik: ZPDV čl. 12 st. 1 / čl. 71 st. 13** | `same_scope` | **BIH-0147**, below. |
| obveznik: Pravilnik o kontroli čl. 3 st. 5 / ZPDV čl. 12 st. 4, 5; uio, indirektni porezi, uvoz dobara | `bylaw_own_scope` (controls) | Not compared. |
| poreski obveznik: Zakon o akcizama čl. 12 / ZPDV; faktura; "zakona" | `other_act` (controls) | Not compared. "zakona" (two bylaws' "Odredba člana … Zakona odnosi se na …") is a precision slip of the tool, no definition. |

Also read: ZSIO čl. 1 ("indirektni porez" … "i sve druge poreze zaračunate na robu i usluge") and ZPIO čl. 6
("indirektni porezi" … "uvozne i izvozne dažbine kada se isključivo navedu, …") define the term in two acts, each
for itself: an `other_act` control the tool does not pair (singular and plural keys).

### BIH-0147: "poreski obveznik" in the ZPDV

ZPDV (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25, as in `corpus/`; paragraphs unnumbered,
cited by position):

- čl. 12 st. 1: "Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost." (st. 2, 3 define
  the activity; st. 4, 5 add cases; st. 6, 7 take public bodies acting as such out unless they compete with
  private firms);
- čl. 44 st. 1: a person whose "ukupan promet" does not exceed the amount of čl. 57 st. 1 "nije obveznik u smislu
  odredbi ovog zakona" (st. 2: unless previously registered; st. 3: small farmers);
- čl. 57 st. 1: "Svako lice čiji oporezivi promet dobrima ili uslugama i promet dobrima oslobođenim uz kredit …
  prelazi … prag od 100.000 KM dužno je dase registrira prema ovom zakonu kao poreski obveznik.";
- čl. 71 ("Tumačenje", st. 1 "U ovom zakonu …") st. 13: "\"Poreski obveznik\" ima značenje dato članom 12. i
  predstavlja lice koje je obavezno da bude registrirano u svrhe PDV-a prema članu 57. ovog zakona."

The two thresholds measure different turnovers: čl. 44 counts total turnover, supplies exempt without credit
(čl. 24, 25) included; čl. 57 st. 1 counts only taxable and zero-rated turnover. A company that independently
provides only exempt financial services, with turnover above 100.000 KM, is a taxpayer under čl. 12 and čl. 44 and
is obliged to register under no paragraph of čl. 57 (st. 1, 9: no taxable turnover; st. 8: no taxable business
started; st. 11, 12: no farmer, no such goods). If čl. 71 st. 13's second clause is a condition of the term, it
is not a taxpayer. No meaning satisfies both: `unsatisfiable`.

**Does the failure survive the reading the act suggests?** Unlike MH-349's C3, no ambiguous reference resolves it:
čl. 71 is a glossary for the whole act, joins the clause to the pointer to čl. 12 with "i", and nothing says it
yields to čl. 12 or čl. 44. The act ties the two thresholds to each other on purpose (čl. 44 st. 1 borrows "iznos
određen članom 57. stav 1."), which shows that it means taxpayer status and the registration duty to coincide; they
part only because the measures of turnover differ. The only escape is to deny čl. 71's clause any force (a
description), and the text does not argue for that. So the candidate is recorded, with the reading stated:

- `defect.reading` / Lean `Clause.condition`: the clause is a condition (every taxpayer is obliged to register);
  "ima značenje dato članom 12." is a pointer to the term's meaning in the act (čl. 12 with čl. 44), the reading
  most favourable to the act; "ukupan promet" in čl. 44 st. 1 includes supplies exempt without credit (the article
  borrows only the amount from čl. 57 st. 1; čl. 33 uses "ukupnom prometu" for all turnover; read as the čl. 57
  measure, the thresholds coincide and there is no failure); "obveznik" and "poreski obveznik" are one term; the registration duty is read as
  widely as čl. 57 allows (st. 8 as a duty of every taxpayer starting taxable business).
- On the other reading (`Clause.description`) the definitions have a meaning and fix it
  (`description_satisfiable`, `description_determined`).

Why it matters: the act attaches duties to the taxpayer as such (čl. 39 st. 3 "Obveznik podnosi prijavu za PDV bez
obzira da li je obavezan platiti PDV …"; čl. 13 t. 1 liability of "obveznici koji vrše promet dobrima ili uslugama
na koje se obračunava PDV"), so a bank, insurer, clinic or school above 100.000 KM of mostly exempt turnover is
inside or outside them depending on which definition is applied. The Authority's registration rulebook follows
čl. 57 (it deregisters a taxpayer that turns to supplies exempt without the right to deduct, Pravilnik o
registraciji i upisu u Jedinstveni registar čl. 34 st. 2 tač. b, čl. 36 st. 1 tač. h). Severity `medium`.

Not verified: the wording of čl. 12, 44 and 71 was read in the Parliamentary Assembly's unofficial consolidation
only; the amending acts before 46/23 were not compared (`corpus/INDEX.md`). Čl. 57 st. 1 was compared with 9/05 and
80/23 at ingest.

Seen on the way, not a definition defect: the registration rulebook (51/12, 68/16) čl. 43 st. 3, 4 still uses
50.000 KM (revoking and returning the identification number), while ZPDV čl. 57 st. 1 has had 100.000 KM since 80/23.
A law-vs-bylaw lead for the tax domain's Find-candidates stage.

## Limits seen in the run

- Recall still misses definitions in the instrumental with "smatra se" after a long subject ("Reprezentativnim
  sindikatom kod poslodavca smatra se …") when no scope phrase follows, and inline ones inside items; the hand
  reading above covers the labour and VAT ones that matter for pairs.
- "obveznik" and "poreski obveznik" are different keys: the tool pairs čl. 12 st. 1 with čl. 71 st. 13 but not with
  st. 4, 5 or čl. 44 ("nije obveznik"), which only a reader joins (Lean reading 2).
- Negative definitions ("nije obveznik u smislu odredbi ovog zakona", "ne smatraju se obveznicima") are not read as
  definitions at all; they matter whenever a term is defined by cases and exceptions, as here.
