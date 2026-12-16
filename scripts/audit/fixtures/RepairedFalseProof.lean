import BihLaw.Defeasible

/-!
Disposable fixture for scripts/audit/test_audit.py (MH-344). FICTIONAL: it cites no real act and is no
finding. A law fixes 8 days to appeal, its bylaw after a repair
also 8 days. The proof of Conflict.lean, reused, must not compile.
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

theorem conflict : GenuineConflict lawNorm bylawNorm :=
  ⟨⟨true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun c h => by
        have h₁ : c = 8 := h.1
        have h₂ : c = 8 := h.2
        omega⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end AuditFixture
