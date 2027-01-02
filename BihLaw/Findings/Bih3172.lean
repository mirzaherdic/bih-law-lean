import BihLaw.Defeasible

/-!
# BIH-3172 (rejected): the age group of a submitter aged 65 in the record of a discrimination case (state Pravilnik o načinu prikupljanja podataka o predmetima diskriminacije, Obrazac 1 against čl. 7 tač. 2 and Obrazac 2)

Decided in MH-2863.

Pravilnik o načinu prikupljanja podataka o predmetima diskriminacije u BiH (Službeni glasnik BiH 51/23):
* Čl. 7 tač. 2 c): the record holds the age: '18-30, … 31-50, … 51-64, … 65 i stariji.' Obrazac 2, table 2.2, has the same four groups.
* Obrazac 1, the record sheet: '18 - 30', '31 - 50', '51 - 65', '65 i stariji'.
* Čl. 2 tač. b: the sheet is an 'obrazac koji se popunjava uz svaki predmet diskriminacije'; čl. 9: the institutions are 'obavezne … putem obrazaca' to deliver the data.

**The sheet is a duty to fill in, no permission** (taken). It asks for a group the person belongs to; no provision gives the institution a choice between two groups. A person of 65 belongs
to '65 i stariji' on the sheet as well, so ticking that box honours the sheet, čl. 7 and Obrazac 2. This is an inference: no sentence says which of the sheet's two groups is to be
ticked. Were the printed group '51 - 65' a leave to tick it, it would collide with čl. 7 (`conflict_if_free_choice`).
-/

namespace BihLaw.Findings.Bih3172

open BihLaw

/-- The four groups, in the order of the sheet. -/
inductive Group where
  | first
  | second
  | third
  | fourth
  deriving DecidableEq, Repr

/-- The groups as Obrazac 1 prints them. -/
def onSheet : Group → Nat → Prop
  | .first, a => 18 ≤ a ∧ a ≤ 30
  | .second, a => 31 ≤ a ∧ a ≤ 50
  | .third, a => 51 ≤ a ∧ a ≤ 65
  | .fourth, a => 65 ≤ a

/-- The groups of čl. 7 tač. 2 c) and of Obrazac 2. -/
def inRecord : Group → Nat → Prop
  | .first, a => 18 ≤ a ∧ a ≤ 30
  | .second, a => 31 ≤ a ∧ a ≤ 50
  | .third, a => 51 ≤ a ∧ a ≤ 64
  | .fourth, a => 65 ≤ a

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o načinu prikupljanja podataka o predmetima diskriminacije u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 51/23", article }

/-- Obrazac 1 with čl. 2 tač. b (quoted above). The situation is the submitter's age, the conduct the group ticked. Condition encoded: an age the groups cover (18 and over).
Compliant: a group of the sheet the person belongs to. -/
def sheet : Norm Nat Group :=
  { source := src "Obrazac 1"
    scope := fun a => 18 ≤ a
    deontic := .duty fun a g => onSheet g a }

/-- Čl. 7 tač. 2 c) (quoted above), under the same condition. Compliant: the group of the record the person belongs to. -/
def record : Norm Nat Group :=
  { source := src "čl. 7 tač. 2"
    scope := fun a => 18 ≤ a
    deontic := .duty fun a g => inRecord g a }

/-- At every age the group of čl. 7 is also a right group of the sheet. -/
theorem record_honours_sheet (g : Group) (a : Nat) (h : inRecord g a) : onSheet g a := by
  cases g <;> simp only [inRecord, onSheet] at h ⊢ <;> omega

theorem no_collision (a : Nat) : ¬ Collide sheet record a := by
  rintro ⟨⟨h, _⟩, _, hc⟩
  have key : ∃ g, inRecord g a := by
    have h' : 18 ≤ a := h
    by_cases h₁ : a ≤ 30
    · exact ⟨.first, h', h₁⟩
    by_cases h₂ : a ≤ 50
    · exact ⟨.second, by omega, h₂⟩
    by_cases h₃ : a ≤ 64
    · exact ⟨.third, by omega, h₃⟩
    · exact ⟨.fourth, by show 65 ≤ a; omega⟩
  obtain ⟨g, hg⟩ := key
  exact hc g ⟨record_honours_sheet g a hg, hg⟩

theorem not_genuine : ¬ GenuineConflict sheet record :=
  fun ⟨a, hg⟩ => no_collision a hg.1

/-! ## Control: the reading not taken -/

/-- The sheet as a leave to tick any printed group the person belongs to. -/
def sheetAsPermission : Norm Nat Group :=
  { sheet with deontic := .permission fun a g => onSheet g a }

/-- Then it would allow '51 - 65' for a person of 65, whom čl. 7 puts in '65 i stariji'; one act, the same conditions, no clause. -/
theorem conflict_if_free_choice : GenuineConflict sheetAsPermission record :=
  ⟨65,
    ⟨Norm.applies_of_no_exceptions rfl (by show 18 ≤ 65; omega), Norm.applies_of_no_exceptions rfl (by show 18 ≤ 65; omega),
      .third, by show 51 ≤ 65 ∧ 65 ≤ 65; omega, by show ¬ (51 ≤ 65 ∧ 65 ≤ 64); omega⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The two sets of groups part only at 65. -/
theorem part_only_at_65 (g : Group) (a : Nat) (h : onSheet g a) (hn : ¬ inRecord g a) : a = 65 := by
  cases g <;> simp only [inRecord, onSheet] at h hn <;> omega

end BihLaw.Findings.Bih3172
