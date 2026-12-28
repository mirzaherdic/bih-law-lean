import BihLaw.Defects

/-!
# BIH-3621: the single prison sentence for joined offences must exceed 20 years and may not exceed 20 years

Brčko Krivični zakon (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2650, on the shape of the FBiH twin BIH-2166.

Čl. 54 st. 2 tač. b: 'ako je za krivična djela u sticaju sud utvrdio kazne zatvora, jedinstvena kazna zatvora mora biti veća od svake pojedine utvrđene kazne, ali ne
smije dostići zbir utvrđenih kazni niti preći dvadeset godina;'

Two cases in which no sentence meets item b):

* **20 years and two years** (`defect`). More than 20 years is required and forbidden. Only item b) is used, not čl. 43 st. 2 (`impossible_whatever_form`).
* **One year and one month** (`impossible_year_month`). The sentence must lie between 12 and 13 months, and over six months prison is imposed only in full years and
  months (čl. 43 st. 2). This case rests on that rule of form (`year_month_without_form`).

'Mora biti veća' is a command. If the heaviest sentence could absorb the others, 20 years would do (`absorption_possible`); the text of item b) does not allow it.
Item d) (at most eight years where every offence carries up to three) only narrows what complies and is not modelled.
-/

namespace BihLaw.Findings.Bih3621

open BihLaw

/-- A prison sentence in months and days. A year is 12 months. -/
structure Term where
  months : Nat
  days : Nat
  deriving DecidableEq, Repr

/-- Length in days, a month counted as 30. Sentences in full months compare the same way whatever length a month is given. -/
def Term.len (t : Term) : Nat := t.months * 30 + t.days

def years (n : Nat) : Term := ⟨12 * n, 0⟩

/-- The sum of the sentences determined ('zbir utvrđenih kazni'). -/
def total : List Term → Nat
  | [] => 0
  | t :: ts => t.len + total ts

/-- čl. 43 st. 1: 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.' -/
def InLimits (t : Term) : Prop := 30 ≤ t.len ∧ t.len ≤ (years 20).len

/-- čl. 43 st. 2: 'Kazna zatvora izriče se na pune godine i mjesece, a do šest mjeseci i na pune dane.' -/
def FullUnits (t : Term) : Prop := t.days < 30 ∧ (t.days = 0 ∨ t.months < 6)

/-- One person tried for several offences. -/
structure Joinder where
  /-- the prison sentences determined, one for each offence (čl. 54 st. 1: 'sud će prvo utvrditi kazne za svako od tih krivičnih djela') -/
  determined : List Term
  /-- the offences form a 'produženo krivično djelo', to which the rules on joinder do not apply (čl. 55 st. 1) -/
  continued : Bool
  /-- an offence committed while serving a sentence, punished independently of the earlier sentence (čl. 56 st. 2) -/
  independent : Bool
  deriving Repr

/-- The consolidated text 19/20 with 3/24 and 14/24 applied in `corpus/`. -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24",
    article }

/-- How many of the sentences exceed ten years. -/
def overTen (ts : List Term) : Nat := (ts.filter fun t => decide ((years 10).len < t.len)).length

/-- čl. 54 st. 2 tač. b (quoted above), with a rule of form `form` for the sentence.

Conditions: two or more offences, prison determined for each within the limits of čl. 43 st. 1. Exceptions: continued offence (čl. 55 st. 1), independent sentence
(čl. 56 st. 2), and item c), long-term imprisonment where two or more sentences exceed ten years. Item c) only permits ('može'); it is counted as an exception so that
the witness does not depend on it. Compliant: longer than each sentence, below their sum, at most 20 years, and imposed in the form the law allows. -/
def single (form : Term → Prop) : Norm Joinder Term :=
  { source := src "čl. 54 st. 2 tač. b"
    scope := fun s => 2 ≤ s.determined.length ∧ ∀ t ∈ s.determined, InLimits t
    exceptions := [
      { source := src "čl. 55 st. 1", holds := fun s => s.continued = true },
      { source := src "čl. 56 st. 2", holds := fun s => s.independent = true },
      { source := src "čl. 54 st. 2 tač. c", holds := fun s => 2 ≤ overTen s.determined }]
    deontic := .duty fun s c =>
      (∀ t ∈ s.determined, t.len < c.len) ∧ c.len < total s.determined ∧ InLimits c ∧ form c }

