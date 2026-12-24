import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1060, cross-check (MH-1219)

Second formalization, written without reading `BihLaw.Findings.Bih1060` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1219 and the text in `corpus/`.

**The two dates.** The laws use the same sentence with another day: "do 1. aprila" and "do 1. juna". For a child whose
sixth birthday falls from 2 April to 1 June they name different calendar years. A child who turns six after 1 April first
satisfies "do 1. aprila navršava šest godina" in the next year, so the framework year is the next one.

**The one-year shift** (framework čl. 16 st. 4, cantonal čl. 3 st. 4) needs the parents' initiative or consent and a
decision of the authority. It is an exception to both norms; the witness has none. The canton's rule moves the start
forward for every such child, without either.

**Čl. 1 st. 17** of the framework law ("ne mogu se smanjivati") does not make an earlier start a permitted improvement:
st. 4 allows an earlier start only with the parents and only in the child's interest.
-/

namespace BihLaw.Findings.Bih1060CrossCheck

open BihLaw

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o osnovnoj školi"
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- A child and its sixth birthday, with what was decided about the start of schooling. -/
structure Situation where
  /-- the child lives in Srednjobosanski kanton, whose authorities and schools both laws bind (framework čl. 1 st. 16) -/
  inCanton : Bool
  /-- calendar year, month and day on which the child turns six -/
  sixYear : Nat
  sixMonth : Nat
  sixDay : Nat
  /-- the authority allowed a start one year earlier or later, on the parents' initiative or with their consent -/
  shiftAllowed : Bool
  deriving DecidableEq, Repr

/-- The birthday falls on or before the given day of its year. -/
def Situation.by (s : Situation) (month day : Nat) : Prop :=
  s.sixMonth < month ∨ (s.sixMonth = month ∧ s.sixDay ≤ day)

instance (s : Situation) (m d : Nat) : Decidable (s.by m d) := by unfold Situation.by; infer_instance

/-- The calendar year by whose cut-off day the child has turned six. -/
def startYear (s : Situation) (month day : Nat) : Nat :=
  if s.by month day then s.sixYear else s.sixYear + 1

/-- Framework čl. 16 st. 4: the authorities "na inicijativu ili uz saglasnost roditelja … mogu dozvoliti jednu godinu
ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta". -/
def stateShift : Exception Situation :=
  { source := okvirni "čl. 16 st. 4", holds := fun s => s.shiftAllowed = true }

/-- Cantonal čl. 3 st. 4: the Ministry, "na inicijativu ili uz saglasnost roditelja, može dopustiti da obavezno
obrazovanje počne jednu godinu ranije ili kasnije, ako je to u djetetovu interesu". -/
def cantonShift : Exception Situation :=
  { source := sbk "čl. 3 st. 4", holds := fun s => s.shiftAllowed = true }

/-- Framework čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest
godina života". In force since 1 July 2003 (čl. 61). The conduct is the calendar year in which the child starts. -/
def byFirstApril : Norm Situation Nat :=
  { source := okvirni "čl. 16 st. 2"
    enacted := 20030701
    scope := fun s => s.inCanton = true ∧ 2005 ≤ s.sixYear
    exceptions := [stateShift]
    deontic := .duty fun s y => y = startYear s 4 1 }

/-- Cantonal čl. 3 st. 2 (17/04, in force 31 December 2004): "Obavezno školovanje počinje u kalendarskoj godini u kojoj
dijete do 1. juna navršava šest godina života". Čl. 37: the parents answer for the enrolment. -/
def byFirstJune : Norm Situation Nat :=
  { source := sbk "čl. 3 st. 2, čl. 37"
    enacted := 20041231
    scope := fun s => s.inCanton = true ∧ 2005 ≤ s.sixYear
    exceptions := [cantonShift]
    deontic := .duty fun s y => y = startYear s 6 1 }

theorem unsettled : ¬ Settled byFirstApril byFirstJune ∧ ¬ Settled byFirstJune byFirstApril :=
  unsettled_of_order_ne (by simp [byFirstApril, byFirstJune, okvirni, sbk]) id id

/-- Every child of the canton who turns six from 2 April to 1 June, without an allowed shift, meets the clash. -/
theorem collide_between (s : Situation) (hc : s.inCanton = true) (hy : 2005 ≤ s.sixYear)
    (hn : s.shiftAllowed = false) (ha : ¬ s.by 4 1) (hj : s.by 6 1) :
    GenuineConflictAt byFirstApril byFirstJune s := by
  refine ⟨⟨⟨⟨hc, hy⟩, ?_⟩, ⟨⟨hc, hy⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    simp [byFirstApril] at he
    subst he
    simp [stateShift, hn]
  · intro e he
    simp [byFirstJune] at he
    subst he
    simp [cantonShift, hn]
  · intro y ⟨h1, h2⟩
    have h1' : y = startYear s 4 1 := h1
    have h2' : y = startYear s 6 1 := h2
    simp only [startYear, if_neg ha] at h1'
    simp only [startYear, if_pos hj] at h2'
    omega

/-- A child in Travnik who turns six on 15 May 2026; no shift was asked for or allowed. -/
def witness : Situation :=
  { inCanton := true, sixYear := 2026, sixMonth := 5, sixDay := 15, shiftAllowed := false }

/-- The canton starts the witness's schooling in 2026, the framework law in 2027. No start year meets both; the laws are
of different legal orders and neither yields. -/
theorem conflict : GenuineConflict byFirstApril byFirstJune :=
  ⟨witness, collide_between witness rfl (by decide) rfl (by decide) (by decide)⟩

/-- Control: a child who turns six by 1 April starts in the same year under both laws. -/
theorem same_year_by_april (s : Situation) (h : s.by 4 1) : startYear s 4 1 = startYear s 6 1 := by
  have h6 : s.by 6 1 := by
    unfold Situation.by at *
    omega
  simp [startYear, h, h6]

/-- Control: where the authority allowed a shift with the parents' consent, nothing collides. -/
theorem no_collision_if_shift (s : Situation) (h : s.shiftAllowed = true) :
    ¬ GenuineConflictAt byFirstApril byFirstJune s :=
  not_genuine_of_defeated (Or.inl ⟨stateShift, by simp [byFirstApril], h⟩)

end BihLaw.Findings.Bih1060CrossCheck
