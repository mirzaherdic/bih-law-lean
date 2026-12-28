import BihLaw.Findings.Bih2811

/-!
# BIH-2813: the Regulatory Agency for Communications sets the fine itself, up to 150.000 KM (state Zakon o komunikacijama čl. 46 st. 3 tač. d) vs an authorised body may impose only a fixed, computed or lowest fine (state Zakon o prekršajima čl. 27 st. 2): no genuine conflict

Formalized in MH-2681. **Rejected**, for the reason of BIH-2811; the regime of the Agency's fines and the decision AP 4275/11 are in `BihLaw/Findings/Bih2811.lean`.
Here the decision is directly in point: the Agency itself had set 20.000 KM by its own decision, the broadcaster objected that only a misdemeanour court could fine
(§ 20), and the Court found the Agency's power and procedure lawful (§§ 37, 39, 40, 53).

* ZP čl. 26 st. 1: an authorised body starts proceedings 'a) izdavanjem prekršajnog naloga; ili b) podnošenjem zahtjeva … nadležnom sudu'.
* ZP čl. 27 st. 2: 'Prekršajni nalog se može izdati samo u slučajevima kada odgovarajući zakon ili drugi propis određuje fiksnu novčanu kaznu, kada novčana kazna može
  biti izračunata korištenjem matematičke formule, ili kada ovlašteni organ odluči da izrekne minimalnu novčanu kaznu …'

Čl. 46 sets no lowest fine. For the control the least amount an order could impose is taken from ZP čl. 19 st. 2 (30, 50 or 500 KM), the reading that leaves the
most room. The overview of breaches and fines that the Council of Ministers adopts (čl. 46 st. 3 tač. d, last sentence) was not found; where it fixed an amount an order
would be possible, so the control speaks of a breach for which it fixes none.
-/

namespace BihLaw.Findings.Bih2813

open BihLaw BihLaw.Findings.Bih2811

structure Decision where
  /-- a court fixes the fine at the body's request; otherwise the body itself -/
  byCourt : Bool
  /-- in KM -/
  amount : Nat
  deriving Repr

/-- The least fine of ZP čl. 19 st. 2, in KM. -/
def least : Offender → Nat
  | .natural => 30
  | .trader => 30
  | .responsible => 50
  | .legal => 500

/-- ZKom čl. 46 st. 3 tač. d as a power: the Agency itself sets any amount up to the ceiling. -/
def agencyFines : Norm Case Decision :=
  { source := zkomSource "čl. 46 st. 3 tač. d"
    enacted := 20031029
    scope := fun c => c.breach = .communications
    deontic := .permission fun c d => d.byCourt = false ∧ d.amount ≤ zkomCap c }

/-- ZP čl. 27 st. 2 with čl. 26 st. 1, read alone, for fines that are neither fixed nor computed. -/
def orderAlone : Norm Case Decision :=
  { source := zpSource "čl. 27 st. 2"
    enacted := 20070612
    scope := fun _ => True
    deontic := .duty fun c d => d.byCourt = false → d.amount = least c.offender }

/-- The same as read here. -/
def order : Norm Case Decision := { orderAlone with exceptions := [agencyRegime] }

/-- **Rejection.** -/
theorem not_genuine : ¬ GenuineConflict agencyFines order :=
  not_genuine_of_regime (fun _ h => h) (by simp [order])

/-- An operator that is a legal person breaches its licence for the first time. -/
def witness : Case := { offender := .legal, breach := .communications, repeated := false, taxOrCustoms := false }

/-- Control: did the ZP reach these fines, the pair would be genuine. The Agency fines the operator 60.000 KM by its own decision. -/
theorem conflict_if_misdemeanour_law_applies : GenuineConflict agencyFines orderAlone :=
  genuine_of_earlier_special (c := witness)
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      ⟨false, 60000⟩, ⟨rfl, by decide⟩, fun h => absurd (h rfl) (by decide)⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun _ _ => trivial, { witness with breach := .otherLaw }, trivial, fun h => Breach.noConfusion h⟩

end BihLaw.Findings.Bih2813
