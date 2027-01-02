import BihLaw.Defeasible

/-!
# BIH-4459: who pays the civilian war victims' allowances, West Herzegovina Canton

Formalized in MH-3788.

ZZH: Županija Zapadnohercegovačka, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (16/01 to 8/26). FZ: FBiH Zakon o
zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).

* ZZH čl. 156 st. 1: 'Sve isplate po ovom zakonu obavlja centar za socijalni rad po službenoj dužnosti.' St. 2: 'Iznimno, novčana primanja korisnicima sa
  prebivalištem u inozemstvu isplate obavlja Ministarstvo.' Čl. 157: the centre keeps the record of the payments made.
* FZ čl. 46 st. 1: 'Isplate novčanih naknada po ovom zakonu za civilne žrtve rata vrši nadležni kantonalni organ uprave.' St. 2: the federal part 'doznačiće se
  nadležnom kantonalnom organu uprave'.

**Two bodies.** The centre is a 'ustanova' for the area of a municipality (ZZH čl. 89), no administrative body of the canton. FZ keeps the two apart: the
centre is its 'nadležni općinski organ' (čl. 12 st. 6), which decides in the first instance, and the 'nadležni kantonalni organ uprave' decides on
appeals against it (čl. 38).

**'Obavlja', 'vrši isplate'.** Both name who makes the payment to the beneficiary. An inference: if FZ only asked that the cantonal body provide and send the
money, the centre could hand it over and both would be honoured (`no_collision_if_funding_enough`). Against it: FZ uses 'doznačiti' for sending the money
(st. 2) and 'isplate vrši' for paying. For it: the municipal body keeps the record of the payments (čl. 47 st. 1), which fits either.

**One right, not two.** FZ čl. 11 st. 2: the allowances of st. 1 a to e 'ostvaruju se po ovom zakonu', paid 70 % from the federal and 30 % from the
cantonal budgets. ZZH čl. 135 names the personal and family disability allowance and the care allowance too, and regulates 'prava civilnih žrtava rata'
(čl. 1) without a word on a right beside the federal one; both laws exclude drawing one right twice (ZZH čl. 8 st. 1, FZ čl. 6 st. 1). So ZZH speaks
of the same allowance. An inference: FZ čl. 4 lets a canton widen the rights, and if the allowances of ZZH were further rights of its own, nothing would
collide (`no_collision_if_separate`).

**Priority.** Two legal orders. FZ čl. 56 tells the cantons to align their rules within six months; it is no clause by which one norm yields.
-/

namespace BihLaw.Findings.Bih4459

open BihLaw

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article }

inductive Body where
  /-- the centre for social work -/
  | centre
  /-- the cantonal administrative body, here the Ministry -/
  | cantonalBody
  deriving DecidableEq, Repr

/-- A month's allowance due to a civilian victim of war or a member of the family. -/
structure Due where
  /-- the month, `YYYYMM` -/
  month : Nat
  /-- a cash allowance recognised by a final decision and due -/
  recognised : Bool
  /-- it is one of FZ čl. 11 st. 1 a to e -/
  federalAllowance : Bool
  /-- the beneficiary resides abroad (ZZH čl. 156 st. 2) -/
  residesAbroad : Bool

/-- One payment: whose funds the money is sent from, and who pays it to the beneficiary. -/
structure Payment where
  sentBy : Body
  paidBy : Body

/-- ZZH čl. 156 st. 1: the centre pays. Exception: st. 2, beneficiaries abroad. -/
def centrePays : Norm Due Payment :=
  { source := cantonal "čl. 156 st. 1"
    scope := fun d => d.recognised = true
    exceptions := [{ source := cantonal "čl. 156 st. 2", holds := fun d => d.residesAbroad = true }]
    deontic := .duty fun _ p => p.paidBy = .centre }

/-- FZ čl. 46 st. 1 with čl. 11 st. 2 and 58: the cantonal body pays. -/
def cantonalBodyPays : Norm Due Payment :=
  { source := federal "čl. 46 st. 1"
    enacted := 20230817
    scope := fun d => d.recognised = true ∧ d.federalAllowance = true ∧ 202401 ≤ d.month
    deontic := .duty fun _ p => p.paidBy = .cantonalBody }

/-- The personal disability allowance for March 2024 of a beneficiary who lives in the canton. -/
def witness : Due := ⟨202403, true, true, false⟩

theorem centre_applies : centrePays.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [centrePays] at he
  subst he
  simp [witness]

theorem cantonal_body_applies : cantonalBodyPays.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 202401 ≤ 202403)⟩

/-- The same month's allowance is to be paid by the centre under ZZH and by the Ministry under FZ; it is paid once, by one of them. -/
theorem conflict : GenuineConflict centrePays cantonalBodyPays :=
  ⟨witness, ⟨centre_applies, cantonal_body_applies, fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a beneficiary with residence abroad is paid by the Ministry under both laws. -/
theorem no_collision_abroad (d : Due) (h : d.residesAbroad = true) : ¬ Collide centrePays cantonalBodyPays d :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

/-- The reading not taken: FZ asks only that the cantonal body send the money. -/
def cantonalBodyFunds : Norm Due Payment :=
  { cantonalBodyPays with deontic := .duty fun _ p => p.sentBy = .cantonalBody }

/-- Control: then money the Ministry sends and the centre pays out honours both. -/
theorem no_collision_if_funding_enough (d : Due) : ¬ Collide centrePays cantonalBodyFunds d :=
  fun ⟨_, _, h⟩ => h ⟨.cantonalBody, .centre⟩ ⟨rfl, rfl⟩

/-- The other reading not taken: ZZH speaks of the payment of further allowances of the canton's own. -/
def centrePaysSeparate : Norm Due Payment :=
  { centrePays with scope := fun d => centrePays.scope d ∧ d.federalAllowance = false }

/-- Control: then no payment falls under both. -/
theorem no_collision_if_separate (d : Due) : ¬ Collide centrePaysSeparate cantonalBodyPays d :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.1.symm.trans ha.1.2)

end BihLaw.Findings.Bih4459
