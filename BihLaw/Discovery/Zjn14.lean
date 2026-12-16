import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zjn14

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zjn-14.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZJN čl. 14 st. 1–4 and čl. 87 st. 2–4: which procedures a procurement may or must use, by value, subject and kind of contracting authority.

* act: Zakon o javnim nabavkama, Službeni glasnik BiH 39/14, 59/22, 50/24; jurisdiction `state`, rank `law`;
  version: the corpus rebuild of 39/14 with 59/22 and 50/24 applied (not an official consolidated text).
* situation: A procurement, by its subject (goods or services, or works), the kind of contracting authority (čl. 4 st. 1 tač. a or c, tač. b, or a sectoral authority of čl. 5), its estimated value and the annual estimated value of procurements of the same kind.
* measures: procijenjena vrijednost nabavke (KM; čl. 14 st. 4: "Kada je vrijednost nabavke robe, usluga i radova"); ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou (KM; čl. 87 st. 3: "ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije veća od 10.000,00 KM").
* feature `subject` (`robaIliUsluge` (robe i usluga), `radovi` (radova)): predmet nabavke (čl. 2 st. 1 tač. a: "ima za cilj nabavku robe, usluga ili izvođenja radova").
* feature `authority` (`tackaAiliC` (člana 4. stav (1) tač. a) i c)), `tackaB` (člana 4. stav (1) tačka b)), `sektorski` (sektorske ugovorne organe)): vrsta ugovornog organa (čl. 1 st. 2: "koje provodi ugovorni organ ili sektorski ugovorni organ iz čl. 4. i 5. ovog zakona").
* outcomes (MH-383): sets of procurement procedures, lawful by membership (`PermOutcomes.oneOf`); each rule is a duty or a permission, and the clash is by stance (two duties: no common member; a permission and a duty: a member the duty does not list; two permissions: never). The values: the eight procedures the ZJN establishes: the open, restricted and negotiated (with or without notice) procedures and the competitive dialogue (čl. 19 st. 1, čl. 25–31), the design contest (čl. 19 st. 3, čl. 33–34), and the two low-value procedures, the competitive request and the direct agreement (čl. 87 st. 1, čl. 88–90). A framework agreement (čl. 32) is concluded after a procedure and is not one. 'Jedan od postupaka utvrđenih ovim zakonom' (čl. 14 st. 1) are all eight; 'jedan od postupaka iz čl. 25.-35.' (čl. 87 st. 4) are the six established in čl. 25–34 (čl. 35 is the notice), not the two low-value procedures.
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* gap domain: every procurement of goods, services or works by a contracting authority of čl. 4 or 5, whatever its value: čl. 14 ('Vrijednosni razredi') sorts every value into a class (čl. 1 st. 2: "Postupak javne nabavke odnosi se na postupke nabavke robe, usluga ili radova koje provodi ugovorni organ ili sektorski ugovorni organ iz čl. 4. i 5. ovog zakona").
* widening read: čl. 87 st. 2 is read with čl. 87 st. 4 ("Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona."): st. 4 names the values of st. 2 and st. 3 and lets the authority use one of the procedures of čl. 25–35 there ('može … provesti'): read together, the paragraph's duty is to use its own procedure or one of those. Read apart, st. 4 would give way wherever st. 2 or st. 3 applies (each is as narrow as st. 4 or narrower, so lex specialis points to them) and would have no effect at all; the noexc variant shows the collisions this reading removes
* widening read: čl. 87 st. 3 is read with čl. 87 st. 4 ("Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona."): st. 4 names the values of st. 2 and st. 3 and lets the authority use one of the procedures of čl. 25–35 there ('može … provesti'): read together, the paragraph's duty is to use its own procedure or one of those. Read apart, st. 4 would give way wherever st. 2 or st. 3 applies (each is as narrow as st. 4 or narrower, so lex specialis points to them) and would have no effect at all; the noexc variant shows the collisions this reading removes
* reading: Measures in whole KM, as written; 'manje od', 'manja od' and 'nije jednaka ili veća od' strict, 'jednaka ili veća od', 'jednaka ili manja od' and 'nije veća od' inclusive. Čl. 14 tests the value only; the annual value of procurements of the same kind is a condition of čl. 87 st. 2–3 alone.
* reading: Stances from the words: čl. 14 st. 1 and čl. 87 st. 4 'može' (permissions); čl. 14 st. 2 'obavezna je', st. 3 'dužan je', st. 4 'obavezan je', čl. 87 st. 2–3 'provodi' (duties). Each list of procedures is read as alternatives ('ili'): any one of them honours the duty.
* reading: Čl. 14 st. 1 is read as written, a permission: 'izuzev direktnog sporazuma' leaves the direct agreement out of what it allows; it is not read a contrario as a prohibition.
* reading: Kind of contracting authority: one value per row of čl. 14 st. 2 (tač. a and c of čl. 4 st. 1 share 250.000,00 KM, so they are one value). The values are read as exclusive: an authority of čl. 4 that procures for the activities of čl. 78–83 is a sectoral authority for that procurement (čl. 5 st. 1 tač. a, 'kada nabavlja robu, usluge ili radove za potrebe obavljanja djelatnosti'), and falls under tač. c only.
* reading: Goods and services are one value of the subject: čl. 14 st. 1–2 and čl. 87 st. 2 never tell them apart ('robe i usluga', 'robe ili usluge'); works are the other. St. 3 names works only; čl. 87 st. 3 names all three subjects, so it tests no feature.
* reading: Čl. 14 st. 4 takes its thresholds from st. 1–3 ('od vrijednosti iz stava (1)', 'manja od vrijednosti iz st. (2) i (3)'): for goods and services from 50.000,00 KM to below the authority's class of st. 2 (250.000, 400.000 or 800.000 KM), for works from 80.000,00 KM to below 9.000.000,00 KM.
* reading: Čl. 87 st. 4 'za vrijednosti nabavke iz st. (2) i (3)' is read as the cases of st. 2 and st. 3, with both of their conditions (the value of the procurement and the annual value).
* reading: That the annual value includes the procurement (annual ≥ value) is a constraint between two measures, which the grid does not take; every grid point used as a witness is checked against it by run.py (`constraints`).
* constraint the grid does not take (checked on every witness by `run.py`): annual ge value: the annual estimated value of procurements of the same kind includes the procurement itself (read from 'ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou'); a constraint between two measures, which the grid does not take, so every point the search uses is checked against it here.
* not modelled (unsupported): čl. 14 st. 1, "uz obavezu ispunjenja propisanih uslova za svaki postupak": the conditions of each procedure (čl. 19 st. 1 'kao izuzetak', čl. 20–24, čl. 30) depend on facts the grid does not have (a failed open procedure, urgency, complexity); the sets of procedures are searched as listed, for every procurement alike.
* not modelled (unsupported): čl. 14 st. 5, "ugovorni organ dužan je dodatno oglasiti i sažetak obavještenja na engleskom jeziku na portalu Agencije i URŽ-a": an additional duty about another conduct (publishing an English summary), not about which procedure; it cannot clash with the procedure rules.
* not modelled (unsupported): čl. 14 st. 6, "Inicijativu za izmjenu i dopunu ovog zakona po hitnom postupku, u pogledu promjene iznosa vrijednosnih razreda, pokreće Agencija": a competence of the Agency to propose amending the value classes; no rule on a procurement.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zjn14

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- predmet nabavke (čl. 2 st. 1 tač. a: "ima za cilj nabavku robe, usluga ili izvođenja radova"). -/
inductive Subject where
  /-- robe i usluga (čl. 14 st. 1) -/
  | robaIliUsluge
  /-- radova (čl. 14 st. 1) -/
  | radovi
  deriving DecidableEq, Repr

