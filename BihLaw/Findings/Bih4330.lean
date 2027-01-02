import BihLaw.Defeasible

/-!
# BIH-4330: maintenance payment for a newborn in foster care while the carer uses the cash aid, Zeničko-dobojski kanton

* FBiH, Zakon o hraniteljstvu (ZH; 19/17), čl. 34 st. 3: 'Iznos mjesečne naknade za izdržavanje hranjenika za tradicionalno hraniteljstvo iznosi najmanje 30% a za specijalizovano najmanje 50%
  od osnovice iz stava (2) ovog člana' (the average net pay in the Federation in the previous year). St. 5: it 'obračunava se prvim danom smještaja i prestaje sa posljednjim danom smještaja
  hranjenika'. Čl. 35 st. 2, 3: the canton bears and pays it where the decision on the placement says so.
* Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti … (ZDK; 4/25), čl. 106 st. 4: in the circumstances of čl. 101 (the mother died, left the child or is prevented 'iz opravdanih razloga') the
  cash aid may go to the 'nezaposleni hranitelj'. St. 5: 'Korištenje prava hranitelja na novčanu pomoć iz stava (1) ovog člana isključuje pravo na naknadu za izdržavanje hranjenika za period
  korištenja prava na novčanu pomoć.'

**Readings taken.**

* The cash aid is the carer's (ZDK čl. 106 st. 4), the maintenance payment is for the child's costs (ZH čl. 2 g, 34 st. 1). So the aid is not that payment under another name. If its sum counted,
  both could be kept whenever it reaches the minimum (`no_collision_if_aid_counts`).
* A carer who chooses the aid does not give up the payment: ZH knows no such waiver. If it did, nothing would collide (`no_collision_if_choice_waives`).

ZDK čl. 47 st. 2 itself gives the payment 'u skladu sa Zakonom o hraniteljstvu'; čl. 106 st. 5 is the special rule beside it within the canton's law, and binds no federal norm.

**Priority.** Two legal orders; neither norm gives way to the other.
-/

namespace BihLaw.Findings.Bih4330

open BihLaw

/-- A full month in which a newborn is placed with a foster carer. Amounts in fening. -/
structure Month where
  /-- the decision on the placement has the canton bear the whole payment (ZH čl. 35 st. 2) -/
  cantonBears : Bool
  /-- specialised foster care, else traditional -/
  specialised : Bool
  /-- average net pay in the Federation in the previous year -/
  averagePay : Nat
  carerEmployed : Bool
  motherDead : Bool
  motherLeft : Bool
  /-- the mother is prevented from caring for the child, for a reason the body accepted -/
  motherPrevented : Bool
  /-- the carer uses the cash aid in this month -/
  aidUsed : Bool
  /-- amount of that aid -/
  aid : Nat

def fosterLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 19/17", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)", article }

/-- The least share of the average pay, in percent (ZH čl. 34 st. 3). -/
def percent (m : Month) : Nat := if m.specialised then 50 else 30

/-- ZH čl. 34 st. 3, 5 with čl. 35 st. 2, 3: for every month of the placement the canton pays at least the minimum. The conduct is the maintenance payment for the month. -/
def maintenance : Norm Month Nat :=
  { source := fosterLaw "čl. 34 st. 3, 5", scope := fun m => m.cantonBears = true
    deontic := .duty fun m pay => percent m * m.averagePay ≤ 100 * pay }

/-- ZDK čl. 106 st. 4, 5: while an unemployed carer uses the aid, which the circumstances of čl. 101 open to them, there is no maintenance payment. -/
def exclusion : Norm Month Nat :=
  { source := cantonal "čl. 106 st. 4, 5"
    scope := fun m => m.carerEmployed = false ∧ (m.motherDead = true ∨ m.motherLeft = true ∨ m.motherPrevented = true) ∧ m.aidUsed = true
    deontic := .duty fun _ pay => pay = 0 }

/-- A newborn left by the mother, in traditional foster care with an unemployed carer who has the cash aid of 1.000 KM; the canton bears the costs. The average pay (1.400 KM) is an example: any
pay above zero does (`collide_of_positive_pay`). -/
def newborn : Month :=
  { cantonBears := true, specialised := false, averagePay := 140000, carerEmployed := false, motherDead := false, motherLeft := true, motherPrevented := false
    aidUsed := true, aid := 100000 }

/-- The federal law has the canton pay at least 420 KM for the child in this month; the cantonal law excludes the payment. -/
theorem conflict : GenuineConflict maintenance exclusion :=
  ⟨newborn,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inl rfl), rfl⟩,
      fun pay h => by
        obtain ⟨h1, h2⟩ := h
        have h2 : pay = 0 := h2
        subst h2
        exact absurd h1 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The collision does not depend on the figure of the average pay. -/
theorem collide_of_positive_pay (m : Month) (hc : m.cantonBears = true) (hx : exclusion.scope m) (hp : 0 < m.averagePay) : Collide maintenance exclusion m :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hx,
    fun pay h => by
      obtain ⟨h1, h2⟩ := h
      have h2 : pay = 0 := h2
      have h1 : percent m * m.averagePay ≤ 100 * pay := h1
      have h3 : 0 < percent m := by unfold percent; split <;> decide
      have h4 := Nat.mul_pos h3 hp
      omega⟩

/-! ## Controls -/

/-- If the aid counted toward the payment for the child, both laws could be kept wherever it reaches the minimum. -/
theorem no_collision_if_aid_counts (m : Month) (h : percent m * m.averagePay ≤ 100 * m.aid) :
    ¬ Collide { maintenance with deontic := .duty fun m pay => percent m * m.averagePay ≤ 100 * (pay + m.aid) } exclusion m :=
  fun hc => hc.2.2 0 ⟨by show percent m * m.averagePay ≤ 100 * (0 + m.aid); rw [Nat.zero_add]; exact h, rfl⟩

/-- If a carer who takes the aid gave up the maintenance payment, nothing would collide. -/
theorem no_collision_if_choice_waives (m : Month) :
    ¬ Collide { maintenance with exceptions := [{ source := fosterLaw "čl. 34", holds := fun m => m.aidUsed = true }] } exclusion m :=
  fun hc => hc.1.2 _ (List.mem_singleton.2 rfl) hc.2.1.1.2.2

/-- A carer who does not use the aid: nothing collides. -/
theorem no_collision_without_aid (m : Month) (h : m.aidUsed = false) : ¬ Collide maintenance exclusion m :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2)

end BihLaw.Findings.Bih4330
