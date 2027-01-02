import BihLaw.Patterns.Numeric

/-!
# BIH-2820 (rejected): benefits paid on a fictitious record of service: to be returned in full (FBiH Zakon o pravima branilaca čl. 61) vs payments made before 30. 12. 2009 are definitive and final (FBiH law on the control of legality čl. 18)

Decided in MH-3081. Both laws are consolidated by the project.

* Zakon o pravima branilaca i članova njihovih porodica (33/04) čl. 61: 'Ako se u postupku revizije izdatih uvjerenja o pripadnosti Oružanim snagama utvrdi fiktivno vođenje pripadnosti Oružanim snagama, korisnik stečenih prava
  iz ovog osnova dužan je vratiti puni novčani iznos'. In force on 20. 6. 2004; 56/05 only took out the word 'RBiH'.
* Zakon o provođenju kontrole zakonitosti korištenja prava … (82/09) čl. 18, under the heading 'Početak i trajanje isplate': 'Sve isplate izvršene do stupanja na snagu ovog Zakona su definitivne i konačne.' In force on 30. 12. 2009.

**The later law prevails** (`settled`). One legal order, one rank, no clause on priority.
* *The conditions cross.* Čl. 61 also covers a beneficiary paid only after 2009 (`paidAfterOnly`); čl. 18 covers 'sve isplate', also those on a true record (`trueRecord`). *Specialis* points to neither, *posterior* to čl. 18.
* *Čl. 61 keeps its use*: what was paid on a fictitious record since 30. 12. 2009 is to be returned (`later_payments_returned`). That it stayed in the law through later amendments therefore shows nothing against čl. 18.

**If čl. 18 speaks of lawful payments only** ('definitivne' as not to be calculated anew), nothing collides at all (`no_collision_if_lawful_only`). Neither answer leaves a finding.

**The reading not taken**: čl. 61 cut down to beneficiaries who were also paid before that day. It is then strictly narrower and earlier, and the conflict is genuine (`genuine_if_cut_down`). Čl. 61 has no such condition.
This is an inference. Čl. 56 st. 3 of the veterans' law (at most the last three years) is not needed for it and is left out.
-/

namespace BihLaw.Findings.Bih2820

open BihLaw BihLaw.Patterns

/-- A beneficiary of rights under the rules on veterans' protection, after the revision of the certificates. Sums in KM. -/
structure Beneficiary where
  /-- 'utvrdi fiktivno vođenje pripadnosti' -/
  fictitious : Bool
  /-- paid before the control law came into force on 30. 12. 2009 -/
  before : Nat
  /-- paid since then -/
  since : Nat
  deriving Repr

def veteransLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 61" }

def controlLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o provođenju kontrole zakonitosti korištenja prava iz oblasti branilačko-invalidske zaštite"
    gazette := "Službene novine Federacije BiH 82/09, 11/10, 103/21", article := "čl. 18" }

/-- Čl. 61. Conduct: the sum returned. Compliant: the full amount. -/
def fullReturn : Norm Beneficiary Nat :=
  { source := veteransLaw, enacted := 20040620
    scope := fun s => s.fictitious = true ∧ 0 < s.before + s.since
    deontic := .duty fun s r => r = s.before + s.since }

/-- Čl. 18: whoever was paid before the law came into force may keep that part, whatever becomes of the rest. -/
def final : Norm Beneficiary Nat :=
  { source := controlLaw, enacted := 20091230
    scope := fun s => 0 < s.before
    deontic := .permission fun s r => r ≤ s.since }

/-- A fictitious record, 10 000 KM paid before 30. 12. 2009 and 5 000 KM after. -/
def witness : Beneficiary := { fictitious := true, before := 10000, since := 5000 }

theorem collide : Collide final fullReturn witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show 0 < 10000 by decide), Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    5000, Nat.le_refl _, fun h => absurd (show 5000 = 15000 from h) (by decide)⟩

def paidAfterOnly : Beneficiary := { witness with before := 0 }
def trueRecord : Beneficiary := { witness with fictitious := false }

theorem not_narrower : ¬ MoreSpecific fullReturn final ∧ ¬ MoreSpecific final fullReturn :=
  ⟨not_moreSpecific_of (t := paidAfterOnly) ⟨rfl, by decide⟩ (fun h => absurd (show 0 < 0 from h) (by decide)),
    not_moreSpecific_of (t := trueRecord) (show 0 < 10000 by decide) (fun h => Bool.noConfusion h.1)⟩

theorem posterior : PrevailsBy .posterior final fullReturn := ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- **The law of 2009 prevails**: it is later, and no rule points to the law of 2004. -/
theorem settled : Settled final fullReturn := by
  refine ⟨⟨.posterior, rfl, posterior⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact not_narrower.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Rank.above_ne h.2 rfl
    · exact Rank.noConfusion h.2.1
    · exact h

/-- **BIH-2820 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict final fullReturn :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Čl. 61 keeps a use beside čl. 18: whoever was paid only since 30. 12. 2009 returns everything. -/
theorem later_payments_returned : fullReturn.applies paidAfterOnly ∧ ¬ final.applies paidAfterOnly :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, fun h => absurd (show 0 < 0 from h.1) (by decide)⟩

/-- Čl. 18 on payments made on a true record only. -/
def finalLawful : Norm Beneficiary Nat := { final with scope := fun s => 0 < s.before ∧ s.fictitious = false }

/-- Control: then the two never govern the same beneficiary. -/
theorem no_collision_if_lawful_only (s : Beneficiary) : ¬ Collide finalLawful fullReturn s :=
  fun h => Bool.noConfusion (h.1.1.2.symm.trans h.2.1.1.1)

/-- Čl. 61 cut down to beneficiaries also paid before 30. 12. 2009. -/
def fullReturnCutDown : Norm Beneficiary Nat := { fullReturn with scope := fun s => s.fictitious = true ∧ 0 < s.before }

/-- Control, the reading not taken: cut down so, the earlier rule is the narrower one and the two rules of priority disagree. -/
theorem genuine_if_cut_down : GenuineConflict final fullReturnCutDown := by
  have hs : PrevailsBy .specialis fullReturnCutDown final :=
    ⟨rfl, rfl, fun _ h => h.2, trueRecord, (show 0 < 10000 by decide), fun h => Bool.noConfusion h.1⟩
  have hu := unsettled_specialis_posterior hs (show PrevailsBy .posterior final fullReturnCutDown from posterior)
  exact ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, collide.2.2⟩, hu.2, hu.1⟩

end BihLaw.Findings.Bih2820
