import BihLaw.Defeasible

/-!
# BIH-4364: a victim of leftover war material with a benefit under another law, Srednjobosanski kanton

Formalized in MH-3773.

* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23), applied from 1. 1. 2024 (čl. 58).
* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).

* FZ čl. 6 st. 1: 'Pravo utvrđeno ovim zakonom ne može ostvarivati osoba koja isto pravo koristi ili može koristiti po osnovu drugih propisa.' St. 2:
  'Izuzetno od stava (1) ovog člana, pravo izbora povoljnijeg prava ima: … b) osoba koja će po osnovu tjelesnog oštećenja usljed eksplozije zaostalog
  ratnog materijala, ispuniti uslove za ostvarivanje povoljnijeg prava po ovom propisu, u odnosu na sva prava koja koristi ili može koristiti po ovom ili
  drugom propisu.'
* FZ čl. 8 st. 2, 10 st. 1 a), 18, 22 (the personal benefit from 60 % of damage), 12 st. 1, 2 (citizens, six months of residence in the Federation),
  20 st. 2 (no time limit for these victims), 13 st. 1, 14 st. 1 (who has no rights).
* SZ čl. 122 st. 1: 'Pravo utvrđeno ovim zakonom ne može ostvariti lice koje takvo pravo koristi prema drugim propisima ili zadovoljava kriterije za
  ostvarenje prava prema nekim drugim propisima.' St. 2: 'Izuzetno', a beneficiary of the care supplement has a right to the difference.

**Who this is.** A person with 90 % damage from a mine who draws 'lična invalidnina' under the FBiH law on persons with disabilities (13/25
čl. 17, 18: 30 % of half the veterans' base, so 15 % of it); under FZ čl. 16 and 23 the personal benefit is 55 % of 70 % of that base, so 38,5 %. Čl. 18
st. 3 of 13/25 excludes whoever can have the benefit as a civilian victim; that does not help here, for SZ bars everyone who 'koristi' the other right.

**The reading taken.** 'Pravo … utvrđeno ovim zakonom' in SZ is the benefit both laws name, on the canton's conditions. For it: SZ čl. 1 'bliže'
regulates 'osnovna prava civilnih žrtava rata i članova njihovih porodica', so rights that exist; čl. 104 gives persons recognised under the rules
applied in the Federation their rights 'u obimu i pod uvjetima propisanim ovim zakonom'; the benefits have the same names and grounds, and the centre
decides on them (čl. 130; FZ čl. 12 st. 6, 38). FZ čl. 4 lets a canton widen the rights, not narrow them, and čl. 56 orders it to align its rules.
Against it: FZ čl. 11 st. 2 says that these benefits 'ostvaruju se po ovom zakonu', so SZ may be read as speaking only of a benefit of the canton's
own; and SZ čl. 122 st. 1 denies its rights to whoever has them 'prema drugim propisima'. If FZ were such an 'other' rule, SZ would leave its
beneficiaries to FZ; but FZ čl. 6 st. 1 says the same, so each law would send them to the other, and both clauses are read as meaning rules on other
persons (veterans, insured persons). No clause excludes the other reading: it is the control `no_collision_if_only_cantonal_rights`.

**Priority.** Two legal orders and no clause by which one yields. The federal law is the one to apply; that does not settle the pair.

**Text.** The amending law 2/06 of SZ was not found; no later law replaced this provision. The proof is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4364

/-- The cash benefits of both laws that depend on one's own damage. -/
inductive Benefit where
  | personal
  | orthopaedic
  /-- 'doplatak za njegu i pomoć drugog lica' -/
  | care
  deriving DecidableEq, Repr

/-- A person hurt by leftover war material who claims a benefit for it. -/
structure Applicant where
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- a citizen of BiH (FZ čl. 12 st. 1; SZ čl. 106 st. 1) -/
  citizen : Bool
  /-- residence ('prebivalište') in a municipality of the canton at the request (SZ čl. 106 st. 1, 165) -/
  residentInCanton : Bool
  /-- full months of residence in the Federation before the request (FZ čl. 12 st. 2) -/
  monthsInFederation : Nat
  benefit : Benefit
  /-- a civilian hurt by the explosion of leftover war material after the war (FZ čl. 6 st. 2 b, 8 st. 2, 10 st. 1 a; SZ čl. 103 st. 1 tač. 3) -/
  hurtByLeftoverMaterial : Bool
  /-- established damage of the body, percent -/
  damage : Nat
  /-- the further conditions of the benefit claimed, the same in both laws: need of care (FZ čl. 24; SZ čl. 109), loss of a limb or of sight (SZ čl. 110);
  none for the personal benefit -/
  meetsFurtherConditions : Bool
  /-- uses such a right under other rules -/
  usesSuchRight : Bool
  /-- does not use it, but meets the conditions for it under other rules -/
  couldUseSuchRight : Bool
  /-- the benefit under the law on civilian victims is the more favourable one -/
  moreFavourableHere : Bool
  /-- finally convicted of a crime named in FZ čl. 13 st. 1 -/
  convictedOfListedCrime : Bool
  /-- serving a prison sentence of six months or more (FZ čl. 14 st. 1) -/
  servingSentence : Bool

inductive Act where
  /-- the right is exercised: claimed and recognised on this request -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- FZ čl. 6 st. 2 b) with čl. 8, 10, 12, 18, 20 st. 2, 38 and 58 (quoted or named above). Conditions: a request since 1. 1. 2024, a citizen, six months of
