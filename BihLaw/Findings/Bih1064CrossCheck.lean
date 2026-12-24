import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1064, cross-check (MH-1219)

Second formalization, written without reading `BihLaw.Findings.Bih1064` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1219 and the text in `corpus/`.

**Who appoints, not how.** Framework čl. 52 st. 1 names the body itself ("imenuje školski odbor") and leaves only the
procedure to cantonal law ("po proceduri koja se bliže uređuje zakonima … kantona"). It has no exception for war, and no
other article of the law has one.

**Same body, two names.** The 'školski odbor' of the framework law (čl. 51) is the 'upravni odbor' of the cantonal law
(čl. 71, 72), which čl. 75 st. 3 lets appoint the director in ordinary times.

**Not decided here:** whether emergency rules outside these two laws could suspend the framework law in a war. Neither law
refers to any.
-/

namespace BihLaw.Findings.Bih1064CrossCheck

open BihLaw

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o osnovnoj školi"
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

structure Situation where
  /-- a primary school in Srednjobosanski kanton -/
  inCanton : Bool
  /-- the Assembly of the canton founded the school -/
  foundedByAssembly : Bool
  /-- a public school: founded by the competent authorities (framework čl. 29 st. 2) -/
  publicSchool : Bool
  /-- "za vrijeme ratnog stanja ili neposredne ratne opasnosti" -/
  warOrImmediateDanger : Bool
  /-- a director is to be appointed -/
  directorToAppoint : Bool
  deriving DecidableEq, Repr

/-- The body that appoints the director. -/
inductive Appointer where
  /-- školski odbor; 'upravni odbor' in the cantonal law -/
  | schoolBoard
  /-- Vlada Kantona -/
  | cantonGovernment
  deriving DecidableEq, Repr

/-- Framework čl. 52 st. 1: "Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje zakonima
entiteta, kantona, Brčko Distrikta BiH i općim aktima škole." Čl. 1 st. 16 binds the canton. In force since 1 July 2003. -/
def boardAppoints : Norm Situation Appointer :=
  { source := okvirni "čl. 52 st. 1"
    enacted := 20030701
    scope := fun s => s.inCanton = true ∧ s.publicSchool = true ∧ s.directorToAppoint = true
    deontic := .duty fun _ c => c = .schoolBoard }

/-- Cantonal čl. 75 st. 6: "Izuzetno, za vrijeme ratnog stanja ili neposredne ratne opasnosti, direktora osnovne škole čiji
je osnivač Skupština Kantona imenuje Vlada Kantona." The law of 11/01, in force since 1 September 2001. -/
def governmentAppoints : Norm Situation Appointer :=
  { source := sbk "čl. 75 st. 6"
    enacted := 20010901
    scope := fun s => s.inCanton = true ∧ s.foundedByAssembly = true ∧ s.warOrImmediateDanger = true ∧
      s.directorToAppoint = true
    deontic := .duty fun _ c => c = .cantonGovernment }

/-- Cantonal čl. 75 st. 3, the ordinary rule: the board appoints, with the Ministry's prior consent; st. 6 is its
exception. -/
def boardAppointsOrdinarily : Norm Situation Appointer :=
  { source := sbk "čl. 75 st. 3"
    enacted := 20010901
    scope := fun s => s.inCanton = true ∧ s.foundedByAssembly = true ∧ s.directorToAppoint = true
    exceptions := [{ source := sbk "čl. 75 st. 6", holds := fun s => s.warOrImmediateDanger = true }]
    deontic := .duty fun _ c => c = .schoolBoard }

theorem unsettled : ¬ Settled boardAppoints governmentAppoints ∧ ¬ Settled governmentAppoints boardAppoints :=
  unsettled_of_order_ne (by simp [boardAppoints, governmentAppoints, okvirni, sbk]) id id

/-- During a declared immediate danger of war, a director is to be appointed at a public primary school the Assembly
founded. -/
def witness : Situation :=
  { inCanton := true, foundedByAssembly := true, publicSchool := true, warOrImmediateDanger := true
    directorToAppoint := true }

/-- The framework law has the board appoint the witness's director, the cantonal law the Government. One appointment cannot
come from both; different legal orders, neither yields. -/
theorem conflict : GenuineConflict boardAppoints governmentAppoints := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  have h1' : c = .schoolBoard := h1
  have h2' : c = .cantonGovernment := h2
  rw [h1'] at h2'
  cases h2'

/-- Control: in ordinary times the cantonal law names the same body as the framework law. -/
theorem no_collision_ordinarily (s : Situation) : ¬ GenuineConflictAt boardAppoints boardAppointsOrdinarily s :=
  fun h => h.1.2.2 .schoolBoard ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1064CrossCheck
