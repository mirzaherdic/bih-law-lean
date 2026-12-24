import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1490: basic salary of a low-ranked SBK police officer: never below 70 % of the average net salary (SBK čl. 6 st. 3–4) vs never above 90 % of the federal salary for such a post (FBiH čl. 33 st. 1)

Formalized in MH-1049, with the shared doubts decided as for its twins BIH-1270 (Tuzlanski kanton, MH-976) and BIH-1311
(Zeničko-dobojski kanton, MH-991).

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14,
6/19, 8/26; "SBK"; čl. 6 and 8 as replaced by 6/19):
* čl. 6 st. 1: 'Osnovna plaća policijskoga službenika utvrđuje se množenjem osnovice za plaću iz člana 8. ovoga zakona i boda za
  obračun plaće s utvrđenim koeficijentom platnog razreda iz člana 9. ovoga zakona i povećava za iznos ostvaren na osnovu radnog
  staža iz stava (3) člana 7. ovoga zakona.' St. 2: 'Osnovna plaća policijskoga službenika obračunava se i iskazuje mjesečno za puno
  radno vrijeme …'.
* čl. 6 st. 3: 'Osnovna plaća policijskoga službenika ne može biti manja od 70% prosječne netoplaće isplaćene u Federaciji Bosne i
  Hercegovine …, prema posljednjem objavljenom statističkom podatku.'
* čl. 6 st. 4: 'Ako množenjem utvrđene osnovice i boda za obračun plaće s pripadajućim koeficijentom platnog razreda osnovna plaća
  iznosi manje od 70% prosječne plaće iz stava (3) ovoga člana, policijskom službeniku isplatit će se plaća u iznosu iz stava (3)
  ovoga člana.'

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 33 st. 1: 'Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća za
  ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom nivou.'
* čl. 6 st. 1, 3, 4: the federal basic salary, base times coefficient plus seniority, with the same floor of 70 %. čl. 7 st. 2: the
  'plaća' holds the basic salary, the supplement of čl. 10 and pay for overtime, night work, …

Modelling choices.
* Situation: a full-time cantonal police officer (part time is SBK čl. 6 st. 5) and the same or a similar federal post, in one month.
  The ten cantonal ranks have the same coefficients in both laws (SBK čl. 9, FBiH čl. 9; 2,70 to 6,95), so the federal counterpart is
  in the situation type.
* Conduct: the monthly basic salary the canton sets and pays, in whole fening.
* The SBK product has a third factor, the point ('bod', čl. 8 st. 2), which the twins' laws lack. The law gives no unit for it; it is
  counted here in hundredths. It matters only for st. 4 (`conflict_paid`): the floor of st. 3 does not depend on the product.
* 'Plaća' in čl. 33 st. 1 is read as widely as čl. 7 st. 2 allows: the federal basic salary **and** everything paid on top of it
  (`fedExtras`). This raises the cap most. `conflict` holds on it, with extras in the witness; on the narrow reading (basic salary
  against basic salary) the cap is lower (`conflict_narrow`).
* Rounding: products are rounded up; the floor and the cap are the least and greatest whole fening they admit.
* The cap is on the 'osnovna plaća', the word čl. 6 st. 3 uses for the amount that may not be lower, not on the coefficients alone.
* The cap is a stated limit of its own, so the result does not rest on what 'usklađen' in čl. 31 st. 1 means.
* SBK čl. 4 tač. c (payment only up to the funds planned in the budget) is not an exception to the floor: čl. 3 st. 1 orders the funds
  to be secured in the budget.
* Two legal orders; neither law says which limit gives way (`unsettled_of_order_ne`).
* Not decided here: whether the federal salary of a rank is in fact below 7/9 of the average in a given year.
-/

namespace BihLaw.Findings.Bih1490

open BihLaw BihLaw.Patterns

/-- One month's pay data for a full-time SBK police officer and the same or a similar federal post (amounts in fening). -/
structure Month where
  /-- 'prosječna neto plaća isplaćena u Federaciji', the latest published figure -/
  average : Nat
  /-- the coefficient of the rank, in hundredths (2,70 is 270): the same in both laws -/
  coefficient : Nat
  /-- the federal base (FBiH čl. 8) -/
  fedBase : Nat
  /-- the federal increase for years of service, part of the basic salary (FBiH čl. 6 st. 1) -/
  fedSeniority : Nat
  /-- what the federal salary holds beyond the basic one: supplement, overtime, … (FBiH čl. 7 st. 2) -/
  fedExtras : Nat
  /-- the cantonal base (SBK čl. 8 st. 1) -/
  sbkBase : Nat
  /-- the cantonal point, 'bod za obračun plaće' (SBK čl. 8 st. 2), in hundredths -/
  sbkPoint : Nat
  /-- the cantonal increase for years of service, part of the basic salary (SBK čl. 6 st. 1) -/
  sbkSeniority : Nat
  deriving Repr

/-- 70 % of the average net salary: the least whole fening not below it. -/
def seventyPercent (m : Month) : Nat := (70 * m.average + 99) / 100

/-- Base times coefficient plus the increase for years of service (FBiH čl. 6 st. 1). -/
def computed (base coefficient seniority : Nat) : Nat := (base * coefficient + 99) / 100 + seniority

/-- The cantonal basic salary as computed: base times point times coefficient, plus the increase for years of service (SBK čl. 6
st. 1). -/
def sbkComputed (m : Month) : Nat := (m.sbkBase * m.sbkPoint * m.coefficient + 9999) / 10000 + m.sbkSeniority