residence in the Federation and residence in the canton, a civilian hurt by leftover war material with at least 60 % damage and the conditions of the
benefit, which is more favourable than the one used or open under other rules. The choice is for the benefit of FZ. Exceptions: čl. 13 st. 1, 14 st. 1. -/
def choiceOfBetterRight : Norm Applicant Act :=
  { source := federal "čl. 6 st. 2 tač. b"
    enacted := 20230817
    scope := fun s => 20240101 ≤ s.requested ∧ s.citizen = true ∧ s.residentInCanton = true ∧ 6 ≤ s.monthsInFederation ∧
      s.hurtByLeftoverMaterial = true ∧ 60 ≤ s.damage ∧ s.meetsFurtherConditions = true ∧
      (s.usesSuchRight = true ∨ s.couldUseSuchRight = true) ∧ s.moreFavourableHere = true
    exceptions :=
      [ { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ a => a = .exercise }

/-- SZ čl. 122 st. 1 (quoted above), for a claim the article reaches (`reach`). Condition: such a right is used, or its conditions are met, under other
rules. Compliant: the right is not exercised. Exception: st. 2, the care supplement. -/
def noSecondRightFor (reach : Applicant → Prop) : Norm Applicant Act :=
  { source := cantonal "čl. 122 st. 1"
    scope := fun s => (s.usesSuchRight = true ∨ s.couldUseSuchRight = true) ∧ reach s
    exceptions := [ { source := cantonal "čl. 122 st. 2", holds := fun s => s.benefit = .care } ]
    deontic := .duty fun _ a => a ≠ .exercise }

/-- The reading taken: the article reaches the benefits of civilian victims. -/
def noSecondRight : Norm Applicant Act := noSecondRightFor fun _ => True

/-- A resident of Travnik with 90 % damage from a mine, who draws the lower 'lična invalidnina' of the law on persons with disabilities and claims the
personal benefit of a civilian victim of war in September 2025. -/
def witness : Applicant :=
  { requested := 20250915, citizen := true, residentInCanton := true, monthsInFederation := 500, benefit := .personal, hurtByLeftoverMaterial := true,
    damage := 90, meetsFurtherConditions := true, usesSuchRight := true, couldUseSuchRight := false, moreFavourableHere := true,
    convictedOfListedCrime := false, servingSentence := false }

/-- The federal law lets the witness take the better right; the canton's bars whoever has such a right under other rules. -/
theorem conflict : GenuineConflict choiceOfBetterRight noSecondRight :=
  ⟨witness, ⟨⟨⟨by decide, rfl, rfl, by decide, rfl, by decide, rfl, Or.inl rfl, rfl⟩, by
        intro e h
        simp only [choiceOfBetterRight, List.mem_cons, List.not_mem_nil, or_false] at h
        rcases h with h | h <;> subst h <;> simp [witness]⟩,
      ⟨⟨Or.inl rfl, trivial⟩, by
        intro e h
        simp only [noSecondRight, noSecondRightFor, List.mem_cons, List.not_mem_nil, or_false] at h
        subst h; simp [witness]⟩,
      .exercise, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The amounts of the witness, as shares of the veterans' base: 55 % of 70 % against 30 % of 50 %. -/
theorem witness_right_is_better : 30 * 50 < 55 * 70 := by decide

/-- Control, the reading not taken: if SZ spoke only of a benefit of the canton's own, it would not reach this claim. -/
theorem no_collision_if_only_cantonal_rights (s : Applicant) : ¬ Collide choiceOfBetterRight (noSecondRightFor fun _ => False) s :=
  fun ⟨_, hb, _⟩ => hb.1.2

/-- Control: for the care supplement SZ čl. 122 st. 2 gives the difference, and its bar does not apply. -/
theorem no_collision_for_care (s : Applicant) (h : s.benefit = .care) : ¬ Collide choiceOfBetterRight noSecondRight s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Control: without such a right under other rules neither article applies. -/
theorem no_collision_without_other_right (s : Applicant) (h1 : s.usesSuchRight = false) (h2 : s.couldUseSuchRight = false) :
    ¬ Collide choiceOfBetterRight noSecondRight s := by
  intro ⟨_, hb, _⟩
  rcases hb.1.1 with h | h
  · rw [h1] at h; cases h
  · rw [h2] at h; cases h

end BihLaw.Findings.Bih4364
