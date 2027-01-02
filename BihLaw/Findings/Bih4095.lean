import BihLaw.Defeasible

/-!
# BIH-4095 (rejected): a secondary pupil may change school only until the end of the first half-year (Brčko Zakon o obrazovanju u osnovnim i srednjim školama čl. 64 st. 4) vs enrolment in another school within seven days of the withdrawal certificate (čl. 67 st. 4)

Decided in MH-3554: the two articles are read together, and nothing collides. **This is an inference; no clause says so.** Its grounds:

* A change of school goes through a withdrawal: čl. 67 st. 1 tač. b names it as a reason ('kada prelazi u drugu školu') and st. 4 gives the days for the enrolment that follows. If st. 4 allowed that enrolment at any time of the year, čl. 64
  st. 4 would forbid no such change that st. 4 does not already shut out (`limit_would_add_nothing`), although it is the only rule on when a pupil may change school, in the article headed 'Prelazak u drugu školu'.
* Read together, every paragraph keeps its work. 'U roku od sedam dana' is a second limit, on the days after the certificate. St. 3 lets a pupil withdraw later in the year 'iz drugih razloga'; after the first half-year that pupil leaves without changing
  school at once, and st. 5 gives the right to enrol again in the same grade next year.
* If a pupil who withdrew for other reasons does not 'change' school at all by enrolling elsewhere, čl. 64 st. 4 does not reach the case, and nothing collides either (`no_collision_if_no_change`).

St. 5 speaks of a pupil 'koji se ne upiše u propisanom roku', which can be read as supposing that the enrolment was open all along. That does not say that it is open after the first half-year. Only with the two articles side by side, neither limiting the
other, do they collide (`conflict_side_by_side`, the reading not taken).
-/

namespace BihLaw.Findings.Bih4095

open BihLaw

/-- A secondary pupil who wants to go on in another secondary school in the running year. -/
structure Pupil where
  /-- 'koji se ispisao iz srednje škole' -/
  withdrew : Bool
  /-- calendar days since the certificate ('ispisnica') was issued -/
  daysSinceCertificate : Nat
  /-- after 'kraja prvog polugodišta tekuće školske godine' -/
  afterFirstHalfYear : Bool
  /-- The enrolment is a change of school ('preći u drugu srednju školu'). -/
  change : Bool
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)", article := article }

/-- Čl. 64 st. 4: 'Učenik može preći u drugu srednju školu najkasnije do kraja prvog polugodišta tekuće školske godine.' After that day no change: the conduct is whether the pupil is enrolled. -/
def changeLimit : Norm Pupil Bool :=
  { source := source "čl. 64 st. 4"
    scope := fun s => s.change = true ∧ s.afterFirstHalfYear = true
    deontic := .duty fun _ enrolled => enrolled = false }

/-- Čl. 67 st. 4: 'Učenik koji se ispisao iz srednje škole može da se upiše u drugu školu u roku od sedam dana od dana izdavanja ispisnice', read alone. -/
def enrolmentAlone : Norm Pupil Bool :=
  { source := source "čl. 67 st. 4"
    scope := fun s => s.withdrew = true ∧ s.daysSinceCertificate ≤ 7
    deontic := .permission fun _ enrolled => enrolled = true }

/-- The same, with čl. 64 st. 4 as its limit: the reading taken. -/
def enrolment : Norm Pupil Bool :=
  { enrolmentAlone with exceptions := [{ source := source "čl. 64 st. 4", holds := fun s => s.change = true ∧ s.afterFirstHalfYear = true }] }

/-- Read together, the two articles never collide. -/
theorem not_genuine : ¬ GenuineConflict enrolment changeLimit :=
  fun ⟨_, hg⟩ => not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, hg.1.2.1.1⟩ hg.1

/-- The ground: a pupil who withdrew and whom čl. 64 st. 4 stops is either within the seven days, where čl. 67 st. 4 read alone would allow the enrolment against it, or past them, where čl. 67 st. 4 itself already shuts it out. So with čl. 67
st. 4 prevailing, čl. 64 st. 4 would decide no change of school that goes through a withdrawal. -/
theorem limit_would_add_nothing (s : Pupil) (hw : s.withdrew = true) (_ : changeLimit.applies s) :
    enrolmentAlone.applies s ∨ 7 < s.daysSinceCertificate := by
  by_cases h : s.daysSinceCertificate ≤ 7
  · exact Or.inl (Norm.applies_of_no_exceptions rfl ⟨hw, h⟩)
  · exact Or.inr (Nat.lt_of_not_le h)

/-! ## Controls -/

/-- If enrolling elsewhere after a withdrawal is no change of school, nothing collides, whatever else is read. -/
theorem no_collision_if_no_change (s : Pupil) (h : s.change = false) : ¬ Collide enrolmentAlone changeLimit s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

/-- An adult pupil withdraws in March and applies to another school three days later. -/
def march : Pupil := { withdrew := true, daysSinceCertificate := 3, afterFirstHalfYear := true, change := true }

/-- The reading not taken: side by side, neither limiting the other, the two articles collide in March; their conditions cross, so nothing settles them. -/
theorem conflict_side_by_side : GenuineConflict enrolmentAlone changeLimit := by
  refine ⟨march, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨true, rfl, fun h => Bool.noConfusion h⟩⟩, ?_⟩
  refine unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { march with afterFirstHalfYear := false }) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (t := { march with daysSinceCertificate := 30 }) ⟨rfl, rfl⟩ (fun h => absurd h.2 (by decide)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4095
