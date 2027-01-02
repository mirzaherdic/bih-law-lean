import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3281: basic salary of a low-ranked Kanton Sarajevo police officer: never below 70 % of the average net salary (KU čl. 26 st. 3–4) vs never above 90 % of the federal salary for such a post (FBiH čl. 33 st. 1)

Formalized in MH-2268. The twin of BIH-2412 (Unsko-sanski kanton).

Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26; "KU"):
* čl. 26 st. 1–2: the basic salary is the base of čl. 24 times the coefficient of čl. 29, 'mjesečno za puno radno vrijeme'. St. 5: part-time
  work is paid in proportion.
* čl. 26 st. 3: 'Osnovna plata ne može biti manja od 70% od prosječne neto plate isplaćene u Federaciji Bosne i Hercegovine …, prema
  posljednjem objavljenom mjesečnom statističkom podatku.'
* čl. 26 st. 4: 'U slučaju da množenjem utvrđene osnovice i pripadajućeg koeficijenta osnovna plata iznosi manje od 70% od prosječne plate,
  policijskom službeniku će se isplatiti plata u navedenom postotku.'
* čl. 1, 2: the Government of the canton concludes it as employer; it binds the Government, the Ministry and the police administration.
* čl. 29: the coefficients of the ten ranks, from 6,95 to 2,70 (policajac).
* čl. 81: in force from the day it was signed (25. 3. 2026), applied 'u vremenskom periodu od 01.01.2026. godine do 31.12.2027. godine'.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 33 st. 1: 'Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća za
  ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom nivou.'
* čl. 6 st. 3–4: the same floor of 70 % for the federal basic salary. čl. 7 st. 2: what else the 'plaća' holds. čl. 9: the coefficients.
* čl. 31 st. 1: the cantonal rule is to be 'usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona'.

**Whether an agreement falls under čl. 33 st. 1** (open term `capReachesAgreement`, the one of BIH-2412).
* For it: the cap is worded for the 'osnovna plaća … u kantonu', whatever sets it; the sentence asks for the union's consent; an agreement must
  accord 'sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1). In this canton there is one more sign: the agreement itself sets the
  coefficients (čl. 29), with the union, which is the very task čl. 33 st. 1 gives the canton's 'propis'.
* Against it: the cap hangs on 's tim da' after 'Kanton će svojim propisom … propisati koeficijente', and an agreement the Government signs as
  employer may be no 'propis' of the canton. The canton's own law leaves the coefficients to a bylaw of the Government (Zakon o policijskim
  službenicima 25/06 čl. 85 st. 4, 95, kept by čl. 133 st. 2 of the law of 2018).
The first is the better reading, but the text does not decide. So `conflict` takes it as a hypothesis; `no_collision_if_not_reached` proves the
other side.

Modelling choices.
* Situation: a full-time police officer of the canton and the same or a similar federal post, in one month. KU čl. 29 and FBiH čl. 9 give the ten
  ranks they share the same coefficients.
* Conduct: the monthly basic salary the canton sets and pays, in whole fening.
* 'Plaća' in čl. 33 st. 1 is read as the whole federal salary of čl. 7 st. 2, which raises the cap most; on the narrow reading, the basic salary
  only, the cap is lower (`conflict_narrow`).
* The cap has no words that except a salary raised to the floor, though čl. 31 st. 1 with čl. 6 asks the canton for the same floor.
  `no_collision_if_floor_excepted` shows what such an exception would do; the twin BIH-1270 was certified without it.
* Two legal orders, and neither text says which limit gives way. The agreement's clause for the most favourable right (čl. 3 st. 3) stands in the
  lower act and cannot displace what a federal law asks of the canton; the canton's police law (2018, čl. 93) lets agreements apply and names
  no such right. Neither is encoded as `yields` or `overrides`.
* Not decided here: whether a federal salary is so low in a given month. In January to October 2026 it was not (in the finding).
-/

namespace BihLaw.Findings.Bih3281

open BihLaw BihLaw.Patterns

