import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1742: basic salary a canton must set for low-ranked police officers: at least 70 % of the average net salary (FBiH čl. 31 st. 1 with čl. 6 st. 3–4) vs at most 90 % of the federal salary for such a post (čl. 33 st. 1)

Formalized in MH-1273. Both sides stand in one act; BIH-1270, 1311, 1433 and 1490 are what cantonal laws that copy the floor make of
them. The conflict rests on an open term: what 'usklađen' asks.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10):
* čl. 31 st. 1: 'Visina i način ostvarivanja plaća, naknada, dodataka na plaću, koeficijenti i platni razredi policijskih službenika u
  kantonalnim ministarstvima unutrašnjih poslova …, utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4. ovog
  zakona i biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
* čl. 6 st. 1: the basic salary is base times coefficient 'i iznos povećanja ostvaren po osnovu radnog staža iz člana 7. stav 3.'
  St. 2: 'Osnovna plaća obračunava se i iskazuje mjesečno za puno radno vrijeme …'.
* čl. 6 st. 3: 'Osnovna plaća ne može biti manja od 70 % od prosječne netoplaće isplaćene u Federaciji Bosne i Hercegovine … prema
  posljednjem objavljenom statističkom podatku.'
* čl. 6 st. 4: 'U slučaju da množenjem utvrđene osnovice i pripadajućeg koeficijenta osnovna plaća iznosi manje od 70 % od prosječne
  plaće, policijskom službeniku će se isplatiti plaća u navedenom postotku.'
* čl. 33 st. 1: 'Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća za
  ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom nivou.'
* čl. 7 st. 2: the 'plaća' holds the basic salary, the supplement of čl. 10 and the pay of čl. 16 for overtime, night work, …; st. 3
  raises it by 0,5 % for each full year of service.

**Why an open term.** Čl. 6 governs the federal officers (čl. 2 tač. 1); it reaches the canton only through 'usklađen' in čl. 31 st. 1,
an open term in BIH-1310 and BIH-1432 too. Aligned with čl. 6 may mean that the cantonal rule keeps the floor at the figure of st. 3, or
only that it has the same elements, among them some floor. For the first: the floor is a share of one average for the whole
Federation, not of the federal salary, so it reads the same for a canton. For the second: st. 1 leaves the 'visina' to the canton,
and a floor at the federal figure runs into čl. 33 st. 1. On the second reading nothing collides (`compatible_if_elements_only`).

Modelling choices.
* Situation: a full-time cantonal police officer and the same or a similar federal post, in one month. The canton prescribes its own
  coefficients (čl. 33 st. 1), so the cantonal one is a separate field.
* Conduct: the monthly basic salary the canton's rule gives the officer, in whole fening.
* The open term stands in what the floor demands, not in its `scope`: it is about the meaning of 'usklađen', not about which officers
  fall under it, and as a condition of one norm only it could make that norm look like the special one.
* 'Plaća' in čl. 33 st. 1 is read as in the twins, as widely as čl. 7 st. 2 allows: the federal basic salary **and** everything paid
  on top of it (`fedExtras`). This raises the cap most; on the narrow reading the cap is lower (`conflict_narrow`).
* The cap is on the 'osnovna plaća', the word čl. 6 st. 3 uses for the amount that may not be lower, not on the coefficients alone.
* The federal salary is itself raised to the floor (čl. 6 st. 3–4). Rounding: the products are rounded up; the floor and the cap are
  the least and greatest whole fening they admit.
* One act and one date, and no clause that orders the two paragraphs (`unsettled_within_act`).
* Left out: the single payment coefficient of čl. 3 st. 2 (a year in which the Government sets one), part-time work (čl. 6 st. 5).
* Not decided here: whether the federal salary of a rank is in fact below 7/9 of the average in a given year.
-/

namespace BihLaw.Findings.Bih1742

open BihLaw BihLaw.Patterns

