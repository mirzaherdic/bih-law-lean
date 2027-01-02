import BihLaw.Defeasible

/-!
# BIH-4463: beneficiary who serves a sentence of exactly six months in prison, West Herzegovina Canton

Formalized in MH-3788.

ZZH: Županija Zapadnohercegovačka, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (16/01 to 8/26). FZ: FBiH Zakon o
zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).

* ZZH čl. 164 st. 1: 'Korisniku prava osuđenom pravomoćnom sudskom presudom na kaznu zatvora duže od šest mjeseci ne pripadaju ta prava za vrijeme dok se
  nalazi na izdržavanju kazne.' Čl. 135: victims have the allowances; čl. 161: they 'isplaćuju se u mjesečnim iznosima'.
* FZ čl. 14 st. 1: 'Korisniku prava, osuđenom pravomoćnom sudskom presudom na kaznu zatvora u trajanju od šest mjeseci i duže, ne pripadaju ta prava za vrijeme
  dok se nalazi na izdržavanju kazne.'

**The cantonal side is no argument a contrario alone.** The right comes from ZZH čl. 135 and 161; čl. 164 st. 1 takes it away only above six months. It is
written as an exception of that right, so at exactly six months the right stands. Both laws agree on every other length (`collide_length`).

**ZZH is the more favourable law here**, and FZ čl. 4 has the cantons 'proširuju obim prava utvrđenih ovim zakonom'. If leaving the allowance to a prisoner were
such a widening, FZ would give way (`settled_if_widening`). Not taken: čl. 14 takes the right away from everyone it names and has no word on another rule
of a canton, while čl. 4 speaks of more rights. No clause decides; this is the main doubt.

**One right, not two.** FZ čl. 11 st. 2: the allowances of st. 1 a to e 'ostvaruju se po ovom zakonu', paid 70 % from the federal and 30 % from the
cantonal budgets. ZZH čl. 135 names the personal and family disability allowance and the care allowance too, and regulates 'prava civilnih žrtava rata'
(čl. 1) without a word on a right beside the federal one; both laws exclude drawing one right twice (ZZH čl. 8 st. 1, FZ čl. 6 st. 1). So ZZH speaks
of the same allowance. An inference: FZ čl. 4 lets a canton widen the rights, and if the allowances of ZZH were further rights of its own, nothing would
collide (`no_collision_if_separate`).

**Priority.** Two legal orders. FZ čl. 56 tells the cantons to align their rules within six months; it is no clause by which one norm yields.
-/

namespace BihLaw.Findings.Bih4463

open BihLaw

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article }

/-- A beneficiary, in one month. -/
structure Beneficiary where
  /-- the month, `YYYYMM` -/
  month : Nat
  /-- a monthly cash allowance has been recognised by a final decision -/
  recognised : Bool
  /-- it is one of FZ čl. 11 st. 1 a to e -/
  federalAllowance : Bool
  /-- length of the prison sentence in a final judgment, in months (0: none) -/
  sentence : Nat
  /-- is serving it -/
  serving : Bool
  /-- the conviction is for a war crime or an attack on the constitutional order (ZZH čl. 133, 165; FZ čl. 13) -/
  excludedCrime : Bool

/-- Whether the beneficiary draws the month's allowance. -/
inductive Conduct where
  | draws
  | doesNot
  deriving DecidableEq, Repr

/-- ZZH čl. 135 with čl. 161: the allowance belongs to the beneficiary monthly. Exceptions: čl. 164 st. 1, a sentence over six months being served; čl. 165
st. 1, the excluded crimes. -/
def cantonalRight : Norm Beneficiary Conduct :=
  { source := cantonal "čl. 164 st. 1"
    scope := fun b => b.recognised = true
    exceptions :=
      [{ source := cantonal "čl. 164 st. 1", holds := fun b => 6 < b.sentence ∧ b.serving = true },
       { source := cantonal "čl. 165 st. 1", holds := fun b => b.excludedCrime = true }]
    deontic := .permission fun _ c => c = .draws }

/-- FZ čl. 14 st. 1 with čl. 11 st. 2 and 58: no allowance while a sentence of six months or more is served. -/
def federalStop : Norm Beneficiary Conduct :=
  { source := federal "čl. 14 st. 1"
    enacted := 20230817
    scope := fun b => b.recognised = true ∧ b.federalAllowance = true ∧ 202401 ≤ b.month ∧ 6 ≤ b.sentence ∧ b.serving = true
    deontic := .duty fun _ c => c = .doesNot }

/-- In March 2024 a beneficiary of the personal disability allowance serves a sentence of exactly six months for an ordinary offence. -/
def witness : Beneficiary := ⟨202403, true, true, 6, true, false⟩

theorem cantonal_applies : cantonalRight.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [cantonalRight] at he
  rcases he with he | he <;> subst he <;> simp [witness]

theorem federal_applies : federalStop.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 202401 ≤ 202403), Nat.le_refl 6, rfl⟩

/-- ZZH leaves the allowance to the prisoner, since the sentence is not longer than six months; FZ takes it away, since it is six months. -/
theorem conflict : GenuineConflict cantonalRight federalStop :=
  ⟨witness, ⟨cantonal_applies, federal_applies, .draws, rfl, fun h => Conduct.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The two collide at no other length of the sentence. -/
theorem collide_length (b : Beneficiary) (h : Collide cantonalRight federalStop b) : b.sentence = 6 := by
  obtain ⟨ha, hb, _⟩ := h
  have h1 : ¬ (6 < b.sentence ∧ b.serving = true) := ha.2 _ (List.Mem.head _)
  have h2 : 6 ≤ b.sentence := hb.1.2.2.2.1
  have h3 : b.serving = true := hb.1.2.2.2.2
  have h4 : ¬ 6 < b.sentence := fun h => h1 ⟨h, h3⟩
  omega

/-- The reading not taken: FZ čl. 4 makes its čl. 14 give way to a more favourable cantonal rule. -/
def federalStopYielding : Norm Beneficiary Conduct :=
  { federalStop with yields := fun src => src = cantonal "čl. 164 st. 1" }

/-- Control: then the cantonal rule prevails and the pair is settled. -/
theorem settled_if_widening : Settled cantonalRight federalStopYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

/-- The other reading not taken: ZZH speaks of further allowances of the canton's own. -/
def cantonalRightSeparate : Norm Beneficiary Conduct :=
  { cantonalRight with scope := fun b => cantonalRight.scope b ∧ b.federalAllowance = false }

/-- Control: then no allowance falls under both. -/
theorem no_collision_if_separate (b : Beneficiary) : ¬ Collide cantonalRightSeparate federalStop b :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.1.symm.trans ha.1.2)

end BihLaw.Findings.Bih4463
