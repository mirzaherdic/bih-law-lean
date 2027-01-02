import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0864: Deferring or advancing the start of compulsory education by more than a year: compulsory education begins in the calendar year in which the child turns six by 1 April, and the competent authorities may allow 'jednu godinu' of earlier or deferred start (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs the Ministry of Kanton 10 may allow 'raniji ili odgođeni početak obveznog obrazovanja' with no limit of length (Zakon o osnovnom školstvu čl. 41 st. 4)

Formalized in MH-3027. The cantonal act is read in 12/04 with 12/08 applied (corpus `meta.json`).

Okvirni zakon čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest
godina života i traje bez prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz
konsultacije s drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka
obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta.'

Zakon o osnovnom školstvu čl. 41 st. 4 (wording of 12/08 čl. 8): 'Ministarstvo može, na inicijativu ili uz suglasnost
roditelja, staratelja, i usvojitelja … i uz konzultacije s drugim stručnim i nadležnim institucijama, dozvoliti raniji
ili odgođeni početak obveznog obrazovanja, ukoliko je to u najboljem interesu djece.' st. 5: 'Dobnu granicu upisa utvrdit
će Ministarstvo posebnim aktom.' That act, Odluka o dobnoj granici upisa djece u osnovnu školu (5/25), čl. 1: the
children who are six 'do 1. rujna tekuće godine'; čl. 2 repeats čl. 41 st. 4, again with no length; čl. 3 refers to the
powers under 'Pravilnika o upisu djece u osnovnu školu (… broj: 5/05)'. That rulebook, čl. 3 st. 3: 'Ministarstvo može
dozvoliti jednu godinu ranijeg ili odgođenog početka obrazovanja, ukoliko je to u najboljem interesu djeteta.'

**The length of the deferral decides, and the texts leave it open** (`Length`).
* `unlimited`: čl. 41 st. 4 lets the Ministry allow any length. For it: until 12/08 the paragraph said 'dozvoliti jednu
  godinu ranijeg ili odgođenog početka', as the framework does; 12/08 took the words 'jednu godinu' out; the decision of
  2025 has no limit either; the rulebook of 2005 was made under the earlier wording and stands below the law.
* `oneYear`: the Ministry may allow one year. For it: the paragraph names no length and so does not say that two years are
  allowed; the Ministry's own rulebook, which its decision of 2025 treats as in force, says 'jednu godinu'.
No words decide between them, so the finding stays a candidate: `conflict` holds on the first reading only, and
`no_conflict_oneYear` shows that on the second nothing collides in any situation.

Other modelling choices (the framework norm as in BIH-0727).
* Situation: a child that has not begun compulsory education, and the calendar year `year` in which it is asked whether
  the child must begin. Conduct: whether the child begins in the school year that starts in `year`.
* `dueYear`: the first calendar year by whose cut-off day the child has turned six: 1 April (framework), 1 September
  (Kanton 10). The witness was born in January, so the two agree and the collision is not about the cut-off.
* Framework st. 4 is an `Exception` of st. 2 and by its words 'jednu godinu' lifts the duty for one year only. It is
  written without the consultations and the best interest, which only narrows the framework norm.
* 'u najboljem interesu djece' is an open term, decided by the Ministry.
* An earlier start of more than a year is not modelled; the title's claim rests here on the deferral.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0864

/-- A child in Kanton 10 who has not begun compulsory education, and the calendar year in question. -/
structure Child where
  /-- The calendar year in which the school year in question starts. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The deferral the Ministry allowed, in years; 0 for none. -/
  deferralYears : Nat
  /-- It was allowed on the parents' initiative or with their consent. -/
  parentsAgree : Bool
  /-- Other professional and competent institutions were consulted. -/
  consulted : Bool
  deriving Repr

/-- The first calendar year by whose `month`/`day` (included) the child has turned six. -/
def Child.dueYear (c : Child) (month day : Nat) : Nat :=
  if c.birthMonth < month ∨ (c.birthMonth = month ∧ c.birthDay ≤ day) then c.birthYear + 6 else c.birthYear + 7

/-- The two readings of the length the Ministry may allow under čl. 41 st. 4. -/
inductive Length where
  /-- Any length: 12/08 removed 'jednu godinu'. -/
  | unlimited
  /-- One year, as rulebook 5/05 čl. 3 st. 3 says. -/
  | oneYear
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def k10Source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08",
    article := article }

