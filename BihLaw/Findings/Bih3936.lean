import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3936: prisoner sentenced to exactly ten years: benefits outside the prison after a half of the sentence vs after a third (RS law on the execution of sanctions čl. 142 st. 1 tač. 1 and st. 2)

Formalized in MH-2634. Text: 63/18 with 55/23 and 29/26 applied in this project; no official consolidated text exists.

Čl. 142:
* st. 1: 'Nakon izdržane jedne polovine pravosnažno izrečene kazne zatvora, pogodnosti koje se koriste van kruga Ustanove mogu se odobravati zatvorenicima: 1) koji su osuđeni na kaznu zatvora u
  trajanju od deset i više godina, bez obzira na vrstu krivičnog djela, …'
* st. 2: 'Nakon izdržane jedne trećine pravosnažno izrečene kazne zatvora, osim lica iz stava 1. t. 2) i 3) ovog člana, mogu se odobriti pogodnosti koje se koriste van kruga Ustanove licima koja
  su osuđena na kaznu zatvora u trajanju od pet do deset godina.'

Readings the proof rests on.
* 'Od pet do deset godina' includes ten, as in BIH-0270 to BIH-0272; čl. 83 st. 5 pairs 'do godinu dana' with 'preko godinu dana', so there the act's 'do' takes its number in. Against it: čl. 142 st. 1,
  144 st. 2 and 188 st. 2 pair 'do x' with 'od x i više', which fits a 'do' that stops short of x. Then nothing collides (`apart_if_exclusive`).
* St. 2 excepts the persons of st. 1 tač. 2 and 3 and not those of tač. 1. The words so leave a sentence of ten years under st. 2. If tač. 1 were read into the exception nothing would collide
  (`no_collision_if_item1_excepted`); the omission may show that the drafters thought the bands did not meet.
* 'Nakon izdržane jedne polovine … mogu se odobravati' also says: not before. St. 5 calls the rules 'kriterijumi'. Read as a bare permission it forbids nothing (`no_collision_if_bare_permission`).

Modelling choices.
* Situation: the prisoner by the sentence, the part served and what the article and čl. 140 ask. Lengths in whole months. Conduct: whether the benefit is granted now.
* St. 5 (extraordinary benefits) is an exception of both rules; the bans of čl. 140 are exceptions of the permission only.
-/

namespace BihLaw.Findings.Bih3936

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
def tenAndMore : Band .month := { lower := .atLeast (years 10) }

/-- St. 1 tač. 1: 'Nakon izdržane jedne polovine … mogu se odobravati zatvorenicima: 1) koji su osuđeni na kaznu zatvora u trajanju od deset i više godina, bez obzira na vrstu krivičnog djela'.
Compliant: no grant before a half is served. -/
def afterHalf : Norm Prisoner Bool :=
  { source := src "čl. 142 st. 1 tač. 1"
    scope := fun p => tenAndMore.Contains p.sentence
    exceptions := [extraordinaryLeave]
    deontic := .duty fun p grant => grant = true → p.base.val ≤ 2 * p.served.val }

instance (p : Prisoner) : Decidable (afterHalf.scope p) :=
  inferInstanceAs (Decidable (tenAndMore.Contains p.sentence))

/-- St. 2: 'Nakon izdržane jedne trećine …, osim lica iz stava 1. t. 2) i 3) ovog člana, mogu se odobriti … licima koja su osuđena na kaznu zatvora u trajanju od pet do deset godina.'
Allowed: a grant once a third is served. -/
def afterThird : Norm Prisoner Bool :=
  { source := src "čl. 142 st. 2"
    scope := fun p => fiveToTen.Contains p.sentence
    exceptions := [personsOfPar1, extraordinaryLeave, generalBans]
    deontic := .permission fun p grant => grant = true ∧ p.base.val ≤ 3 * p.served.val }

instance (p : Prisoner) : Decidable (afterThird.scope p) :=
  inferInstanceAs (Decidable (fiveToTen.Contains p.sentence))

/-- Ten years for an offence that is not listed, four years served, none of the excepted persons, an ordinary benefit. -/
def witness : Prisoner :=
  { sentence := years 10, base := years 10, served := years 4, listedOffence := false, personAtRisk := false,
    extraordinary := false, barred := false }

theorem collide : Collide afterHalf afterThird witness := by
  refine ⟨⟨by decide, ?_⟩, ⟨by decide, ?_⟩, true, ?_, ?_⟩
  · simp [afterHalf, extraordinaryLeave, witness]
  · simp [afterThird, personsOfPar1, extraordinaryLeave, generalBans, witness]
  · exact ⟨rfl, by decide⟩
  · intro h
    exact absurd (h rfl) (by decide)

/-- The witness in words: the prisoner has exactly ten years, which is 'deset i više' and 'od pet do deset'. After four years a third (three years and four months) is served and a half (five years)
is not. St. 2 lets the director grant the benefit, st. 1 does not. One article, no clause on priority, and the bands cross (twelve years only in st. 1, seven only in st. 2), so the collision is
genuine. -/
theorem conflict : GenuineConflict afterHalf afterThird :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with sentence := years 12 }) (t₂ := { witness with sentence := years 7 })
    (by decide) (by decide) (by decide) (by decide)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The bands share ten years and nothing else. -/
theorem overlap_only_at_ten (p : Prisoner) (h₁ : afterHalf.scope p) (h₂ : afterThird.scope p) :
    p.sentence.val = 120 := by
  have a : 12 * 10 ≤ p.sentence.val := h₁.1
  have b : p.sentence.val ≤ 12 * 10 := h₂.2
  omega

/-- Control: with 'do deset godina' read as below ten the bands do not meet. -/
theorem apart_if_exclusive :
    Band.Disjoint { lower := .atLeast (years 5), upper := .below (years 10) } tenAndMore :=
  Band.halfOpen_disjoint _ _ _

/-- Control: if st. 2 also excepted the persons of st. 1 tač. 1, nothing would collide. -/
theorem no_collision_if_item1_excepted (p : Prisoner) :
    ¬ Collide afterHalf
      { afterThird with exceptions :=
          { source := src "čl. 142 st. 1 tač. 1", holds := afterHalf.scope } :: afterThird.exceptions } p :=
  fun h => h.2.1.2 _ (List.Mem.head _) h.1.1

/-- Control: if st. 1 only allowed a grant after a half and forbade nothing, nothing would collide. -/
theorem no_collision_if_bare_permission (p : Prisoner) :
    ¬ Collide { afterHalf with deontic := .permission fun p grant => grant = true ∧ p.base.val ≤ 2 * p.served.val }
      afterThird p :=
  fun h => h.2.2

end BihLaw.Findings.Bih3936
