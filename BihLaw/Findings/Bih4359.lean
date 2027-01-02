import BihLaw.Defeasible

/-!
# BIH-4359: a civilian victim of war who serves a sentence of exactly six months, Srednjobosanski kanton

Formalized in MH-3775. The same pair as BIH-4463 (West Herzegovina).

SZ: Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom. FZ: FBiH Zakon o zaštiti civilnih žrtava
rata u Federaciji Bosne i Hercegovine (60/23; applied from 1. 1. 2024, čl. 58).

* SZ čl. 126 st. 1: 'Korisniku prava osuđenom pravosnažnom sudskom presudom na zatvorsku kaznu dulju od šest mjeseci, ne pripadaju ta prava za vrijeme dok se
  nalazi na izdržavanju kazne.' Čl. 107: victims have the allowances; čl. 123: these 'isplaćuju se u mjesečnim iznosima'; čl. 170: the rights 'traju dok za to
  postoje uvjeti prema odredbama ovoga zakona'.
* FZ čl. 14 st. 1: 'Korisniku prava, osuđenom pravomoćnom sudskom presudom na kaznu zatvora u trajanju od šest mjeseci i duže, ne pripadaju ta prava za vrijeme
  dok se nalazi na izdržavanju kazne.'

**The cantonal side is no argument a contrario alone.** The right comes from SZ čl. 107, 123 and 170; čl. 126 st. 1 takes it away only above six months, so it
is written as an exception of that right. The two laws part at no other length (`collide_length`), and the two bars by themselves do not clash
(`bars_do_not_clash`).

**Two readings are open, and no clause decides either** (controls):
* *A widening.* FZ čl. 4 has the cantons 'proširuju obim prava utvrđenih ovim zakonom', and SZ is the more favourable law here. If leaving the allowance to
  the prisoner is such a widening, FZ gives way (`settled_if_widening`). Against it: čl. 14 has no word on another rule of a canton, and čl. 56 orders the
  cantons to align their rules.
* *A separate right.* SZ is read as regulating the allowances FZ names (same names, grounds and persons; SZ čl. 1 'bliže se uređuju', čl. 104; FZ čl. 3, 4, 56).
  FZ čl. 11 st. 2 has them exercised 'po ovom zakonu', and SZ čl. 122 st. 1 refuses its rights to whoever meets the conditions 'prema nekim drugim propisima'.
  If SZ spoke only of an allowance of its own, the federal bar would not reach it (`no_collision_if_separate`).

**Priority.** Two legal orders. FZ čl. 56 is no clause by which one norm yields.

**Text.** The amending law 2/06 was not found, and no later law replaced these provisions. The result is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4359

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article }

/-- A beneficiary resident in the canton, in one month. -/
structure Beneficiary where
  /-- the month, `YYYYMM` -/
  month : Nat
  /-- a monthly cash allowance has been recognised by a final decision -/
  recognised : Bool
  /-- it is one of the allowances of FZ čl. 11 st. 1 a) to e) -/
  federalAllowance : Bool
  /-- length of the prison sentence in a final judgment, in whole months (0: none) -/
  sentence : Nat
  /-- is serving it ('na izdržavanju kazne') -/
  serving : Bool
  /-- convicted of, or under proceedings for, a war crime or an attack on the constitutional order (SZ čl. 8, 127; FZ čl. 13) -/
  listedCrime : Bool

/-- Whether the beneficiary draws the month's allowance. -/
inductive Conduct where
  | draws
  | doesNot
  deriving DecidableEq, Repr

/-- SZ čl. 107, 123 and 170: the recognised allowance belongs to the beneficiary every month. Exceptions: čl. 126 st. 1, a sentence over six months being
served; čl. 127, the listed crimes. -/
def cantonalRight : Norm Beneficiary Conduct :=
  { source := cantonal "čl. 126 st. 1"
    scope := fun b => b.recognised = true
    exceptions :=
      [{ source := cantonal "čl. 126 st. 1", holds := fun b => 6 < b.sentence ∧ b.serving = true },
       { source := cantonal "čl. 127", holds := fun b => b.listedCrime = true }]
    deontic := .permission fun _ c => c = .draws }

/-- FZ čl. 14 st. 1 with čl. 11 st. 2 and 58: no allowance while a sentence of six months or more is served. -/
def federalStop : Norm Beneficiary Conduct :=
  { source := federal "čl. 14 st. 1"
    enacted := 20230817
    scope := fun b => b.recognised = true ∧ b.federalAllowance = true ∧ 202401 ≤ b.month ∧ 6 ≤ b.sentence ∧ b.serving = true
    deontic := .duty fun _ c => c = .doesNot }

/-- In March 2024 a victim with the personal disability allowance serves a sentence of exactly six months for an ordinary offence. -/
def witness : Beneficiary := ⟨202403, true, true, 6, true, false⟩

theorem cantonal_applies : cantonalRight.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [cantonalRight] at he
  rcases he with he | he <;> subst he <;> simp [witness]

theorem federal_applies : federalStop.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 202401 ≤ 202403), Nat.le_refl 6, rfl⟩

/-- SZ leaves the allowance to the prisoner, since the sentence is not longer than six months; FZ takes it away, since it is six months. -/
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

/-! ## Controls -/

/-- SZ čl. 126 st. 1 read only as a bar, without the right it limits. -/
def cantonalBar : Norm Beneficiary Conduct :=
  { source := cantonal "čl. 126 st. 1"
    scope := fun b => b.recognised = true ∧ 6 < b.sentence ∧ b.serving = true
    deontic := .duty fun _ c => c = .doesNot }

/-- Two bars, one wider than the other: not drawing the allowance honours both. So the conflict needs the right of čl. 107, 123 and 170. -/
theorem bars_do_not_clash (b : Beneficiary) : ¬ Collide cantonalBar federalStop b :=
  fun ⟨_, _, h⟩ => h .doesNot ⟨rfl, rfl⟩

/-- The reading not taken: FZ čl. 4 makes its čl. 14 give way to a more favourable cantonal rule. -/
def federalStopYielding : Norm Beneficiary Conduct :=
  { federalStop with yields := fun src => src = cantonal "čl. 126 st. 1" }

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

/-- The other reading not taken: SZ speaks only of allowances of the canton's own. -/
def cantonalRightSeparate : Norm Beneficiary Conduct :=
  { cantonalRight with scope := fun b => cantonalRight.scope b ∧ b.federalAllowance = false }

/-- Control: then no allowance falls under both. -/
theorem no_collision_if_separate (b : Beneficiary) : ¬ Collide cantonalRightSeparate federalStop b :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.1.symm.trans ha.1.2)

end BihLaw.Findings.Bih4359
