import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3934: prisoner sentenced to exactly eight years: benefits outside the prison after a half of the sentence vs after a third (state law on the execution of sanctions čl. 174 st. 2)

Formalized in MH-2634. Text: the official consolidated text 22/16.

Čl. 174 ('Ograničenja za odobravanje pogodnosti') st. 2: 'Licima koja su osuđena na kaznu zatvora od osam do deset godina, a nisu počinila krivična djela iz tač. 1. i 2. stava (1) ovog člana i
nisu višestruki povratnici, alkoholičari ili narkomani, pogodnosti koje se koriste van kruga zavoda mogu se odobriti nakon izdržane jedne polovine izrečene kazne zatvora, a za lica osuđena na
kaznu zatvora od pet do osam godina zatvora, pogodnosti koje se koriste van kruga zavoda, mogu se odobriti nakon izdržane jedne trećine kazne zatvora.'

Readings the proof rests on.
* 'Od x do y' includes both ends, as in BIH-0270 to BIH-0272. The article begins the next band with 'preko deset godina' (st. 1 tač. 2) where 'do deset' ends, and čl. 150 st. 3 pairs 'do jedne
  godine' with 'preko jedne godine', so the act's 'do' takes its number in. With 'do osam' read as below eight nothing collides (`apart_if_exclusive`).
* 'Mogu se odobriti nakon izdržane jedne polovine' also says that the benefit may not be granted before. The article is headed 'Ograničenja', and st. 5 calls its rules 'kriteriji'. Read as a bare
  permission it forbids nothing and nothing collides (`no_collision_if_bare_permission`).

Modelling choices.
* Situation: the prisoner whose benefit the director decides on, by the sentence, the part served and what st. 1 and 5 ask. Lengths in whole months.
* Conduct: whether the benefit is granted now (`true`) or not.
* The second rule does not repeat the conditions on offences and persons; st. 1 (three fifths for listed offences, alcoholics, addicts and multiple recidivists) is its exception.
  In the first rule 'krivična djela iz tač. 1. i 2.' means those of tač. 1: tač. 2 names a length, no offence.
* St. 5 takes the leave for illness, death and the like (čl. 169 tač. 4) out of both rules; st. 9 bars every benefit during treatment outside the prison.
* Added after the cross-check (MH-2638): čl. 175 (benefits withheld in exceptional circumstances) and čl. 176 (persons deprived of citizenship or declared dangerous to national security) are exceptions of the
  second rule too (`generalBars`).
-/

namespace BihLaw.Findings.Bih3934

open BihLaw BihLaw.Patterns

/-- A prisoner for whom a benefit used outside the prison is being decided on. -/
structure Prisoner where
  /-- The sentence imposed ('izrečena kazna zatvora'). -/
  sentence : Qty .month
  /-- The part of it already served. -/
  served : Qty .month
  /-- Sentenced for an offence listed in čl. 174 st. 1 tač. 1. -/
  listedOffence : Bool
  /-- 'Alkoholičar, narkoman' or 'višestruki povratnik' (st. 1 tač. 3, st. 2). -/
  personAtRisk : Bool
  /-- The benefit is the leave of čl. 169 tač. 4 (st. 5). -/
  extraordinary : Bool
  /-- In treatment in a health institution outside the prison (st. 9). -/
  inTreatment : Bool
  /-- Benefits are withheld (čl. 175), or the prisoner has the status of čl. 176. -/
  barred : Bool
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)", article }

/-- St. 5: 'Kriteriji iz st. (1), (2), (3) i (4) ovog člana ne odnose se na odobravanje pogodnosti iz tačke 4. člana 169.' -/
def extraordinaryLeave : Exception Prisoner :=
  { source := src "čl. 174 st. 5", holds := fun p => p.extraordinary = true }

/-- St. 9: 'Za vrijeme boravka na liječenju … ne mogu odobravati vanzavodske pogodnosti.' -/
def treatment : Exception Prisoner :=
  { source := src "čl. 174 st. 9", holds := fun p => p.inTreatment = true }

/-- Čl. 175 st. 1: 'korištenje pogodnosti može se uskratiti'; čl. 176: 'neće se odobravati pogodnosti van kruga zavoda' (added in MH-2638). -/
def generalBars : Exception Prisoner :=
  { source := src "čl. 175, 176", holds := fun p => p.barred = true }

