import BihLaw.Defeasible

/-!
# BIH-1935: return of a finished file to the registry in Zapadnohercegovački kanton: through the internal delivery book or the electronic document management system (FBiH Pravilnik o kancelarijskom poslovanju čl. 62 st. 1) vs through the internal delivery book (ŽZH Pravilnik o uredskom poslovanju čl. 74 st. 1)

Proved in MH-1400. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each). The
words on the electronic system are from 91/23 čl. 10, in force on 2. 12. 2023.

Modelling choices.
* Situation: a case officer has finished a file and returns it to the registry. Conduct: whether the return is entered in the internal delivery book, and whether it
  is made through the system.
* 'Putem interne dostavne knjige, odnosno putem elektronskog sistema' names two ways; the second is open to a body that has the system. If 'odnosno' gives the
  system to electronic files and the book to paper ones, the pair still collides for electronic files, and the witness is one (`conflict_if_divided_by_form`).
* The cantonal rule covers electronic files too: its 'predmet' is a set of 'pismena' and 'dokumenti', which may be electronic (čl. 5 tač. f, g, i), and čl. 22 st. 3
  speaks of files in electronic form.
* The internal delivery book is an auxiliary book (cantonal čl. 10 st. 3 tač. a); čl. 22 allows electronic keeping for the basic books only. So a trace of the
  return in the system is not an entry in the cantonal book. If it counted as one, nothing would collide (`no_collision_if_system_is_the_book`).
* An officer who uses the book, or both, meets both rulebooks; the conflict is in the way the federal one opens and the cantonal one does not.
* Whether the Federation may prescribe the office work of cantonal and municipal bodies is the doubt of BIH-1455; it is not modelled. Cantonal čl. 108 ends
  the application of other office-work regulations in the canton; a cantonal minister cannot do that to a federal one, so it decides nothing here.
-/

namespace BihLaw.Findings.Bih1935

open BihLaw

/-- A finished file in an administrative body of the canton, returned to its registry. -/
structure FinishedFile where
  /-- the body has an 'elektronski sistem za upravljanje dokumentima' -/
  bodyHasSystem : Bool
  /-- the file is in electronic form -/
  electronic : Bool
  deriving DecidableEq, Repr

structure Return where
  /-- entered in the internal delivery book -/
  book : Bool
  /-- made through the electronic system -/
  system : Bool
  deriving DecidableEq, Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 62 st. 1: "Službenik ovlašten za rješavanje predmeta i akata dužan je sve riješene predmete i akte vratiti pisarnici putem interne dostavne knjige,
odnosno putem elektronskog sistema za upravljanje dokumentima." Either way is allowed, the second where the body has the system. -/
def fbihTwoWays : Norm FinishedFile Return :=
  { source := fbih "čl. 62 st. 1"
    enacted := 20191228
    scope := fun _ => True
    deontic := .permission fun f r => r.book = true ∨ (f.bodyHasSystem = true ∧ r.system = true) }

/-- Cantonal čl. 74 st. 1: "Uposlenik obrađivač predmeta dužan je predmet nakon obrade vratiti pisarnici putem interne dostavne knjige." -/
def cantonBook : Norm FinishedFile Return :=
  { source := canton "čl. 74 st. 1"
    enacted := 20210214
    scope := fun _ => True
    deontic := .duty fun _ r => r.book = true }

/-- The rules collide exactly in bodies that have the system. -/
theorem collide_iff (f : FinishedFile) : Collide fbihTwoWays cantonBook f ↔ f.bodyHasSystem = true := by
  constructor
  · intro ⟨_, _, _, hp, hn⟩
    exact hp.elim (fun h => absurd h hn) (fun h => h.1)
  · intro h
    exact ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      ⟨false, true⟩, Or.inr ⟨h, rfl⟩, fun hb => Bool.noConfusion hb⟩

/-- The witness in words: a cantonal ministry has a document management system, and its case officer returns a finished electronic file to the registry through it,
with no entry in the internal delivery book. The federal rulebook allows that; the cantonal one obliges the officer to use the book. The rulebooks belong
to two legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict fbihTwoWays cantonBook :=
  ⟨⟨true, true⟩, (collide_iff _).mpr rfl, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- 'Odnosno' as dividing the files: electronic ones through the system, the others through the book. -/
def fbihByForm : Norm FinishedFile Return :=
  { fbihTwoWays with
    deontic := .permission fun f r => if f.electronic then f.bodyHasSystem = true ∧ r.system = true else r.book = true }

theorem conflict_if_divided_by_form : GenuineConflict fbihByForm cantonBook :=
  ⟨⟨true, true⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    ⟨false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not taken: a return through the system counts as made through the book. -/
def cantonBookOrSystem : Norm FinishedFile Return :=
  { cantonBook with deontic := .duty fun _ r => r.book = true ∨ r.system = true }

theorem no_collision_if_system_is_the_book (f : FinishedFile) : ¬ Collide fbihTwoWays cantonBookOrSystem f :=
  fun ⟨_, _, _, hp, hn⟩ => hn (hp.elim Or.inl fun h => Or.inr h.2)

end BihLaw.Findings.Bih1935
