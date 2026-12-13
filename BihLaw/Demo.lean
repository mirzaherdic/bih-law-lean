import BihLaw.Core

/-!
# BihLaw.Demo

A **fictional** example that shows the shape of a finding. It cites no real act and is
not a finding: real findings live in `BihLaw/Findings/` and in `findings/findings.json`.

A law fixes an 8-day appeal deadline for first-instance decisions; its implementing
bylaw fixes 15 days for the same decisions.
-/

namespace BihLaw.Demo

/-- The situations: is the decision a first-instance administrative decision? -/
structure Case where
  firstInstance : Bool

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "DEMO Law on Procedure",
    gazette := "fictional", article := "Art. 1(1)" }

def bylawSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "DEMO Rulebook",
    gazette := "fictional", article := "Art. 4" }

/-- The appeal deadline in days the authority must apply. -/
def lawDeadline : Duty Case Nat := fixes lawSource (fun s => s.firstInstance = true) 8
def bylawDeadline : Duty Case Nat := fixes bylawSource (fun s => s.firstInstance = true) 15

theorem demo_conflict : DutyConflict lawDeadline bylawDeadline :=
  fixes_conflict ⟨true⟩ rfl rfl (by decide)

/-- The same conflict proved by hand, the form a finding uses when `fixes` does not fit. -/
theorem demo_conflict' : DutyConflict lawDeadline bylawDeadline := by
  refine ⟨⟨true⟩, rfl, rfl, ?_⟩
  intro c h
  have h₁ : c = 8 := h.1
  have h₂ : c = 15 := h.2
  omega

end BihLaw.Demo