/-- St. 1 tač. 1 and 3: three fifths for the listed offences and persons. -/
def stricterRule : Exception Prisoner :=
  { source := src "čl. 174 st. 1", holds := fun p => p.listedOffence = true ∨ p.personAtRisk = true }

def eightToTen : Band .month := { lower := .atLeast (years 8), upper := .atMost (years 10) }
def fiveToEight : Band .month := { lower := .atLeast (years 5), upper := .atMost (years 8) }

/-- St. 2, first rule: 'Licima koja su osuđena na kaznu zatvora od osam do deset godina, a nisu počinila krivična djela iz tač. 1. i 2. … i nisu višestruki povratnici, alkoholičari ili narkomani, …
mogu se odobriti nakon izdržane jedne polovine izrečene kazne'. Compliant: no grant before a half is served. -/
def afterHalf : Norm Prisoner Bool :=
  { source := src "čl. 174 st. 2"
    scope := fun p => eightToTen.Contains p.sentence ∧ p.listedOffence = false ∧ p.personAtRisk = false
    exceptions := [extraordinaryLeave]
    deontic := .duty fun p grant => grant = true → p.sentence.val ≤ 2 * p.served.val }

instance (p : Prisoner) : Decidable (afterHalf.scope p) :=
  inferInstanceAs (Decidable (eightToTen.Contains p.sentence ∧ p.listedOffence = false ∧ p.personAtRisk = false))

/-- St. 2, second rule: 'za lica osuđena na kaznu zatvora od pet do osam godina zatvora, … mogu se odobriti nakon izdržane jedne trećine kazne'. Allowed: a grant once a third is served. -/
def afterThird : Norm Prisoner Bool :=
  { source := src "čl. 174 st. 2"
    scope := fun p => fiveToEight.Contains p.sentence
    exceptions := [stricterRule, extraordinaryLeave, treatment, generalBars]
    deontic := .permission fun p grant => grant = true ∧ p.sentence.val ≤ 3 * p.served.val }

instance (p : Prisoner) : Decidable (afterThird.scope p) :=
  inferInstanceAs (Decidable (fiveToEight.Contains p.sentence))

/-- Eight years for robbery, three years served, none of the listed persons, a weekend at home. -/
def witness : Prisoner :=
  { sentence := years 8, served := years 3, listedOffence := false, personAtRisk := false,
    extraordinary := false, inTreatment := false, barred := false }

theorem collide : Collide afterHalf afterThird witness := by
  refine ⟨⟨by decide, ?_⟩, ⟨by decide, ?_⟩, true, ?_, ?_⟩
  · simp [afterHalf, extraordinaryLeave, witness]
  · simp [afterThird, stricterRule, extraordinaryLeave, treatment, generalBars, witness]
  · exact ⟨rfl, by decide⟩
  · intro h
    exact absurd (h rfl) (by decide)

/-- The witness in words: the prisoner has exactly eight years, so both bands name the sentence. After three years a third (two years and eight months) is served and a half (four years) is not. The
second rule lets the director grant the weekend, the first does not. One sentence of one paragraph, no clause on priority, and the bands cross (nine years only in the first, six only in the
second), so the collision is genuine. -/
theorem conflict : GenuineConflict afterHalf afterThird :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with sentence := years 9 }) (t₂ := { witness with sentence := years 6 })
    (by decide) (by decide) (by decide) (by decide)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The bands share eight years and nothing else. -/
theorem overlap_only_at_eight (p : Prisoner) (h₁ : afterHalf.scope p) (h₂ : afterThird.scope p) :
    p.sentence.val = 96 := by
  have a : 12 * 8 ≤ p.sentence.val := h₁.1.1
  have b : p.sentence.val ≤ 12 * 8 := h₂.2
  omega

/-- Control: with 'do osam godina' read as below eight the bands do not meet. -/
theorem apart_if_exclusive :
    Band.Disjoint { lower := .atLeast (years 5), upper := .below (years 8) } eightToTen :=
  Band.halfOpen_disjoint _ _ _

/-- Control: if the first rule only allowed a grant after a half and forbade nothing, nothing would collide. -/
theorem no_collision_if_bare_permission (p : Prisoner) :
    ¬ Collide { afterHalf with deontic := .permission fun p grant => grant = true ∧ p.sentence.val ≤ 2 * p.served.val }
      afterThird p :=
  fun h => h.2.2

end BihLaw.Findings.Bih3934
