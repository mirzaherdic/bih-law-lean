import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-3833, blind cross-check (MH-2579)

Independent second formalization, from the claim and the corpus text only. 21/22 čl. 3 st. 1 put a new st. 2 into čl. 45 of the Brčko
income tax law: the Directorate must align the bylaws within 60 days 'od dana stupanja na snagu ovog zakona'. Čl. 50 of that law: it
entered into force on 28 December 2010.
-/

namespace BihLaw.Findings.Bih3833CrossCheck

open BihLaw

/-- Zakon o porezu na dohodak of Brčko District, at the article given. -/
def zpd (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o porezu na dohodak"
    gazette := "Službeni glasnik Brčko distrikta BiH 60/10, 14/17, 24/20, 21/22, 45/22, 5/25"
    article }

/-- Čl. 50: 'Ovaj zakon stupio je na snagu 28. decembra 2010. godine'. -/
def inForce : Date := ⟨2010, 12, 28⟩

/-- Sixty days from then. -/
def periodEnd : Date := inForce.addDays 60

set_option maxRecDepth 10000 in
theorem periodEnd_eq : periodEnd = ⟨2011, 2, 26⟩ := by decide

/-- A lower bound for the day st. 2 joined the law: 21/22 is an issue of 2022. The corpus does not record the day of publication, and the proof
needs only that it is after February 2011. -/
def earliest21_22 : Date := ⟨2022, 1, 1⟩

structure Situation where
  /-- the Directorate ('Direkcija') -/
  directorate : Bool
  /-- on the day st. 2 enters into force the bylaws are in line with the law as amended -/
  inLine : Bool
  /-- the day st. 2 entered into force -/
  dutyFrom : Date

structure Conduct where
  /-- the day the aligned bylaws are adopted -/
  alignDay : Date

/-- Complying when the time ends on `p`: nothing is left to align, or it is aligned after the duty and the provisions to align with came into
being, and by `p`. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.inLine = true ∨ (s.dutyFrom ≤ c.alignDay ∧ c.alignDay ≤ p)

/-- Čl. 45 st. 2: 'Direkcija je dužna u roku od 60 dana od dana stupanja na snagu ovog zakona izvršiti usklađivanje podzakonskih akata s odredbama
ovog zakona', the time ending on `p`. -/
def alignBy (p : Date) : Norm Situation Conduct where
  source := zpd "čl. 45 st. 2, čl. 50"
  scope s := s.directorate = true ∧ earliest21_22 ≤ s.dutyFrom
  deontic := .duty (CompliantBy p)

/-- As written in the law: 'ovog zakona' is the income tax law, which čl. 50 dates. -/
def align : Norm Situation Conduct := alignBy periodEnd

/-- The Directorate with bylaws not yet aligned; the day is an example, any day from 2022 on does. -/
def witness : Situation := { directorate := true, inLine := false, dutyFrom := ⟨2022, 7, 1⟩ }

/-- Every case with something left to align is one where nobody can comply. -/
theorem impossibleAt (s : Situation) (hd : s.directorate = true) (hn : s.inLine = false) (hf : earliest21_22 ≤ s.dutyFrom) :
    ImpossibleDutyAt align s := by
  refine ⟨⟨⟨hd, hf⟩, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨h1, h2⟩
  · rw [hn] at h; cases h
  · have hp : periodEnd < earliest21_22 := by rw [periodEnd_eq]; decide
    rw [Date.le_def] at h1 h2 hf
    rw [Date.lt_def] at hp
    omega

/-- The sixty days ended on 26 February 2011, some eleven years before the paragraph existed. -/
theorem defect : ImpossibleDuty align := ⟨witness, impossibleAt witness rfl rfl (by decide)⟩

/-- Control, surely what was meant: counted from 21/22's own entry into force, or to any later day, the duty can be met. -/
theorem meetable_if_amending_law (s : Situation) (p : Date) (h : s.dutyFrom ≤ p) : ∃ c, CompliantBy p s c :=
  ⟨⟨s.dutyFrom⟩, Or.inr ⟨Nat.le_refl _, h⟩⟩

end BihLaw.Findings.Bih3833CrossCheck
