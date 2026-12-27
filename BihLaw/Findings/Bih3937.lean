import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3937 (rejected): prisoner sentenced to exactly five years: 'Drugim zatvorenicima' leaves the case to čl. 142 st. 2 (RS law on the execution of sanctions čl. 142 st. 2 and 3)

Decided in MH-2634. Text: 63/18 with 55/23 and 29/26 applied in this project; no official consolidated text exists.

Čl. 142:
* st. 2: 'Nakon izdržane jedne trećine pravosnažno izrečene kazne zatvora, osim lica iz stava 1. t. 2) i 3) ovog člana, mogu se odobriti pogodnosti … licima koja su osuđena na kaznu zatvora u
  trajanju od pet do deset godina.'
* st. 3: 'Drugim zatvorenicima koji su osuđeni na kaznu zatvora do pet godina, osim lica iz stava 1. t. 2) i 3) ovog člana, može se odobriti pogodnost … nakon izdržane jedne četvrtine …'

Why nothing collides. St. 3 speaks of 'drugi zatvorenici', prisoners other than those the paragraphs before it name. Whoever is sentenced to exactly five years is one of the persons of st. 2 ('od pet'), so not
one of the others. The state law's parallel rule is residual too ('ostalim zatvorenicima', čl. 174 st. 3). This is an inference from one word, no clause: st. 3 also names its own length and
repeats the exceptions, which a purely residual rule would not need. The word would then say nothing, though, so it is given its ordinary meaning and written as an `Exception`. The reading
without it is `conflict_if_not_residual`. If 'do pet' stopped below five nothing would collide either, so every other reading of the ends agrees.
-/

namespace BihLaw.Findings.Bih3937

open BihLaw BihLaw.Patterns

/-- A prisoner for whom a benefit used outside the prison is being decided on. -/
structure Prisoner where
  /-- The sentence imposed by the final judgment ('pravosnažno izrečena kazna zatvora'). -/
  sentence : Qty .month
  /-- What the fractions are taken of: the sentence, or after an amnesty the rest being served (st. 10). -/
  base : Qty .month
  /-- The part of `base` already served. -/
  served : Qty .month
  /-- Sentenced for an offence listed in st. 1 tač. 2. -/
  listedOffence : Bool
  /-- 'Povratnik u vršenju krivičnih djela', alcoholic or addict (st. 1 tač. 3). -/
  personAtRisk : Bool
  /-- The benefit is an extraordinary one (st. 5, čl. 141 st. 1 tač. 4). -/
  extraordinary : Bool
  /-- One of the bans of čl. 140 st. 5 to 10 holds (judgment not final, other criminal proceedings, …). -/
  barred : Bool
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- St. 5: 'Kriterijumi iz st. 1, 2, 3. i 4. ovog člana ne odnose se na vanredne pogodnosti'. -/
def extraordinaryLeave : Exception Prisoner :=
  { source := src "čl. 142 st. 5", holds := fun p => p.extraordinary = true }

/-- Čl. 140 st. 5 to 10: prisoners to whom no benefit outside the prison may be granted ('ne mogu se odobravati'). -/
def generalBans : Exception Prisoner :=
  { source := src "čl. 140 st. 5, 6, 7, 8, 9, 10", holds := fun p => p.barred = true }

/-- 'Osim lica iz stava 1. t. 2) i 3) ovog člana' (st. 2 and 3): the listed offences, recidivists, alcoholics, addicts. -/
def personsOfPar1 : Exception Prisoner :=
  { source := src "čl. 142 st. 1 tač. 2, 3"
    holds := fun p => (p.listedOffence = true ∧ p.sentence ≤ years 10) ∨ p.personAtRisk = true }

def fiveToTen : Band .month := { lower := .atLeast (years 5), upper := .atMost (years 10) }
def upToFive : Band .month := { upper := .atMost (years 5) }

