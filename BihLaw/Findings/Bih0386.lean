import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0386: the space for visits to patients, optional (čl. 20 st. 4) and required (čl. 20 st. 6)

Unsko-sanski kanton, Pravilnik o uvjetima za rad Kantonalne bolnice (Službeni glasnik Unsko-sanskog kantona
21/17, 24/20), čl. 20 (Uvjeti za prostor):

* st. 2: "Bolnica mora imati najmanje: …" (the spaces every hospital must have);
* st. 4: "Bolnica može imati i prostor za prehranu i dnevni boravak pacijenta, te prostor za posjet pacijenta."
* st. 6: "Osim uvjeta iz stava 1. ovog člana bolnica mora imati i dodatno: • prostor za posjet pacijenta,
  • prostor za depoziciju leša (mrtvačnicu)."

The addressee of both is "bolnica", the cantonal hospital (čl. 1: "uvjeti … koje treba ispunjavati kantonalna
bolnica (u daljem tekstu bolnica)"); neither paragraph adds a condition. St. 6's "Osim uvjeta iz stava 1." refers
to st. 1, the sanitary conditions of čl. 4–19; it names no category of hospital.

**The reading taken.** In an article that lists what the hospital "mora imati najmanje" (st. 2) and "mora imati i
dodatno" (st. 6), st. 4's "može imati i" lists spaces that are not conditions: the hospital may have them or do
without them (the facultative reading). That is the only reading that gives st. 4 an effect; read as a bare
permission to have the space, st. 4 would say nothing a rulebook of minimum conditions needs to say. On this reading
a hospital without a space for visits to patients is lawful by st. 4 and fails a condition of st. 6
(`conflict`). On the weak reading the two never collide (`weak_no_collision`); it is stated, not taken.

The mortuary of st. 6 is not part of the finding (st. 7 says how it may be provided), nor the dining and day-stay
space of st. 4 (st. 6 does not name it).
-/

namespace BihLaw.Findings.Bih0386

open BihLaw

/-- The cantonal hospital whose spaces are checked (čl. 1). The rulebook governs the one hospital and neither
paragraph distinguishes cases, so the situation carries no field. -/
structure Hospital where

/-- The hospital's choice for the space the paragraphs name. -/
structure Spaces where
  /-- "prostor za posjet pacijenta" -/
  visitSpace : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pravilnik o uvjetima za rad Kantonalne bolnice",
    gazette := "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20", article }

/-- čl. 20 st. 4: "Bolnica može imati i … prostor za posjet pacijenta."

Conditions encoded: none beyond the hospital (čl. 1). Allows (facultative reading): having the space or doing
without it. -/
def optional : Norm Hospital Spaces :=
  { source := src "čl. 20 st. 4",
    scope := fun _ => True,
    deontic := .permission fun _ _ => True }

/-- čl. 20 st. 6: "Osim uvjeta iz stava 1. ovog člana bolnica mora imati i dodatno: • prostor za posjet
pacijenta, …"

Conditions encoded: none beyond the hospital (čl. 1; "Osim uvjeta iz stava 1." adds to st. 1, it does not
restrict). Compliant: the hospital has the space. -/
def required : Norm Hospital Spaces :=
  { source := src "čl. 20 st. 6",
    scope := fun _ => True,
    deontic := .duty fun _ c => c.visitSpace = true }

/-- The cantonal hospital. -/
def hospital : Hospital := {}

/-- The hospital has no space for visits to patients: st. 4 allows that, st. 6 forbids it. -/
theorem collide : Collide optional required hospital :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    ⟨{ visitSpace := false }, trivial, by decide⟩⟩

/-- The witness: the cantonal hospital, which has no space for visits to patients. Both paragraphs govern it
with no further condition; st. 4 allows it to do without the space, st. 6 requires the space. Both are
paragraphs of one article with the same conditions and no clause on priority, so neither specialis nor posterior
nor an express clause decides (`unsettled_within_act`). -/
theorem conflict : GenuineConflict optional required :=
  ⟨hospital, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The weak reading of st. 4: the hospital may have the space (a permission to have it only). -/
def optionalWeak : Norm Hospital Spaces :=
  { optional with deontic := .permission fun _ c => c.visitSpace = true }

/-- Control: on the weak reading there is no collision anywhere. -/
theorem weak_no_collision (s : Hospital) : ¬ Collide optionalWeak required s := by
  intro ⟨_, _, c, ha, hn⟩
  exact hn ha

end BihLaw.Findings.Bih0386
