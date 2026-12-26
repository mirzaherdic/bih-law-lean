import BihLaw.Defeasible

/-!
# BIH-2303: act received later on a case already in the FBiH journal: only columns 3, 4 and 5 (Pravilnik o kancelarijskom poslovanju čl. 36 st. 7) vs its number and date in column 6 (Obrazac broj 5, instruction 6)

Proved in MH-1745. Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 96/19, 91/23).

* čl. 36 st. 7: 'Svi naknadno primljeni akti koji se odnose na isti predmet zavode se na taj način što se popunjavaju samo kolone 3, 4, 5, u okviru istog
  osnovnog broja, i to redom kojim su akti primljeni.'
* Obrazac broj 5, instruction 6: 'U kolonu broj 6 upisuje se broj i datum iz zaglavlja primljenog akta, ako taj broj postoji.'
* Čl. 36 st. 8: 'Djelovodnik predmeta i akata popunjava se na način objašnjen u uputi datoj u sastavu njegovog obrasca.' The form is a part of the rulebook
  (čl. 92 st. 5).

**The form gives column 6 to later acts too** (source PDF page 43, read on a rendering): under one case the columns 3, 4, 5 and 6 are
divided into rows, one for each sub-number, while the columns 1, 2 and 7 to 11 have one undivided cell. A sub-number belongs only to an act received later
(čl. 36 st. 5, instruction 3). So instruction 6 cannot be read as speaking of the first act alone, and columns 5 and 6 stand under one heading, the sender of the submission.

**The doubt: is the paragraph the special rule for later acts?** It names them and says 'samo'. But neither provision is narrower as written: the paragraph
also covers later acts without a number, the instruction also first acts (`conflict`). The order turns on how the instruction is divided, and the
two divisions point opposite ways: leave the number condition out and the paragraph is narrower and prevails (`settled_if_number_is_left_out`); take what the
form's rows say of later acts by itself and the instruction is narrower and prevails (`settled_if_rows_are_a_rule`). St. 8 sends to the
instructions for the whole journal without an exception for st. 7 and without saying which prevails, so it is no priority clause.
-/

namespace BihLaw.Findings.Bih2303

open BihLaw

/-- A received act being entered in the journal of cases and acts. -/
structure Entry where
  /-- it was received later and belongs to a case already in the journal -/
  later : Bool
  /-- its heading has a number (with its date) -/
  hasNumber : Bool
  deriving DecidableEq, Repr

/-- The columns of the journal filled in for this act, by number. -/
abbrev Filled := Nat → Prop

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

/-- čl. 36 st. 7: only columns 3, 4 and 5 are filled in for an act received later on the same case. -/
def onlyThree : Norm Entry Filled :=
  { source := src "čl. 36 st. 7"
    scope := fun s => s.later = true
    deontic := .duty fun _ c => ∀ k, c k ↔ k = 3 ∨ k = 4 ∨ k = 5 }

/-- Obrazac broj 5, instruction 6: the number and date from the heading of the received act are entered in column 6, 'ako taj broj postoji'. -/
def columnSix : Norm Entry Filled :=
  { source := src "Obrazac broj 5"
    scope := fun s => s.hasNumber = true
    deontic := .duty fun _ c => c 6 }

/-- Witness: a second letter of another body on a case already in the journal, with its own number and date. The paragraph leaves column 6 empty, the
instruction fills it. The conditions cross: a later act without a number falls only under the paragraph, a first act with one only under the instruction. -/
theorem conflict : GenuineConflict onlyThree columnSix :=
  ⟨⟨true, true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => absurd ((h.1 6).1 h.2) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false⟩) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := ⟨false, true⟩) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings that would settle it, and the cases without a collision -/

/-- Instruction 6 taken as a rule for every received act, its number condition left out. -/
def columnSixForAll : Norm Entry Filled :=
  { columnSix with scope := fun _ => True }

theorem settled_if_number_is_left_out : Settled onlyThree columnSixForAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, true⟩, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- What the form says of the rows for sub-numbers alone: a later act with a number has it in column 6. -/
def columnSixInRows : Norm Entry Filled :=
  { columnSix with scope := fun s => s.later = true ∧ s.hasNumber = true }

theorem settled_if_rows_are_a_rule : Settled columnSixInRows onlyThree :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, false⟩, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Only a later act with a number in its heading is caught between the two. -/
theorem collision_only_for_later_acts_with_number (s : Entry) (h : Collide onlyThree columnSix s) :
    s.later = true ∧ s.hasNumber = true :=
  ⟨h.1.1, h.2.1.1⟩

end BihLaw.Findings.Bih2303
