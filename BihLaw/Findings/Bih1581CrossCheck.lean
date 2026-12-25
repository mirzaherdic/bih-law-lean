import BihLaw.Defects

/-!
# BIH-1581, cross-check (MH-1447)

Zakon o proračunima u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25,
8/26). Written from the claim and the corpus text, before the first module was opened.

* čl. 37 st. 1: 'Ako se za vrijeme provođenja mjera privremene obustave izvršavanja proračuna proračun ne može
  uravnotežiti, Vlada mora predložiti Skupštini izmjene i dopune proračuna, najkasnije u roku od 15 dana prije isteka
  roka za privremenu obustavu izvršavanja proračuna.'
* čl. 36 st. 1: the Government may suspend expenditure 'u trajanju do 45 dana'.
* čl. 37 st. 3: 'U tijeku postupka izmjena i dopuna proračuna, Vlada može, na prijedlog ministra financija, produljiti
  privremenu obustavu izvršavanja pojedinih izdataka.'
* čl. 37 st. 2: an amendment follows 'istom postupku koji se primjenjuje kod donošenja proračuna'; that procedure has steps
  before the Government's proposal to the Assembly (čl. 33 st. 1: the Ministry obtains an opinion 'prije dostavljanja
  nacrta, odnosno prijedloga proračuna Vladi').

**The reading.** Everything depends on the term from whose end the 15 days count. If it is the term the decision under
čl. 36 set, the duty is impossible when the imbalance shows in its last 15 days (`defect`). If a suspension extended under
čl. 37 st. 3 ends only when the extension ends, the Government can extend it and propose in time (`meetable_if_extended`).
The text does not say which 'rok' it means.
-/

namespace BihLaw.Findings.Bih1581CrossCheck

open BihLaw

/-- A suspension of expenditure. Its first day is day 1. -/
structure Suspension where
  /-- The length its decision set (čl. 36 st. 1). -/
  length : Nat
  /-- The day on which it shows that the budget cannot be balanced. -/
  shown : Nat
  deriving DecidableEq, Repr

/-- What the Government does. -/
structure Conduct where
  /-- The day of the proposal to the Assembly. -/
  proposed : Nat
  /-- Days by which it extends the suspension (čl. 37 st. 3); 0: no extension. -/
  extension : Nat
  deriving DecidableEq, Repr

/-- Which 'rok za privremenu obustavu' the 15 days are counted back from. -/
inductive Term where
  /-- The one set by the decision under čl. 36 st. 1. -/
  | asDecided
  /-- The one as extended under čl. 37 st. 3. -/
  | asExtended
  deriving DecidableEq, Repr

/-- The day the term ends. -/
def Term.ends : Term → Suspension → Conduct → Nat
  | .asDecided, s, _ => s.length
  | .asExtended, s, c => s.length + c.extension

/-- The duty of čl. 37 st. 1. Conditions: a suspension of at most 45 days (čl. 36 st. 1), and an imbalance that shows
while it runs ('za vrijeme provođenja mjera'). Compliant: a proposal that answers the imbalance, so not before it shows,
at least 15 days before the term ends. -/
def propose (t : Term) : Norm Suspension Conduct :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law
        act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
        gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26"
        article := "čl. 37 st. 1" }
    enacted := 20201231
    scope := fun s => s.length ≤ 45 ∧ 1 ≤ s.shown ∧ s.shown ≤ s.length
    deontic := .duty fun s c => s.shown ≤ c.proposed ∧ c.proposed + 15 ≤ t.ends s c }

/-- On the first reading the duty is impossible whenever the imbalance shows less than 15 days before the end. -/
theorem impossible_of_late (s : Suspension) (h : (propose .asDecided).scope s) (hl : s.length < s.shown + 15) :
    ImpossibleDutyAt (propose .asDecided) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨h1, h2⟩
  simp only [Term.ends] at h2
  omega

/-- Witness, on the reading that the term is the one the decision set: a suspension of 45 days, and on day 40 it shows that
the budget cannot be balanced. The last day for the proposal was day 30. -/
theorem defect : ImpossibleDuty (propose .asDecided) :=
  ⟨⟨45, 40⟩, impossible_of_late ⟨45, 40⟩ (by simp [propose]) (by decide)⟩

/-- A suspension of 15 days or less leaves no day at all. -/
theorem impossible_if_short (s : Suspension) (h : (propose .asDecided).scope s) (hs : s.length ≤ 15) :
    ImpossibleDutyAt (propose .asDecided) s :=
  impossible_of_late s h (by have := h.2.1; omega)

/-- On the other reading the duty can always be met: propose on the day the imbalance shows and extend by 15 days. -/
theorem meetable_if_extended : ¬ ImpossibleDuty (propose .asExtended) := by
  refine not_impossibleDuty_of_meetable rfl ?_
  intro s ⟨⟨_, _, h⟩, _⟩
  exact ⟨⟨s.shown, 15⟩, Nat.le_refl _, by simp only [Term.ends]; omega⟩

end BihLaw.Findings.Bih1581CrossCheck
