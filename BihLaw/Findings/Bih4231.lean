import BihLaw.Patterns.HouseRules

/-!
# BIH-4231: a prisoner writes to a family member who is also in prison: forbidden (house rules of the prison in Sarajevo čl. 49 st. 3) vs letters with the family without limit (FBiH law on the execution of sanctions čl. 86)

Formalized in MH-3682.

**The law**, čl. 86: 'Osuđene osobe imaju pravo dopisivati se sa članovima svoje porodice bez ograničenja.'

**The house rules**, čl. 49 st. 3: 'Dopisivanje sa drugim osuđenim licima je zabranjeno.' St. 1: 'Osuđene osobe imaju pravo dopisivanja bez ograničenja
sa članovima uže porodice …'; čl. 102: '… imaju pravo da se dopisuju sa članovima svoje porodice bez ograničenja i cenzure.'

**The doubts.**
* *Are čl. 49 st. 1 and čl. 102 exceptions of the ban?* The ban stands after st. 1, names no exception, and its conditions cross with theirs (family,
  convicted), so no rule inside the house rules orders them (`house_rules_unsettled`). Read as exceptions, nothing collides
  (`no_collision_if_family_excepted`). St. 1 alone would leave the relatives outside the list of st. 2 (`conflict_beyond_close_family`), if 'porodica'
  of the law reaches further than 'uža porodica', as the law's own use of both words suggests (čl. 86 and 87; an inference).
* *Is it left to the house rules?* Čl. 100 st. 1 lets them regulate 'dopisivanje' more closely and names limits for parcels, visits and privileges
  only; čl. 86 says 'bez ograničenja'. `no_conflict_if_left` is the other reading.
-/

namespace BihLaw.Findings.Bih4231

open BihLaw BihLaw.Patterns.HouseRules

/-- The person a prisoner of the prison in Sarajevo wants to write to. -/
structure Addressee where
  /-- a member of the prisoner's family ('članovi svoje porodice') -/
  family : Bool
  /-- in the list of čl. 49 st. 2 of the house rules: parents, siblings, partner, children and so on ('uža porodica') -/
  closeFamily : Bool
  /-- a convicted person too, in this prison or another ('druga osuđena lica') -/
  convicted : Bool
  deriving Repr

inductive Conduct where
  | writes
  | doesNotWrite
  deriving DecidableEq, Repr

/-- Čl. 86 (quoted above). Condition: the addressee is family. Allowed: writing. -/
def familyLetters : Norm Addressee Conduct :=
  { source := executionLaw "čl. 86"
    scope := fun s => s.family = true
    deontic := .permission fun _ c => c = .writes }

/-- Čl. 49 st. 3 (quoted above). Condition: the addressee is a convicted person. Compliant: not writing. -/
def ban : Norm Addressee Conduct :=
  { source := sarajevo "čl. 49 st. 3"
    scope := fun s => s.convicted = true
    deontic := .duty fun _ c => c = .doesNotWrite }

/-- Witness: a brother or sister who serves a sentence in another prison. -/
def witness : Addressee := { family := true, closeFamily := true, convicted := true }

theorem collide : Collide familyLetters ban witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .writes, rfl, fun h => Conduct.noConfusion h⟩

/-- Two siblings serve sentences in different prisons and one, in Sarajevo, writes to the other. The law gives letters with the family without limit;
the house rules forbid letters to other convicted persons. -/
theorem conflict : GenuineConflict familyLetters ban :=
  genuine collide rfl rfl (fun h => h) (fun h => h)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails familyLetters ban witness :=
  Patterns.HouseRules.law_prevails collide rfl rfl rfl (fun h => h) (fun h => h)

/-- Čl. 102 of the house rules (quoted above), as a permission beside the ban. -/
def ownFamilyLetters : Norm Addressee Conduct := { familyLetters with source := sarajevo "čl. 102" }

/-- Inside the house rules no rule orders čl. 102 and the ban: a relative who is free falls under the first only, a convicted stranger under the
second only. -/
theorem house_rules_unsettled : ¬ Settled ownFamilyLetters ban ∧ ¬ Settled ban ownFamilyLetters :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, true, false⟩) rfl (fun h => Bool.noConfusion h))
    (not_moreSpecific_of (t := ⟨false, false, true⟩) rfl (fun h => Bool.noConfusion h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The reading not taken: čl. 102 is an exception of the ban. -/
def banExceptFamily : Norm Addressee Conduct :=
  { ban with exceptions := [{ source := sarajevo "čl. 102", holds := fun s => s.family = true }] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_family_excepted : ¬ GenuineConflict familyLetters banExceptFamily :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- The ban with only čl. 49 st. 1 and 2 as its exception. -/
def banExceptCloseFamily : Norm Addressee Conduct :=
  { ban with exceptions := [{ source := sarajevo "čl. 49 st. 1, 2", holds := fun s => s.closeFamily = true }] }

/-- With only that exception a convicted relative outside the list of čl. 49 st. 2 (say, a grandparent) still cannot be written to. -/
theorem conflict_beyond_close_family : GenuineConflict familyLetters banExceptCloseFamily := by
  refine genuine (s := ⟨true, false, true⟩)
    ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, .writes, rfl, fun h => Conduct.noConfusion h⟩
    rfl rfl (fun h => h) (fun h => h)
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Bool.noConfusion h

/-- Control, the reading not taken: the law leaves limits on letters to the house rules. -/
theorem no_conflict_if_left : ¬ GenuineConflict (leftToHouseRules familyLetters) ban :=
  not_genuine_if_left rfl rfl rfl (fun h => h)

/-- Control: letters to family who are not convicted are free under both. -/
theorem no_collision_if_not_convicted (s : Addressee) (h : s.convicted = false) : ¬ Collide familyLetters ban s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

end BihLaw.Findings.Bih4231
