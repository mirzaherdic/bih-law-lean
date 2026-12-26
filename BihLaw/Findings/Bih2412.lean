import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2412: basic salary of a low-ranked police officer of Unsko-sanski kanton: never below 70 % of the average net salary (KU čl. 27 st. 3–4) vs never above 90 % of the federal salary for such a post (FBiH čl. 33 st. 1)

Formalized in MH-1826. The twin of BIH-1270, with the floor in a collective agreement and not in a law.

Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije … i Sindikata policijskih službenika … (Službeni glasnik Unsko-sanskog
kantona 13/24; "KU"):
* čl. 27 st. 1–2: the basic salary is base times coefficient, 'mjesečno za puno radno vrijeme'. St. 5: part-time work is paid in proportion.
* čl. 27 st. 3: 'Osnovna plaća ne može biti manja od 70% od prosječne neto plaće isplaćene u Federaciji Bosne i Hercegovine …, prema
  posljednjem objavljenom statističkom podatku.'
* čl. 27 st. 4: 'U slučaju da množenjem utvrđene osnovice i pripadajućeg koeficijenta osnovna plaća iznosi manje od 70% od prosječne plaće,
  policijskom službeniku će se isplatiti plaća u navedenom postotku.'
* čl. 1, 2: the Government of the canton concludes it as employer and is bound by it.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 33 st. 1: 'Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća za
  ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom nivou.'
* čl. 6 st. 3–4: the same floor of 70 % for the federal basic salary. čl. 7 st. 2: what else the 'plaća' holds.

**Whether an agreement falls under čl. 33 st. 1** (open term `capReachesAgreement`).
* For it: the cap is worded for the 'osnovna plaća … u kantonu', whatever sets it; the same sentence asks for the union's consent, so it knows
  pay settled with the unions; an agreement must accord 'sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1); and a canton could
  otherwise promise as employer what it may not prescribe.
* Against it: the cap hangs on 's tim da' after 'Kanton će svojim propisom … propisati koeficijente'. Read as a limit on that regulation alone, it
  is kept by the canton's decision on coefficients (13/24), and an agreement the Government signs as employer is not the canton's 'propis'.
The first is the better reading, but the text does not decide, and the same question is open in BIH-1542. So `conflict` takes it as a hypothesis;
`no_collision_if_not_reached` proves the other side.

Modelling choices.
* Situation: a full-time cantonal police officer and the same or a similar federal post, in one month. The canton's decision (13/24) and FBiH čl. 9 list
  the canton's ten ranks with the same coefficients.
* Conduct: the monthly basic salary the canton sets and pays, in whole fening.
* 'Plaća' in čl. 33 st. 1 is read as the whole federal salary of čl. 7 st. 2, which raises the cap most; on the narrow reading, the basic salary
  only, the cap is lower (`conflict_narrow`).
* Two legal orders, and neither text says which limit gives way. The clause for the most favourable right in the canton's Zakon o policijskim službenicima
  (čl. 97 st. 2) names that law, an agreement and the Zakon o radu, not the federal pay law, and a clause of a cantonal law could not displace what a
  federal law asks of the canton. The agreement's own clause (čl. 3 st. 3) stands lower still. Neither is encoded as `yields`.
* Not decided here: whether a federal salary is so low in a given year. In 2024 to October 2026 it was not (MH-1836, in the finding).
-/

namespace BihLaw.Findings.Bih2412

open BihLaw BihLaw.Patterns

/-- One month's pay data of a full-time USK police officer and the same or a similar federal post (amounts in fening). -/
structure Month where
  /-- 'prosječna neto plaća isplaćena u Federaciji', the latest published figure -/
  average : Nat
  /-- the coefficient of the rank, in hundredths: the same in both orders -/
  coefficient : Nat
  /-- the federal base (FBiH čl. 8) -/
  fedBase : Nat
  /-- what the federal salary holds beyond the basic amount: seniority, supplement, overtime (FBiH čl. 7 st. 2, 3) -/
  fedExtras : Nat
  /-- the cantonal base (KU čl. 25) -/
  uskBase : Nat
  deriving Repr

/-- 70 % of the average net salary: the least whole fening not below it. -/
def seventyPercent (m : Month) : Nat := (70 * m.average + 99) / 100

/-- The federal basic salary: base times coefficient, and at least 70 % of the average (FBiH čl. 6 st. 1, 3, 4). -/
def fedBasic (m : Month) : Nat := max ((m.fedBase * m.coefficient + 99) / 100) (seventyPercent m)

/-- The whole federal salary (FBiH čl. 7 st. 2). -/
def fedPay (m : Month) : Nat := fedBasic m + m.fedExtras

/-- The cap: the greatest whole fening not above 90 % of `pay`. -/
def ninetyPercent (pay : Nat) : Nat := 90 * pay / 100

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24", article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- FBiH čl. 33 st. 1. Held to be met when the cap also binds a basic salary that a collective agreement of the canton's Government orders paid. -/
def capReachesAgreement : OpenTerm Month :=
  { term := "Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća"
    source := fbihSource "čl. 33 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether the cap limits every basic salary in the canton or only the canton's own regulation, nor whether a collective \
agreement the cantonal Government concludes as employer is such a regulation" }

