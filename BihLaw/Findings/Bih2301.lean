import BihLaw.Defeasible

/-!
# BIH-2301: form 14 (Register of made facsimiles) in Zapadnohercegovački kanton: vertical A-4 (Pravilnik o uredskom poslovanju čl. 98 st. 1 tač. d) vs the mark 'Format A - 3' on the form

Proved in MH-1745. Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 1/21).

**The mark is a rule, not a caption.** The annex is a part of the rulebook (čl. 100), the ban on departing from the prescribed size (čl. 99 st. 1) speaks of
what the whole rulebook prescribes, and for form 16, which no item of čl. 98 st. 1 names, only the mark ('Format A- 5') gives a size.

**The mark means the size of the form as čl. 98 does**, not that of a sheet folded into two A-4 pages: the other vertical A-4 forms (5, 6, 9, 13) are marked
'A-4'. The federal rulebook has this register in A-3 (its čl. 61 st. 4), so the article may be the slip; nothing in the cantonal
act says which text is wrong. BIH-1923 rejected a conflict of the cantonal article with the federal rule because of this mark, and left the contradiction
inside the cantonal act to this finding. The register is kept on form 14 by čl. 68 st. 4.
-/

namespace BihLaw.Findings.Bih2301

open BihLaw

/-- One of the forms the rulebook provides for, being printed. -/
structure Form where
  number : Nat
  deriving DecidableEq, Repr

inductive Size where
  | a3
  | a4
  | a5
  /-- a size given in centimetres -/
  | other
  deriving DecidableEq, Repr

inductive Orientation where
  | vertical
  | horizontal
  deriving DecidableEq, Repr

/-- The format in which the form is printed. -/
structure Format where
  size : Size
  orientation : Orientation
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- čl. 98 st. 1 tač. d, for form 14: 'obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu A-4'.
Binding on whoever prints the form: 'Pri tiskanju obrazaca predviđenih ovim pravilnikom ne može se odstupiti od oblika, veličine, sadržaja i
kvalitete papira, koji su propisani ovim pravilnikom' (čl. 99 st. 1).
The item is a list of forms, each named by its number; what it says of form 14 is the rule compared here. -/
def itemD : Norm Form Format :=
  { source := src "čl. 98 st. 1 tač. d"
    scope := fun f => f.number = 14
    deontic := .duty fun _ c => c = ⟨.a4, .vertical⟩ }

/-- Obrazac broj 14: 'Format A - 3'. The forms 'nalaze se u prilogu ovog pravilnika i čine njegov sastavni dio' (čl. 100), and the same ban on departing from the prescribed size covers them. The mark names no
orientation, so none is required here. -/
def mark : Norm Form Format :=
  { source := src "Obrazac broj 14"
    scope := fun f => f.number = 14
    deontic := .duty fun _ c => c.size = .a3 }

/-- Witness: form 14 is printed. The article asks for A-4, the mark on the form for A-3, and one sheet has one size. Both provisions name this one form,
stand in one act and have no clause on priority. -/
theorem conflict : GenuineConflict itemD mark :=
  ⟨⟨14⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => absurd ((congrArg Format.size h.1).symm.trans h.2) (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The item read as one rule for its whole list. -/
def itemWhole : Norm Form Format :=
  { itemD with scope := fun f => f.number ∈ [5, 6, 9, 13, 14, 15] }

/-- The reading not taken: if the item is one general rule for a class of forms, the mark is the special rule for form 14 and prevails. The item names form
14 by its number, as the mark does, so it is not general towards it. -/
theorem settled_if_item_is_one_rule : Settled mark itemWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => by
        have h : t.number = 14 := h
        show t.number ∈ [5, 6, 9, 13, 14, 15]
        rw [h]; decide,
      ⟨5⟩, by show _ ∈ _; decide, by show ¬ _ = _; decide⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With the mark 'A-4' the form could be printed as both ask. -/
theorem no_clash_if_mark_is_a4 (f : Form) :
    ¬ Collide itemD { mark with deontic := .duty fun _ c => c.size = .a4 } f :=
  fun h => h.2.2 ⟨.a4, .vertical⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2301
