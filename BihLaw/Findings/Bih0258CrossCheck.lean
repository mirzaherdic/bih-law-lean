import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0258, cross-check (MH-634)

Second formalization, written without reading `BihLaw.Findings.Bih0258` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/canton-unsko-sanski/zakon-o-osnovnom-odgoju-i-obrazovanju/` (Službeni glasnik Unsko-sanskog kantona
19/23 with 20/24 and 5/26 applied by hand; neither amending law touched čl. 22, 74 or 76) and
`corpus/state/okvirni-zakon-o-osnovnom-i-srednjem-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH
18/03, no amending law; paragraphs unnumbered in the source, counted as `meta.json` says).

**The cantonal law.** Zakon o osnovnom odgoju i obrazovanju (USK 19/23, 20/24, 5/26):

* čl. 76 st. 5: "U prvi razred se upisuju djeca koja u martu tekuće godine napune 5 godina i šest mjeseci i
  koja su zdravstveno sposobna." (st. 1: enrolment in April "na osnovi spiska školskih obveznika"; st. 2: on the
  school commission's finding and the medical certificate; st. 6: an older child not enrolled earlier "može se
  upisati".)
* čl. 74 st. 1: "Roditelji djeteta koje je uzrasta za obavezno školovanje dužni su osigurati da dijete bude
  upisano u školu, …" — enrolment under čl. 76 st. 5 is compulsory, not a parents' option.
* čl. 22 st. 1: "Ministar, na inicijativu roditelja i uz konsultaciju s nadležnom službom u primarnoj
  zdravstvenoj zaštiti može dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je
  to u najboljem interesu djeteta." A granted delay takes the child out of čl. 76 st. 5 for the year
  (`Exception`).

**The state law.** Okvirni zakon o osnovnom i srednjem obrazovanju u BiH (Službeni glasnik BiH 18/03):

* čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest
  godina života …"
* čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s
  drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog
  obrazovanja, ukoliko je to u najboljem interesu djeteta."
* čl. 16 st. 6: "Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života."
* čl. 1 st. 16: the competent education authorities of the cantons and the schools "obavezni su primjenjivati i
  poštivati principe i norme utvrđene ovim zakonom"; st. 17: "Principi i standardi … ne mogu se smanjivati."

**Readings.**

* *Start year under the state law.* A child born on or before 1 April turns six by 1 April of its sixth
  birthday's year, so compulsory education begins that year; a child born later in the year begins it in the
  next calendar year (`stateStart`).
* *The start is binding, not a floor the canton may lower.* čl. 16 st. 2 fixes when compulsory education begins,
  and st. 4 allows one year earlier only by a decision of the authorities taken on the parents' initiative or with
  their consent. Read together, compulsory education does not begin before the year of st. 2 unless st. 4 is used
  (`stateStartRule`, with st. 4 as its `Exception`).
* *"u martu tekuće godine napune 5 godina i šest mjeseci".* Read as a cut-off: the children who have turned five
  and a half by the end of March of the enrolment year (`turnedFiveAndHalfByMarch`). The literal reading (who turn
  it in March) gives only children born in September; the witness is such a child, so both readings cover it
  (`witness_turns_in_march`).
* *Age in months.* The child turns five and a half in month `birthYear·12 + (birthMonth − 1) + 66` (months
  counted from year 0, January = 0); the day of the month does not matter for March as a whole.
* "zdravstveno sposobna" is the finding of the medical certificate (čl. 76 st. 2), a fact of the situation.
* *The conduct.* Whether the child's compulsory schooling begins (enrolment in the first grade) in the year.

**The collision.** A healthy child born on 15 September 2020, in 2026, whose parents neither ask for nor agree to
an earlier start and for whom no authority has allowed one: it turned five and a half on 15 March 2026, so čl. 76
st. 5 enrols it in the first grade in 2026; it turns six only on 15 September 2026, after 1 April, so under čl. 16
st. 2 its compulsory education begins in 2027, and st. 4 is not used. No conduct honours both (`conflict`).

