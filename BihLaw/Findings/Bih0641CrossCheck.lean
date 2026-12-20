import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0641, cross-check (MH-725)

Second formalization, written without reading `BihLaw.Findings.Bih0641` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-725 and the text in
`corpus/fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine/`
(51/11 with 55/12, 5/16 and 62/21 applied by the project; no amending rulebook touches čl. 2, 4, 18 or 21 st. 2).

**The text.** čl. 18: "Za obavljene veterinarsko-zdravstvene preglede i kontrolu u objektima za hlađenje,
zamrzavanje i uskladištenje proizvoda i sirovina životinjskog porijekla u unutrašnjem prometu, prema ukupnoj
količini otpremljenih pošiljaka, plaća se mjesečna naknada:
1. Do 10 t 230,00 KM
2. Od 10 do 25 t 300,00 KM
3. Od 25 do 50 t 350,00 KM
4. Preko 50 t 400,00 KM".

**Reading of the band ends.** "Od x" includes x and "Do x" includes x, as the act's own pairs show (čl. 5 st. 1
tač. 5 "do 2000 komada" / "od 2001 …"; čl. 10 tač. 1 "do 1.000 kg" / "od 1.001 kg …": no hole only if "do x"
takes x). čl. 18 itself points the same way: tač. 4 begins "Preko 50 t", exclusive, right after tač. 3 ends
"do 50 t"; that pair leaves no hole only if "do 50 t" takes 50 t. So a month's dispatch of exactly 10 t is in
tač. 1 and tač. 2 (and 25 t in tač. 2 and 3). Read "do" as exclusive instead, 10 t would fall in tač. 2 alone,
but 50 t would fall in no point.

**Other provisions checked.** čl. 4 st. 1 (30% more outside working hours) raises both amounts alike (299,00
against 390,00 KM): modelled, and the clash stays. čl. 4 st. 2 transport costs are a separate item. čl. 21 st. 2
(the 90% reduction, 55/12) does not list čl. 18. čl. 19 covers imported consignments in the same kind of
establishment; čl. 18 is limited to domestic trade ("u unutrašnjem prometu"), which the witness meets. No
provision makes an exception to čl. 18.

**The norms.** Each point of čl. 18 is a duty to pay the point's monthly amount. Conditions: the examinations
and control in an establishment for chilling, freezing and storing products and raw materials of animal origin,
in domestic trade, and the total quantity of consignments dispatched in the month in the point's band. The
conduct is the monthly amount paid, in fening.

**Priority.** One article of one rulebook, no clause on priority, bands that cross (5 t only in tač. 1, 20 t
only in tač. 2): `genuine_of_one_act`.
-/

namespace BihLaw.Findings.Bih0641CrossCheck

open BihLaw BihLaw.Patterns

/-- An establishment's month of dispatches. -/
structure Situation where
  /-- "objektima za hlađenje, zamrzavanje i uskladištenje proizvoda i sirovina životinjskog porijekla" -/
  coldStore : Bool
  /-- "u unutrašnjem prometu" -/
  domesticTrade : Bool
  /-- "prema ukupnoj količini otpremljenih pošiljaka": dispatched in the month, in kg -/
  dispatchedKg : Nat
  /-- examinations outside working hours (čl. 4 st. 1) -/
  outsideWorkingHours : Bool
  deriving DecidableEq, Repr

/-- The monthly amount paid, in fening. -/
abbrev Conduct := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The amount due for a printed base amount, raised by 30% outside working hours (čl. 4 st. 1:
"koji se obavljaju izvan radnog vremena plaća se naknada povećana za 30%"), without division. -/
def Due (base : Nat) (s : Situation) (c : Conduct) : Prop :=
  c * 10 = base * (if s.outsideWorkingHours then 13 else 10)

/-- A point of čl. 18. -/
def point (article : String) (band : Band .count) (base : Nat) : Norm Situation Conduct :=
  { source := src article
    enacted := 20110811
    scope := fun s => s.coldStore = true ∧ s.domesticTrade = true ∧ band.Contains ⟨s.dispatchedKg⟩
    deontic := .duty (Due base) }