/-- vrsta ugovornog organa (čl. 1 st. 2: "koje provodi ugovorni organ ili sektorski ugovorni organ iz čl. 4. i 5. ovog zakona"). -/
inductive Authority where
  /-- člana 4. stav (1) tač. a) i c) (čl. 14 st. 2 tač. a) -/
  | tackaAiliC
  /-- člana 4. stav (1) tačka b) (čl. 14 st. 2 tač. b) -/
  | tackaB
  /-- sektorske ugovorne organe (čl. 14 st. 2 tač. c) -/
  | sektorski
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- predmet nabavke (čl. 2 st. 1 tač. a: "ima za cilj nabavku robe, usluga ili izvođenja radova") -/
  subject : Subject
  /-- vrsta ugovornog organa (čl. 1 st. 2: "koje provodi ugovorni organ ili sektorski ugovorni organ iz čl. 4. i 5. ovog zakona") -/
  authority : Authority
  deriving DecidableEq, Repr

/-- subject = robaIliUsluge, authority = tackaAiliC -/
def a0 : Features := ⟨.robaIliUsluge, .tackaAiliC⟩
/-- subject = robaIliUsluge, authority = tackaB -/
def a1 : Features := ⟨.robaIliUsluge, .tackaB⟩
/-- subject = robaIliUsluge, authority = sektorski -/
def a2 : Features := ⟨.robaIliUsluge, .sektorski⟩
/-- subject = radovi, authority = tackaAiliC -/
def a3 : Features := ⟨.radovi, .tackaAiliC⟩
/-- subject = radovi, authority = tackaB -/
def a4 : Features := ⟨.radovi, .tackaB⟩
/-- subject = radovi, authority = sektorski -/
def a5 : Features := ⟨.radovi, .sektorski⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- procurement procedures. -/
inductive Outcome where
  /-- otvorenog postupka (čl. 25: "U provođenju otvorenog postupka") -/
  | otvoreni
  /-- ograničenog postupka (čl. 26 st. 1: "U provođenju ograničenog postupka") -/
  | ograniceni
  /-- pregovaračkog postupka s objavom obavještenja (čl. 27: "U provođenju pregovaračkog postupka s objavom obavještenja o nabavci") -/
  | pregovarackiSObjavom
  /-- pregovaračkom postupku bez objave obavještenja (čl. 28 st. 2: "U pregovaračkom postupku bez objave obavještenja o nabavci") -/
  | pregovarackiBezObjave
  /-- takmičarskog dijaloga (čl. 29 st. 1: "u pozivu za dostavljanje ponuda putem takmičarskog dijaloga") -/
  | takmicarskiDijalog
  /-- Konkurs za izradu idejnog rješenja (čl. 33 st. 1: "Konkurs za izradu idejnog rješenja (u daljnjem tekstu: konkurs) provodi se") -/
  | konkurs
  /-- konkurentski zahtjev za dostavu ponuda (čl. 87 st. 1 tač. a: "konkurentski zahtjev za dostavu ponuda") -/
  | konkurentskiZahtjev
  /-- direktni sporazum (čl. 87 st. 1 tač. b: "direktni sporazum") -/
  | direktniSporazum
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "KM" }, { name := "ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou", unit := "KM" }]

