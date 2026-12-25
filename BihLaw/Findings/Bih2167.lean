import BihLaw.Defects

/-!
# BIH-2167: the single long-term imprisonment must exceed 45 years and may not exceed 45 years

FBiH Krivični zakon, čl. 54 st. 2 tač. a (since 42/10): 'ako je za krivična djela u sticaju sud utvrdio kazne dugotrajnog zatvora ili dugotrajnog zatvora i zatvora,
jedinstvena kazna dugotrajnog zatvora mora biti veća od svake pojedine utvrđene kazne, ali ne smije prijeći 45 godina;'

Long-term imprisonment lasts 21 to 45 years (čl. 43b st. 1) and is imposed only in full years (st. 4). Where a court determines 45 years for one offence and any
sentence for another, the single sentence would have to be longer than 45 years and not longer. Čl. 43b st. 2 (never the only punishment laid down for an offence)
does not stop a court from choosing it, nor from choosing its upper limit (čl. 49 st. 1). 45 years is the only such sentence (`below_max_possible`).
-/

namespace BihLaw.Findings.Bih2167

open BihLaw

/-- A sentence determined for one offence, in months. -/
inductive Sentence where
  /-- 'kazna dugotrajnog zatvora', in full years (čl. 43b st. 4) -/
  | longTerm (years : Nat)
  /-- 'kazna zatvora' -/
  | prison (months : Nat)
  deriving DecidableEq, Repr

def Sentence.months : Sentence → Nat
  | .longTerm y => 12 * y
  | .prison m => m

def Sentence.isLongTerm : Sentence → Bool
  | .longTerm _ => true
  | .prison _ => false

/-- čl. 43b st. 1: 'od 21 do 45 godina'; čl. 43 st. 1: 30 days (here one month) to 20 years. -/
def Sentence.InLimits : Sentence → Prop
  | .longTerm y => 21 ≤ y ∧ y ≤ 45
  | .prison m => 1 ≤ m ∧ m ≤ 240

/-- One person tried for several offences. -/
structure Joinder where
  determined : List Sentence
  /-- a 'produženo krivično djelo' (čl. 55 st. 1) -/
  continued : Bool
  /-- an offence committed while serving a sentence, punished independently (čl. 56 st. 2) -/
  independent : Bool
  deriving Repr

/-- The law of 36/03 as amended to 58/25 (amendments applied in `corpus/`, no official consolidated text). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article }

/-- čl. 54 st. 2 tač. a (quoted above).

Conditions: two or more offences, a sentence within its legal limits for each, at least one of them long-term imprisonment. Exceptions: continued offence (čl. 55 st. 1),
independent sentence (čl. 56 st. 2). Conduct: the years of the single long-term imprisonment. Compliant: longer than each sentence determined, at most 45 years, at least 21. -/
def single : Norm Joinder Nat :=
  { source := src "čl. 54 st. 2 tač. a", enacted := 20030801
    scope := fun s => 2 ≤ s.determined.length ∧ (∀ t ∈ s.determined, t.InLimits) ∧ ∃ t ∈ s.determined, t.isLongTerm = true
    exceptions := [
      { source := src "čl. 55 st. 1", holds := fun s => s.continued = true },
      { source := src "čl. 56 st. 2", holds := fun s => s.independent = true }]
    deontic := .duty fun s y => (∀ t ∈ s.determined, t.months < 12 * y) ∧ 21 ≤ y ∧ y ≤ 45 }

/-- Long-term imprisonment of `y` years for one offence, five years of prison for another. -/
def withFive (y : Nat) : Joinder := ⟨[.longTerm y, .prison 60], false, false⟩

theorem withFive_applies {y : Nat} (h1 : 21 ≤ y) (h2 : y ≤ 45) : single.applies (withFive y) := by
  refine ⟨⟨Nat.le_refl 2, ?_, .longTerm y, List.mem_cons_self .., rfl⟩, ?_⟩
  · intro t ht
    simp only [withFive, List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl
    · exact ⟨h1, h2⟩
    · exact ⟨by decide, by decide⟩
  · intro e he
    simp only [single, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> exact Bool.false_ne_true

/-- Witness: a court determines 45 years of long-term imprisonment for one offence and five years of prison for another. -/
theorem defect : ImpossibleDuty single := by
  refine ⟨withFive 45, withFive_applies (by decide) (by decide), ?_⟩
  intro y ⟨h, _, hy⟩
  have : 12 * 45 < 12 * y := h (.longTerm 45) (List.mem_cons_self ..)
  omega

/-- Control: below 45 years there is always a sentence, one year more (beside five years of prison). -/
theorem below_max_possible {y : Nat} (h1 : 21 ≤ y) (h2 : y < 45) : ¬ ImpossibleDutyAt single (withFive y) := by
  intro h
  refine h.2 (y + 1) ⟨?_, by omega, by omega⟩
  intro t ht
  simp only [withFive, List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> simp only [Sentence.months] <;> omega

/-- Control: if the single sentence had only to be no shorter than each sentence, 45 years would do. -/
theorem absorption_possible : ∀ t ∈ (withFive 45).determined, t.months ≤ 12 * 45 := by
  unfold withFive
  decide

end BihLaw.Findings.Bih2167