/-- čl. 18 tač. 1: "Do 10 t 230,00 KM". -/
def upTo10t : Norm Situation Conduct := point "čl. 18 tač. 1" { upper := .atMost ⟨10000⟩ } (km 230).val

/-- čl. 18 tač. 2: "Od 10 do 25 t 300,00 KM". -/
def from10to25t : Norm Situation Conduct :=
  point "čl. 18 tač. 2" { lower := .atLeast ⟨10000⟩, upper := .atMost ⟨25000⟩ } (km 300).val

/-- čl. 18 tač. 3: "Od 25 do 50 t 350,00 KM". -/
def from25to50t : Norm Situation Conduct :=
  point "čl. 18 tač. 3" { lower := .atLeast ⟨25000⟩, upper := .atMost ⟨50000⟩ } (km 350).val

/-- čl. 18 tač. 4: "Preko 50 t 400,00 KM". -/
def over50t : Norm Situation Conduct := point "čl. 18 tač. 4" { lower := .above ⟨50000⟩ } (km 400).val

/-- A domestic-trade cold store that dispatched exactly 10 t in the month, examined in working hours. -/
def witness : Situation :=
  { coldStore := true, domesticTrade := true, dispatchedKg := 10000, outsideWorkingHours := false }

def fiveTonnes : Situation := { witness with dispatchedKg := 5000 }
def twentyTonnes : Situation := { witness with dispatchedKg := 20000 }

theorem clash_of_ne {b₁ b₂ : Nat} (h : b₁ ≠ b₂) (s : Situation) :
    Deontic.Clash (.duty (Due b₁)) (.duty (Due b₂)) s := by
  intro c ⟨h₁, h₂⟩
  apply h
  have hk : 0 < (if s.outsideWorkingHours then 13 else 10) := by split <;> decide
  exact Nat.eq_of_mul_eq_mul_right hk (h₁.symm.trans h₂)

/-- In the witness, a chilling, freezing and storage establishment in domestic trade dispatched exactly 10 t
in the month: "Do 10 t" (tač. 1) and "Od 10 do 25 t" (tač. 2) both take it, so the monthly charge is 230,00 KM
under one and 300,00 KM under the other. Same article, crossing bands, no priority clause: genuine. -/
theorem conflict : GenuineConflict upTo10t from10to25t :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
     clash_of_ne (by decide) witness⟩
    rfl (t₁ := fiveTonnes) (t₂ := twentyTonnes)
    ⟨rfl, rfl, by decide⟩ (fun h => absurd h.2.2 (by decide))
    ⟨rfl, rfl, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at 25 t: tač. 2 (300,00 KM) and tač. 3 (350,00 KM). -/
theorem conflict_25t : GenuineConflict from10to25t from25to50t :=
  genuine_of_one_act (s := { witness with dispatchedKg := 25000 })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
     clash_of_ne (by decide) _⟩
    rfl (t₁ := twentyTonnes) (t₂ := { witness with dispatchedKg := 40000 })
    ⟨rfl, rfl, by decide⟩ (fun h => absurd h.2.2 (by decide))
    ⟨rfl, rfl, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: at 50 t tač. 3 and tač. 4 ("Preko 50 t") do not meet. -/
theorem no_collide_50t : ¬ Collide from25to50t over50t { witness with dispatchedKg := 50000 } :=
  fun h => absurd h.2.1.1.2.2 (by decide)

/-- Control: outside working hours both amounts rise by 30% and still differ. -/
theorem conflict_outside_hours :
    Collide upTo10t from10to25t { witness with outsideWorkingHours := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
   Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
   clash_of_ne (by decide) _⟩

/-- Control: imports (not domestic trade) are outside čl. 18. -/
theorem no_collide_import : ¬ Collide upTo10t from10to25t { witness with domesticTrade := false } :=
  fun h => absurd h.1.1.2.1 (by decide)

/-- Control: if "Do 10 t" excluded its figure, the bands would not meet at 10 t. -/
theorem no_collide_if_exclusive :
    ¬ Collide (point "čl. 18 tač. 1" { upper := .below ⟨10000⟩ } (km 230).val) from10to25t witness :=
  fun h => absurd h.1.1.2.2 (by decide)

end BihLaw.Findings.Bih0641CrossCheck