/-- Kanton 10 čl. 41 st. 4. -/
def bestInterest : OpenTerm Child :=
  { term := "ukoliko je to u najboljem interesu djece"
    source := k10Source "čl. 41 st. 4"
    decidedBy := "the cantonal Ministry allowing the deferral, under court review"
    why := "what is best for the child is an assessment of the single case" }

/-- Framework čl. 16 st. 4: '… mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja …'. A
deferral, of whatever length, lifts the duty for one year: the year in which the child was due. -/
def oneYearDeferral : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.year = c.dueYear 4 1 ∧ 1 ≤ c.deferralYears ∧ c.parentsAgree = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života'.

Conditions encoded: the child has not begun, and the year in which it is six by 1 April has come. Exception: st. 4.
Compliant: the child begins in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.dueYear 4 1 ≤ c.year
    exceptions := [oneYearDeferral]
    deontic := .duty fun _ begins => begins = true }

/-- Kanton 10 čl. 41 st. 4: 'Ministarstvo može … dozvoliti raniji ili odgođeni početak obveznog obrazovanja, ukoliko je
to u najboljem interesu djece.'

Conditions encoded: a deferral allowed on the parents' initiative or with their consent, after consultations and in the
child's best interest; `year` is one of the deferred years, counted from the cantonal due year (st. 5, decision 5/25
čl. 1); on the `oneYear` reading the deferral is of one year. Allowed: the child does not begin in `year`. -/
def k10Deferral (l : Length) : Norm Child Bool :=
  ({ source := k10Source "čl. 41 st. 4"
     applies := fun c => 1 ≤ c.deferralYears ∧ (l = .oneYear → c.deferralYears ≤ 1) ∧ c.parentsAgree = true ∧
       c.consulted = true ∧ bestInterest.Holds c ∧
       c.dueYear 9 1 ≤ c.year ∧ c.year < c.dueYear 9 1 + c.deferralYears
     allows := fun _ begins => begins = false } : Permission Child Bool).toNorm

/-- Witness: a child with a developmental delay, born on 10 January 2020 in Glamoč. Under both laws it was due to begin
in 2026. At the parents' request and after consultations the Ministry allowed a start in 2028. The question is whether
the child must begin in 2027. -/
def witness : Child :=
  { year := 2027, birthYear := 2020, birthMonth := 1, birthDay := 10, deferralYears := 2,
    parentsAgree := true, consulted := true }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨show witness.dueYear 4 1 ≤ witness.year by decide, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  intro h
  exact absurd h.1 (by decide)

/-- On the `unlimited` reading, if the Ministry determines the deferral to be in the child's best interest (`h`), both
norms govern the witness: Kanton 10 allows the child not to begin in 2027, the second deferred year; the framework
required a start in 2026, lets one year be deferred, and so requires the start in 2027. Different legal orders, no
deferring clause: genuine. -/
theorem conflict (h : Determined [bestInterest] witness) :
    GenuineConflict frameworkStart (k10Deferral .unlimited) :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨by decide, (fun h => by cases h), rfl, rfl, h _ (by simp),
      by decide, by decide⟩,
    ⟨false, rfl, fun hx => Bool.noConfusion hx⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The cantonal due year is never later than the framework's: 1 September comes after 1 April. -/
theorem k10_due_le (c : Child) : c.dueYear 9 1 ≤ c.dueYear 4 1 := by
  unfold Child.dueYear
  split <;> split <;> omega

/-- On the `oneYear` reading nothing collides, whatever the date of birth: in the one deferred year the framework's own
st. 4 lifts the duty, or the child is not yet due under the framework. -/
theorem no_conflict_oneYear : ¬ GenuineConflict frameworkStart (k10Deferral .oneYear) := by
  intro ⟨c, hg⟩
  have hc := hg.1
  have hs : c.dueYear 4 1 ≤ c.year := hc.1.1
  obtain ⟨h1, h2, h3, _, _, _, h5⟩ := hc.2.1.1
  have h2' := h2 rfl
  have hle := k10_due_le c
  exact not_collide_of_defeated_left
    ⟨oneYearDeferral, List.mem_singleton.mpr rfl, by omega, h1, h3⟩ hc

/-- Control: in 2026, the first deferred year, nothing collides on either reading. -/
theorem no_collision_first_year (l : Length) :
    ¬ Collide frameworkStart (k10Deferral l) { witness with year := 2026 } :=
  not_collide_of_defeated_left ⟨oneYearDeferral, List.mem_singleton.mpr rfl, by decide, by decide, rfl⟩

end BihLaw.Findings.Bih0864
