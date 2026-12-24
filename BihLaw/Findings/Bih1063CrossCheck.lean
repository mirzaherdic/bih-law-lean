import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1063, cross-check (MH-1219)

Second formalization, written without reading `BihLaw.Findings.Bih1063` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1219 and the text in `corpus/`.

**Eight years, not an age.** The framework law measures compulsory education by its length. Čl. 46 st. 5 of the cantonal law
lets the teachers' council end the pupil's status at 15 and does not ask how long the pupil has been at school. A pupil who
started late has less than eight years at 15.

**Adult education is not a continuation.** Losing the status ends compulsory education. The cantonal Zakon o obrazovanju
odraslih osoba (5/17) čl. 19 st. 3 admits persons over 15 without primary education, by voluntary enrolment in a programme.

**Čl. 3 of the cantonal law** repeats the eight years (st. 2) and speaks of children "od šeste do petnaeste godine života"
(st. 1). Neither is a condition in čl. 46 st. 5. If čl. 46 st. 5 were read as silently subject to čl. 3 st. 2, nothing would
collide (`no_collision_if_eight_years_done`).

**The witness's months.** Turned six in June 2010, after both cut-off days, so due to start in September 2011; start
deferred one year (allowed by framework čl. 16 st. 4 and cantonal čl. 3 st. 4) to September 2012; 15 in June 2019. That is
81 months, seven school years.

**Changed after the comparison** (the blind version is in the branch's first commit): the paragraph on adult
education cited only čl. 41 of this law and missed 5/17; the upper limit of 17 years is now a condition of čl. 46 st. 5.
-/

namespace BihLaw.Findings.Bih1063CrossCheck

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
  /-- "upućen da ponovi razred" (čl. 46 st. 4) -/
  sentToRepeat : Bool
  /-- the teachers' council decided on the loss of status -/
  councilDecision : Bool
  /-- the pupil's age in completed months at the decision -/
  ageMonths : Nat
  /-- months since the pupil's compulsory education began -/
  schoolingMonths : Nat
  deriving DecidableEq, Repr

/-- What the school does with the pupil's status. -/
inductive Conduct where
  | keepsStatus
  | endsStatus
  deriving DecidableEq, Repr

/-- Cantonal čl. 46 st. 5: the ground for the loss of status. -/
def improperConduct : OpenTerm Situation :=
  { term := "neprimjerenog odnosa prema učenju, nastavnicima, drugim učenicima te školskoj imovini"
    source := sbk "čl. 46 st. 5"
    decidedBy := "the teachers' council of the school (nastavničko vijeće, čl. 46 st. 5)"
    why := "the law does not say which conduct is improper or how grave it must be" }

/-- Framework čl. 16 st. 2: compulsory education "traje bez prekida tokom perioda koji ne može biti kraći od osam godina".
Čl. 1 st. 16 binds the canton's schools and authorities. Until eight years have passed, the school may not end it. In
force since 1 July 2003 (čl. 61). The law has no exception for conduct or failure. -/
def eightYears : Norm Situation Conduct :=
  { source := okvirni "čl. 16 st. 2"
    enacted := 20030701
    scope := fun s => s.inCanton = true
    deontic := .duty fun s c => s.schoolingMonths < 8 * 12 → c = .keepsStatus }

/-- Cantonal čl. 46 st. 5: a pupil sent to repeat a grade "u slučaju neprimjerenog odnosa … može, po odluci nastavničkog
vijeća, izgubiti status učenika osnovne škole kada navrši 15 godina života"; at 17 the status ends anyway. The law of 11/01, in force since 1 September
2001. -/
def lossOfStatus : Norm Situation Conduct :=
  { source := sbk "čl. 46 st. 5"
    enacted := 20010901
    scope := fun s => s.inCanton = true ∧ s.sentToRepeat = true ∧ improperConduct.Holds s ∧
      s.councilDecision = true ∧ 15 * 12 ≤ s.ageMonths ∧ s.ageMonths < 17 * 12
    deontic := .permission fun _ c => c = .endsStatus }

theorem unsettled : ¬ Settled lossOfStatus eightYears ∧ ¬ Settled eightYears lossOfStatus :=
  unsettled_of_order_ne (by simp [lossOfStatus, eightYears, okvirni, sbk]) id id

/-- Born in June 2004, started in September 2012 after an allowed deferral, sent to repeat a grade in June 2019 at 15. -/
def witness : Situation :=
  { inCanton := true, sentToRepeat := true, councilDecision := true, ageMonths := 180, schoolingMonths := 81 }

/-- If the teachers' council finds the conduct improper, čl. 46 st. 5 lets it end the witness's status after seven school
years; the framework law requires at least eight. Different legal orders, neither yields. -/
theorem conflict (h : improperConduct.Holds witness) : GenuineConflict lossOfStatus eightYears :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h, rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    .endsStatus, rfl, fun h => by cases h (by decide)⟩, unsettled⟩

/-- Control: once eight years have passed, the loss of status collides with nothing here. -/
theorem no_collision_if_eight_years_done (s : Situation) (h : 8 * 12 ≤ s.schoolingMonths) :
    ¬ GenuineConflictAt lossOfStatus eightYears s := by
  intro ⟨⟨_, _, c, _, hn⟩, _⟩
  exact hn fun hlt => absurd hlt (Nat.not_lt.mpr h)

end BihLaw.Findings.Bih1063CrossCheck