**Priority.** A cantonal law against a state law: no specialis, posterior or express clause reaches across legal
orders, and neither text yields to the other (`unsettled_of_order_ne`): genuine. Whether the state framework law
prevails over the cantonal law (čl. 1 st. 16, the canton's duty to harmonise, čl. 59 st. 3) is the question of
which norm to apply, not of whether the collision is a defect.

**Controls.** A child born on 15 March 2020 (six by 1 April 2026) falls under both and is enrolled in 2026 under
both (`no_collision_spring_birth`). Where the parents consent and the authority allowed an earlier start, the
state norm is defeated (`no_collision_with_permission`).
-/

namespace BihLaw.Findings.Bih0258CrossCheck

open BihLaw

/-- A child, in a calendar year in which it may be enrolled in the first grade. -/
structure Situation where
  birthYear : Nat
  /-- 1 = January … 12 = December -/
  birthMonth : Nat
  birthDay : Nat
  /-- the calendar year of the enrolment -/
  year : Nat
  /-- čl. 76 st. 5: "zdravstveno sposobna" (the medical certificate, čl. 76 st. 2) -/
  healthFit : Bool
  /-- state čl. 16 st. 4: "na inicijativu ili uz saglasnost roditelja" -/
  parentsInitiativeOrConsent : Bool
  /-- state čl. 16 st. 4 / USK čl. 22 st. 1: the authority allowed one year earlier start -/
  earlierStartAllowed : Bool
  /-- USK čl. 22 st. 1: the minister allowed one year delayed start -/
  delayedStartAllowed : Bool
  deriving Repr, DecidableEq

/-- Whether the child's compulsory schooling begins (enrolment in the first grade) in `year`. -/
structure Conduct where
  startsThisYear : Bool
  deriving Repr, DecidableEq

/-- The month (counted from January of year 0 as 0) in which the child turns five years and six months. -/
def fiveAndHalfMonth (s : Situation) : Nat := s.birthYear * 12 + (s.birthMonth - 1) + 66

/-- March of the enrolment year, counted the same way. -/
def marchOfYear (s : Situation) : Nat := s.year * 12 + 2

/-- čl. 76 st. 5 read as a cut-off: the child has turned five and a half by the end of March of the year. -/
def turnedFiveAndHalfByMarch (s : Situation) : Prop := fiveAndHalfMonth s ≤ marchOfYear s

/-- The child turns six by 1 April of its sixth birthday's year. -/
def sixByFirstApril (s : Situation) : Prop :=
  s.birthMonth < 4 ∨ (s.birthMonth = 4 ∧ s.birthDay = 1)

instance (s : Situation) : Decidable (sixByFirstApril s) := by
  unfold sixByFirstApril; infer_instance

/-- State čl. 16 st. 2: the calendar year in which compulsory education begins. -/
def stateStart (s : Situation) : Nat :=
  if sixByFirstApril s then s.birthYear + 6 else s.birthYear + 7

def uskSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

/-- USK čl. 76 st. 5: "U prvi razred se upisuju djeca koja u martu tekuće godine napune 5 godina i šest mjeseci
i koja su zdravstveno sposobna." (with čl. 74 st. 1: the parents' duty to enrol). Conditions: the child has
turned five and a half by March of the year; it is healthy. Duty: its schooling begins this year. Exception
(čl. 22 st. 1): the minister allowed a delayed start. -/
def uskEnrolment : Norm Situation Conduct :=
  { source := uskSrc "čl. 76 st. 5",
    scope := fun s => turnedFiveAndHalfByMarch s ∧ s.healthFit = true,
    exceptions := [{ source := uskSrc "čl. 22 st. 1", holds := fun s => s.delayedStartAllowed = true }],
    deontic := .duty fun _ c => c.startsThisYear = true }

/-- State čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila
navršava šest godina života …", read with st. 4. Condition: the year is before the year in which compulsory
education begins. Duty: it does not begin this year. Exception (st. 4): "na inicijativu ili uz saglasnost
roditelja … mogu dozvoliti jednu godinu ranijeg … početka": the parents asked or consented, the authority allowed
it, and the year is the one before the start year. -/
def stateStartRule : Norm Situation Conduct :=
  { source := stateSrc "čl. 16 st. 2",
    scope := fun s => s.year < stateStart s,
    exceptions := [{ source := stateSrc "čl. 16 st. 4",
                     holds := fun s => s.parentsInitiativeOrConsent = true ∧ s.earlierStartAllowed = true ∧
                       s.year + 1 = stateStart s }],
    deontic := .duty fun _ c => c.startsThisYear = false }

/-- The witness: a healthy child born on 15 September 2020, in 2026; no parental initiative or consent, no
earlier or delayed start allowed. -/
def witness : Situation :=
  { birthYear := 2020, birthMonth := 9, birthDay := 15, year := 2026, healthFit := true,
    parentsInitiativeOrConsent := false, earlierStartAllowed := false, delayedStartAllowed := false }

/-- The witness turns five and a half in March 2026 itself, so the literal reading covers it too. -/
theorem witness_turns_in_march : fiveAndHalfMonth witness = marchOfYear witness := by decide

theorem witness_start : stateStart witness = 2027 := by decide

theorem collide : Collide uskEnrolment stateStartRule witness := by
  refine ⟨⟨⟨show fiveAndHalfMonth witness ≤ marchOfYear witness by decide, rfl⟩, ?_⟩,
    ⟨show witness.year < stateStart witness by decide, ?_⟩, ?_⟩
  · intro e he
    simp [uskEnrolment] at he
    subst he
    intro h; cases h
  · intro e he
    simp [stateStartRule] at he
    subst he
    intro h; exact absurd h.1 (by decide)
  · intro c ⟨h1, h2⟩
    have h1' : c.startsThisYear = true := h1
    have h2' : c.startsThisYear = false := h2
    rw [h1'] at h2'
    cases h2'

theorem unsettled : ¬ Settled uskEnrolment stateStartRule ∧ ¬ Settled stateStartRule uskEnrolment :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- A healthy child born on 15 September 2020, in 2026, without parental initiative or consent and without any
authority's decision: čl. 76 st. 5 enrols it in the first grade in 2026 (five and a half on 15 March 2026);
under state čl. 16 st. 2 its compulsory education begins only in 2027 (six on 15 September 2026, after 1 April),
and st. 4 is not used. Cantonal against state law, no priority clause: genuine. -/
theorem conflict : GenuineConflict uskEnrolment stateStartRule :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- A child born on 15 March 2020 is six by 1 April 2026: compulsory education begins in 2026 under both, and
the state norm does not govern. -/
theorem no_collision_spring_birth :
    ¬ Collide uskEnrolment stateStartRule { witness with birthMonth := 3 } := by
  intro ⟨_, hb, _⟩
  have h : ({ witness with birthMonth := 3 } : Situation).year < stateStart { witness with birthMonth := 3 } := hb.1
  exact absurd h (by decide)

/-- With the parents' consent and the authority's permission (state čl. 16 st. 4) the state norm is defeated
in the year before the start year. -/
theorem no_collision_with_permission :
    ¬ Collide uskEnrolment stateStartRule
      { witness with parentsInitiativeOrConsent := true, earlierStartAllowed := true } := by
  intro ⟨_, hb, _⟩
  exact hb.2 _ (List.Mem.head _) ⟨rfl, rfl, by decide⟩

end BihLaw.Findings.Bih0258CrossCheck