/-- čl. 14 st. 1, its own conditions: "Za nabavke vrijednosti manje od 50.000,00 KM, u slučaju robe i usluga, ili 80.000,00 KM, u slučaju radova, ugovorni organ može primijeniti jedan od postupaka utvrđenih ovim zakonom, izuzev direktnog sporazuma, uz obavezu ispunjenja propisanih uslova za svaki postupak." | "Za nabavke vrijednosti manje od 50.000,00 KM, u slučaju robe i usluga, ili 80.000,00 KM, u slučaju radova" A permission ("može primijeniti"). -/
def c14_1 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 14 st. 1", [⟨fun f => decide (f.subject = .robaIliUsluge), (.atom (.cmp 0 .lt 50000 "KM"))⟩, ⟨fun f => decide (f.subject = .radovi), (.atom (.cmp 0 .lt 80000 "KM"))⟩], (.permission, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs, Outcome.konkurentskiZahtjev])⟩
def g14_1 : FRule Features (Stance × List Outcome) := c14_1
/-- čl. 14 st. 2, its own conditions: "Primjena otvorenog ili ograničenog postupka, ili pregovaračkog postupka s objavom obavještenja ili bez objave obavještenja, ili konkursa za izradu idejnog rješenja, ili takmičarskog dijaloga obavezna je u slučaju kada je vrijednost nabavke za robe i usluge jednaka ili veća od: a) 250.000,00 KM, za ugovorne organe iz člana 4. stav (1) tač. a) i c) ovog zakona;" | "Primjena otvorenog ili ograničenog postupka, ili pregovaračkog postupka s objavom obavještenja ili bez objave obavještenja, ili konkursa za izradu idejnog rješenja, ili takmičarskog dijaloga obavezna je u slučaju kada je vrijednost nabavke za robe i usluge jednaka ili veća od: a) 250.000,00 KM, za ugovorne organe iz člana 4. stav (1) tač. a) i c) ovog zakona; b) 400.000,00 KM, za ugovorne organe iz člana 4. stav (1) tačka b) ovog zakona;" | "Primjena otvorenog ili ograničenog postupka, ili pregovaračkog postupka s objavom obavještenja ili bez objave obavještenja, ili konkursa za izradu idejnog rješenja, ili takmičarskog dijaloga obavezna je u slučaju kada je vrijednost nabavke za robe i usluge jednaka ili veća od: a) 250.000,00 KM, za ugovorne organe iz člana 4. stav (1) tač. a) i c) ovog zakona; b) 400.000,00 KM, za ugovorne organe iz člana 4. stav (1) tačka b) ovog zakona; c) 800.000,00 KM, za sektorske ugovorne organe iz člana 5. ovog zakona." A duty ("obavezna je"). -/
def c14_2 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 14 st. 2", [⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .tackaAiliC), (.atom (.cmp 0 .ge 250000 "KM"))⟩, ⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .tackaB), (.atom (.cmp 0 .ge 400000 "KM"))⟩, ⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .sektorski), (.atom (.cmp 0 .ge 800000 "KM"))⟩], (.duty, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs])⟩
def g14_2 : FRule Features (Stance × List Outcome) := c14_2
/-- čl. 14 st. 3, its own conditions: "Kada je vrijednost nabavke, u slučaju radova, jednaka ili veća od 9.000.000,00 KM, ugovorni organ dužan je provesti otvoreni ili ograničeni postupak, ili pregovarački postupak s objavom obavještenja ili bez objave obavještenja, ili konkurs za izradu idejnog rješenja, ili takmičarski dijalog." A duty ("dužan je provesti"). -/
def c14_3 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 14 st. 3", [⟨fun f => decide (f.subject = .radovi), (.atom (.cmp 0 .ge 9000000 "KM"))⟩], (.duty, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs])⟩
def g14_3 : FRule Features (Stance × List Outcome) := c14_3
/-- čl. 14 st. 4, its own conditions: "Kada je vrijednost nabavke robe, usluga i radova jednaka ili veća od vrijednosti iz stava (1) ovog člana, a manja od vrijednosti iz st. (2) i (3) ovog člana, ugovorni organ obavezan je primijeniti otvoreni ili ograničeni postupak, ili pregovarački postupak s objavom obavještenja ili bez objave obavještenja, ili konkurs za izradu idejnog rješenja, ili takmičarski dijalog." | "Kada je vrijednost nabavke robe, usluga i radova jednaka ili veća od vrijednosti iz stava (1) ovog člana, a manja od vrijednosti iz st. (2) i (3) ovog člana, ugovorni organ obavezan je primijeniti otvoreni ili ograničeni postupak, ili pregovarački postupak s objavom obavještenja ili bez objave obavještenja, ili konkurs za izradu idejnog rješenja, ili takmičarski dijalog." | "Kada je vrijednost nabavke robe, usluga i radova jednaka ili veća od vrijednosti iz stava (1) ovog člana, a manja od vrijednosti iz st. (2) i (3) ovog člana, ugovorni organ obavezan je primijeniti otvoreni ili ograničeni postupak, ili pregovarački postupak s objavom obavještenja ili bez objave obavještenja, ili konkurs za izradu idejnog rješenja, ili takmičarski dijalog." | "Kada je vrijednost nabavke robe, usluga i radova jednaka ili veća od vrijednosti iz stava (1) ovog člana, a manja od vrijednosti iz st. (2) i (3) ovog člana, ugovorni organ obavezan je primijeniti otvoreni ili ograničeni postupak, ili pregovarački postupak s objavom obavještenja ili bez objave obavještenja, ili konkurs za izradu idejnog rješenja, ili takmičarski dijalog." A duty ("obavezan je primijeniti"). -/
def c14_4 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 14 st. 4", [⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .tackaAiliC), (.and (.atom (.cmp 0 .ge 50000 "KM")) (.atom (.cmp 0 .lt 250000 "KM")))⟩, ⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .tackaB), (.and (.atom (.cmp 0 .ge 50000 "KM")) (.atom (.cmp 0 .lt 400000 "KM")))⟩, ⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .sektorski), (.and (.atom (.cmp 0 .ge 50000 "KM")) (.atom (.cmp 0 .lt 800000 "KM")))⟩, ⟨fun f => decide (f.subject = .radovi), (.and (.atom (.cmp 0 .ge 80000 "KM")) (.atom (.cmp 0 .lt 9000000 "KM")))⟩], (.duty, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs])⟩
def g14_4 : FRule Features (Stance × List Outcome) := c14_4
/-- čl. 87 st. 2, its own conditions: "Ugovorni organ provodi postupak konkurentskog zahtjeva za dostavu ponuda u slučaju da je procijenjena vrijednost nabavke robe ili usluge manja od iznosa od 50.000,00 KM, odnosno kada je za nabavku radova procijenjena vrijednost manja od iznosa od 80.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije jednaka ili veća od 50.000,00 KM za robu ili usluge" | "Ugovorni organ provodi postupak konkurentskog zahtjeva za dostavu ponuda u slučaju da je procijenjena vrijednost nabavke robe ili usluge manja od iznosa od 50.000,00 KM, odnosno kada je za nabavku radova procijenjena vrijednost manja od iznosa od 80.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije jednaka ili veća od 50.000,00 KM za robu ili usluge, odnosno 80.000,00 KM za radove." A duty ("provodi"), widened by čl. 87 st. 4 ("Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona.": st. 4 names the values of st. 2 and st. 3 and lets the authority use one of the procedures of čl. 25–35 there ('može … provesti'): read together, the paragraph's duty is to use its own procedure or one of those. Read apart, st. 4 would give way wherever st. 2 or st. 3 applies (each is as narrow as st. 4 or narrower, so lex specialis points to them) and would have no effect at all; the noexc variant shows the collisions this reading removes). -/
def c87_2 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 87 st. 2", [⟨fun f => decide (f.subject = .robaIliUsluge), (.and (.atom (.cmp 0 .lt 50000 "KM")) (.atom (.cmp 1 .lt 50000 "KM")))⟩, ⟨fun f => decide (f.subject = .radovi), (.and (.atom (.cmp 0 .lt 80000 "KM")) (.atom (.cmp 1 .lt 80000 "KM")))⟩], (.duty, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs, Outcome.konkurentskiZahtjev])⟩
def g87_2 : FRule Features (Stance × List Outcome) := c87_2
/-- čl. 87 st. 3, its own conditions: "Ugovorni organ provodi postupak direktnog sporazuma za nabavku robe, usluga ili radova čija je procijenjena vrijednost jednaka ili manja od iznosa od 6.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije veća od 10.000,00 KM." A duty ("provodi"), widened by čl. 87 st. 4 ("Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona.": st. 4 names the values of st. 2 and st. 3 and lets the authority use one of the procedures of čl. 25–35 there ('može … provesti'): read together, the paragraph's duty is to use its own procedure or one of those. Read apart, st. 4 would give way wherever st. 2 or st. 3 applies (each is as narrow as st. 4 or narrower, so lex specialis points to them) and would have no effect at all; the noexc variant shows the collisions this reading removes). -/
def c87_3 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 87 st. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .le 6000 "KM")) (.atom (.cmp 1 .le 10000 "KM")))⟩], (.duty, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs, Outcome.direktniSporazum])⟩
def g87_3 : FRule Features (Stance × List Outcome) := c87_3
/-- čl. 87 st. 4, its own conditions: "Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona." | "Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona." | "Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona." A permission ("može"). -/
def c87_4 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 87 st. 4", [⟨fun f => decide (f.subject = .robaIliUsluge), (.and (.atom (.cmp 0 .lt 50000 "KM")) (.atom (.cmp 1 .lt 50000 "KM")))⟩, ⟨fun f => decide (f.subject = .radovi), (.and (.atom (.cmp 0 .lt 80000 "KM")) (.atom (.cmp 1 .lt 80000 "KM")))⟩, ⟨fun _ => true, (.and (.atom (.cmp 0 .le 6000 "KM")) (.atom (.cmp 1 .le 10000 "KM")))⟩], (.permission, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs])⟩
def g87_4 : FRule Features (Stance × List Outcome) := c87_4