/-- The federal basic salary: as computed, and at least 70 % of the average (FBiH čl. 6 st. 1, 3, 4). -/
def fedBasic (m : Month) : Nat := max (computed m.fedBase m.coefficient m.fedSeniority) (seventyPercent m)

/-- The whole federal salary (FBiH čl. 7 st. 2). -/
def fedPay (m : Month) : Nat := fedBasic m + m.fedExtras

/-- The cap: the greatest whole fening not above 90 % of `pay`. -/
def ninetyPercent (pay : Nat) : Nat := 90 * pay / 100

def sbkSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article }

/-- SBK čl. 6 st. 3 (quoted above): 'ne može biti manja od 70% prosječne netoplaće'.

Conditions: a police officer of the canton, full time (the situation type). -/
def cantonalFloor : Norm Month (Qty .fening) :=
  { source := sbkSource "čl. 6 st. 3"
    enacted := 20111025
    scope := fun _ => True
    deontic := atLeast fun m => ⟨seventyPercent m⟩ }

/-- SBK čl. 6 st. 4 (quoted above): the amount of st. 3 is paid.

Condition encoded: the basic salary as computed under st. 1 is below 70 % of the average. St. 4 names only the product of base,
point and coefficient; an officer without a full year of service, as in the witness, has no increase, so both ways of counting agree
there. -/
def cantonalFloorPaid : Norm Month (Qty .fening) :=
  { source := sbkSource "čl. 6 st. 4"
    enacted := 20111025
    scope := fun m => sbkComputed m < seventyPercent m
    deontic := exactly fun m => ⟨seventyPercent m⟩ }

/-- FBiH čl. 33 st. 1 (quoted above), 'plaća' read as the whole federal salary.

Conditions: the same or a similar post in the canton (the situation type). -/
def federalCap : Norm Month (Qty .fening) :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 45/10", article := "čl. 33 st. 1" }
    enacted := 20100730
    scope := fun _ => True
    deontic := atMost fun m => ⟨ninetyPercent (fedPay m)⟩ }

/-- The same cap with 'plaća' read as the federal basic salary only. -/
def federalCapNarrow : Norm Month (Qty .fening) :=
  { federalCap with deontic := atMost fun m => ⟨ninetyPercent (fedBasic m)⟩ }

/-- Average 1.000 KM; a policajac (2,70) without a full year of service; federal base 250 KM with 35 KM of supplements; cantonal base
225 KM and point 1,00. The federal product is 675 KM, raised to 700; with the supplements 735 KM. -/
def witness : Month :=
  { average := 100000, coefficient := 270, fedBase := 25000, fedSeniority := 0, fedExtras := 3500, sbkBase := 22500,
    sbkPoint := 100, sbkSeniority := 0 }

/-- In the witness month the cantonal law forbids a basic salary below 700 KM and the federal law one above 661,50 KM (90 % of the
whole federal salary of 735 KM). No amount honours both, and no rule of either legal order makes one limit give way. -/
theorem conflict : GenuineConflict cantonalFloor federalCap :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    clash_atLeast_atMost (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same month under st. 4: base times point times coefficient is 607,50 KM, so 700 KM must be paid, above the cap of 661,50 KM. -/
theorem conflict_paid : GenuineConflict cantonalFloorPaid federalCap := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl
      (show sbkComputed witness < seventyPercent witness by decide),
    Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have a : c = ⟨seventyPercent witness⟩ := h₁
  subst a
  exact absurd h₂ (by decide)

/-- On the narrow reading the cap is 630 KM: the conflict does not depend on which reading is taken. -/
theorem conflict_narrow : GenuineConflict cantonalFloor federalCapNarrow :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    clash_atLeast_atMost (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Exactly when they collide: when the cap lies below the floor. -/
theorem collide_iff (m : Month) :
    Collide cantonalFloor federalCap m ↔ ninetyPercent (fedPay m) < seventyPercent m := by
  constructor
  · intro ⟨_, _, h⟩
    apply Nat.lt_of_not_le
    intro hle
    exact not_clash_atLeast_atMost (lo := fun m => ⟨seventyPercent m⟩) (hi := fun m => ⟨ninetyPercent (fedPay m)⟩) hle h
  · intro h
    exact ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, clash_atLeast_atMost h⟩

/-- Every month in which the whole federal salary is below 7/9 of the average (90 % of it below 70 %) is such a month. -/
theorem collide_below_seven_ninths (m : Month) (h : 9 * fedPay m < 7 * m.average) :
    Collide cantonalFloor federalCap m := by
  rw [collide_iff]
  unfold ninetyPercent seventyPercent
  omega

/-- Control: an inspektor (4,00) in the same month. The federal salary is 1.000 KM without extras, the cap 900 KM: the cantonal
product of 900 KM honours both. -/
theorem no_collision_inspektor :
    ¬ Collide cantonalFloor federalCap { witness with coefficient := 400, fedExtras := 0 } := by
  rw [collide_iff]
  decide

/-- Control: in the witness month federal extras of 80 KM (above 1/9 of the basic salary) would lift the cap to the floor. -/
theorem no_collision_high_extras : ¬ Collide cantonalFloor federalCap { witness with fedExtras := 8000 } := by
  rw [collide_iff]
  decide

end BihLaw.Findings.Bih1490