/-- St. 2, for 'od pet do deset godina', outside the persons of st. 1 tač. 2 and 3. Compliant: no grant before a third is served. -/
def afterThird : Norm Prisoner Bool :=
  { source := src "čl. 142 st. 2"
    scope := fun p => fiveToTen.Contains p.sentence
    exceptions := [personsOfPar1, extraordinaryLeave]
    deontic := .duty fun p grant => grant = true → p.base.val ≤ 3 * p.served.val }

instance (p : Prisoner) : Decidable (afterThird.scope p) :=
  inferInstanceAs (Decidable (fiveToTen.Contains p.sentence))

/-- St. 3 without the word 'drugim': 'zatvorenicima koji su osuđeni na kaznu zatvora do pet godina, osim lica iz stava 1. t. 2) i 3)'. Allowed: a grant once a quarter is served. -/
def afterQuarterAlone : Norm Prisoner Bool :=
  { source := src "čl. 142 st. 3"
    scope := fun p => upToFive.Contains p.sentence
    exceptions := [personsOfPar1, extraordinaryLeave, generalBans]
    deontic := .permission fun p grant => grant = true ∧ p.base.val ≤ 4 * p.served.val }

instance (p : Prisoner) : Decidable (afterQuarterAlone.scope p) :=
  inferInstanceAs (Decidable (upToFive.Contains p.sentence))

/-- 'Drugim zatvorenicima': not those st. 2 names. -/
def namedInPar2 : Exception Prisoner :=
  { source := src "čl. 142 st. 3", holds := fun p => fiveToTen.Contains p.sentence }

/-- St. 3 as written. -/
def afterQuarter : Norm Prisoner Bool :=
  { afterQuarterAlone with exceptions := namedInPar2 :: afterQuarterAlone.exceptions }

instance (p : Prisoner) : Decidable (afterQuarter.scope p) :=
  inferInstanceAs (Decidable (upToFive.Contains p.sentence))

theorem no_collision (p : Prisoner) : ¬ Collide afterThird afterQuarter p :=
  fun h => h.2.1.2 _ (List.Mem.head _) h.1.1

/-- The finding fails: whoever falls under st. 2 is none of the 'other prisoners' of st. 3. -/
theorem not_genuine : ¬ GenuineConflict afterThird afterQuarter :=
  not_genuine_of_no_collide no_collision

/-- Five years for fraud, a year and a half served, none of the excepted persons, an ordinary benefit. -/
def witness : Prisoner :=
  { sentence := years 5, base := years 5, served := ⟨18⟩, listedOffence := false, personAtRisk := false,
    extraordinary := false, barred := false }

/-- St. 3 keeps its field: a prisoner with four years is governed by it. -/
theorem still_governs : afterQuarter.applies { witness with sentence := years 4, base := years 4 } := by
  refine ⟨by decide, ?_⟩
  intro e he
  simp only [afterQuarter, afterQuarterAlone, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact (by decide : ¬ fiveToTen.Contains (years 4))
  · simp [personsOfPar1, witness]
  · simp [extraordinaryLeave, witness]
  · simp [generalBans, witness]

/-- Control: the reading not taken. If 'drugim' excluded nobody, exactly five years would fall under both, a third (20 months) against a quarter (15 months). -/
theorem conflict_if_not_residual : GenuineConflict afterThird afterQuarterAlone := by
  refine genuine_of_one_act (s := witness) ⟨⟨by decide, ?_⟩, ⟨by decide, ?_⟩, true, ⟨rfl, by decide⟩, ?_⟩ rfl
    (t₁ := { witness with sentence := years 7 }) (t₂ := { witness with sentence := years 4 })
    (by decide) (by decide) (by decide) (by decide)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · simp [afterThird, personsOfPar1, extraordinaryLeave, witness]
  · simp [afterQuarterAlone, personsOfPar1, extraordinaryLeave, generalBans, witness]
  · intro h
    exact absurd (h rfl) (by decide)

end BihLaw.Findings.Bih3937