/-- One month's pay data of a full-time Kanton Sarajevo police officer and the same or a similar federal post (amounts in fening). -/
structure Month where
  /-- the month, `YYYYMM` -/
  month : Nat
  /-- 'prosječna neto plata isplaćena u Federaciji', the latest published monthly figure -/
  average : Nat
  /-- the coefficient of the rank, in hundredths: the same in both orders (KU čl. 29, FBiH čl. 9) -/
  coefficient : Nat
  /-- the federal base (FBiH čl. 8) -/
  fedBase : Nat
  /-- what the federal salary holds beyond the basic amount: seniority, supplement, overtime (FBiH čl. 7 st. 2, 3) -/
  fedExtras : Nat
  /-- the cantonal base (KU čl. 24) -/
  ksBase : Nat
  deriving Repr

/-- 70 % of the average net salary: the least whole fening not below it. -/
def seventyPercent (m : Month) : Nat := (70 * m.average + 99) / 100

/-- The federal basic salary: base times coefficient, and at least 70 % of the average (FBiH čl. 6 st. 1, 3, 4). -/
def fedBasic (m : Month) : Nat := max ((m.fedBase * m.coefficient + 99) / 100) (seventyPercent m)

/-- The whole federal salary (FBiH čl. 7 st. 2). -/
def fedPay (m : Month) : Nat := fedBasic m + m.fedExtras

/-- The cap: the greatest whole fening not above 90 % of `pay`. -/
def ninetyPercent (pay : Nat) : Nat := 90 * pay / 100

/-- KU čl. 81: applied from 1. 1. 2026 to 31. 12. 2027. -/
def InForce (m : Month) : Prop := 202601 ≤ m.month ∧ m.month ≤ 202712

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 13/26", article }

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

/-- KU čl. 26 st. 3 (quoted above). Conditions: a police officer of the canton, full time (the situation type); a month in which the agreement
is applied (čl. 81). -/
def agreementFloor : Norm Month (Qty .fening) :=
  { source := kuSource "čl. 26 st. 3"
    enacted := 20260325
    scope := InForce
    deontic := atLeast fun m => ⟨seventyPercent m⟩ }

/-- KU čl. 26 st. 4 (quoted above). Conditions: as for st. 3, and the cantonal base times the coefficient is below 70 % of the average. -/
def agreementFloorPaid : Norm Month (Qty .fening) :=
  { source := kuSource "čl. 26 st. 4"
    enacted := 20260325
    scope := fun m => InForce m ∧ m.ksBase * m.coefficient < 70 * m.average
    deontic := exactly fun m => ⟨seventyPercent m⟩ }

/-- FBiH čl. 33 st. 1 (quoted above), 'plaća' read as the whole federal salary.

Conditions: the same or a similar post in the canton (the situation type); the cap reaches pay set by an agreement (open term). The law has been in
force since 30. 7. 2010, before every month of the agreement. -/
def federalCap : Norm Month (Qty .fening) :=
  { source := fbihSource "čl. 33 st. 1"
    enacted := 20100730
    scope := fun m => capReachesAgreement.Holds m
    deontic := atMost fun m => ⟨ninetyPercent (fedPay m)⟩ }

/-- The same cap with 'plaća' read as the federal basic salary only. -/
def federalCapNarrow : Norm Month (Qty .fening) :=
  { federalCap with deontic := atMost fun m => ⟨ninetyPercent (fedBasic m)⟩ }

/-- A reading the text has no words for: the cap leaves room for the floor of FBiH čl. 6 st. 3, with which čl. 31 st. 1 aligns the canton. -/
def federalCapSparingFloor : Norm Month (Qty .fening) :=
  { federalCap with deontic := atMost fun m => ⟨max (ninetyPercent (fedPay m)) (seventyPercent m)⟩ }

/-- January 2027, average 1.000 KM; a policajac (2,70); federal base 250 KM with 35 KM of supplements; cantonal base 225 KM. The federal product is
675 KM, raised to 700; with the supplements 735 KM. Invented figures. -/
def witness : Month :=
  { month := 202701, average := 100000, coefficient := 270, fedBase := 25000, fedExtras := 3500, ksBase := 22500 }

theorem witness_inForce : InForce witness := by unfold InForce; decide