def rules : List (FRule Features (Stance × List Outcome)) :=
  [g14_1, g14_2, g14_3, g14_4, g87_2, g87_3, g87_4]

def schedule : FSchedule Features (Stance × List Outcome) :=
  { measures := measures, rules := rules, clash := (PermOutcomes.oneOf Outcome).clashS }

/-- The domain a gap is searched in, for every feature assignment: every procurement of goods, services or works by a contracting authority of čl. 4 or 5, whatever its value: čl. 14 ('Vrijednosni razredi') sorts every value into a class. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions and widenings read from other provisions (`unless`, `also`): what each of these readings removes. -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "KM" }, { name := "ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou", unit := "KM" }]

/-- čl. 14 st. 1, its own conditions: "Za nabavke vrijednosti manje od 50.000,00 KM, u slučaju robe i usluga, ili 80.000,00 KM, u slučaju radova, ugovorni organ može primijeniti jedan od postupaka utvrđenih ovim zakonom, izuzev direktnog sporazuma, uz obavezu ispunjenja propisanih uslova za svaki postupak." | "Za nabavke vrijednosti manje od 50.000,00 KM, u slučaju robe i usluga, ili 80.000,00 KM, u slučaju radova" A permission ("može primijeniti"). -/
def c14_1 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 14 st. 1", [⟨fun f => decide (f.subject = .robaIliUsluge), (.atom (.cmp 0 .lt 50000 "KM"))⟩, ⟨fun f => decide (f.subject = .radovi), (.atom (.cmp 0 .lt 80000 "KM"))⟩], (.permission, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs, Outcome.konkurentskiZahtjev])⟩
def g14_1 : FRule Features (Stance × List Outcome) := c14_1
/-- čl. 14 st. 2, its own conditions: "Primjena otvorenog ili ograničenog postupka, ili pregovaračkog postupka s objavom obavještenja ili bez objave obavještenja, ili konkursa za izradu idejnog rješenja, ili takmičarskog dijaloga obavezna je u slučaju kada je vrijednost nabavke za robe i usluge jednaka ili veća od: a) 250.000,00 KM, za ugovorne organe iz člana 4. stav (1) tač. a) i c) ovog zakona;" | "Primjena otvorenog ili ograničenog postupka, ili pregovaračkog postupka s objavom obavještenja ili bez objave obavještenja, ili konkursa za izradu idejnog rješenja, ili takmičarskog dijaloga obavezna je u slučaju kada je vrijednost nabavke za robe i usluge jednaka ili veća od: a) 250.000,00 KM, za ugovorne organe iz člana 4. stav (1) tač. a) i c) ovog zakona; b) 400.000,00 KM, za ugovorne organe iz člana 4. stav (1) tačka b) ovog zakona;" | "Primjena otvorenog ili ograničenog postupka, ili pregovaračkog postupka s objavom obavještenja ili bez objave obavještenja, ili konkursa za izradu idejnog rješenja, ili takmičarskog dijaloga obavezna je u slučaju kada je vrijednost nabavke za robe i usluge jednaka ili veća od: a) 250.000,00 KM, za ugovorne organe iz člana 4. stav (1) tač. a) i c) ovog zakona; b) 400.000,00 KM, za ugovorne organe iz člana 4. stav (1) tačka b) ovog zakona; c) 800.000,00 KM, za sektorske ugovorne organe iz člana 5. ovog zakona." A duty ("obavezna je"). -/
def c14_2 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 14 st. 2", [⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .tackaAiliC), (.atom (.cmp 0 .ge 250000 "KM"))⟩, ⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .tackaB), (.atom (.cmp 0 .ge 400000 "KM"))⟩, ⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .sektorski), (.atom (.cmp 0 .ge 800000 "KM"))⟩], (.duty, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs])⟩
def g14_2 : FRule Features (Stance × List Outcome) := c14_2
/-- čl. 14 st. 3, its own conditions: "Kada je vrijednost nabavke, u slučaju radova, jednaka ili veća od 9.000.000,00 KM, ugovorni organ dužan je provesti otvoreni ili ograničeni postupak, ili pregovarački postupak s objavom obavještenja ili bez objave obavještenja, ili konkurs za izradu idejnog rješenja, ili takmičarski dijalog." A duty ("dužan je provesti"). -/
def c14_3 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 14 st. 3", [⟨fun f => decide (f.subject = .radovi), (.atom (.cmp 0 .ge 9000000 "KM"))⟩], (.duty, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs])⟩
def g14_3 : FRule Features (Stance × List Outcome) := c14_3
/-- čl. 14 st. 4, its own conditions: "Kada je vrijednost nabavke robe, usluga i radova jednaka ili veća od vrijednosti iz stava (1) ovog člana, a manja od vrijednosti iz st. (2) i (3) ovog člana, ugovorni organ obavezan je primijeniti otvoreni ili ograničeni postupak, ili pregovarački postupak s objavom obavještenja ili bez objave obavještenja, ili konkurs za izradu idejnog rješenja, ili takmičarski dijalog." | "Kada je vrijednost nabavke robe, usluga i radova jednaka ili veća od vrijednosti iz stava (1) ovog člana, a manja od vrijednosti iz st. (2) i (3) ovog člana, ugovorni organ obavezan je primijeniti otvoreni ili ograničeni postupak, ili pregovarački postupak s objavom obavještenja ili bez objave obavještenja, ili konkurs za izradu idejnog rješenja, ili takmičarski dijalog." | "Kada je vrijednost nabavke robe, usluga i radova jednaka ili veća od vrijednosti iz stava (1) ovog člana, a manja od vrijednosti iz st. (2) i (3) ovog člana, ugovorni organ obavezan je primijeniti otvoreni ili ograničeni postupak, ili pregovarački postupak s objavom obavještenja ili bez objave obavještenja, ili konkurs za izradu idejnog rješenja, ili takmičarski dijalog." | "Kada je vrijednost nabavke robe, usluga i radova jednaka ili veća od vrijednosti iz stava (1) ovog člana, a manja od vrijednosti iz st. (2) i (3) ovog člana, ugovorni organ obavezan je primijeniti otvoreni ili ograničeni postupak, ili pregovarački postupak s objavom obavještenja ili bez objave obavještenja, ili konkurs za izradu idejnog rješenja, ili takmičarski dijalog." A duty ("obavezan je primijeniti"). -/
def c14_4 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 14 st. 4", [⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .tackaAiliC), (.and (.atom (.cmp 0 .ge 50000 "KM")) (.atom (.cmp 0 .lt 250000 "KM")))⟩, ⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .tackaB), (.and (.atom (.cmp 0 .ge 50000 "KM")) (.atom (.cmp 0 .lt 400000 "KM")))⟩, ⟨fun f => decide (f.subject = .robaIliUsluge) && decide (f.authority = .sektorski), (.and (.atom (.cmp 0 .ge 50000 "KM")) (.atom (.cmp 0 .lt 800000 "KM")))⟩, ⟨fun f => decide (f.subject = .radovi), (.and (.atom (.cmp 0 .ge 80000 "KM")) (.atom (.cmp 0 .lt 9000000 "KM")))⟩], (.duty, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs])⟩
def g14_4 : FRule Features (Stance × List Outcome) := c14_4
/-- čl. 87 st. 2, its own conditions: "Ugovorni organ provodi postupak konkurentskog zahtjeva za dostavu ponuda u slučaju da je procijenjena vrijednost nabavke robe ili usluge manja od iznosa od 50.000,00 KM, odnosno kada je za nabavku radova procijenjena vrijednost manja od iznosa od 80.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije jednaka ili veća od 50.000,00 KM za robu ili usluge" | "Ugovorni organ provodi postupak konkurentskog zahtjeva za dostavu ponuda u slučaju da je procijenjena vrijednost nabavke robe ili usluge manja od iznosa od 50.000,00 KM, odnosno kada je za nabavku radova procijenjena vrijednost manja od iznosa od 80.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije jednaka ili veća od 50.000,00 KM za robu ili usluge, odnosno 80.000,00 KM za radove." A duty ("provodi"). -/
def c87_2 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 87 st. 2", [⟨fun f => decide (f.subject = .robaIliUsluge), (.and (.atom (.cmp 0 .lt 50000 "KM")) (.atom (.cmp 1 .lt 50000 "KM")))⟩, ⟨fun f => decide (f.subject = .radovi), (.and (.atom (.cmp 0 .lt 80000 "KM")) (.atom (.cmp 1 .lt 80000 "KM")))⟩], (.duty, [Outcome.konkurentskiZahtjev])⟩
def g87_2 : FRule Features (Stance × List Outcome) := c87_2
/-- čl. 87 st. 3, its own conditions: "Ugovorni organ provodi postupak direktnog sporazuma za nabavku robe, usluga ili radova čija je procijenjena vrijednost jednaka ili manja od iznosa od 6.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije veća od 10.000,00 KM." A duty ("provodi"). -/
def c87_3 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 87 st. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .le 6000 "KM")) (.atom (.cmp 1 .le 10000 "KM")))⟩], (.duty, [Outcome.direktniSporazum])⟩
def g87_3 : FRule Features (Stance × List Outcome) := c87_3
/-- čl. 87 st. 4, its own conditions: "Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona." | "Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona." | "Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona." A permission ("može"). -/
def c87_4 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 87 st. 4", [⟨fun f => decide (f.subject = .robaIliUsluge), (.and (.atom (.cmp 0 .lt 50000 "KM")) (.atom (.cmp 1 .lt 50000 "KM")))⟩, ⟨fun f => decide (f.subject = .radovi), (.and (.atom (.cmp 0 .lt 80000 "KM")) (.atom (.cmp 1 .lt 80000 "KM")))⟩, ⟨fun _ => true, (.and (.atom (.cmp 0 .le 6000 "KM")) (.atom (.cmp 1 .le 10000 "KM")))⟩], (.permission, [Outcome.otvoreni, Outcome.ograniceni, Outcome.pregovarackiSObjavom, Outcome.pregovarackiBezObjave, Outcome.takmicarskiDijalog, Outcome.konkurs])⟩
def g87_4 : FRule Features (Stance × List Outcome) := c87_4