def two (a b : Term) : Joinder := ⟨[a, b], false, false⟩

theorem two_applies (form : Term → Prop) (a b : Term) (ha : InLimits a) (hb : InLimits b) (h : overTen [a, b] < 2) :
    (single form).applies (two a b) := by
  refine ⟨⟨Nat.le_refl 2, ?_⟩, ?_⟩
  · intro t ht
    simp only [two, List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl <;> assumption
  · intro e he
    simp only [single, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact Bool.false_ne_true
    · exact Bool.false_ne_true
    · exact Nat.not_le_of_lt h

/-- 20 years for one offence, two years for another: impossible whatever the rule on the form of a sentence. -/
theorem impossible_whatever_form (form : Term → Prop) : ImpossibleDuty (single form) := by
  refine ⟨two (years 20) (years 2), two_applies form _ _ (by unfold InLimits; decide) (by unfold InLimits; decide) (by decide), ?_⟩
  intro c ⟨h, _, hl, _⟩
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (h (years 20) (List.mem_cons_self ..)) hl.2)

/-- The duty as the law has it. Witness: a court determines 20 years, the longest prison sentence, for one offence and two years for another. Both are prison sentences
within čl. 43, only one exceeds ten years, so item b) governs. The single sentence would have to be longer than 20 years and not longer. -/
theorem defect : ImpossibleDuty (single FullUnits) := impossible_whatever_form FullUnits

/-- The second case: one year and one month. No sentence in full months lies between 12 and 13 months. -/
theorem impossible_year_month : ImpossibleDutyAt (single FullUnits) (two (years 1) ⟨1, 0⟩) := by
  refine ⟨two_applies _ _ _ (by unfold InLimits; decide) (by unfold InLimits; decide) (by decide), ?_⟩
  intro c ⟨h, hs, _, hd, hf⟩
  have h1 : 360 < c.months * 30 + c.days := h (years 1) (List.mem_cons_self ..)
  have h2 : c.months * 30 + c.days < 390 := hs
  omega

/-- Control: without čl. 43 st. 2 the second case has a sentence, a year and 15 days. -/
theorem year_month_without_form : ∃ c : Term, (∀ t ∈ [years 1, ⟨1, 0⟩], t.len < c.len) ∧ c.len < total [years 1, ⟨1, 0⟩] ∧ InLimits c :=
  ⟨⟨12, 15⟩, by decide, by decide, by unfold InLimits; decide⟩

/-- Control: an ordinary case can be met. Five years and three years: six years. -/
theorem ordinary_possible : ¬ ImpossibleDutyAt (single FullUnits) (two (years 5) (years 3)) := by
  intro h
  exact h.2 (years 6) ⟨by unfold two; decide, by decide, by unfold InLimits; decide, by unfold FullUnits; decide⟩

/-- Control: if the single sentence had only to be no shorter than each sentence (absorption), 20 years would do in the first case. -/
theorem absorption_possible : (∀ t ∈ [years 20, years 2], t.len ≤ (years 20).len) ∧ (years 20).len < total [years 20, years 2] ∧
    InLimits (years 20) ∧ FullUnits (years 20) :=
  ⟨by decide, by decide, by unfold InLimits; decide, by unfold FullUnits; decide⟩

/-- Control: with two sentences over ten years item c) opens long-term imprisonment, and the case is left out. -/
theorem long_term_route : ¬ (single FullUnits).applies (two (years 20) (years 11)) :=
  Norm.not_applies_of_defeated ⟨_, List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)), by
    show 2 ≤ overTen [years 20, years 11]
    decide⟩

end BihLaw.Findings.Bih3621
