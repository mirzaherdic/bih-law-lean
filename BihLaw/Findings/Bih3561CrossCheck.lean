import BihLaw.Defects

/-!
# BIH-3561, second formalization (cross-check, MH-2533)

State Krivični zakon čl. 53 st. 2 tač. a): the single sentence of long-term imprisonment for offences in concurrence.
Written from the articles alone.
-/

namespace BihLaw.Findings.Bih3561CrossCheck

def kz (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article := article }

/-- A sentence determined for one offence, in months. -/
inductive Sentence where
  | prison (months : Nat)
  | longTerm (years : Nat)
  deriving DecidableEq

def Sentence.months : Sentence → Nat
  | .prison m => m
  | .longTerm y => 12 * y

/-- Čl. 42 st. 1: prison of at most twenty years (its days, below six months, play no part here). Čl. 42b st. 1: long-term
imprisonment 'u trajanju od 21 do 45 godina', st. 4 'samo na pune godine'. -/
def Sentence.Valid : Sentence → Prop
  | .prison m => 1 ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

structure Case where
  determined : List Sentence
  /-- Čl. 53 st. 1: 'za koja mu se istovremeno sudi'; or čl. 55 st. 1: an earlier sentence is taken 'kao već utvrđenu'. -/
  triedTogetherOrTakenOver : Bool
  /-- Čl. 54 st. 1, 2: the acts form one continued offence. -/
  continuedOffence : Bool
  /-- Čl. 55 st. 2: an offence during the serving of a sentence, punished independently of it. -/
  punishedIndependently : Bool

/-- Tač. a): 'jedinstvena kazna dugotrajnog zatvora mora biti veća od svake pojedine utvrđene kazne, ali ne smije preći 45
godina'. The conduct is the single sentence imposed; it must be long-term imprisonment, in full years within čl. 42b. -/
def Complies (s : Case) (c : Sentence) : Prop :=
  ∃ y, c = .longTerm y ∧ 21 ≤ y ∧ (∀ t ∈ s.determined, t.months < 12 * y) ∧ y ≤ 45

/-- Čl. 53 st. 1 and st. 2 tač. a): 'više krivičnih djela'; 'ako je za krivična djela u sticaju sud utvrdio kazne dugotrajnog
zatvora ili dugotrajnog zatvora i zatvora': at least one of the sentences is long-term imprisonment. -/
def singleLongTerm : Norm Case Sentence :=
  { source := kz "čl. 53 st. 2 tač. a"
    scope := fun s => s.triedTogetherOrTakenOver = true ∧ 2 ≤ s.determined.length ∧
      (∀ t ∈ s.determined, t.Valid) ∧ ∃ y, .longTerm y ∈ s.determined
    exceptions :=
      [{ source := kz "čl. 54 st. 1", holds := fun s => s.continuedOffence = true },
       { source := kz "čl. 55 st. 2", holds := fun s => s.punishedIndependently = true }]
    deontic := .duty Complies }

/-- 45 years of long-term imprisonment for the first offence, five years of prison for the second. -/
def witness : Case :=
  { determined := [.longTerm 45, .prison 60], triedTogetherOrTakenOver := true, continuedOffence := false,
    punishedIndependently := false }

/-- The witness falls under tač. a) (long-term imprisonment and prison); the single sentence must be longer than 45 years
and may not be longer than 45 years. St. 2 has no other rule for a case with long-term imprisonment. -/
theorem defect : ImpossibleDuty singleLongTerm := by
  refine ⟨witness, ⟨⟨rfl, by decide, ?_, 45, by simp [witness]⟩, by simp [singleLongTerm, witness]⟩, ?_⟩
  · intro t ht
    simp [witness] at ht
    rcases ht with rfl | rfl <;> simp [Sentence.Valid]
  · intro c ⟨y, _, _, hgt, hmax⟩
    have := hgt (.longTerm 45) (by simp [witness])
    simp [Sentence.months] at this
    omega

/-- The defect is exactly the ceiling: with no sentence of 45 years determined, 45 years always comply. -/
theorem meetable_below_ceiling (s : Case) (h : ∀ t ∈ s.determined, t.months < 12 * 45) :
    Complies s (.longTerm 45) :=
  ⟨45, rfl, by omega, h, Nat.le_refl _⟩

/-- Control: if 'veća' only meant 'not smaller', 45 years would answer the witness. -/
theorem meetable_if_not_smaller : ∀ t ∈ witness.determined, t.months ≤ (Sentence.longTerm 45).months := by
  intro t ht
  simp [witness] at ht
  rcases ht with rfl | rfl <;> simp [Sentence.months]

end BihLaw.Findings.Bih3561CrossCheck
