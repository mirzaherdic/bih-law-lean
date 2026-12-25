import BihLaw.Defeasible

/-!
# BIH-1901: cover of a refugee's travel document: 'BOSNA I HERCEGOVINA' first (state Zakon o putnim ispravama čl. 7a st. 1) vs 'PUTNA ISPRAVA' first and the state's name last (rulebook 65/16 čl. 2 tač. c)

Proved in MH-1392. State Zakon o putnim ispravama Bosne i Hercegovine (ZPI; 4/97 … 60/13), Pravilnik o putnoj ispravi za izbjeglice (Službeni glasnik BiH
65/16, in force 10. 9. 2016).

* ZPI čl. 7a st. 1 tač. 2: 'prednja strana korica sadrži sljedećim redom: a) riječi: “BOSNA I HERCEGOVINA” b) riječi: “PUTNA ISPRAVA”, c) riječi:
  “(Konvencija od 28. jula 1951.)”, d) oznaka za elektronsku putnu ispravu.'
* Rulebook čl. 2 tač. c: 'Prednja strana korica sadrži riječi slijedećim redoslijedom: 1) "PUTNA ISPRAVA" 2) "(Konvencija od 28.jula 1951) " 3) "BOSNA I
  HERCEGOVINA".'

**What clashes.** Only the order of the words. The rulebook orders the *words* ('sadrži riječi'), so its silence on the mark of an electronic document forbids
nothing: a cover with the mark can satisfy it (`mark_is_compatible`), and the mark is no part of the conflict.

**Authority.** The Zakon o azilu čl. 81 st. 2 lets the Ministry of Civil Affairs prescribe the document's 'formu, sadržaj'; so does ZPI čl. 8a st. 2 ('Oblik,
sadržaj i minimalne zaštitne elemente'). Neither empowers it to depart from the order the law fixes, and čl. 75 of the asylum law calls the document one
'propisanu … Zakonom o putnim ispravama BiH'. The rulebook for stateless persons of the same day follows the law's order (its čl. 2 st. 2; ZPI čl. 7b).

The repetition of the words in four language versions (ZPI čl. 7a st. 2, rulebook čl. 2 tač. d) is left out: it is the same in both.
-/

namespace BihLaw.Findings.Bih1901

open BihLaw

/-- A form of the travel document for refugees to be printed. Neither provision has a further condition. -/
structure Form where
  deriving DecidableEq, Repr

/-- What stands on the front cover. -/
inductive Element where
  | stateName
  | travelDocument
  | convention
  | electronicMark
  deriving DecidableEq, Repr

/-- Words, as against the mark (a sign). -/
def Element.isWords : Element → Bool
  | .electronicMark => false
  | _ => true

/-- The front cover, read from the top. -/
abbrev Cover := List Element

/-- ZPI čl. 7a st. 1 tač. 2 (quoted above): the four elements in this order. -/
def law : Norm Form Cover :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article := "čl. 7a st. 1" }
    enacted := 19971231
    scope := fun _ => True
    deontic := .duty fun _ c => c = [.stateName, .travelDocument, .convention, .electronicMark] }

/-- Rulebook čl. 2 tač. c (quoted above): the words on the cover stand in this order. Nothing is said of the mark. -/
def rulebook : Norm Form Cover :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za izbjeglice", gazette := "Službeni glasnik BiH 65/16",
        article := "čl. 2 tač. c" }
    enacted := 20160910
    scope := fun _ => True
    deontic := .duty fun _ c => c.filter Element.isWords = [.travelDocument, .convention, .stateName] }

/-- Witness: any form of the travel document for refugees. A cover in the law's order starts its words with the state's name; the rulebook puts the state's
name last. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨⟨⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun c h => by
        obtain ⟨h1, h2⟩ := h
        have h1' : c = [.stateName, .travelDocument, .convention, .electronicMark] := h1
        subst h1'
        exact absurd h2 (by decide)⟩,
    unsettled_of_rank_ne (by simp [law, rulebook]) (fun h => h) (fun h => h)⟩

/-- A cover in the rulebook's order that also bears the mark meets the rulebook: the missing mention of the mark is no clash. -/
theorem mark_is_compatible :
    ([.travelDocument, .convention, .stateName, .electronicMark] : Cover).filter Element.isWords = [.travelDocument, .convention, .stateName] := by
  decide

end BihLaw.Findings.Bih1901
