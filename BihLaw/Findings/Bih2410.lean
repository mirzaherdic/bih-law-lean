import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2410: basic salary of a low-ranked Posavski police officer: 70 % of the average salary where the product is lower (ZP čl. 93 st. 4) vs never above 90 % of the federal salary for such a post (FBiH čl. 33 st. 1)

Formalized in MH-1819, with the shared doubts decided as for its twins BIH-1270, BIH-1311, BIH-1433 and BIH-1490.

Zakon o policijskim službenicima Županije Posavske (Narodne novine Županije Posavske 17/25; "ZP"):
* čl. 93 st. 4: 'U slučaju da množenjem utvrđene osnovice za obračun plaće i pripadajućeg koeficijenta čina temeljna plaća iznosi manje
  od 70% prosječne plaće u Federaciji prema posljednjim objavljenim statističkim podacima, policijskom službeniku će se isplatiti plaća
  u navedenom postotku.'
* čl. 93 st. 3: 'Najniža plaća policijskom službeniku u činu policajca utvrđuje se u visini od najmanje 70% prosječne neto-plaće
  isplaćene po uposlenom …'. It speaks of the 'najniža plaća', not of the basic salary, so the conflict is **not** rested on it.
* čl. 94 tač. a: 'temeljna plaća: određuje se tako što se osnovica za obračun plaće … pomnoži sa koeficijentom čina …'. Tač. b: 'temeljna
  plaća se uvećava za 0,5% za svaku započetu godinu staža osiguranja …, s tim da ukupno uvećanje ne može biti veće od 20%'.
* čl. 95 st. 3–4 (supplement of 30 % or 40 % on certain posts) and 96 st. 1 (night, holiday, weekend and overtime work): what else the
  salary may hold.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 33 st. 1: 'Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća za
  ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom nivou.'
* čl. 6 st. 1, 3, 4: the federal basic salary, base times coefficient plus seniority, with the same floor of 70 %. čl. 7 st. 2: the
  'plaća' holds the basic salary, the supplement of čl. 10 and pay for overtime, night work, …

Modelling choices.
* Situation: a full-time ZP police officer and the same or a similar federal post, in one month. The two laws have the same ten ranks;
  the coefficients are kept apart, since the ZP Government sets its own (čl. 93 st. 5).
* Conduct of `conflict`: the 'temeljna plaća' the canton pays, in whole fening. The seniority of čl. 94 tač. b is outside it. The federal
  'osnovna plaća' includes seniority (FBiH čl. 6 st. 1), so capping the 'temeljna plaća' alone asks the canton for less than čl. 33 does.
* 'Plaća' in FBiH čl. 33 st. 1 is read as widely as čl. 7 st. 2 allows, the whole federal salary, which raises the cap most; on the
  narrow reading the cap is lower (`conflict_narrow`).
* **'Plaća u navedenom postotku' in st. 4.** Read as the basic salary raised to the 70 %: the sentence compares the 'temeljna plaća' with
  the floor and says what is paid instead. On the other reading, the whole pay must reach the 70 %, what the law adds to the
  basic salary counts too (`cantonalWholePay`). The conflict stays for an officer who has only the increase for years of service
  (`conflict_whole_pay`), and goes for one with the supplement of čl. 95 (`no_collision_whole_pay_supplement`).
* 'Prosječna plaća' in st. 4 is read as the average **net** salary of st. 3. A gross average is higher and only raises the floor.
* Rounding: products are rounded up; the floor and the cap are the least and greatest whole fening they admit.
* The canton cannot escape st. 4 by a higher base or coefficient: then the product itself is above the cap (`no_product_helps`).
* Two legal orders; neither law says which limit gives way (`unsettled_of_order_ne`).
* Not decided here: whether a federal salary is so low in a given year. In 2024 to 2026 it was not (MH-1836, in the finding).
-/

namespace BihLaw.Findings.Bih2410

open BihLaw BihLaw.Patterns