/-- KU čl. 27 st. 3 (quoted above). Conditions: a police officer of the canton, full time (the situation type). -/
def agreementFloor : Norm Month (Qty .fening) :=
  { source := kuSource "čl. 27 st. 3"
    enacted := 20240402
    scope := fun _ => True
    deontic := atLeast fun m => ⟨seventyPercent m⟩ }

/-- KU čl. 27 st. 4 (quoted above). Condition encoded: the cantonal base times the coefficient is below 70 % of the average. -/
def agreementFloorPaid : Norm Month (Qty .fening) :=
  { source := kuSource "čl. 27 st. 4"
    enacted := 20240402
    scope := fun m => m.uskBase * m.coefficient < 70 * m.average
    deontic := exactly fun m => ⟨seventyPercent m⟩ }

/-- FBiH čl. 33 st. 1 (quoted above), 'plaća' read as the whole federal salary.

Conditions: the same or a similar post in the canton (the situation type); the cap reaches pay set by an agreement (open term). -/
def federalCap : Norm Month (Qty .fening) :=
  { source := fbihSource "čl. 33 st. 1"
    enacted := 20100730
    scope := fun m => capReachesAgreement.Holds m
    deontic := atMost fun m => ⟨ninetyPercent (fedPay m)⟩ }

/-- The same cap with 'plaća' read as the federal basic salary only. -/
def federalCapNarrow : Norm Month (Qty .fening) :=
  { federalCap with deontic := atMost fun m => ⟨ninetyPercent (fedBasic m)⟩ }

/-- Average 1.000 KM; a policajac (2,70); federal base 250 KM with 35 KM of supplements; cantonal base 225 KM. The federal product is 675 KM,
raised to 700; with the supplements 735 KM. -/
def witness : Month :=
  { average := 100000, coefficient := 270, fedBase := 25000, fedExtras := 3500, uskBase := 22500 }

/-- In the witness month the agreement forbids a basic salary below 700 KM; the federal law, **if** its cap reaches pay set by an agreement, forbids one
above 661,50 KM (90 % of 735 KM). No amount honours both, and no rule of either legal order makes one limit give way. -/
theorem conflict (h : Determined [capReachesAgreement] witness) : GenuineConflict agreementFloor federalCap :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), clash_atLeast_atMost (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same month under st. 4: base times coefficient is 607,50 KM, so 700 KM must be paid. -/
theorem conflict_paid (h : Determined [capReachesAgreement] witness) : GenuineConflict agreementFloorPaid federalCap := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show 22500 * 270 < 70 * 100000 by decide),
    Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have a : c = ⟨seventyPercent witness⟩ := h₁
  subst a
  exact absurd h₂ (by decide)

/-- With 'plaća' as the federal basic salary only, the cap is 630 KM: the conflict does not depend on that reading. -/
theorem conflict_narrow (h : Determined [capReachesAgreement] witness) : GenuineConflict agreementFloor federalCapNarrow :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), clash_atLeast_atMost (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Exactly when they collide: the cap reaches the agreement and lies below the floor. -/
theorem collide_iff (m : Month) :
    Collide agreementFloor federalCap m ↔ capReachesAgreement.Holds m ∧ ninetyPercent (fedPay m) < seventyPercent m := by
  constructor
  · intro ⟨_, hb, h⟩
    refine ⟨hb.1, Nat.lt_of_not_le fun hle => ?_⟩
    exact not_clash_atLeast_atMost (lo := fun m => ⟨seventyPercent m⟩) (hi := fun m => ⟨ninetyPercent (fedPay m)⟩) hle h
  · intro ⟨ht, h⟩
    exact ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ht, clash_atLeast_atMost h⟩

/-- Every month in which the whole federal salary is below 7/9 of the average is such a month. -/
theorem collide_below_seven_ninths (m : Month) (ht : capReachesAgreement.Holds m) (h : 9 * fedPay m < 7 * m.average) :
    Collide agreementFloor federalCap m := by
  rw [collide_iff]
  refine ⟨ht, ?_⟩
  unfold ninetyPercent seventyPercent
  omega

/-- The other side of the open term: if the cap binds only the canton's regulation on coefficients, nothing collides. -/
theorem no_collision_if_not_reached (m : Month) (h : ¬ capReachesAgreement.Holds m) : ¬ Collide agreementFloor federalCap m :=
  fun hc => h hc.2.1.1

/-- Control: an inspektor (4,00) in the same month. The federal salary is 1.000 KM without extras, the cap 900 KM. -/
theorem no_collision_inspektor :
    ¬ Collide agreementFloor federalCap { witness with coefficient := 400, fedExtras := 0 } := by
  rw [collide_iff]
  exact fun h => absurd h.2 (by decide)

end BihLaw.Findings.Bih2412
