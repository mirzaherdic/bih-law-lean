import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0640, cross-check (MH-725)

Second formalization, written without reading `BihLaw.Findings.Bih0640` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-725 and the text in
`corpus/fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine/`
(51/11 with 55/12, 5/16 and 62/21 applied by the project; no amending rulebook touches čl. 2, 4, 16 or 21 st. 2).

**The text.** čl. 16: "Za veterinarsko-zdravstveni pregled i kontrolu objekata za sakupljanje, konzerviranje,
skladištenje i promet sirovom kožom, krznom, vunom i dlakom životinja plaća se naknada u visini:
1. objekti za sakupljanje,konzerviranje, skladištenje i promet sirovih koža, krzna i vune mjesečnog ulaska do
10 t po kg primljene sirovine 0,005 KM
2. … mjesečnog ulaska od 10 do 50 t po kg primljene sirovine 0,003 KM
3. … mjesečnog ulaska od 50 - 100 t po kg primljene sirovine 0,002 KM
4. … mjesečnog ulaska od 100 t po kg primljene sirovine 0,0015 KM".

**Reading of the band ends.** "od x" includes x and "do x" includes x. The act itself shows it: čl. 5 st. 1
tač. 5 has "perad (ako se dnevno kolje do 2000 komada)" followed by "od 2001 do uključujući 10 000 komada", and
čl. 10 tač. 1 has "do 1.000 kg" followed by "od 1.001 kg do 1.500 kg"; both pairs leave no hole only if "do x"
takes x and "od x" begins at x. Elsewhere (čl. 5 tač. 1, 4, 6-9) the act writes "do uključujući", which says
the same in more words. Read so, a monthly intake of exactly 10 t lies in tač. 1 and in tač. 2 (likewise 50 t in
tač. 2 and 3, and 100 t in tač. 3 and 4). The clash disappears only if "do" is read as excluding its figure,
which the act's own pairs above contradict.

**Other provisions checked.** čl. 4 st. 1 raises every charge of the rulebook by 30% for examinations outside
working hours: it raises both rates alike (0,0065 against 0,0039 KM), so it is modelled and does not remove the
clash. čl. 4 st. 2 adds transport costs on top of the charges, a separate item. The 90% reduction of čl. 21 st. 2
(55/12) covers "čl. 5., 6., 7., 8., 9.,10., 11. i 13.", not čl. 16. No provision makes an exception to čl. 16.
"Mjesečnog ulaska" is the quantity of raw material received in the month; the amount is a rate per kg of it.

