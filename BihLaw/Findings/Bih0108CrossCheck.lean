import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0108, cross-check (MH-329)

Second formalization, written without reading `BihLaw.Findings.Bih0108` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/zakon-o-bankama/` (27/17, 22/25, 59/26; čl. 2 as replaced by 22/25 čl. 1) and
`corpus/fbih/odluka-o-velikim-izlozenostima/` (98/25, not amended), with the definition of the
central government in `corpus/fbih/odluka-o-izracunavanju-kapitala-banke/` (čl. 2 tač. w).

**The provisions.** Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26):

* čl. 2 tač. a: "Banka je dioničarsko društvo sa sjedištem u Federaciji Bosne i Hercegovine …, koje ima
  dozvolu za rad Agencije …".
* čl. 2 tač. k: "Kontrolno učešće postoji kada jedno lice: 1) … ima direktno ili indirektno 50% ili više
  glasačkih prava …, 2) mogućnost izbora najmanje polovine članova nadzornog odbora, ili 3) na drugi
  način vrši dominantan uticaj …".
* čl. 2 tač. u, last part: "Grupa povezanih lica znači jedno od slјedećeg: 1) dva ili više fizičkih ili
  pravnih lica koje, ako se ne dokaže drugačije, predstavlјaju jedan rizik, jer jedno od njih, direktno ili
  indirektno, ima kontrolu nad drugim licem ili drugim licima; 2) … [economic interconnection]".
* čl. 90 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene tehnika
  smanjenja kreditnog rizika ne smije prelaziti 25% osnovnog kapitala banke." st. 3: the only exception,
  an excess wholly from the trading book (conditions a–d). st. 7: "Agencija propisuje bliže uslove i način
  izračuna velike izloženosti …".
* čl. 254: in force on the eighth day after publication (12. 4. 2017), so 20. 4. 2017.

Odluka o velikim izloženostima (Službene novine Federacije BiH 98/25), binding banks with their seat in
FBiH licensed by the Agency (čl. 1 st. 2):

* čl. 2 tač. c: the group of connected clients is the group of ZoB čl. 2 tač. u "uzimajući dodatno pri
  tome u obzir i odredbe poglavlja I. ove odluke".
* čl. 3 st. 8: "Zbog posebnosti profila rizika centralne vlade, neovisno o članu 2. tačka u) alineja 1)
  i 2) Zakona o bankama, …, kada centralna vlada … ima direktnu kontrolu, odnosno kontrolno učešće nad
  … jednim ili više fizičkih ili pravnih lica, grupa koju čine centralna vlada i sva fizička ili pravna
  lica nad kojima ona … ima direktnu ili indirektnu kontrolu … ne mora se smatrati jednom grupom
  povezanih lica. Umjesto toga, postojanje grupe povezanih lica koju čine centralna vlada i druga fizička
  ili pravna lica može se procjenjivati posebno za svako lice nad kojim ona … ima direktnu kontrolu …
  i sva fizička i pravna lica nad kojima to lice … ima kontrolu … ili koja su … međusobno povezana sa tim
  licem, uključujući centralnu vladu."
* čl. 3 st. 9: "Odredbe iz stava (8) ovog člana se odnose i na Vladu FBiH, Vladu Republike Srpske, Vladu
  Brčko distrikta i vlade kantona u FBiH."
* čl. 9 st. 1: the same 25 % limit for one person or group of connected clients.
* čl. 27: in force on the eighth day after publication (24. 12. 2025), so 1. 1. 2026.

**The collision.** A cantonal government directly controls two companies, B and C, which neither control
each other nor are economically interconnected; nobody has proven that the government and its companies
are not one risk. A bank has no exposure to the government itself and 15 % of its Tier 1 capital to each
company (ordinary corporate claims, not exempt under decision čl. 14). Under the law the government, B and
C are one group (the government controls the others): 30 % > 25 %, forbidden. Under decision čl. 3
st. 8–9 the bank may instead assess {government, B} and {government, C} separately: 15 % each, within the
limit, allowed.

**Priority.** A law and a bylaw of the Federation; neither yields to the other ("neovisno o" in st. 8
sets the decision against the law's definition, it is not a clause of the law). Genuine
(`unsettled_of_rank_ne`); the law prevails as the higher norm (`law_prevails`).

**Readings.**

* "ako se ne dokaže drugačije" is read as a rebuttal the bank may make by proof; the witness is a case
  where no such proof was given (`contraryProven = false`). Decision čl. 3 st. 8 asks for no proof; its
  rebuttal is the separate st. 10 (documented exceptional cases), not used here.
* A government (central, entity, Brčko or cantonal) can be one of the "fizička ili pravna lica" of the
  law's definition: the decision itself, by "neovisno o" the law's definition, presupposes that the
  definition would otherwise reach it.
* The separate groups of st. 8 include the government ("uključujući centralnu vladu"), so the permission
  allows a conduct only where the government's exposure plus each company's stays within 25 %. With no
  exposure to the government the witness does not depend on this.
* B and C must not be grouped on another basis (control of one over the other, or economic
  interconnection, decision čl. 3 st. 1, čl. 5): that is a condition of the permission's allowance.
* The trading-book exception of ZoB čl. 90 st. 3 is one `Exception`; the witness's claims are in the
  banking book.
-/

namespace BihLaw.Findings.Bih0108CrossCheck

open BihLaw

/-- A bank's exposures to a government and two persons it directly controls. -/
structure Situation where
  /-- a bank with its seat in FBiH and the Agency's licence (ZoB čl. 2 tač. a; decision čl. 1 st. 2) -/
  fbihBank : Bool
  /-- the controlling person is a central government (capital decision čl. 2 tač. w), the Government of
  FBiH, of RS, of Brčko District or a cantonal government (decision čl. 3 st. 8–9) -/
  listedGovernment : Bool
  /-- it has direct control (kontrolno učešće, ZoB čl. 2 tač. k) over person B -/
  controlsB : Bool
  /-- it has direct control over person C -/
  controlsC : Bool
  /-- it has been proven that the government, B and C do not represent one risk (ZoB čl. 2 tač. u
  al. 1, "ako se ne dokaže drugačije") -/
  contraryProven : Bool
  /-- B and C are grouped on another basis: one controls the other, or they are economically
  interconnected (ZoB čl. 2 tač. u al. 2; decision čl. 3 st. 1, čl. 5) -/
  bcConnected : Bool
  /-- an excess over 25 % would arise wholly from the trading book and meet ZoB čl. 90 st. 3 tač. a–d -/
  tradingBookExcess : Bool
  deriving Repr, DecidableEq

/-- The bank's exposures after credit risk mitigation, in % of Tier 1 capital. -/
structure Conduct where
  toGovernment : Nat
  toB : Nat
  toC : Nat
  deriving Repr, DecidableEq

def zobSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def leSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o velikim izloženostima",
    gazette := "Službene novine Federacije BiH 98/25", article }

/-- ZoB čl. 90 st. 3: an excess wholly from the trading book, conditions a–d met. -/
def tradingBook : Exception Situation :=
  { source := zobSrc "čl. 90 st. 3", holds := fun s => s.tradingBookExcess = true }

/-- ZoB čl. 90 st. 1 with čl. 2 tač. u al. 1: "Izloženost banke prema jednom licu ili grupi povezanih
lica … ne smije prelaziti 25% osnovnog kapitala banke"; "dva ili više fizičkih ili pravnih lica koje, ako
se ne dokaže drugačije, predstavlјaju jedan rizik, jer jedno od njih … ima kontrolu nad drugim licem ili
drugim licima". Conditions: an FBiH bank; one person controls B and C; the contrary is not proven. Duty:
the exposure to the group (the controlling person, B and C) at most 25 %. Exception: st. 3. -/
def lawGroupLimit : Norm Situation Conduct :=
  { source := zobSrc "čl. 90 st. 1, čl. 2 tač. u al. 1",
    enacted := 20170420,
    scope := fun s => s.fbihBank = true ∧ s.controlsB = true ∧ s.controlsC = true ∧
      s.contraryProven = false,
    exceptions := [tradingBook],
    deontic := .duty fun _ c => c.toGovernment + c.toB + c.toC ≤ 25 }

/-- Decision čl. 3 st. 8–9 with čl. 9 st. 1: where a listed government "ima direktnu kontrolu … nad …
jednim ili više fizičkih ili pravnih lica", the government and those persons "ne mora[ju] se smatrati
jednom grupom povezanih lica"; the group "može se procjenjivati posebno za svako lice nad kojim ona …
ima direktnu kontrolu …, uključujući centralnu vladu". Conditions: an FBiH bank; a listed government;
direct control of B and C; B and C not grouped on another basis. Allows: each separate group
(government with B, government with C) within 25 %. -/
def separateAssessment : Norm Situation Conduct :=
  { source := leSrc "čl. 3 st. 8–9, čl. 9 st. 1",
    enacted := 20260101,
    scope := fun s => s.fbihBank = true ∧ s.listedGovernment = true ∧ s.controlsB = true ∧
      s.controlsC = true ∧ s.bcConnected = false,
    deontic := .permission fun _ c => c.toGovernment + c.toB ≤ 25 ∧ c.toGovernment + c.toC ≤ 25 }

/-- The witness: a cantonal government controlling two unconnected companies, no rebuttal, banking book. -/
def witness : Situation :=
  { fbihBank := true, listedGovernment := true, controlsB := true, controlsC := true,
    contraryProven := false, bcConnected := false, tradingBookExcess := false }

/-- The bank's exposures: none to the government, 15 % to each company. -/
def exposures : Conduct := { toGovernment := 0, toB := 15, toC := 15 }

theorem collide : Collide separateAssessment lawGroupLimit witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, exposures, ?_, ?_⟩
  · intro e he; cases he
  · intro e he
    simp [lawGroupLimit] at he
    subst he
    simp [tradingBook, witness]
  · show 0 + 15 ≤ 25 ∧ 0 + 15 ≤ 25
    decide
  · show ¬ (0 + 15 + 15 ≤ 25)
    decide

theorem unsettled :
    ¬ Settled separateAssessment lawGroupLimit ∧ ¬ Settled lawGroupLimit separateAssessment :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is applied where they collide: it is the higher norm of one legal order. -/
theorem law_prevails : Prevails lawGroupLimit separateAssessment witness :=
  (superior_beats_posterior (a := lawGroupLimit) (b := separateAssessment) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- A cantonal government directly controls companies B and C, which are neither controlled by one
another nor economically interconnected, and nobody has proven that they are not one risk. An FBiH bank
holds no claim on the government and banking-book claims of 15 % of its Tier 1 capital on each company.
Decision čl. 3 st. 8–9 lets it assess {government, B} and {government, C} separately, each within 25 %;
ZoB čl. 2 tač. u al. 1 makes the three one group, and čl. 90 st. 1 caps the group at 25 % (here 30 %).
Bylaw against law: no reconciling rule decides it. -/
theorem conflict : GenuineConflict separateAssessment lawGroupLimit :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0108CrossCheck
