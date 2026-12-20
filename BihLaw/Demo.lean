import BihLaw.Core
import BihLaw.Defeasible

/-!
# BihLaw.Demo

A **fictional** example that shows the shape of a finding. It cites no real act and is
not a finding: real findings live in `BihLaw/Findings/` and in `findings/findings.json`.

A law fixes an 8-day appeal deadline for first-instance decisions; its implementing
bylaw fixes 15 days for the same decisions. The second half shows the defeasible layer
(`BihLaw.Defeasible`): the same conflict proved genuine, an exception, a *lex specialis* case
proved settled instead of rejected by prose, a conclusion that rests on an open term, and a
decree against the instruction issued under it (`outranks`, MH-722).
`BihLaw.DefectsDemo` shows the defect kinds with a proof predicate.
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

/-! ## The same conflict as a genuine conflict -/

def lawNorm : Norm Case Nat := lawDeadline.toNorm
def bylawNorm : Norm Case Nat := bylawDeadline.toNorm

/-- The bylaw is of lower rank, neither norm yields to the other, so no rule reconciles them; the
collision in the witness is genuine. -/
theorem demo_genuine : GenuineConflict lawNorm bylawNorm :=
  ⟨⟨true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun c h => by
        have h₁ : c = 8 := h.1
        have h₂ : c = 15 := h.2
        omega⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Lean also tells which deadline to apply: the law's, by *lex superior* (the bylaw is unlawful
where it says 15 days; that is the defect the finding reports). -/
theorem demo_law_applies : Prevails lawNorm bylawNorm ⟨true⟩ :=
  (superior_beats_posterior (a := lawNorm) (b := bylawNorm) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl rfl) (Norm.applies_of_no_exceptions rfl rfl)).2

/-! ## Exceptions and *lex specialis* -/

/-- A first-instance decision, possibly in an urgent matter. -/
structure UrgentCase where
  firstInstance : Bool
  urgent : Bool

def lawArt (article : String) : Source :=
  { lawSource with article }

/-- Art. 1(1): 8 days to appeal a first-instance decision. -/
def general : Norm UrgentCase Nat :=
  { source := lawArt "Art. 1(1)", scope := fun s => s.firstInstance = true,
    deontic := .duty fun _ c => c = 8 }

/-- Art. 7: 3 days to appeal a first-instance decision in an urgent matter. -/
def urgentRule : Norm UrgentCase Nat :=
  { source := lawArt "Art. 7", scope := fun s => s.firstInstance = true ∧ s.urgent = true,
    deontic := .duty fun _ c => c = 3 }

/-- Art. 7 is strictly narrower than Art. 1(1) in the same act: *lex specialis* settles it, so
the two collide in urgent matters without a genuine conflict. A session proves this instead of
rejecting the candidate by prose. -/
theorem demo_specialis_settled : Settled urgentRule general :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨⟨true, false⟩, rfl, fun h => Bool.false_ne_true h.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem demo_specialis_not_genuine (s : UrgentCase) : ¬ GenuineConflictAt urgentRule general s :=
  not_genuine_of_settled (.inl demo_specialis_settled)

/-- The same rule written as an exception: Art. 1(1) "except in urgent matters" (Art. 1(2)). -/
def generalWithException : Norm UrgentCase Nat :=
  { general with exceptions := [{ source := lawArt "Art. 1(2)", holds := fun s => s.urgent = true }] }

/-- In an urgent matter the exception defeats Art. 1(1): it is part of no genuine conflict there,
whatever it is compared with. -/
theorem demo_exception (b : Norm UrgentCase Nat) :
    ¬ GenuineConflictAt generalWithException b ⟨true, true⟩ :=
  not_genuine_of_defeated (.inl ⟨_, List.Mem.head _, rfl⟩)

/-! ## An open term -/

/-- Art. 9: "iz opravdanih razloga" (for justified reasons) the authority may extend the appeal
period. Whether a reason is justified is for the authority, under the court's review. -/
def justifiedReasons : OpenTerm UrgentCase :=
  { term := "iz opravdanih razloga", source := lawArt "Art. 9",
    decidedBy := "the authority deciding the appeal, under review by the court",
    why := "the law gives no criteria; it is a judgement on the facts of the case" }

/-- Art. 9 as a permission: where a justified reason exists, an appeal period over 8 days is
allowed. -/
def extension : Norm UrgentCase Nat :=
  { source := lawArt "Art. 9", scope := fun s => s.firstInstance = true ∧ justifiedReasons.Holds s,
    deontic := .permission fun _ c => 8 < c }

/-- The bylaw, Art. 5: the appeal period is never longer than 8 days. -/
def bylawCap : Norm UrgentCase Nat :=
  { source := { bylawSource with article := "Art. 5" }, scope := fun s => s.firstInstance = true,
    deontic := .duty fun _ c => c ≤ 8 }

/-- The bylaw collides with the law's permission only where the authority finds a justified
reason: the theorem takes that determination as a hypothesis, and the finding lists the open
term. (Within the law itself Art. 9 is an exception to Art. 1(1); whether *lex specialis* settles
that pair depends on the open term too, so it stays unproved.) -/
theorem demo_open_term (h : Determined [justifiedReasons] ⟨true, false⟩) :
    GenuineConflict extension bylawCap :=
  ⟨⟨true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _)⟩,
      Norm.applies_of_no_exceptions rfl rfl, 9, by decide, by decide⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## A bylaw issued under another bylaw (MH-722) -/

def decreeSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "DEMO Decree", gazette := "fictional", article := "Art. 3" }

def instructionSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "DEMO Instruction", gazette := "fictional", article := "Point 2" }

/-- The Government's decree, Art. 3: 8 days. Its Art. 10 authorises the ministry to issue an instruction executing
it; the instruction's preamble names Art. 10. The priority that gives the decree over the instruction (in a real
module: the authorising clause, the preamble and the organisation law, quoted) is `outranks`. -/
def decree : Norm Case Nat :=
  { (fixes decreeSource (fun s => s.firstInstance = true) 8).toNorm with
    enacted := 20100101, outranks := fun src => src.act = "DEMO Instruction" }

/-- The ministry's instruction, point 2, issued later under the decree: 15 days. -/
def instruction : Norm Case Nat :=
  { (fixes instructionSource (fun s => s.firstInstance = true) 15).toNorm with enacted := 20100601 }

theorem decree_collides : Collide decree instruction ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun c h => by
      have h₁ : c = 8 := h.1
      have h₂ : c = 15 := h.2
      omega⟩

/-- Both are `.bylaw`; *lex posterior* points to the later instruction, *lex superior* to the decree it executes:
neither is settled, and the instruction is unlawful where it says 15 days. -/
theorem demo_issued_under : GenuineConflict decree instruction :=
  ⟨⟨true⟩, decree_collides,
    unsettled_of_outranks rfl (fun h => h) (by decide) (fun h => h.2.elim fun _ ⟨h₁, h₂⟩ => h₂ h₁)
      (fun h => h) (fun h => h)⟩

/-- Without `outranks` the framework would read the later instruction as displacing the decree it executes. -/
theorem demo_without_outranks : Settled instruction { decree with outranks := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, (by decide : "DEMO Instruction" ≠ "DEMO Decree"), by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ ⟨h₁, h₂⟩ => h₂ h₁
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Demo