/-- One month's pay data for a full-time cantonal police officer and the same or a similar federal post (amounts in fening). -/
structure Month where
  /-- 'prosječna netoplaća isplaćena u Federaciji', the latest published figure -/
  average : Nat
  /-- the federal base (čl. 8) -/
  fedBase : Nat
  /-- the federal coefficient of the rank, in hundredths (2,70 is 270; čl. 9) -/
  fedCoefficient : Nat
  /-- the federal increase for years of service, part of the basic salary (čl. 6 st. 1) -/
  fedSeniority : Nat
  /-- what the federal salary holds beyond the basic one: supplement, overtime, … (čl. 7 st. 2) -/
  fedExtras : Nat
  /-- the base the canton sets -/
  cantonBase : Nat
  /-- the coefficient the canton prescribes, in hundredths (čl. 33 st. 1) -/
  cantonCoefficient : Nat
  deriving Repr

/-- 70 % of the average net salary: the least whole fening not below it. -/
def seventyPercent (m : Month) : Nat := (70 * m.average + 99) / 100

/-- Base times coefficient, rounded up to a whole fening. -/
def product (base coefficient : Nat) : Nat := (base * coefficient + 99) / 100

/-- The federal basic salary: product and increase, and at least 70 % of the average (čl. 6 st. 1, 3, 4). -/
def fedBasic (m : Month) : Nat := max (product m.fedBase m.fedCoefficient + m.fedSeniority) (seventyPercent m)

/-- The whole federal salary (čl. 7 st. 2). -/
def fedPay (m : Month) : Nat := fedBasic m + m.fedExtras