/-- In the witness month the agreement forbids a basic salary below 700 KM; the federal law, **if** its cap reaches pay set by an agreement, forbids one
above 661,50 KM (90 % of 735 KM). No amount honours both, and no rule of either legal order makes one limit give way. -/
theorem conflict (h : Determined [capReachesAgreement] witness) : GenuineConflict agreementFloor federalCap :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_inForce,
    Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), clash_atLeast_atMost (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same month under st. 4: base times coefficient is 607,50 KM, so 700 KM must be paid. -/
theorem conflict_paid (h : Determined [capReachesAgreement] witness) : GenuineConflict agreementFloorPaid federalCap := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨witness_inForce, show 22500 * 270 < 70 * 100000 by decide⟩,
    Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have a : c = ⟨seventyPercent witness⟩ := h₁
  subst a
  exact absurd h₂ (by decide)

/-- With 'plaća' as the federal basic salary only, the cap is 630 KM: the conflict does not depend on that reading. -/
theorem conflict_narrow (h : Determined [capReachesAgreement] witness) : GenuineConflict agreementFloor federalCapNarrow :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_inForce,
    Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), clash_atLeast_atMost (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Exactly when they collide: the agreement is applied, the cap reaches it and lies below the floor. -/
theorem collide_iff (m : Month) :
    Collide agreementFloor federalCap m ↔
      InForce m ∧ capReachesAgreement.Holds m ∧ ninetyPercent (fedPay m) < seventyPercent m := by
  constructor
  · intro ⟨ha, hb, h⟩
    refine ⟨ha.1, hb.1, Nat.lt_of_not_le fun hle => ?_⟩
    exact not_clash_atLeast_atMost (lo := fun m => ⟨seventyPercent m⟩) (hi := fun m => ⟨ninetyPercent (fedPay m)⟩) hle h
  · intro ⟨hf, ht, h⟩
    exact ⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl ht, clash_atLeast_atMost h⟩

/-- Every month of the agreement in which the whole federal salary is below 7/9 of the average is such a month. -/
theorem collide_below_seven_ninths (m : Month) (hf : InForce m) (ht : capReachesAgreement.Holds m)
    (h : 9 * fedPay m < 7 * m.average) : Collide agreementFloor federalCap m := by
  rw [collide_iff]
  refine ⟨hf, ht, ?_⟩
  unfold ninetyPercent seventyPercent
  omega

/-- The other side of the open term: if the cap binds only the canton's regulation on coefficients, nothing collides. -/
theorem no_collision_if_not_reached (m : Month) (h : ¬ capReachesAgreement.Holds m) : ¬ Collide agreementFloor federalCap m :=
  fun hc => h hc.2.1.1

/-- Control: if the cap spared a salary raised to the floor, nothing would collide in any month. -/
theorem no_collision_if_floor_excepted (m : Month) : ¬ Collide agreementFloor federalCapSparingFloor m :=
  fun hc => not_clash_atLeast_atMost (lo := fun m => ⟨seventyPercent m⟩)
    (hi := fun m => ⟨max (ninetyPercent (fedPay m)) (seventyPercent m)⟩) (Nat.le_max_right _ _) hc.2.2

/-- Control: an inspektor (4,00) in the same month. The federal salary is 1.000 KM without extras, the cap 900 KM. -/
theorem no_collision_inspektor :
    ¬ Collide agreementFloor federalCap { witness with coefficient := 400, fedExtras := 0 } := by
  rw [collide_iff]
  exact fun h => absurd h.2.2 (by decide)

/-- Control: the highest figures of 2026 to October for a policajac without supplements (federal base 540 KM, average 1.757 KM): the cap of
1.312,20 KM lies above the floor of 1.229,90 KM, whatever the cantonal base. -/
theorem no_collision_2026 (m : Month) (ha : m.average = 175700) (hc : m.coefficient = 270) (hb : m.fedBase = 54000) :
    ¬ Collide agreementFloor federalCap m := by
  rw [collide_iff]
  intro ⟨_, _, h⟩
  unfold ninetyPercent fedPay fedBasic seventyPercent at h
  rw [ha, hc, hb] at h
  omega

end BihLaw.Findings.Bih3281
