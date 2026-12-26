import BihLaw.Defeasible

/-!
# BIH-2300: form 13 (Book of the use of the facsimile) in the FBiH: vertical A-4 (Pravilnik o kancelarijskom poslovanju čl. 92 st. 1 tač. d) vs the mark 'Format A – 3' on the form

Proved in MH-1745. Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 96/19, 91/23).

**The mark is a rule, not a caption.** The annex is a part of the rulebook (čl. 92 st. 5), the ban on departing from the prescribed size (st. 3) speaks of
what the whole rulebook prescribes, and for form 2, which no item of st. 1 names, only the mark ('Format 7 x 3 cm') gives a size.

**The mark means the size of the form as st. 1 does**, not that of a sheet folded into two A-4 pages: the other vertical A-4 forms (7, 8, 9, 10, 16) are marked
'A-4'. Form 13 is the only one of the 18 whose mark names another size than st. 1. It may be a slip (form 14, the next book on facsimiles, is A-3 in both
places), but nothing in the act says which of the two texts is wrong.
-/

namespace BihLaw.Findings.Bih2300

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
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

/-- čl. 92 st. 1 tač. d, for form 13: 'obrasci br. 7., 8., 9., 10., 13. i 16. u uspravnom formatu A-4'.
Binding on whoever prints the form: 'Pri štampanju obrazaca predviđenih ovim pravilnikom ne može se odstupiti od oblika, veličine, sadržine i
kvaliteta papira, koji su njime propisani' (st. 3).
The item is a list of forms, each named by its number; what it says of form 13 is the rule compared here. -/
def itemD : Norm Form Format :=
  { source := src "čl. 92 st. 1 tač. d"
    scope := fun f => f.number = 13
    deontic := .duty fun _ c => c = ⟨.a4, .vertical⟩ }

/-- Obrazac broj 13: 'Format A – 3'. The forms 'nalaze se u prilogu ovog pravilnika i čine njegov sastavni dio' (čl. 92 st. 5), and the same ban on departing from the prescribed size covers them. The mark names no
orientation, so none is required here. -/
def mark : Norm Form Format :=
  { source := src "Obrazac broj 13"
    scope := fun f => f.number = 13
    deontic := .duty fun _ c => c.size = .a3 }

/-- Witness: form 13 is printed. The article asks for A-4, the mark on the form for A-3, and one sheet has one size. Both provisions name this one form,
stand in one act and have no clause on priority. -/
theorem conflict : GenuineConflict itemD mark :=
  ⟨⟨13⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => absurd ((congrArg Format.size h.1).symm.trans h.2) (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The item read as one rule for its whole list. -/
def itemWhole : Norm Form Format :=
  { itemD with scope := fun f => f.number ∈ [7, 8, 9, 10, 13, 16] }

/-- The reading not taken: if the item is one general rule for a class of forms, the mark is the special rule for form 13 and prevails. The item names form
13 by its number, as the mark does, so it is not general towards it. -/
theorem settled_if_item_is_one_rule : Settled mark itemWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => by
        have h : t.number = 13 := h
        show t.number ∈ [7, 8, 9, 10, 13, 16]
        rw [h]; decide,
      ⟨9⟩, by show _ ∈ _; decide, by show ¬ _ = _; decide⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With the mark 'A-4' the form could be printed as both ask. -/
theorem no_clash_if_mark_is_a4 (f : Form) :
    ¬ Collide itemD { mark with deontic := .duty fun _ c => c.size = .a4 } f :=
  fun h => h.2.2 ⟨.a4, .vertical⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2300