/-- The cap: the greatest whole fening not above 90 % of `pay`. -/
def ninetyPercent (pay : Nat) : Nat := 90 * pay / 100

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- Čl. 31 st. 1: the cantonal rule is to be 'usklađen sa … čl. 6., 7. i 9.'. Held to be met when the alignment with čl. 6 covers the
floor of st. 3–4 at its own figure, 70 % of the average, not only the presence of the same elements. -/
def alignedInFloor : OpenTerm Month :=
  { term := "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"
    source := lawSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a cantonal rule is aligned only when it keeps the floor of 70 % of the average, or also with the same elements and another floor" }

/-- Čl. 31 st. 1 with čl. 6 st. 3 (quoted above): the cantonal basic salary is not below 70 % of the average.

Conditions: a police officer of a cantonal ministry of the interior, full time (the situation type). The demand holds if 'usklađen'
covers the figure of the floor (open term). -/
def floorForCantons : Norm Month (Qty .fening) :=
  { source := lawSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun _ => True
    deontic := .duty fun m c => alignedInFloor.Holds m → seventyPercent m ≤ c.val }

/-- Čl. 31 st. 1 with čl. 6 st. 4 (quoted above): the amount of the floor is paid.

Condition encoded: the canton's base times its coefficient is below 70 % of the average. The same open term. -/
def floorPaidForCantons : Norm Month (Qty .fening) :=
  { source := lawSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun m => product m.cantonBase m.cantonCoefficient < seventyPercent m
    deontic := .duty fun m c => alignedInFloor.Holds m → c.val = seventyPercent m }

/-- Čl. 33 st. 1 (quoted above), 'plaća' read as the whole federal salary.

Conditions: the same or a similar post in the canton (the situation type). -/
def cap : Norm Month (Qty .fening) :=
  { source := lawSource "čl. 33 st. 1"
    enacted := 20100730
    scope := fun _ => True
    deontic := atMost fun m => ⟨ninetyPercent (fedPay m)⟩ }

/-- The same cap with 'plaća' read as the federal basic salary only. -/
def capNarrow : Norm Month (Qty .fening) :=
  { cap with deontic := atMost fun m => ⟨ninetyPercent (fedBasic m)⟩ }

/-- Average 1.000 KM; a policajac (2,70) without any service yet, so with no increase; federal base 250 KM with 35 KM of supplements;
cantonal base 225 KM and the federal coefficient. The federal product is 675 KM, raised to 700; with the supplements 735 KM. -/
def witness : Month :=
  { average := 100000, fedBase := 25000, fedCoefficient := 270, fedSeniority := 0, fedExtras := 3500, cantonBase := 22500,
    cantonCoefficient := 270 }

/-- If the alignment covers the figure of the floor, the two collide exactly when the cap lies below the floor. -/
theorem collide_iff (m : Month) (h : Determined [alignedInFloor] m) :
    Collide floorForCantons cap m ↔ ninetyPercent (fedPay m) < seventyPercent m := by
  constructor
  · intro ⟨_, _, hc⟩
    apply Nat.lt_of_not_le
    intro hle
    exact hc ⟨seventyPercent m⟩ ⟨fun _ => Nat.le_refl _, hle⟩
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
    intro c ⟨h₁, h₂⟩
    have a : seventyPercent m ≤ c.val := h₁ (h alignedInFloor (List.mem_singleton.2 rfl))
    have b : c.val ≤ ninetyPercent (fedPay m) := h₂
    omega

/-- In the witness month the canton must give at least 700 KM and may give at most 661,50 KM (90 % of the whole federal salary of
735 KM). No amount honours both paragraphs, and nothing in the act orders them. A conflict **if** 'usklađen' covers the figure of the
floor. -/
theorem conflict (h : Determined [alignedInFloor] witness) : GenuineConflict floorForCantons cap :=
  genuine_of_one_act_same_scope (s := witness) ((collide_iff witness h).2 (by decide))
    rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On the narrow reading of 'plaća' the cap is 630 KM: the conflict does not depend on which reading of that word is taken. -/
theorem conflict_narrow (h : Determined [alignedInFloor] witness) : GenuineConflict floorForCantons capNarrow := by
  refine genuine_of_one_act_same_scope (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
    rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro c ⟨h₁, h₂⟩
  have a : seventyPercent witness ≤ c.val := h₁ (h alignedInFloor (List.mem_singleton.2 rfl))
  exact absurd (Nat.le_trans a h₂) (by decide)

/-- The same month under st. 4: the cantonal product is 607,50 KM, so 700 KM are to be paid, above the cap of 661,50 KM. Only the
collision is stated: the condition of st. 4 is narrower than that of the cap, so taken alone it would count as the special rule. It is
not a rule of its own, though: it says how the floor of st. 3 is paid when the product falls short, and st. 3 covers every post, as the
cap does. The finding therefore rests on st. 3 (`conflict`). -/
theorem collide_paid (h : Determined [alignedInFloor] witness) : Collide floorPaidForCantons cap witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl
      (show product witness.cantonBase witness.cantonCoefficient < seventyPercent witness by decide),
    Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h₁, h₂⟩
  have a : c.val = seventyPercent witness := h₁ (h alignedInFloor (List.mem_singleton.2 rfl))
  exact absurd (Nat.le_trans (Nat.le_of_eq a.symm) h₂) (by decide)

/-- Every month in which the whole federal salary is below 7/9 of the average (90 % of it below 70 %) is such a month, whatever base
and coefficients the canton sets. -/
theorem collide_below_seven_ninths (m : Month) (h : Determined [alignedInFloor] m) (hp : 9 * fedPay m < 7 * m.average) :
    Collide floorForCantons cap m := by
  rw [collide_iff m h]
  unfold ninetyPercent seventyPercent
  omega

/-- Control, the other reading: where 'usklađen' does not cover the figure of the floor, any amount up to the cap honours both. -/
theorem compatible_if_elements_only (m : Month) (h : ¬ alignedInFloor.Holds m) : ¬ Collide floorForCantons cap m :=
  fun ⟨_, _, hc⟩ => hc ⟨ninetyPercent (fedPay m)⟩ ⟨fun ha => absurd ha h, Nat.le_refl _⟩

/-- Control: an inspektor (4,00) in the same month. The federal salary is 1.000 KM without extras and the cap 900 KM, above the floor,
on either reading of 'usklađen'. -/
theorem no_collision_inspektor :
    ¬ Collide floorForCantons cap { witness with fedCoefficient := 400, cantonCoefficient := 400, fedExtras := 0 } :=
  fun ⟨_, _, hc⟩ => hc ⟨70000⟩ ⟨fun _ => by decide, by show 70000 ≤ _; decide⟩

/-- Control: in the witness month federal extras of 80 KM (above 1/9 of the basic salary) lift the cap to the floor. -/
theorem no_collision_high_extras : ¬ Collide floorForCantons cap { witness with fedExtras := 8000 } :=
  fun ⟨_, _, hc⟩ => hc ⟨70000⟩ ⟨fun _ => by decide, by show 70000 ≤ _; decide⟩

end BihLaw.Findings.Bih1742
