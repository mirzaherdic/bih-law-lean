import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0115, cross-check (MH-329)

Second formalization, written without reading `BihLaw.Findings.Bih0115` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-bankama-republike-srpske/` (4/17, 19/18, 54/19, 63/24, 45/25; čl. 107 as amended by
45/25 čl. 13) and `corpus/rs/odluka-o-velikim-izlozenostima/` (106/25 with the amending decision 103/26,
which inserted čl. 3a).

**The provisions.** Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18,
54/19, 63/24, 45/25):

* čl. 2 st. 1 tač. 1: "banka je akcionarsko društvo sa sjedištem u Republici Srpskoj koje ima dozvolu za
  rad Agencije za bankarstvo Republike Srpske …".
* čl. 2 st. 1 tač. 12: "kontrolno učešće je kada jedno lice: 1. … ima direktno ili indirektno, 50% ili
  više vlasništva … ili učešća u glasačkim pravima …, 2. mogućnost izbora najmanje polovine članova …,
  3. na drugi način vrši dominantan uticaj …".
* čl. 2 st. 1 tač. 24: "grupa povezanih lica (klijenata) su: 1. dva ili više fizičkih ili pravnih lica
  koja, ako se ne dokaže drugačije, predstavlјaju jedan rizik za banku, jer jedno od njih neposredno ili
  posredno ima kontrolu nad drugim licem ili drugim licima, 2. … [economic interconnection]".
* čl. 107 st. 1: "Zabranjeno je da izloženost banke prema jednom licu ili grupi povezanih lica nakon
  primjene tehnike smanjenja kreditnog rizika prelazi 25% njenog osnovnog kapitala." čl. 109 st. 1: the
  only exception, an excess wholly from the trading book (conditions 1–4).
* čl. 296: in force on the eighth day after publication (17. 1. 2017), so 25. 1. 2017.

Одлука о великим изложеностима (Službeni glasnik Republike Srpske 106/25, 103/26), binding banks with
their seat in RS licensed by the Agency (čl. 1 st. 2):

* čl. 3a st. 1: groups are formed "у складу са чланом 2. став 1. тачка 24. Закона о банкама Републике
  Српске".
* čl. 3a st. 8: "Независно од дефиниције групе повезаних лица из члана 2. став 1. тачка 24. подт. 1. и 2.
  Закона о банкама Републике Српске, када Савјет министара Босне и Херцеговине, Влада Републике Српске,
  Влада Федерације Босне и Херцеговине, Влада Брчко Дистрикта Босне и Херцеговине и централне владе
  других земаља имају контролно учешће/контролу у правном лицу …, група сваког од горе побројаних
  субјеката коју чине сва физичка или правна лица у којима они … имају контролно учешће … не мора се
  сматрати групом повезаних лица. Умјесто тога, постојање групе повезаних лица утврђује се појединачно
  … и може се процјењивати одвојено за свако наведено лице у којем они … имају контролно учешће … и за
  сва физичка и правна лица у којима наведени субјекти … имају контролно учешће или који су … међусобно
  повезани са тим лицима."
* čl. 6 st. 1: the same 25 % limit for one person or group of connected clients.
* 103/26 čl. 5 st. 2 (read in its transcription, `scripts/corpus/banking_bylaws.py`): "Члан 1. став 1. и
  члан 2. ове одлуке примјењује се од 31.12.2026. године." Its čl. 2 inserts čl. 3a, so st. 8 governs
  from 31 December 2026; the situation type carries the date.

**The collision.** On or after 31 December 2026 the Government of RS controls two companies, B and C,
which neither control each other nor are economically interconnected; nobody has proven that they are
not one risk. An RS bank has no exposure to the Government and 15 % of its Tier 1 capital to each company
(ordinary corporate claims, not exempt under decision čl. 11). Under the law the Government, B and C are
one group: 30 % > 25 %, forbidden. Under decision čl. 3a st. 8 the bank may assess B and C separately:
15 % each, allowed.

**Priority.** A law and a bylaw of RS; neither yields to the other ("Независно од" in st. 8 sets the
decision against the law, it is no clause of the law). Genuine (`unsettled_of_rank_ne`); the law
prevails as the higher norm (`law_prevails`).

**Readings.**

* "ako se ne dokaže drugačije" is a rebuttal by proof; the witness has none (`contraryProven = false`).
  Decision st. 8 asks for no proof; its documented exception is st. 9–10, not used here.
* A listed government is one of the "fizička ili pravna lica" of the law's definition: st. 8, by
  departing from it "Независно од", presupposes that the definition reaches it.
* Whether each separately assessed group includes the government (the FBiH text says "uključujući
  centralnu vladu"; the RS text is less clear) is left open by allowing a conduct only where the
  government's exposure plus each company's stays within 25 %, the stricter reading. With no exposure to
  the government the witness does not depend on it.
* B and C must not be grouped on another basis (control of one over the other, economic or financial
  interconnection, čl. 3a st. 1–3): a condition of the permission's allowance.
* The trading-book exception of čl. 109 st. 1 is one `Exception`; the witness's claims are in the
  banking book.
-/

namespace BihLaw.Findings.Bih0115CrossCheck

open BihLaw

/-- A bank's exposures to a government and two persons it controls. -/
structure Situation where
  /-- a bank with its seat in RS and the Agency's licence (ZB RS čl. 2 st. 1 tač. 1; decision čl. 1 st. 2) -/
  rsBank : Bool
  /-- the controlling person is the Council of Ministers of BiH, the Government of RS, of FBiH, of Brčko
  District, or a foreign central government (decision čl. 3a st. 8) -/
  listedGovernment : Bool
  /-- it has control (kontrolno učešće, ZB RS čl. 2 st. 1 tač. 12) over person B -/
  controlsB : Bool
  /-- it has control over person C -/
  controlsC : Bool
  /-- it has been proven that they do not represent one risk (ZB RS čl. 2 st. 1 tač. 24 podtač. 1) -/
  contraryProven : Bool
  /-- B and C are grouped on another basis (one controls the other, or interconnection; decision čl. 3a) -/
  bcConnected : Bool
  /-- an excess over 25 % would arise wholly from the trading book and meet ZB RS čl. 109 st. 1 -/
  tradingBookExcess : Bool
  /-- the day, as YYYYMMDD -/
  date : Nat
  deriving Repr, DecidableEq

/-- The bank's exposures after credit risk mitigation, in % of Tier 1 capital. -/
structure Conduct where
  toGovernment : Nat
  toB : Nat
  toC : Nat
  deriving Repr, DecidableEq

def zbSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

def leSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о великим изложеностима",
    gazette := "Službeni glasnik Republike Srpske 106/25, 103/26", article }

/-- ZB RS čl. 109 st. 1: an excess wholly from the trading book, conditions 1–4 met. -/
def tradingBook : Exception Situation :=
  { source := zbSrc "čl. 109 st. 1", holds := fun s => s.tradingBookExcess = true }

/-- ZB RS čl. 107 st. 1 with čl. 2 st. 1 tač. 24 podtač. 1: "Zabranjeno je da izloženost banke prema
jednom licu ili grupi povezanih lica … prelazi 25% njenog osnovnog kapitala"; "dva ili više fizičkih ili
pravnih lica koja, ako se ne dokaže drugačije, predstavlјaju jedan rizik za banku, jer jedno od njih
neposredno ili posredno ima kontrolu nad drugim licem ili drugim licima". Conditions: an RS bank; one
person controls B and C; the contrary is not proven. Duty: the group's exposure at most 25 %. -/
def lawGroupLimit : Norm Situation Conduct :=
  { source := zbSrc "čl. 107 st. 1, čl. 2 st. 1 tač. 24 podtač. 1",
    enacted := 20170125,
    scope := fun s => s.rsBank = true ∧ s.controlsB = true ∧ s.controlsC = true ∧
      s.contraryProven = false,
    exceptions := [tradingBook],
    deontic := .duty fun _ c => c.toGovernment + c.toB + c.toC ≤ 25 }

/-- Decision čl. 3a st. 8 with čl. 6 st. 1 (applied from 31. 12. 2026, 103/26 čl. 5 st. 2): the group of
a listed government and the persons it controls "не мора се сматрати групом повезаних лица"; it "може се
процјењивати одвојено за свако наведено лице у којем они … имају контролно учешће". Conditions: an RS
bank; a listed government; control of B and C; B and C not grouped on another basis; on or after
31. 12. 2026. Allows: each separate group within 25 %. -/
def separateAssessment : Norm Situation Conduct :=
  { source := leSrc "čl. 3a st. 8, čl. 6 st. 1",
    enacted := 20251213,
    scope := fun s => s.rsBank = true ∧ s.listedGovernment = true ∧ s.controlsB = true ∧
      s.controlsC = true ∧ s.bcConnected = false ∧ 20261231 ≤ s.date,
    deontic := .permission fun _ c => c.toGovernment + c.toB ≤ 25 ∧ c.toGovernment + c.toC ≤ 25 }

/-- The witness: the Government of RS controlling two unconnected companies, no rebuttal, banking book,
on 31 December 2026. -/
def witness : Situation :=
  { rsBank := true, listedGovernment := true, controlsB := true, controlsC := true,
    contraryProven := false, bcConnected := false, tradingBookExcess := false, date := 20261231 }

def exposures : Conduct := { toGovernment := 0, toB := 15, toC := 15 }

theorem collide : Collide separateAssessment lawGroupLimit witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl, rfl, by decide⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, exposures, ?_, ?_⟩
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

/-- On 31 December 2026 the Government of RS controls companies B and C, which are neither controlled by
one another nor interconnected, and nobody has proven that they are not one risk. An RS bank holds no
claim on the Government and banking-book claims of 15 % of its Tier 1 capital on each company. Decision
čl. 3a st. 8 lets it assess them separately, each within 25 %; ZB RS čl. 2 st. 1 tač. 24 podtač. 1 makes
the three one group, and čl. 107 st. 1 forbids more than 25 % to it (here 30 %). Bylaw against law. -/
theorem conflict : GenuineConflict separateAssessment lawGroupLimit :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0115CrossCheck
