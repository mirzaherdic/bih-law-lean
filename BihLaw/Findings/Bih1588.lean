import BihLaw.Defeasible

/-!
# BIH-1588: the minister of finance of Zapadnohercegovački kanton approves a payment from the budget reserve

Formalized in MH-1110.

Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu (Narodne novine ŽZH 28/25, 14/26; "ZIP"), čl. 15 st. 6: 'Ministar
financija može raspolagati sredstvima tekuće zalihe Proračuna do iznosa od 50.000 KM tromjesečno.'

Zakon o proračunima u Županiji Zapadnohercegovačkoj (30/20, 41/23, 12/25, 8/26; "ZP"), čl. 59 st. 1: 'Korištenje sredstava tekuće zalihe iz članka
58. ovoga Zakona odobrava, do određenih iznosa sukladno Zakonu o izvršavanju proračuna, Vlada na prijedlog Ministarstva financija, predsjednik
Vlade i ministar financija.'

Zakon o budžetima u Federaciji Bosne i Hercegovine (102/13 … 6/26):
* čl. 61 st. 1: 'Korištenje sredstava tekuće rezerve iz člana 60. ovog zakona odobrava do određenih iznosa u skladu sa zakonom o izvršavanju
  budžeta Vlada na prijedlog Ministarstva finansija, premijer i zamjenici premijera.'
* čl. 66: 'Odredbe čl. od 46. do 65. ovog zakona shodno se primjenjuju kod izvršavanja budžeta kantona, gradova i općina i vanbudžetskih fondova.'
* čl. 105: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti sa ovim zakonom, primjenjivat će se ovaj zakon.'

**The federal list is closed.** It gives a power over public money to named holders; a holder it does not name has no such power under it. What it
leaves to the execution law is the amounts ('do određenih iznosa').

**'Shodno'.** The rule is adapted where the canton is built differently. Here nothing needs adapting: the canton has a Government, a prime minister
and two deputy prime ministers, appointed from among the ministers (Ustav Županije Zapadnohercegovačke čl. 38 st. 2). A minister of finance who
is also a deputy prime minister is on the federal list (`compatible_if_deputy`). If 'shodno' leaves the canton free to choose the holders, nothing
collides (`compatible_if_free_choice`).

**Priority.** The laws belong to two legal orders, so neither the later nor the more special one displaces the other. Čl. 105 names the federal law
as the one to apply, which makes the cantonal rule unlawful where they collide and does not settle the pair. The clauses ZP čl. 102 and ZIP čl. 63
st. 1, which stand against each other in BIH-1582, 1584 and 1587, play no part: the two cantonal laws agree here.

Modelling choices. Situation: one payment from the canton's reserve. Conduct: who approves it.
-/

namespace BihLaw.Findings.Bih1588

open BihLaw

inductive Approver where
  | government
  | primeMinister
  | deputyPrimeMinister
  | ministerOfFinance
  deriving DecidableEq, Repr

structure Payment where
  fiscalYear : Nat
  /-- KM -/
  amount : Nat
  /-- what the minister has already used from the reserve in the quarter, KM -/
  usedInQuarter : Nat
  /-- the minister of finance is also a deputy prime minister -/
  ministerIsDeputy : Bool

def order : Jurisdiction := .canton "Zapadnohercegovački"

/-- ZIP čl. 15 st. 6 (quoted above). Conditions: the fiscal year 2026; within 50.000 KM in the quarter. Allows: approval by the minister alone. -/
def zip : Norm Payment Approver :=
  { source := { jurisdiction := order, rank := .law, act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu",
                gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 15 st. 6" }
    enacted := 20251223
    scope := fun p => p.fiscalYear = 2026 ∧ p.usedInQuarter + p.amount ≤ 50000
    deontic := .permission fun _ a => a = .ministerOfFinance }

/-- ZP čl. 59 st. 1 (quoted above), for the minister. Conditions: within the amount of the execution law, read for 2026. -/
def zp : Norm Payment Approver :=
  { source := { jurisdiction := order, rank := .law, act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj",
                gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 59 st. 1" }
    enacted := 20201231
    scope := zip.scope
    deontic := .permission fun _ a => a = .ministerOfFinance }

/-- On the federal list, with the canton's own office holders. -/
def Listed (p : Payment) (a : Approver) : Prop := a = .ministerOfFinance → p.ministerIsDeputy = true

/-- FBiH budget law čl. 61 st. 1, applied by čl. 66 (quoted above). Conditions: use of the reserve in executing a cantonal budget (the situation
type). Compliant: approved by the Government, the prime minister or a deputy prime minister. -/
def fbih : Norm Payment Approver :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
                article := "čl. 61 st. 1, čl. 66" }
    enacted := 20140102
    scope := fun _ => True
    deontic := .duty Listed }

/-- 40.000 KM, the first use in the quarter; the minister is no deputy prime minister. -/
def witness : Payment := { fiscalYear := 2026, amount := 40000, usedInQuarter := 0, ministerIsDeputy := false }

theorem in_limit : zip.scope witness := ⟨rfl, by decide⟩

theorem clash : Deontic.Clash (.permission fun (_ : Payment) a => a = Approver.ministerOfFinance) fbih.deontic witness :=
  ⟨.ministerOfFinance, rfl, fun h => Bool.noConfusion (h rfl)⟩

/-- The canton's minister of finance, who is not a deputy prime minister, alone approves 40.000 KM from the reserve. ZIP čl. 15 st. 6 allows it; the
federal list of those who approve such use does not have the minister. -/
theorem conflict : GenuineConflict zip fbih :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl in_limit, Norm.applies_of_no_exceptions rfl trivial, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the canton's budget law, čl. 59 st. 1. -/
theorem conflict_zp : GenuineConflict zp fbih :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl in_limit, Norm.applies_of_no_exceptions rfl trivial, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a minister who is also a deputy prime minister is on the federal list. -/
theorem compatible_if_deputy (p : Payment) (h : p.ministerIsDeputy = true) : ¬ Collide zip fbih p :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: if 'shodno' lets the canton name the holders itself, the federal rule forbids nothing here. -/
theorem compatible_if_free_choice (p : Payment) : ¬ Collide zip { fbih with deontic := .duty fun _ _ => True } p :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

end BihLaw.Findings.Bih1588
