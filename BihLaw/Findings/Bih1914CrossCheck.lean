import BihLaw.Defeasible

/-!
# BIH-1914, second formalization (MH-1738): the format of form 15

Written without sight of the first module. Read in `corpus/`: Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji
Zapadnohercegovačkoj (1/21), čl. 1–3, 67–73, 98–102, 107–109 and Obrasci 11, 15 and 16.

* **Čl. 98 st. 1**: "Obrasci predviđeni ovim pravilnikom izrađuju se u sljedećim formatima, i to: … d) obrasci broj 5, 6, 9, 13, 14 i 15
  u okomitom formatu A-4, e) obrasci broj 11 i 15 u vodoravnom formatu A-5".
* **Čl. 99 st. 1**: "Pri tiskanju obrazaca predviđenih ovim pravilnikom ne može se odstupiti od oblika, veličine, sadržaja i kvalitete
  papira, koji su propisani ovim pravilnikom." So each item is a duty, not a choice.
* Form 15 is the Book of the use of the facsimile (čl. 70 st. 7).

**Not decided elsewhere in the act.** The form itself (part of the rulebook, čl. 100) is marked 'Format A - 3', which is neither
format. Item e) probably meant form 16: čl. 98 gives that form no format, and it is marked 'Format A- 5'. That explains the slip but
the published text says 15 in both items.
-/

namespace BihLaw.Findings.Bih1914CrossCheck

inductive Size where
  | a3
  | a4
  | a5
  /-- a size given in centimetres -/
  | other
  deriving DecidableEq

inductive Orientation where
  /-- okomiti -/
  | vertical
  /-- vodoravni -/
  | horizontal
  deriving DecidableEq

/-- The format in which a copy of the form is made. -/
structure Format where
  size : Size
  orientation : Orientation
  deriving DecidableEq

/-- A copy of a form being made. -/
structure Making where
  /-- the form is one the rulebook provides for -/
  ofThisRulebook : Bool
  /-- its number -/
  number : Nat

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
    article := article }

/-- Čl. 98 st. 1 tač. d: forms 5, 6, 9, 13, 14 and 15 'u okomitom formatu A-4'; binding by čl. 99 st. 1. -/
def itemD : Norm Making Format :=
  { source := rulebook "čl. 98 st. 1 tač. d"
    scope := fun s => s.ofThisRulebook = true ∧ s.number ∈ [5, 6, 9, 13, 14, 15]
    deontic := .duty fun _ f => f = ⟨.a4, .vertical⟩ }

/-- Čl. 98 st. 1 tač. e: forms 11 and 15 'u vodoravnom formatu A-5'; binding by čl. 99 st. 1. -/
def itemE : Norm Making Format :=
  { source := rulebook "čl. 98 st. 1 tač. e"
    scope := fun s => s.ofThisRulebook = true ∧ s.number ∈ [11, 15]
    deontic := .duty fun _ f => f = ⟨.a5, .horizontal⟩ }

/-- One act and no clause on priority; form 5 is only in d) and form 11 only in e), so neither item is special. -/
theorem unsettled : ¬ Settled itemD itemE ∧ ¬ Settled itemE itemD :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, 5⟩) ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide)))
    (not_moreSpecific_of (t := ⟨true, 11⟩) ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An office of the canton has form 15 made. -/
def witness : Making := { ofThisRulebook := true, number := 15 }

/-- **Item d) against item e).** The Book of the use of the facsimile has to be made upright in A-4 and lying in A-5. -/
theorem conflict : GenuineConflict itemD itemE := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩, unsettled⟩
  intro f ⟨h1, h2⟩
  exact absurd (h1.symm.trans h2) (by decide)

/-! ## Controls -/

/-- Form 15 is the only form in both items. -/
theorem collision_only_for_form_15 (s : Making) (h : Collide itemD itemE s) : s.number = 15 := by
  have hd : s.number ∈ [5, 6, 9, 13, 14, 15] := h.1.1.2
  have he : s.number ∈ [11, 15] := h.2.1.1.2
  simp at hd he
  omega

/-- The mark on form 15 ('Format A - 3') agrees with neither item, whatever the orientation. -/
theorem mark_on_form_fits_neither (o : Orientation) :
    (⟨.a3, o⟩ : Format) ≠ ⟨.a4, .vertical⟩ ∧ (⟨.a3, o⟩ : Format) ≠ ⟨.a5, .horizontal⟩ := by
  cases o <;> decide

end BihLaw.Findings.Bih1914CrossCheck
