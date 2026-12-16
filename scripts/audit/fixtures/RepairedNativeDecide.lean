import BihLaw.Defeasible

/-!
Disposable fixture for scripts/audit/test_audit.py (MH-344). FICTIONAL: it cites no real act and is no
finding. A law fixes 8 days to appeal, its bylaw after a repair
also 8 days. A step of the proof trusts the compiler (native_decide).
-/

namespace AuditFixture
open BihLaw

structure Case where
  firstInstance : Bool

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "FIXTURE Law", gazette := "fictional", article := "Art. 1" }
def bylawSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "FIXTURE Rulebook", gazette := "fictional", article := "Art. 4" }

def lawNorm : Norm Case Nat := (fixes lawSource (fun s => s.firstInstance = true) 8).toNorm
def bylawNorm : Norm Case Nat := (fixes bylawSource (fun s => s.firstInstance = true) 8).toNorm

theorem days_differ : (15 : Nat) ≠ 8 := by native_decide

/-- True, but proved by running compiled code instead of by the kernel. -/
theorem deadlines_differ_somewhere : ∃ c : Nat, c ≠ 8 := ⟨15, days_differ⟩

end AuditFixture
