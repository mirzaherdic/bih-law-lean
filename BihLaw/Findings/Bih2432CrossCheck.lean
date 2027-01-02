import BihLaw.Defeasible

/-!
# BIH-2432, cross-check (MH-2269): severance with exactly 15 years of service

Decree of Bosansko-podrinjski kanton Goražde on police pay, čl. 28 st. 2, its first against its second half.

**'Do 15 godina' includes 15.** The decree counts so: čl. 14 st. 1 has sick pay 'do 42 kalendarska dana' and st. 2 'preko 42
kalendarska dana', which leaves day 42 to 'do'. It is an inference, since '15 i više' in the same sentence can be taken as the
sign that 'do 15' stops before 15 (`no_collision_if_do_excludes`).

**The law** (čl. 104 st. 2 of the police officials law) gives 12 salaries from 'najmanje 15 godina'. It tells which half is
lawful at exactly 15 years. It does not change what the decree's first half says.
Written from the claim and the corpus text, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2432CrossCheck

open BihLaw

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23"
    article }

/-- An officer whose employment ends. -/
structure Case where
  officer : Bool
  /-- employment ends by a final decision 'zbog prekobrojnosti' (law čl. 75) -/
  surplus : Bool
  /-- day it ends, YYYYMMDD; proceedings open on 16. 7. 2022 end by the earlier decree (čl. 30) -/
  day : Nat
  openBeforeDecree : Bool
  /-- 'radni staž', in months -/
  serviceMonths : Nat

/-- The severance as a number of the officer's monthly salaries when declared surplus. -/
abbrev Salaries := Nat

def Common (s : Case) : Prop :=
  s.officer = true ∧ s.surplus = true ∧ 20220716 ≤ s.day ∧ s.openBeforeDecree = false

/-- 'Policijski službenik koji ima do 15 godina radnog staža ima pravo na otpremninu koja odgovara iznosu šest – mjesečnih neto
plaća policijskog službenika u vrijeme kada je proglašen prekobrojnim'. -/
def six : Norm Case Salaries :=
  { source := decreeSource "čl. 28 st. 2", enacted := 20220716
    scope := fun s => Common s ∧ s.serviceMonths ≤ 15 * 12
    deontic := .duty fun _ c => c = 6 }

/-- '… a policijski službenik koji ima 15 i više godina radnog staža ima pravo na otpremninu koja odgovara iznosu od 12
njegovih plaća u vrijeme kada je proglašen prekobrojnim.' -/
def twelve : Norm Case Salaries :=
  { source := decreeSource "čl. 28 st. 2", enacted := 20220716
    scope := fun s => Common s ∧ 15 * 12 ≤ s.serviceMonths
    deontic := .duty fun _ c => c = 12 }

def officerWith (months : Nat) : Case := ⟨true, true, 20260901, false, months⟩

theorem common (m : Nat) : Common (officerWith m) :=
  ⟨rfl, rfl, by show 20220716 ≤ 20260901; decide, rfl⟩

/-- Ten years fall under the first half only, 20 under the second only, so neither is the special rule. -/
theorem unsettled : ¬ Settled six twelve ∧ ¬ Settled twelve six :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := officerWith 120) ⟨common _, by decide⟩ (fun h => absurd h.2 (by decide)))
    (not_moreSpecific_of (t := officerWith 240) ⟨common _, by decide⟩ (fun h => absurd h.2 (by decide)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **Conflict.** An officer declared surplus with exactly 15 years of service: six salaries by the first half, 12 by the
second. -/
theorem conflict : GenuineConflict six twelve :=
  ⟨officerWith 180,
    ⟨Norm.applies_of_no_exceptions rfl ⟨common _, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨common _, by decide⟩,
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩,
    unsettled⟩

/-- They meet at exactly 15 years and nowhere else. -/
theorem only_at_fifteen {s : Case} (h : Collide six twelve s) : s.serviceMonths = 180 := by
  have h1 : s.serviceMonths ≤ 15 * 12 := h.1.1.2
  have h2 : 15 * 12 ≤ s.serviceMonths := h.2.1.1.2
  omega

/-- Control: with 'do 15' read as 'less than 15' nobody falls under both. -/
theorem no_collision_if_do_excludes (s : Case) :
    ¬ Collide { six with scope := fun s => Common s ∧ s.serviceMonths < 15 * 12 } twelve s := by
  intro h
  have h1 : s.serviceMonths < 15 * 12 := h.1.1.2
  have h2 : 15 * 12 ≤ s.serviceMonths := h.2.1.1.2
  omega

end BihLaw.Findings.Bih2432CrossCheck
