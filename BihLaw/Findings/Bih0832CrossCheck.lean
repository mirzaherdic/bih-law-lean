import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0832, cross-check (MH-1147)

Second formalization, written without reading `BihLaw.Findings.Bih0832` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/`.

**The state law.** Okvirni zakon o visokom obrazovanju, čl. 14 st. 1: the governing board answers for the business of a
'licencirane javne visokoškolske ustanove'. Čl. 15 st. 1: the board has 7 to 11 members, 'od kojih najmanje jednu
trećinu imenuje osnivač, a ostale imenuje senat te visokoškolske ustanove u skladu sa statutom'. St. 2: "Senat
univerziteta imenuje i razrješava članove upravnog odbora na mandat od četiri godine, u javnoj i transparentnoj proceduri
javnog konkursa." Čl. 65 excepts theological institutions.

**The canton's law.** Zakon o visokom obrazovanju (Kanton Sarajevo), čl. 58 st. 2: the board of a public university 'ima
11 članova – četiri imenuje osnivač, a ostale članove imenuje senat univerziteta od kojih je jedan predstavnik redovnih
studenta'. St. 10: "Članovi upravnog odbora imenuju se na period od četiri godine, sa mogućnošću još jednog izbora, osim
predstavnika studenata čiji mandat traje godinu dana."

**Readings.**

* 'Na mandat od četiri godine' fixes the length; it says neither 'do' nor 'najviše', and has no exception for the
  student member. So the student representative the senate appoints is one of 'članove upravnog odbora'.
* That the senate also 'razrješava' members lets it end a mandate early in a single case; it does not let the mandate
  itself be given for one year.
* St. 2 speaks of the 'senat univerziteta', so a public college is left out, and only members the senate appoints are
  governed (those of the founder: čl. 15 st. 1).
* The public competition of st. 2 is the same on both sides of the comparison and is not modelled.
-/

namespace BihLaw.Findings.Bih0832CrossCheck

open BihLaw

inductive Imenuje where
  | senat
  | osnivac
  deriving Repr, DecidableEq

/-- The appointment of a member of the governing board of an institution in Kanton Sarajevo. -/
structure Imenovanje where
  /-- a university (not a college) -/
  univerzitet : Bool
  /-- a licensed public institution (framework law čl. 14 st. 1) -/
  licenciranaJavna : Bool
  /-- a theological institution (framework law čl. 65) -/
  teoloska : Bool
  imenuje : Imenuje
  /-- the member is the representative of the regular students (canton čl. 58 st. 2) -/
  predstavnikStudenata : Bool
  deriving Repr, DecidableEq

/-- The mandate the member is appointed for, in years. -/
abbrev Mandat := Nat

def srcOkvirni : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 15 st. 2" }

def srcKS (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Framework law čl. 15 st. 2 with čl. 14 st. 1: at a licensed public university the senate appoints the board's
members for four years. Not at a theological institution (čl. 65). -/
def cetiriGodine : Norm Imenovanje Mandat :=
  { source := srcOkvirni, enacted := 20070815,
    scope := fun i => i.univerzitet = true ∧ i.licenciranaJavna = true ∧ i.imenuje = .senat,
    exceptions := [{ source := { srcOkvirni with article := "čl. 65" }, holds := fun i => i.teoloska = true }],
    deontic := .duty fun _ g => g = 4 }

/-- Canton čl. 58 st. 10, last clause, with st. 2: the mandate of the students' representative, whom the senate of the
public university appoints, lasts one year. -/
def godinuDana : Norm Imenovanje Mandat :=
  { source := srcKS "čl. 58 st. 10", enacted := 20220916,
    scope := fun i => i.univerzitet = true ∧ i.licenciranaJavna = true ∧ i.imenuje = .senat ∧
      i.predstavnikStudenata = true,
    deontic := .duty fun _ g => g = 1 }

/-- Canton čl. 58 st. 10, main clause: the other members are appointed for four years. -/
def ostali : Norm Imenovanje Mandat :=
  { source := srcKS "čl. 58 st. 10", enacted := 20220916,
    scope := fun _ => True,
    exceptions := [{ source := srcKS "čl. 58 st. 10", holds := fun i => i.predstavnikStudenata = true }],
    deontic := .duty fun _ g => g = 4 }

/-- Every appointment the canton's clause governs at an institution that is not theological is a collision. -/
theorem collide_always {i : Imenovanje} (h : godinuDana.scope i) (ht : i.teoloska = false) :
    Collide cetiriGodine godinuDana i := by
  refine ⟨⟨⟨h.1, h.2.1, h.2.2.1⟩, ?_⟩, Norm.applies_of_no_exceptions rfl h, ?_⟩
  · intro e he
    rw [List.mem_singleton.mp he]
    show ¬ i.teoloska = true
    rw [ht]
    exact Bool.false_ne_true
  · intro g hg
    have h₁ : g = 4 := hg.1
    have h₂ : g = 1 := hg.2
    rw [h₁] at h₂
    exact absurd h₂ (by decide)

/-- The senate of a licensed public university in Kanton Sarajevo appoints the representative of the regular students to
the governing board. The framework law gives every member the senate appoints a mandate of four years, the canton's law
gives this one a year. -/
theorem conflict : GenuineConflict cetiriGodine godinuDana :=
  ⟨⟨true, true, false, .senat, true⟩, collide_always ⟨rfl, rfl, rfl, rfl⟩ rfl,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-! ## Control -/

/-- For every other member the two laws set the same mandate. -/
theorem no_collision_ostali (i : Imenovanje) : ¬ Collide cetiriGodine ostali i :=
  fun ⟨_, _, h⟩ => h 4 ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0832CrossCheck
