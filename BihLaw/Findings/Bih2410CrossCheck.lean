import BihLaw.Defeasible

/-!
# BIH-2410, cross-check (MH-2218)

Second formalization, made from the claim and the articles alone. The basic salary paid for a month to a
police officer of Županija Posavska: the canton's floor (70 % of the average net salary) against the
federal ceiling (90 % of the federal salary for the same post).
-/

namespace BihLaw.Findings.Bih2410CrossCheck

/-- One month of a full-time police officer without years of service (the increase for service is a part
of its own in čl. 94 tač. b of the canton's law; leaving it at nothing treats both laws alike). Money in
fening, coefficients in tenths. -/
structure Month where
  /-- employed in the Uprava policije of the canton's ministry of internal affairs (canton čl. 2 st. 1;
  federal čl. 31 st. 1 'policijskih službenika u kantonalnim ministarstvima unutrašnjih poslova') -/
  cantonalPolice : Bool
  /-- there is the same or a similar post at the federal level ('ista ili slična radna mjesta') -/
  sameFederalPost : Bool
  /-- the last published average net salary in the Federation -/
  average : Nat
  /-- the canton's base and the coefficient of the officer's rank (čl. 93 st. 1, 2, 5) -/
  base : Nat
  coefficient : Nat
  /-- the federal base and coefficient for that rank (federal čl. 8, 9) -/
  federalBase : Nat
  federalCoefficient : Nat

/-- The federal basic salary for the post in thousandths of a fening: base times coefficient (čl. 6 st. 1),
but not under 70 % of the average (čl. 6 st. 3 and 4). -/
def Month.federalBasic (s : Month) : Nat :=
  max (s.federalBase * s.federalCoefficient * 100) (s.average * 700)

/-- Čl. 93 st. 4 of the canton's law: 'U slučaju da množenjem utvrđene osnovice za obračun plaće i
pripadajućeg koeficijenta čina temeljna plaća iznosi manje od 70% prosječne plaće u Federaciji prema
posljednjim objavljenim statističkim podacima, policijskom službeniku će se isplatiti plaća u navedenom
postotku.' With st. 3: the lowest pay in the rank of policajac is 'najmanje 70% prosječne neto-plaće'.
The conduct is the basic salary paid, in fening. -/
def floor : Norm Month Nat :=
  { source :=
      { jurisdiction := .canton "Posavski", rank := .law
        act := "Zakon o policijskim službenicima Županije Posavske"
        gazette := "Narodne novine Županije Posavske 17/25", article := "čl. 93 st. 3–4" }
    enacted := 20251228
    scope := fun s => s.cantonalPolice = true ∧ s.base * s.coefficient * 100 < s.average * 700
    deontic := .duty fun s paid => s.average * 70 ≤ paid * 100 }

/-- Čl. 33 st. 1 of the federal law: 'Kanton će svojim propisom … propisati koeficijente za radna mjesta,
s tim da osnovna plaća za ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva
radna mjesta na federalnom nivou.' The ceiling is on the basic salary itself, whatever leads to it. 'Plaće
za takva radna mjesta' is read as the federal basic salary: only that belongs to a post and its rank
(čl. 6 st. 2), the supplements being set for each post 'do 30 %' (čl. 10). -/
def ceiling : Norm Month Nat :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 45/10", article := "čl. 33 st. 1" }
    enacted := 20100730
    scope := fun s => s.cantonalPolice = true ∧ s.sameFederalPost = true
    deontic := .duty fun s paid => paid * 1000 * 100 ≤ 90 * s.federalBasic }

/-- A policajac in 2026: the canton's base 185 KM (the corpus has the conclusion applied from 1. 7. 2023) times 5,5
= 1.017,50 KM; the federal base 540 KM (law on the execution of the budget for 2026, čl. 19 st. 2) times 2,70
= 1.458 KM. The average net salary, 1.900 KM, is assumed: no published figure is in the corpus. -/
def witness : Month :=
  { cantonalPolice := true, sameFederalPost := true, average := 190000
    base := 18500, coefficient := 55, federalBase := 54000, federalCoefficient := 27 }

/-- At an average of 1.900 KM the canton's law asks for at least 1.330 KM, and the federal law allows at
most 90 % of 1.458 KM, 1.312,20 KM. The two laws are of two legal orders, and neither has words that
it gives way to the other. -/
theorem conflict : GenuineConflict floor ceiling := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro paid ⟨h1, h2⟩
  have h1' : 190000 * 70 ≤ paid * 100 := h1
  have h2' : paid * 1000 * 100 ≤ 90 * 145800000 := h2
  omega

/-- The class of cases: whenever both norms govern and 90 % of the federal basic salary is below 70 % of the
average (the federal salary below 7/9 of the average), no salary honours both. -/
theorem collide_below_seven_ninths (s : Month) (ha : floor.applies s) (hb : ceiling.applies s)
    (h : 90 * s.federalBasic < s.average * 70 * 1000) : Collide floor ceiling s := by
  refine ⟨ha, hb, ?_⟩
  intro paid ⟨h1, h2⟩
  have h1' : s.average * 70 ≤ paid * 100 := h1
  have h2' : paid * 1000 * 100 ≤ 90 * s.federalBasic := h2
  omega

/-! ## Controls -/

/-- At an average of 1.800 KM nothing collides: 1.300 KM honours both. The conflict depends on the figures
of the year. -/
theorem compatible_at_lower_average : ¬ Collide floor ceiling { witness with average := 180000 } :=
  fun h => h.2.2 130000 ⟨by decide, by decide⟩

/-- Reading A: čl. 31 st. 1 orders the canton's rule to agree with čl. 6, so also with its floor of 70 %, and
čl. 33 then gives way where that floor is what is paid. Not taken: čl. 33 st. 1 has no exception and čl. 31
none that names it; an inference. -/
def ceilingUnderFloor : Norm Month Nat :=
  { ceiling with
    exceptions := [{ source := { ceiling.source with article := "čl. 31 st. 1, čl. 6 st. 3–4" }
                     holds := fun s => s.base * s.coefficient * 100 < s.average * 700 }] }

theorem compatible_if_federal_floor_prevails : ¬ GenuineConflict floor ceilingUnderFloor := by
  intro ⟨s, h⟩
  exact h.1.2.1.2 _ (List.mem_singleton.mpr rfl) h.1.1.1.2

/-- Reading B: 'plaće' is the whole federal pay with the full supplement of 30 % (čl. 10 st. 1). -/
def ceilingOnWholePay : Norm Month Nat :=
  { ceiling with deontic := .duty fun s paid => paid * 1000 * 1000 ≤ 9 * 130 * s.federalBasic }

/-- On reading B the witness has no collision: 90 % of 1.895,40 KM is 1.705,86 KM. -/
theorem compatible_if_whole_pay : ¬ Collide floor ceilingOnWholePay witness :=
  fun h => h.2.2 133000 ⟨by decide, by decide⟩

/-- Reading C: the ceiling only limits the coefficients the canton writes, not a salary raised to the floor.
Not taken: the words limit 'osnovna plaća'. -/
def ceilingOnCoefficients : Norm Month Nat :=
  { ceiling with deontic := .duty fun s _ => s.base * s.coefficient * 100 * 100 ≤ 90 * s.federalBasic }

theorem compatible_if_only_coefficients : ¬ Collide floor ceilingOnCoefficients witness :=
  fun h => h.2.2 133000 ⟨by decide, by decide⟩

end BihLaw.Findings.Bih2410CrossCheck
