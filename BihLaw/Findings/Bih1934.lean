import BihLaw.Defeasible

/-!
# BIH-1934 (rejected): files sent to one address on one day in Zapadnohercegovački kanton: 'stavljaju se u jedan koverat' (FBiH Pravilnik o kancelarijskom poslovanju čl. 71 st. 1) and 'mogu se staviti u jednu kovertu' (ŽZH Pravilnik o uredskom poslovanju čl. 84 st. 1)

Rejected in MH-1400. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

* Federal čl. 71 st. 1: 'Predmeti ili akti koji se istog dana upućuju na istu adresu, stavljaju se u jedan koverat.'
* Cantonal čl. 84 st. 1: 'Predmeti ili akti koji se istog dana upućuju na istu adresu mogu se staviti u jednu kovertu.'

**Reading followed.** The cantonal sentence allows one thing in words, the common envelope, and that is what the federal one orders. A registry that uses one envelope
does what both say (`not_genuine`). The cantonal text names no separate envelopes as a choice the registry keeps; it only does not order the common one. A
stricter rule of another regulation in the space it leaves open does not contradict it. BIH-1927 differs: there the cantonal rule names the
alternative the federal one excludes ('može biti jedna za sve …, a može se voditi i za svaku').

**Reading not followed.** 'Mogu' also guarantees the freedom to send the files separately: then the federal duty forbids what the canton allows
(`genuine_if_free_choice`).

Materials that do not fit in an envelope (st. 3 of both) are left out of the situation type.
-/

namespace BihLaw.Findings.Bih1934

open BihLaw

/-- Files or acts sent to one address on one day that fit in one envelope. -/
structure Dispatch where
  /-- how many there are -/
  items : Nat
  deriving DecidableEq, Repr

structure Packing where
  oneEnvelope : Bool
  deriving DecidableEq, Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 71 st. 1 (quoted above). -/
def fbihOne : Norm Dispatch Packing :=
  { source := fbih "čl. 71 st. 1"
    enacted := 20191228
    scope := fun d => 2 ≤ d.items
    deontic := .duty fun _ p => p.oneEnvelope = true }

/-- Cantonal čl. 84 st. 1 (quoted above): the common envelope is allowed. -/
def cantonMayJoin : Norm Dispatch Packing :=
  { source := canton "čl. 84 st. 1"
    enacted := 20210214
    scope := fun d => 2 ≤ d.items
    deontic := .permission fun _ p => p.oneEnvelope = true }

/-- **The rejection**: what the cantonal rule allows is what the federal one orders. -/
theorem not_genuine : ¬ GenuineConflict fbihOne cantonMayJoin :=
  fun ⟨_, ⟨_, _, _, hp, hn⟩, _⟩ => hn hp

/-! ## The reading not taken -/

/-- 'Mogu' as a free choice between one envelope and several. -/
def cantonFreeChoice : Norm Dispatch Packing :=
  { cantonMayJoin with deontic := .permission fun _ _ => True }

/-- Witness: a cantonal ministry sends two decisions to one company on one day in two envelopes. -/
theorem genuine_if_free_choice : GenuineConflict fbihOne cantonFreeChoice :=
  ⟨⟨2⟩, ⟨Norm.applies_of_no_exceptions rfl (Nat.le_refl 2), Norm.applies_of_no_exceptions rfl (Nat.le_refl 2),
    ⟨false⟩, trivial, fun h => Bool.noConfusion h⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1934
