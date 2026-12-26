import BihLaw.Defects

/-!
# BIH-2551: deregistering an employee at the latest on the day the work ended, where the employer learns of the death later (FBiH law on the unified system of contributions čl. 14 st. 1) (rejected)

* Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa (42/09 to 96/21) čl. 14 st. 1, as replaced by 30/16: '… a odjava osiguranja za zaposlenika
  najkasnije sa danom prestanka rada osiguranika.'
* Zakon o radu (26/16 to 39/24) čl. 94 tač. a: the contract ends 'smrću radnika'.
* Rulebook on applications (73/09 to 86/26) čl. 18 st. 2: 'Odjava osiguranika vrši se na osnovu obrasca odjave osiguranja (JS3100) koji se podnosi nadležnoj ispostavi
  Porezne uprave. Prijava se može podnijeti i elektronskim putem (JS3100E).'

**The candidate** took a worker who dies at home on Saturday, of whom the employer hears on Monday, and held that no deregistration could be in time.

**The case is that of BIH-2140 and is decided alike.** A duty to report an event is addressed to whoever knows or has to know of it. So read, čl. 14 st. 1 governs the
ending the employer knew or had to know of on that day, and it can always be met (`not_defect`). The article does not say this; it is an inference from what reporting is.
Zakon o prekršajima čl. 2 st. 2 and 3 agrees with it: without fault there is no misdemeanour.

**On the literal reading no provision stands in the way either.** The law and the rulebook ask for a form and for no paper on the death: contrast voluntary insurance (rulebook
čl. 21 st. 1: the institute's ruling is enclosed) and BIH-1993, where the prescribed form must hold a finding that does not exist yet. What is missing is only the employer's knowledge, a fact
about the person and not a rule of law. `impossible_if_unknown_governed` shows that the defect needs both steps: the literal scope, and knowledge as a condition of compliance.
-/

namespace BihLaw.Findings.Bih2551

open BihLaw

/-- The end of an employee's work. Days from any common start. -/
structure Ending where
  /-- the insured person is an employee ('za zaposlenika') -/
  employee : Bool
  /-- the day the work ended ('dan prestanka rada osiguranika'); for a death, that day -/
  ended : Nat
  /-- the first day on which the employer knew or had to know of it: days after `ended`, 0 for an ending known on the day or before; `none` if never -/
  knownAfter : Option Nat
  deriving Repr

/-- Which endings the duty governs. -/
inductive Reading where
  /-- those the employer knew or had to know of on the day: the reading taken -/
  | knowable
  /-- all, known or not -/
  | everyEnding
  deriving DecidableEq, Repr

def Governs : Reading → Ending → Prop
  | .knowable, s => s.knownAfter = some 0
  | .everyEnding, _ => True

/-- 'najkasnije sa danom prestanka rada osiguranika' -/
def InTime (s : Ending) (day : Nat) : Prop := day ≤ s.ended

/-- The employer knew or had to know of the ending by `day`. -/
def KnownBy (s : Ending) (day : Nat) : Prop := ∃ k, s.knownAfter = some k ∧ s.ended + k ≤ day

/-- Čl. 14 st. 1, last clause (quoted above). Conditions: an employee whose work ended, governed on the reading `r`. Conduct: the day of the deregistration. Compliant:
no later than the day the work ended and, though no provision says so, not before the employer could know of it. -/
def deregister (r : Reading) : Norm Ending Nat :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article := "čl. 14 st. 1" }
    enacted := 20090714
    scope := fun s => s.employee = true ∧ Governs r s
    deontic := .duty fun s day => InTime s day ∧ KnownBy s day }

/-- Every ending the duty governs can be reported in time, on the day itself, even if a report needs knowledge. -/
theorem not_defect : ¬ ImpossibleDuty (deregister .knowable) :=
  not_impossibleDuty_of_meetable (n := deregister .knowable) rfl fun s h =>
    ⟨s.ended, Nat.le_refl _, 0, h.1.2, Nat.le_refl _⟩

/-- The candidate's case: death on Saturday, learned of on Monday. -/
def deathAtHome : Ending := ⟨true, 0, some 2⟩

/-- It is a defect only if the duty governs unknown endings **and** a report before knowledge is counted as impossible. -/
theorem impossible_if_unknown_governed : ImpossibleDuty (deregister .everyEnding) := by
  refine ⟨deathAtHome, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, fun day hc => ?_⟩
  obtain ⟨h1, k, hk, h2⟩ := hc
  have h1 : day ≤ 0 := h1
  have h2 : 0 + k ≤ day := h2
  have : 2 = k := Option.some.inj hk
  omega

/-- What the article itself asks leaves a day for every ending, known or not. -/
theorem in_time_exists (s : Ending) : ∃ day, InTime s day :=
  ⟨s.ended, Nat.le_refl _⟩

/-- The candidate's case lies outside the duty on the reading taken. -/
theorem unknown_not_governed : ¬ (deregister .knowable).applies deathAtHome := by
  intro h
  have e : some 2 = some 0 := h.1.2
  exact absurd e (by decide)

end BihLaw.Findings.Bih2551