/-- One month's pay data of a full-time ZP police officer and the same or a similar federal post (amounts in fening). -/
structure Month where
  /-- 'prosječna plaća u Federaciji', the latest published figure (net) -/
  average : Nat
  /-- the federal base (FBiH čl. 8) -/
  fedBase : Nat
  /-- the federal coefficient of the rank, in hundredths (FBiH čl. 9) -/
  fedCoefficient : Nat
  /-- the federal increase for years of service, part of the basic salary (FBiH čl. 6 st. 1) -/
  fedSeniority : Nat
  /-- what the federal salary holds beyond the basic one (FBiH čl. 7 st. 2) -/
  fedExtras : Nat
  /-- 'osnovica za obračun plaće' (ZP čl. 93 st. 1) -/
  zpBase : Nat
  /-- 'koeficijent čina' in hundredths (ZP čl. 93 st. 2, 5) -/
  zpCoefficient : Nat
  /-- what ZP čl. 94 tač. b, 95 and 96 add for this officer, in thousandths of the basic salary -/
  zpAdditions : Nat
  deriving Repr

/-- Base times coefficient (in hundredths), rounded up to a whole fening. -/
def product (base coefficient : Nat) : Nat := (base * coefficient + 99) / 100

/-- 70 % of the average salary: the least whole fening not below it. -/
def seventyPercent (m : Month) : Nat := (70 * m.average + 99) / 100

/-- The 'temeljna plaća' as computed (ZP čl. 94 tač. a). -/
def zpProduct (m : Month) : Nat := product m.zpBase m.zpCoefficient

/-- The federal basic salary: as computed, and at least 70 % of the average (FBiH čl. 6 st. 1, 3, 4). -/
def fedBasic (m : Month) : Nat := max (product m.fedBase m.fedCoefficient + m.fedSeniority) (seventyPercent m)

/-- The whole federal salary (FBiH čl. 7 st. 2). -/
def fedPay (m : Month) : Nat := fedBasic m + m.fedExtras

/-- The cap: the greatest whole fening not above 90 % of `pay`. -/
def ninetyPercent (pay : Nat) : Nat := 90 * pay / 100

/-- ZP čl. 93 st. 4 (quoted above): where the product is too low, the 70 % is paid.