def rules : List (FRule Features (Stance × List Outcome)) :=
  [g14_1, g14_2, g14_3, g14_4, g87_2, g87_3, g87_4]

def schedule : FSchedule Features (Stance × List Outcome) :=
  { measures := measures, rules := rules, clash := (PermOutcomes.oneOf Outcome).clashS }

/-- The domain a gap is searched in, for every feature assignment: every procurement of goods, services or works by a contracting authority of čl. 4 or 5, whatever its value: čl. 14 ('Vrijednosni razredi') sorts every value into a class. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c14_1 : Text.g14_1.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_1.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_2 : Text.g14_2.Holds a0 (Logic.vecFun [250000, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_2.cond a0) = .found [[250000, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_3 : Text.g14_3.Holds a3 (Logic.vecFun [9000000, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_3.cond a3) = .found [[9000000, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_4 : Text.g14_4.Holds a0 (Logic.vecFun [50000, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_4.cond a0) = .found [[50000, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c87_2 : Text.g87_2.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g87_2.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c87_3 : Text.g87_3.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g87_3.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c87_4 : Text.g87_4.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g87_4.cond a0) = .found [[0, 0], [0, 10001], [6001, 0], [6001, 10001]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 3"),
      ([0, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 10001], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 10001], "čl. 87 st. 4", "čl. 87 st. 2")] := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 3"),
      ([0, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 10001], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 10001], "čl. 87 st. 4", "čl. 87 st. 2")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 3"),
      ([0, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 10001], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 10001], "čl. 87 st. 4", "čl. 87 st. 2")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 3"),
      ([0, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 10001], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 10001], "čl. 87 st. 4", "čl. 87 st. 2")] := by decide

/-- Noexc, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 3"),
      ([0, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 10001], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 10001], "čl. 87 st. 4", "čl. 87 st. 2")] := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([0, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 0], "čl. 14 st. 1", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 3", "čl. 14 st. 1"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 4"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([0, 0], "čl. 87 st. 4", "čl. 87 st. 3"),
      ([0, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([0, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([0, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([0, 10001], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 0], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 0], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 0], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 0], "čl. 87 st. 4", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 14 st. 1", "čl. 87 st. 2"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 14 st. 1"),
      ([6001, 10001], "čl. 87 st. 2", "čl. 87 st. 4"),
      ([6001, 10001], "čl. 87 st. 4", "čl. 87 st. 2")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc, a4: every value of the domain has an outcome. -/
theorem noexc_gaps_4 : checkGaps (Noexc.schedule.at a4) Noexc.domain = .none := by decide

/-- Noexc, a5: every value of the domain has an outcome. -/
theorem noexc_gaps_5 : checkGaps (Noexc.schedule.at a5) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c14_1 : Noexc.g14_1.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g14_1.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c14_2 : Noexc.g14_2.Holds a0 (Logic.vecFun [250000, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g14_2.cond a0) = .found [[250000, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c14_3 : Noexc.g14_3.Holds a3 (Logic.vecFun [9000000, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g14_3.cond a3) = .found [[9000000, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c14_4 : Noexc.g14_4.Holds a0 (Logic.vecFun [50000, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g14_4.cond a0) = .found [[50000, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c87_2 : Noexc.g87_2.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g87_2.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c87_3 : Noexc.g87_3.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g87_3.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c87_4 : Noexc.g87_4.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g87_4.cond a0) = .found [[0, 0], [0, 10001], [6001, 0], [6001, 10001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A procurement, by its subject (goods or services, or works), the kind of contracting authority (čl. 4 st. 1 tač. a or c, tač. b, or a sectoral authority of čl. 5), its estimated value and the annual estimated value of procurements of the same kind. -/
structure Procurement where
  /-- predmet nabavke -/
  subject : Subject
  /-- vrsta ugovornog organa -/
  authority : Authority
  /-- procijenjena vrijednost nabavke, in KM -/
  value : Nat
  /-- ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou, in KM -/
  annual : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Procurement`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Procurement where
  measures := Text.measures
  read s i := if i = 0 then s.value else s.annual
  build x := ⟨.robaIliUsluge, .tackaAiliC, x 0, x 1⟩
  read_build x i hi := by
    have : i = 0 ∨ i = 1 := by simp [Text.measures] at hi; omega
    rcases this with rfl | rfl <;> rfl

/-- The features of a `Procurement`. -/
def feat (s : Procurement) : Features := ⟨s.subject, s.authority⟩

/-- čl. 14 st. 1, a permission with no exception written elsewhere. -/
abbrev n_c14_1 : Norm Procurement Outcome :=
  fmnorm (PermOutcomes.oneOf Outcome) reading feat (src "čl. 14 st. 1") Text.c14_1 []

/-- čl. 87 st. 3, a duty with no exception written elsewhere, widened by čl. 87 st. 4 (its lawful set includes what they allow). -/
abbrev n_c87_3 : Norm Procurement Outcome :=
  fmnorm (PermOutcomes.oneOf Outcome) reading feat (src "čl. 87 st. 3") Text.c87_3 []

/-- čl. 87 st. 2, a duty with no exception written elsewhere, widened by čl. 87 st. 4 (its lawful set includes what they allow). -/
abbrev n_c87_2 : Norm Procurement Outcome :=
  fmnorm (PermOutcomes.oneOf Outcome) reading feat (src "čl. 87 st. 2") Text.c87_2 []

/-- čl. 87 st. 4, a permission with no exception written elsewhere. -/
abbrev n_c87_4 : Norm Procurement Outcome :=
  fmnorm (PermOutcomes.oneOf Outcome) reading feat (src "čl. 87 st. 4") Text.c87_4 []

theorem collide_c14_1_c87_3 : Collide n_c14_1 n_c87_3 ⟨.robaIliUsluge, .tackaAiliC, 0, 0⟩ :=
  (fmcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 87 st. 3 is strictly narrower than čl. 14 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c14_1_c87_3 : Settled n_c87_3 n_c14_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.robaIliUsluge, .tackaAiliC, 0, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c14_1_c87_3 : ¬ GenuineConflict n_c14_1 n_c87_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c14_1_c87_3)

/-- Without the exceptions and widenings čl. 14 st. 1 and čl. 87 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c14_1_c87_2 : ∀ s, ¬ Collide n_c14_1 n_c87_2 s :=
  fmapart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions and widenings čl. 87 st. 2 and čl. 87 st. 3 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c87_2_c87_3 : ∀ s, ¬ Collide n_c87_2 n_c87_3 s :=
  fmapart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions and widenings čl. 87 st. 2 and čl. 87 st. 4 collide (noexc, same_conditions); with them they
never do, for any feature assignment and value. -/
theorem apart_c87_2_c87_4 : ∀ s, ¬ Collide n_c87_2 n_c87_4 s :=
  fmapart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions and widenings čl. 87 st. 3 and čl. 87 st. 4 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c87_3_c87_4 : ∀ s, ¬ Collide n_c87_3 n_c87_4 s :=
  fmapart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.Zjn14
