import BihLaw.Defeasible

/-!
# BIH-1932 (rejected): the head's own use of the facsimile in Zapadnohercegovački kanton: 'se posebno ne evidentira u skladu s odredbama ovog pravilnika' (FBiH Pravilnik o kancelarijskom poslovanju čl. 56 st. 7) and the record in the Book (ŽZH Pravilnik o uredskom poslovanju čl. 67 st. 3)

Rejected in MH-1400. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

* Federal čl. 56 st. 7: 'Ukoliko rukovodilac … svojeručno koristi faksimil, upotreba faksimila se posebno ne evidentira u skladu s odredbama ovog pravilnika, ali
  je rukovodilac dužan staviti svoj paraf-potpis na arhivski primjerak akta koji ostaje u organu.'
* Cantonal čl. 67 st. 3: 'Ako rukovoditelj osobno koristi faksimil kao zamjenu za svojeručni potpis, rukovoditelj će evidentirati upotrebu faksimila sukladno
  članku 70. ovog pravilnika'; čl. 70 st. 5: the head signs the copy that stays with the body.

**Reading followed.** The federal sentence takes the head's own use out of the recording that 'ovaj pravilnik' prescribes for the authorised person (čl. 56
st. 1 to 6). It limits itself to that rulebook and does not say that a record which another regulation wants may be left out or is forbidden. Čl. 54 st. 2 of the
same rulebook has the head record such a use at once, so a record by the head is nothing it wants to prevent. What čl. 56 st. 7 orders is the initials on
the archive copy. An entry in the Book and the signature on that copy meet both rulebooks (`both_honoured`).

**Readings not followed.** The entry is forbidden (`genuine_if_forbidden`), or the head is left free not to record against any other rule
(`genuine_if_free`): genuine conflicts. The words 'u skladu s odredbama ovog pravilnika' and čl. 54 st. 2 speak against both.

**BIH-1910** (čl. 54 st. 2 against čl. 56 st. 7) is not touched: there both sentences are rules of the one rulebook, so its own release from recording meets
its own duty to record.

Several acts in one file (federal čl. 56 st. 8, an official note) are left out of the situation type.
-/

namespace BihLaw.Findings.Bih1932

open BihLaw

/-- The head of a body in the canton uses the facsimile on one act that may carry it. -/
structure Use where
  /-- 'svojeručno', 'osobno': the head, not the authorised person -/
  byHead : Bool
  deriving DecidableEq, Repr

structure Conduct where
  /-- an entry in the Book of the use of the facsimile -/
  bookEntry : Bool
  /-- the head's initials or signature on the copy that stays with the body -/
  signedCopy : Bool
  deriving DecidableEq, Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 56 st. 7 as read here: no entry is asked for by this rulebook; the head initials the archive copy. -/
def fbihInitials : Norm Use Conduct :=
  { source := fbih "čl. 56 st. 7"
    enacted := 20191228
    scope := fun u => u.byHead = true
    deontic := .duty fun _ c => c.signedCopy = true }

/-- Cantonal čl. 67 st. 3 with čl. 70 st. 5 (quoted above). -/
def cantonRecord : Norm Use Conduct :=
  { source := canton "čl. 67 st. 3, čl. 70 st. 5"
    enacted := 20210214
    scope := fun u => u.byHead = true
    deontic := .duty fun _ c => c.bookEntry = true ∧ c.signedCopy = true }

/-- An entry and the signature on the copy meet both. -/
theorem both_honoured (u : Use) : ¬ Collide fbihInitials cantonRecord u :=
  fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl, rfl⟩

/-- **The rejection.** -/
theorem not_genuine : ¬ GenuineConflict fbihInitials cantonRecord :=
  fun ⟨u, h, _⟩ => both_honoured u h

/-! ## The readings not taken -/

/-- Čl. 56 st. 7 as a ban on the entry. -/
def fbihForbids : Norm Use Conduct :=
  { fbihInitials with deontic := .duty fun _ c => c.bookEntry = false ∧ c.signedCopy = true }

theorem genuine_if_forbidden : GenuineConflict fbihForbids cantonRecord :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion (h.1.1.symm.trans h.2.1)⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Čl. 56 st. 7 as leave not to record, whatever another regulation says. -/
def fbihFrees : Norm Use Conduct :=
  { fbihInitials with deontic := .permission fun _ c => c.signedCopy = true }

theorem genuine_if_free : GenuineConflict fbihFrees cantonRecord :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨false, true⟩, rfl, fun h => Bool.noConfusion h.1⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1932
