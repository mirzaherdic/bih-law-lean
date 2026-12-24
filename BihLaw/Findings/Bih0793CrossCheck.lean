import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0793, cross-check (MH-1137)

Second formalization, written without reading `BihLaw.Findings.Bih0793` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1137 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju/`.

**The texts.**

* Framework law čl. 33 st. 1, 3: the election periods; st. 2: "Redovni profesor zaključuje ugovor o radu na neodređeno
  vrijeme."; st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na
  period na koji je izabran. …"
* Cantonal law čl. 70 st. 1 to 3: the same periods and the same rule for the full professor; čl. 71 st. 2: "Akademsko
  osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, ako ugovorom nije drukčije određeno.
  …"

**Readings.**

* "Ako ugovorom nije drukčije određeno" makes the fixed term a default the parties may replace: a permission to agree
  otherwise. Čl. 33 st. 4 has no such clause, and says how long the fixed term is.
* What 'drukčije' reaches: the plain reading is the whole rule (an indefinite contract too). On the narrow reading the
  contract stays fixed-term and only its length is free; that collides as well (`conflict_narrow_reading`).
* The clause gives way to a *contract*, not to another norm: `yields` stays unset.
* The full professor is an exception in both laws (st. 2). The college professor is elected 'trajno' (st. 3), so there is
  no elected period for st. 4 to fix; left out of the framework norm.
* Theological institutions are outside both laws (čl. 65; čl. 160). Cantonal čl. 15 st. 5 (co-founders of a public
  institution may agree which laws apply) is an exception of the cantonal norm.

**Added after the comparison.** The blind version (commit "MH-1137: Blind second formalizations …") overlooked cantonal
čl. 82 st. 1: "Radni odnos u javnoj visokoškolskoj ustanovi zasniva se putem javnog natječaja, …, a na razdoblje kako je
određeno člankom 70. ovoga Zakona." The first module has it. At a public institution it fixes the period, so the
permission of čl. 71 st. 2 is now excepted there (`publicPeriod`) and the witness is at a private university. The proofs
are otherwise unchanged.
-/

namespace BihLaw.Findings.Bih0793CrossCheck

open BihLaw

/-- The academic titles of čl. 33 st. 1 and 3 (cantonal čl. 70 st. 1 and 3). -/
inductive Title where
  | asistent
  | visiAsistent
  | lektor
  | docent
  | vanredniProfesor
  | redovniProfesor
  | asistentVisokeSkole
  | predavacVisokeSkole
  | profesorVisokeSkole
  deriving DecidableEq, Repr

/-- The period of election in years, the same in both laws; `none`: 'trajno'. -/
def Title.electedFor : Title → Option Nat
  | .asistent | .asistentVisokeSkole => some 4
  | .visiAsistent | .lektor | .docent | .predavacVisokeSkole => some 5
  | .vanredniProfesor => some 6
  | .redovniProfesor | .profesorVisokeSkole => none

/-- A member of academic staff elected to a title and about to sign the employment contract. -/
structure Appointment where
  title : Title
  theological : Bool
  /-- "javna visokoškolska ustanova" (cantonal čl. 82 st. 1); added after the comparison -/
  publicInstitution : Bool
  /-- the institution falls under the cantonal law (čl. 1, čl. 2 st. 1) -/
  underCantonalLaw : Bool
  /-- a public institution whose co-founders agreed on another law (cantonal čl. 15 st. 5) -/
  foundersChoseOtherLaw : Bool
  deriving DecidableEq, Repr

/-- The duration the contract provides. -/
inductive Duration where
  | indefinite
  | fixedYears (n : Nat)
  deriving DecidableEq, Repr

/-- Framework law čl. 33 st. 2: the full professor's contract is for an indefinite time. -/
def fullProfessorState : Exception Appointment where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 33 st. 2" }
  holds := fun s => s.title = .redovniProfesor

/-- Framework law čl. 33 st. 4: fixed-term, 'i to na period na koji je izabran'. -/
def electedPeriod : Norm Appointment Duration where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 33 st. 4" }
  enacted := 20070815
  scope := fun s => s.theological = false ∧ s.title ≠ .profesorVisokeSkole
  exceptions := [fullProfessorState]
  deontic := .duty fun s c => ∃ n, s.title.electedFor = some n ∧ c = .fixedYears n

/-- Cantonal law čl. 70 st. 2. -/
def fullProfessorCanton : Exception Appointment where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article := "čl. 70 st. 2" }
  holds := fun s => s.title = .redovniProfesor

/-- Cantonal law čl. 15 st. 5. -/
def otherLawAgreed : Exception Appointment where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article := "čl. 15 st. 5" }
  holds := fun s => s.publicInstitution = true ∧ s.foundersChoseOtherLaw = true

/-- Cantonal law čl. 82 st. 1: at a public institution employment is 'na razdoblje kako je određeno člankom 70.' (added
after the comparison). -/
def publicPeriod : Exception Appointment where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article := "čl. 82 st. 1" }
  holds := fun s => s.publicInstitution = true

/-- Cantonal law čl. 71 st. 2, with what 'drukčije' reaches as a parameter. -/
def agreedOtherwise (reach : Duration → Prop) : Norm Appointment Duration where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article := "čl. 71 st. 2" }
  enacted := 20090714
  scope := fun s => s.theological = false ∧ s.underCantonalLaw = true
  exceptions := [fullProfessorCanton, otherLawAgreed, publicPeriod]
  deontic := .permission fun _ c => reach c

/-- The plain reading: the contract may provide any duration, also an indefinite one. -/
def freeDuration : Norm Appointment Duration := agreedOtherwise fun _ => True

/-- A docent at a private university, elected for five years. -/
def witness : Appointment :=
  { title := .docent, theological := false, publicInstitution := false, underCantonalLaw := true
    foundersChoseOtherLaw := false }

/-- The collision for any reading of 'drukčije' that reaches some duration other than the docent's five years. -/
theorem conflict_of_reach {reach : Duration → Prop} {c : Duration} (hr : reach c) (hc : c ≠ .fixedYears 5) :
    GenuineConflict (agreedOtherwise reach) electedPeriod := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [agreedOtherwise, electedPeriod])
    (fun h => h) (fun h => h)⟩
  · exact ⟨by simp [agreedOtherwise, witness],
      by simp [agreedOtherwise, fullProfessorCanton, otherLawAgreed, publicPeriod, witness]⟩
  · exact ⟨by simp [electedPeriod, witness], by simp [electedPeriod, fullProfessorState, witness]⟩
  · refine ⟨c, hr, ?_⟩
    rintro ⟨n, hn, rfl⟩
    simp [witness, Title.electedFor] at hn
    exact hc (by rw [hn])

/-- A docent is elected for five years at a private university and the contract provides an indefinite employment. Cantonal čl. 71 st. 2 lets
the contract provide otherwise than a fixed term; čl. 33 st. 4 of the framework law requires a fixed term equal to the
period of election. Two legal orders, no clause giving way to the other norm: nothing reconciles them. -/
theorem conflict : GenuineConflict freeDuration electedPeriod :=
  conflict_of_reach (c := .indefinite) trivial (by simp)

/-- The same on the narrow reading, where only the length of the fixed term is free: three years for a docent. -/
theorem conflict_narrow_reading :
    GenuineConflict (agreedOtherwise fun c => ∃ n, c = .fixedYears n) electedPeriod :=
  conflict_of_reach (c := .fixedYears 3) ⟨3, rfl⟩ (by simp)

end BihLaw.Findings.Bih0793CrossCheck
