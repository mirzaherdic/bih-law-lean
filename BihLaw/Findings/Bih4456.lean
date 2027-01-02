import BihLaw.Defeasible

/-!
# BIH-4456: base of the civilian war victims' allowances, West Herzegovina Canton

Formalized in MH-3788.

ZZH: Županija Zapadnohercegovačka, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (16/01 to 8/26). FZ: FBiH Zakon o
zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).

* ZZH čl. 136 st. 1: 'Mjesečna svota osobne invalidnine određuje se od osnovice za obračun invalidnine.' St. 2: 'Osnovicu utvrđuje Vlada Županije na
  prijedlog Ministarstva.'
* FZ čl. 16: 'Osnovica za obračun novčanih primanja iz člana 11. stav (1), tačka a) do e) ovog zakona iznosi 70% od osnovice utvrđene federalnim propisima
  o pravima branilaca i članova njihovih porodica.' Čl. 17: it is adjusted as that base moves.

**No collision.** ZZH says who sets the base, by a decision on a proposal; it says nothing on its height. FZ says how high it is and not by what act a canton
puts it into figures. A decision that sets 70 % of the veterans' base honours both (`compatible`, `not_genuine`). What can collide with FZ čl. 16 is a
decision of the Government that sets another figure. None is in the corpus: the Odluka 8/08 (last amended 3/25) sets the bases of the permanent social
support and of the benefit while waiting for employment, and none for čl. 136.

An inference: 'utvrđuje' carries no words on a free choice, and a power is used within the laws. Read as leave to set any base, st. 2 would allow what
FZ rules out: the control `conflict_if_free_choice`.

**One right, not two.** FZ čl. 11 st. 2: the allowances of st. 1 a to e 'ostvaruju se po ovom zakonu', paid 70 % from the federal and 30 % from the
cantonal budgets. ZZH čl. 135 names the personal and family disability allowance and the care allowance too, and regulates 'prava civilnih žrtava rata'
(čl. 1) without a word on a right beside the federal one; both laws exclude drawing one right twice (ZZH čl. 8 st. 1, FZ čl. 6 st. 1). So ZZH speaks
of the same allowance. An inference: FZ čl. 4 lets a canton widen the rights, and if the allowances of ZZH were further rights of its own, nothing would
collide (`no_collision_if_separate`).

**Priority.** Two legal orders. FZ čl. 56 tells the cantons to align their rules within six months; it is no clause by which one norm yields.
-/

namespace BihLaw.Findings.Bih4456

open BihLaw

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article }

/-- The cantonal Government sets the base of the allowances. -/
structure Case where
  /-- the month the base is for, `YYYYMM` -/
  month : Nat
  /-- the Ministry has proposed it -/
  proposed : Bool
  /-- the base is that of the allowances of FZ čl. 11 st. 1 a to e -/
  federalAllowance : Bool
  /-- base of the federal rules on veterans, in fening -/
  veteransBase : Nat

inductive Body where
  | government
  | other
  deriving DecidableEq, Repr

/-- A base: who sets it, and its height in tenths of a fening. -/
structure Base where
  setBy : Body
  height : Nat

/-- ZZH čl. 136 st. 1, 2: on the Ministry's proposal the Government sets the base. The height is left open. -/
def setByGovernment : Norm Case Base :=
  { source := cantonal "čl. 136 st. 1, 2"
    scope := fun c => c.proposed = true
    deontic := .duty fun _ b => b.setBy = .government }

/-- FZ čl. 16, 17 with čl. 11 st. 2 and 58: the base is 70 % of the veterans' base. -/
def seventyPercent : Norm Case Base :=
  { source := federal "čl. 16"
    enacted := 20230817
    scope := fun c => c.federalAllowance = true ∧ 202401 ≤ c.month
    deontic := .duty fun c b => b.height = 7 * c.veteransBase }

/-- The decision that honours both, in every case. -/
theorem compatible (c : Case) : ∃ b : Base, b.setBy = .government ∧ b.height = 7 * c.veteransBase :=
  ⟨⟨.government, 7 * c.veteransBase⟩, rfl, rfl⟩

/-- The rejection: in no case do the two articles collide. -/
theorem not_genuine : ¬ GenuineConflict setByGovernment seventyPercent := by
  intro ⟨c, ⟨_, _, h⟩, _⟩
  obtain ⟨b, hb⟩ := compatible c
  exact h b hb

/-- The reading not taken: the Government may set whatever base it likes. -/
def freeChoice : Norm Case Base :=
  { setByGovernment with deontic := .permission fun _ b => b.setBy = .government }

/-- Control: then the canton allows a base of 300 KM where FZ has 637 KM (70 % of 910 KM). -/
theorem conflict_if_free_choice : GenuineConflict freeChoice seventyPercent :=
  ⟨⟨202403, true, true, 91000⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : 202401 ≤ 202403)⟩,
      ⟨.government, 300000⟩, rfl, (by decide : ¬ (300000 = 7 * 91000))⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The free choice of a base for allowances of the canton's own. -/
def freeChoiceSeparate : Norm Case Base :=
  { freeChoice with scope := fun c => freeChoice.scope c ∧ c.federalAllowance = false }

/-- Control: for those nothing collides even with a free choice. -/
theorem no_collision_if_separate (c : Case) : ¬ Collide freeChoiceSeparate seventyPercent c :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.1.symm.trans ha.1.2)

end BihLaw.Findings.Bih4456
