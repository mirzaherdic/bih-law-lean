import BihLaw.Defeasible

/-!
# BIH-1031, cross-check: composition of the governing board of a public preschool institution (Goražde)

Second formalization, written from the claim and the articles only (MH-1212).
-/

namespace BihLaw.Findings.Bih1031CrossCheck

/-- Where the institution works. The state law binds every education authority and every registered
institution in BiH (čl. 3), the cantonal law the area of the canton (čl. 1 st. 1). -/
inductive Place where
  | bpkGorazde
  | elsewhereInBiH
  | abroad
  deriving DecidableEq

structure Institution where
  place : Place
  /-- 'javna predškolska ustanova' -/
  isPublic : Bool

/-- The board chosen: how many members come from each of the three groups. -/
structure Board where
  founder : Nat
  parents : Nat
  staff : Nat

/-- Cantonal law čl. 55 st. 1: 'Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor, koji ima pet
članova'; st. 2: 'Članovi upravnog odbora biraju se na osnovu javnog konkursa po principu paritetne zastupljenosti
i to jedan član iz reda osnivača, dva člana iz reda roditelja i dva člana iz reda stručnog osoblja'. -/
def canton : Norm Institution Board :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
        act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14"
        article := "čl. 55" }
    enacted := 20091230
    scope := fun s => s.place = .bpkGorazde ∧ s.isPublic = true
    deontic := .duty fun _ b => b.founder = 1 ∧ b.parents = 2 ∧ b.staff = 2 ∧
      b.founder + b.parents + b.staff = 5 }

/-- State law čl. 36 st. 1: 'Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor'; st. 2: 'Članovi
upravnog odbora biraju se na osnovu javnog konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja
i stručnog osoblja predškolske ustanove u skladu s procedurom koja se utvrđuje propisima i aktima koje donose
nadležne obrazovne vlasti'. Parity of the three is read as the same number of members each, the word's ordinary
meaning; the authorities' regulations are left the procedure, not the ratio. Čl. 3 binds the cantons'
authorities and the institutions; čl. 51 had the cantons align their laws. -/
def state : Norm Institution Board :=
  { source :=
      { jurisdiction := .state, rank := .law
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
        gazette := "Službeni glasnik BiH 88/07"
        article := "čl. 36 st. 2" }
    enacted := 20071121
    scope := fun s => s.place ≠ .abroad ∧ s.isPublic = true
    deontic := .duty fun _ b => 0 < b.founder ∧ b.founder = b.parents ∧ b.parents = b.staff }

/-- Any public preschool institution in the canton: its board must have one member from the founder and two from each of
the other groups, and also as many from the founder as from each of them. The cantonal text calls its own numbers
parity, but no clause makes it give way to the framework law or the reverse. -/
theorem conflict : GenuineConflict canton state := by
  refine ⟨⟨.bpkGorazde, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  intro b ⟨h, h'⟩
  have h1 := h.1
  have h2 := h.2.1
  have h3 := h'.2.1
  omega

/-- The numbers of čl. 55 cannot be repaired by another split: no board of five has equal parts. -/
theorem no_parity_of_five (b : Board) (h5 : b.founder + b.parents + b.staff = 5) :
    ¬ (b.founder = b.parents ∧ b.parents = b.staff) := by
  omega

end BihLaw.Findings.Bih1031CrossCheck