**The norms.** Each point of čl. 16 is a duty to charge (the establishment to pay) the point's rate per kg
received. Conditions: an establishment for collecting, preserving, storing and trading raw hides, fur and wool
(the points' own words; the lead-in adds animal hair), whose monthly intake is in the point's band. The
conduct is the rate per kg charged, in ten-thousandths of a KM (0,0015 KM is 15), so every printed rate is a
whole number.

**Priority.** Both points are of one article of one rulebook (same act, rank and legal order, no clause on
priority); their bands cross (5 t only in tač. 1, 20 t only in tač. 2), so neither is more special and no rule
settles the collision (`genuine_of_one_act`).
-/

namespace BihLaw.Findings.Bih0640CrossCheck

open BihLaw BihLaw.Patterns

/-- An establishment's month of intake. -/
structure Situation where
  /-- "objekti za sakupljanje, konzerviranje, skladištenje i promet sirovih koža, krzna i vune" -/
  hideEstablishment : Bool
  /-- "mjesečnog ulaska": raw material received in the month, in kg ("po kg primljene sirovine") -/
  monthlyIntakeKg : Nat
  /-- the examinations are carried out outside working hours (čl. 4 st. 1, čl. 2 "rad izvan radnog vremena") -/
  outsideWorkingHours : Bool
  deriving DecidableEq, Repr

/-- The rate charged per kg received, in ten-thousandths of a KM. -/
abbrev Conduct := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The rate due for a printed base rate: the base, or the base raised by 30% outside working hours
(čl. 4 st. 1: "koji se obavljaju izvan radnog vremena plaća se naknada povećana za 30%"). Stated without
division: ten times the rate charged equals the base times 10 (or 13). -/
def Due (base : Nat) (s : Situation) (c : Conduct) : Prop :=
  c * 10 = base * (if s.outsideWorkingHours then 13 else 10)

/-- A point of čl. 16: an establishment of the article whose monthly intake lies in the band. -/
def point (article : String) (band : Band .count) (base : Nat) : Norm Situation Conduct :=
  { source := src article
    enacted := 20110811
    scope := fun s => s.hideEstablishment = true ∧ band.Contains ⟨s.monthlyIntakeKg⟩
    deontic := .duty (Due base) }

/-- čl. 16 tač. 1: "mjesečnog ulaska do 10 t po kg primljene sirovine 0,005 KM" ("do 10 t" inclusive). -/
def upTo10t : Norm Situation Conduct :=
  point "čl. 16 tač. 1" { upper := .atMost ⟨10000⟩ } 50

/-- čl. 16 tač. 2: "mjesečnog ulaska od 10 do 50 t po kg primljene sirovine 0,003 KM". -/
def from10to50t : Norm Situation Conduct :=
  point "čl. 16 tač. 2" { lower := .atLeast ⟨10000⟩, upper := .atMost ⟨50000⟩ } 30

/-- čl. 16 tač. 3: "mjesečnog ulaska od 50 - 100 t po kg primljene sirovine 0,002 KM". -/
def from50to100t : Norm Situation Conduct :=
  point "čl. 16 tač. 3" { lower := .atLeast ⟨50000⟩, upper := .atMost ⟨100000⟩ } 20

/-- čl. 16 tač. 4: "mjesečnog ulaska od 100 t po kg primljene sirovine 0,0015 KM". -/
def from100t : Norm Situation Conduct :=
  point "čl. 16 tač. 4" { lower := .atLeast ⟨100000⟩ } 15

/-- A hide, fur and wool establishment that received exactly 10 t in the month, examined in working hours. -/
def witness : Situation :=
  { hideEstablishment := true, monthlyIntakeKg := 10000, outsideWorkingHours := false }

/-- 5 t: under tač. 1 only. -/
def fiveTonnes : Situation := { witness with monthlyIntakeKg := 5000 }

/-- 20 t: under tač. 2 only. -/
def twentyTonnes : Situation := { witness with monthlyIntakeKg := 20000 }

/-- Two different base rates are never both due. -/
theorem clash_of_ne {b₁ b₂ : Nat} (h : b₁ ≠ b₂) (s : Situation) :
    Deontic.Clash (.duty (Due b₁)) (.duty (Due b₂)) s := by
  intro c ⟨h₁, h₂⟩
  apply h
  have hk : 0 < (if s.outsideWorkingHours then 13 else 10) := by split <;> decide
  exact Nat.eq_of_mul_eq_mul_right hk (h₁.symm.trans h₂)

/-- In the witness, a hide, fur and wool establishment received exactly 10 t of raw material in the month:
"do 10 t" (tač. 1) and "od 10 do 50 t" (tač. 2) both take 10 t, so the rate per kg is 0,005 KM under one and
0,003 KM under the other, and no rate meets both. The two points are of one article, their bands cross and
neither has a priority clause, so no rule settles the collision. -/
theorem conflict : GenuineConflict upTo10t from10to50t :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
     clash_of_ne (by decide) witness⟩
    rfl (t₁ := fiveTonnes) (t₂ := twentyTonnes)
    ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide))
    ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at 50 t: tač. 2 ("od 10 do 50 t", 0,003 KM) and tač. 3 ("od 50 - 100 t", 0,002 KM). -/
theorem conflict_50t : GenuineConflict from10to50t from50to100t :=
  genuine_of_one_act (s := { witness with monthlyIntakeKg := 50000 })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
     clash_of_ne (by decide) _⟩
    rfl (t₁ := twentyTonnes) (t₂ := { witness with monthlyIntakeKg := 70000 })
    ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide))
    ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at 100 t: tač. 3 ("od 50 - 100 t", 0,002 KM) and tač. 4 ("od 100 t", 0,0015 KM). -/
theorem conflict_100t : GenuineConflict from50to100t from100t :=
  genuine_of_one_act (s := { witness with monthlyIntakeKg := 100000 })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
     clash_of_ne (by decide) _⟩
    rfl (t₁ := { witness with monthlyIntakeKg := 70000 }) (t₂ := { witness with monthlyIntakeKg := 200000 })
    ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide))
    ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: outside working hours both rates rise by 30% and still differ (0,0065 against 0,0039 KM). -/
theorem conflict_outside_hours :
    Collide upTo10t from10to50t { witness with outsideWorkingHours := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
   Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
   clash_of_ne (by decide) _⟩

/-- Control: one kg past 10 t, only tač. 2 governs; the overlap is the shared figure alone. -/
theorem no_collide_10001kg : ¬ Collide upTo10t from10to50t { witness with monthlyIntakeKg := 10001 } :=
  fun h => absurd h.1.1.2 (by decide)

/-- Control: if "do 10 t" excluded its figure, the bands would not meet at 10 t. -/
theorem no_collide_if_exclusive :
    ¬ Collide (point "čl. 16 tač. 1" { upper := .below ⟨10000⟩ } 50) from10to50t witness :=
  fun h => absurd h.1.1.2 (by decide)

end BihLaw.Findings.Bih0640CrossCheck
