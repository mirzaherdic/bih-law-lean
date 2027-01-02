import BihLaw.Defeasible

/-!
# BIH-4170: the health card kept ten years after discharge and the card that follows the patient for life (rejected)

Decided in MH-3668. FBiH Zakon o evidencijama u oblasti zdravstva (37/12):

* Čl. 64 st. 1: 'Medicinska dokumentacija čuva se 10 godina od posljednjeg unosa podataka, osim stomatološkog kartona koji se čuva trajno i zdravstvenog kartona i historije bolesti koji se čuvaju 10 godina nakon otpuštanja pacijenta iz bolnice.' St. 2: it is kept
  'u skladu sa ovim zakonom i Zakonom o arhivskoj građi Federacije Bosne i Hercegovine'.
* Čl. 43 st. 2: 'Zdravstveni karton … prati svakog pacijenta tokom cijelog života, a u slučaju promjene doktora medicine, zdravstvene ustanove ili mjesta stanovanja zdravstveni karton ili prijepis podataka iz zdravstvenog kartona obavezno se dostavlja novoj
  zdravstvenoj ustanovi'.

**Čl. 64 st. 1 is a least period, no leave to destroy.** An inference from these words:
* it says that the documentation 'čuva se', and the law fines whoever 'ne čuva medicinsku dokumentaciju u rokovima' (čl. 70 st. 1 tač. 9, čl. 71 st. 1 tač. 6), never whoever keeps it longer;
* st. 2 sends the keeping to the archive law (45/02), under which records are destroyed only after selection and 'samo na temelju rješenja' of the archive (čl. 12 st. 1). The decree for legal persons (12/03) čl. 11 st. 2 lets only records go 'kojima je prestala važnost za tekući rad';
  the card of a living patient, which has to go to the next doctor, is not among them;
* the end of one duty to keep is no freedom from another duty.

So an institution that keeps the card, and sends the card or a copy when the patient changes doctor, honours both articles in every situation (`no_conflict`). The reading not taken, leave to destroy the card after ten years, would collide (`conflict_if_leave_to_destroy`), but not for a
card the archive has not released (`no_collision_without_release`).
-/

namespace BihLaw.Findings.Bih4170

open BihLaw

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o evidencijama u oblasti zdravstva", gazette := "Službene novine Federacije BiH 37/12", article := article }

/-- A health card and its patient. -/
structure Card where
  /-- Full years since the patient's last discharge from hospital; `none`: never in hospital. -/
  yearsSinceDischarge : Option Nat
  patientAlive : Bool
  /-- The patient changes doctor, institution or place of residence. -/
  patientChanges : Bool
  /-- The archive has allowed by a ruling that the card be destroyed (archive law čl. 12 st. 1). -/
  releasedByArchive : Bool
  deriving Repr

/-- What the institution does. -/
structure Conduct where
  /-- it has the card, or has handed it over whole -/
  preserves : Bool
  /-- it sends the card or a copy of its data to the new institution -/
  sends : Bool
  /-- what was destroyed cannot be sent -/
  possible : sends = true → preserves = true

/-- Čl. 64 st. 1 (quoted above), for the health card. Condition: less than ten years since the discharge. -/
def keepTenYears : Norm Card Conduct :=
  { source := law "čl. 64 st. 1"
    scope := fun k => ∃ n, k.yearsSinceDischarge = some n ∧ n < 10
    deontic := .duty fun _ c => c.preserves = true }

/-- Čl. 43 st. 2 (quoted above). Conditions: a living patient, who changes doctor, institution or residence. -/
def followsPatient : Norm Card Conduct :=
  { source := law "čl. 43 st. 2"
    scope := fun k => k.patientAlive = true ∧ k.patientChanges = true
    deontic := .duty fun _ c => c.sends = true }

/-- Preserving the card and sending it honours both, in every situation. -/
theorem no_conflict : ¬ GenuineConflict keepTenYears followsPatient :=
  fun ⟨_, h⟩ => h.1.2.2 { preserves := true, sends := true, possible := fun _ => rfl } ⟨rfl, rfl⟩

/-! ## The reading not taken -/

/-- Čl. 64 st. 1 read a contrario: after ten years the card may be destroyed. -/
def mayDestroy (more : List (Exception Card)) : Norm Card Conduct :=
  { source := law "čl. 64 st. 1"
    scope := fun k => ∃ n, k.yearsSinceDischarge = some n ∧ 10 ≤ n
    exceptions := more
    deontic := .permission fun _ c => c.preserves = false }

/-- A living patient who left hospital twelve years ago changes doctor. -/
def witness : Card := { yearsSinceDischarge := some 12, patientAlive := true, patientChanges := true, releasedByArchive := false }

/-- Control: leave to destroy the card after ten years would collide with the duty to send it, and no rule would decide. -/
theorem conflict_if_leave_to_destroy : GenuineConflict (mayDestroy []) followsPatient := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨12, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      { preserves := false, sends := false, possible := fun h => Bool.noConfusion h }, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := { witness with patientAlive := false }) ⟨12, rfl, by decide⟩ fun h => Bool.noConfusion h.1
  · refine not_moreSpecific_of (t := { witness with yearsSinceDischarge := none }) ⟨rfl, rfl⟩ ?_
    rintro ⟨_, h, _⟩
    exact Option.noConfusion h

/-- Archive law čl. 12 st. 1: 'preostalu bezvrijednu registraturnu građu predati preduzeću za otkup papira ili ga uništi, samo na temelju rješenja Arhiva Federacije'; čl. 64 st. 2 of the records law applies that law. -/
def notReleased : Exception Card :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o arhivskoj građi Federacije Bosne i Hercegovine", gazette := "Službene novine Federacije BiH 45/02", article := "čl. 12 st. 1" }
    holds := fun k => k.releasedByArchive = false }

/-- Control: even on that reading nothing collides while the archive has not released the card. -/
theorem no_collision_without_release (k : Card) (h : k.releasedByArchive = false) : ¬ Collide (mayDestroy [notReleased]) followsPatient k :=
  not_collide_of_defeated_left ⟨notReleased, by simp [mayDestroy], h⟩

end BihLaw.Findings.Bih4170