Condition encoded: base times coefficient gives a 'temeljna plaća' below 70 % of the average. A police officer of the canton, full time:
the situation type. -/
def cantonalFloorPaid : Norm Month (Qty .fening) :=
  { source := { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o policijskim službenicima Županije Posavske",
                gazette := "Narodne novine Županije Posavske 17/25", article := "čl. 93 st. 4" }
    enacted := 20251228
    scope := fun m => zpProduct m < seventyPercent m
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

/-- Average 1.000 KM; a policajac in the first year of service, without supplements. Federal base 250 KM, coefficient 2,70, 35 KM of
federal supplements: the product of 675 KM is raised to 700, with the supplements 735 KM. Cantonal base 110 KM and coefficient 5,50:
605 KM. The officer's only addition is 0,5 % for the started year. -/
def witness : Month :=
  { average := 100000, fedBase := 25000, fedCoefficient := 270, fedSeniority := 0, fedExtras := 3500, zpBase := 11000,
    zpCoefficient := 550, zpAdditions := 5 }

/-- They collide in every month in which the product is below the floor and the cap is below it too. -/
theorem collide_of_lt (m : Month) (hp : zpProduct m < seventyPercent m) (h : ninetyPercent (fedPay m) < seventyPercent m) :
    Collide cantonalFloorPaid federalCap m := by
  refine ⟨Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h₁, h₂⟩
  have e : c = ⟨seventyPercent m⟩ := h₁
  subst e
  have g : seventyPercent m ≤ ninetyPercent (fedPay m) := h₂
  omega

/-- In the witness month the product (605 KM) is below 70 % of the average, so ZP čl. 93 st. 4 orders 700 KM; the federal law allows the
canton at most 661,50 KM for the post (90 % of 735 KM). No amount honours both, and no rule of either legal order makes one give way. -/
theorem conflict : GenuineConflict cantonalFloorPaid federalCap :=
  ⟨witness, collide_of_lt witness (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- With 'plaća' as the federal basic salary only, the cap is 630 KM: the conflict does not depend on which reading is taken. -/
theorem conflict_narrow : GenuineConflict cantonalFloorPaid federalCapNarrow := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show zpProduct witness < seventyPercent witness by decide),
    Norm.applies_of_no_exceptions rfl trivial, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have e : c = ⟨seventyPercent witness⟩ := h₁
  subst e
  exact absurd h₂ (by decide)

/-- Exactly when they collide: the product and the cap both lie below the floor. -/
theorem collide_iff (m : Month) :
    Collide cantonalFloorPaid federalCap m ↔
      zpProduct m < seventyPercent m ∧ ninetyPercent (fedPay m) < seventyPercent m := by
  constructor
  · intro ⟨ha, _, h⟩
    refine ⟨ha.1, Nat.lt_of_not_le fun hle => h ⟨seventyPercent m⟩ ⟨rfl, hle⟩⟩
  · intro ⟨hp, h⟩
    exact collide_of_lt m hp h

/-- Every month in which the whole federal salary is below 7/9 of the average has its cap below the floor. -/
theorem cap_below_floor (m : Month) (h : 9 * fedPay m < 7 * m.average) :
    ninetyPercent (fedPay m) < seventyPercent m := by
  unfold ninetyPercent seventyPercent
  omega

/-- In such a month no base and coefficient help the canton: the basic salary it owes, the product or the 70 % where the product is
lower, is always above the cap. -/
theorem no_product_helps (m : Month) (h : 9 * fedPay m < 7 * m.average) :
    ninetyPercent (fedPay m) < max (zpProduct m) (seventyPercent m) :=
  Nat.lt_of_lt_of_le (cap_below_floor m h) (Nat.le_max_right _ _)

/-! ## The other reading of 'plaća u navedenom postotku': the whole pay -/

/-- ZP čl. 93 st. 4 with 'plaća' read as the whole pay: the basic salary paid, with what the law adds to it for this officer, reaches
70 % of the average (compared exactly, in thousandths of a fening). -/
def cantonalWholePay : Norm Month (Qty .fening) :=
  { cantonalFloorPaid with deontic := .duty fun m c => 1000 * seventyPercent m ≤ c.val * (1000 + m.zpAdditions) }

/-- The officer of the witness has no supplement: 661,50 KM and 0,5 % of it are 664,81 KM, below 700 KM. The conflict stays. -/
theorem conflict_whole_pay : GenuineConflict cantonalWholePay federalCap := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show zpProduct witness < seventyPercent witness by decide),
    Norm.applies_of_no_exceptions rfl trivial, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have a : 1000 * 70000 ≤ c.val * (1000 + 5) := h₁
  have b : c.val ≤ 66150 := h₂
  omega

/-- Control: on that reading an officer with the supplement of 30 % (čl. 95 st. 3) reaches the floor under the cap. -/
theorem no_collision_whole_pay_supplement : ¬ Collide cantonalWholePay federalCap { witness with zpAdditions := 305 } :=
  fun h => h.2.2 ⟨66150⟩ ⟨show 1000 * 70000 ≤ 66150 * (1000 + 305) by decide, show 66150 ≤ 66150 from Nat.le_refl _⟩

/-! ## Controls on the reading taken -/

/-- An inspektor (federal coefficient 4,00) in the same month: the federal salary is 1.000 KM without extras, the cap 900 KM. -/
theorem no_collision_inspektor :
    ¬ Collide cantonalFloorPaid federalCap { witness with fedCoefficient := 400, fedExtras := 0 } := by
  rw [collide_iff]
  decide

/-- Federal extras of 80 KM in the witness month would lift the cap to the floor. -/
theorem no_collision_high_extras : ¬ Collide cantonalFloorPaid federalCap { witness with fedExtras := 8000 } := by
  rw [collide_iff]
  decide

end BihLaw.Findings.Bih2410
