import BihLaw.Defects

/-!
# BIH-3560, second formalization (cross-check, MH-2533)

State Krivični zakon čl. 53 st. 2 tač. b): the single prison sentence for offences in concurrence. Written from the
articles alone.
-/

namespace BihLaw.Findings.Bih3560CrossCheck

def kz (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article := article }

inductive Kind where
  | prison
  | longTerm
  deriving DecidableEq

/-- A sentence of deprivation of liberty: whole months (a year is twelve) and days. -/
structure Sentence where
  kind : Kind
  months : Nat
  days : Nat
  deriving DecidableEq

/-- Length for comparison. A month counts 31, more than the days a sentence may name beside its months. -/
def Sentence.size (t : Sentence) : Nat := 31 * t.months + t.days

/-- A prison sentence the code knows. Čl. 42 st. 1: 'ne može biti kraća od 30 dana ni duža od 20 godina'; st. 2: 'izriče se
na pune godine i mjesece, a do šest mjeseci i na pune dane'. -/
def Sentence.ValidPrison (t : Sentence) : Prop :=
  t.kind = .prison ∧ (1 ≤ t.months ∨ t.days = 30) ∧ t.size ≤ 31 * 240 ∧ (t.days = 0 ∨ t.months < 6 ∧ t.days ≤ 30)

/-- Long-term imprisonment. Čl. 42b st. 1: 'u trajanju od 21 do 45 godina'; st. 4: 'izriče se samo na pune godine'. -/
def Sentence.ValidLongTerm (t : Sentence) : Prop :=
  t.kind = .longTerm ∧ t.days = 0 ∧ ∃ y, t.months = 12 * y ∧ 21 ≤ y ∧ y ≤ 45

/-- One offender, the sentences the court has determined for the offences. -/
structure Case where
  determined : List Sentence
  /-- Čl. 53 st. 1: 'za koja mu se istovremeno sudi'; or čl. 55 st. 1: an earlier sentence is taken 'kao već utvrđenu'. -/
  triedTogetherOrTakenOver : Bool
  /-- Čl. 54 st. 1, 2: the acts form one continued offence. -/
  continuedOffence : Bool
  /-- Čl. 55 st. 2: an offence during the serving of a sentence, punished independently of it. -/
  punishedIndependently : Bool
  /-- Čl. 42b st. 3: the offender had turned 21 at the time of the offence. -/
  turned21 : Bool

def total (ts : List Sentence) : Nat := (ts.map Sentence.size).sum

/-- Tač. c): 'ako je za dva ili više krivičnih djela … utvrdio kazne zatvora u trajanju dužem od deset godina'. -/
def twoOverTenYears (ts : List Sentence) : Prop :=
  2 ≤ (ts.filter fun t => decide (31 * 120 < t.size)).length

/-- What the court can lawfully impose for all the offences.

* Tač. b): 'jedinstvena kazna zatvora mora biti veća od svake pojedine utvrđene kazne, ali ne smije dostignuti zbir
  utvrđenih kazni niti preći dvadeset godina', in a length čl. 42 allows.
* Tač. c): in its case the court 'može izreći jedinstvenu kaznu dugotrajnog zatvora koja ne smije dostići zbir pojedinačnih
  kazni zatvora', within čl. 42b. This is the only way out of prison that st. 2 opens where only prison was determined.

Tač. d) only adds a ceiling of eight years in its cases, so leaving it out makes compliance easier, not harder. -/
def Complies (s : Case) (c : Sentence) : Prop :=
  (c.ValidPrison ∧ (∀ t ∈ s.determined, t.size < c.size) ∧ c.size < total s.determined ∧ c.size ≤ 31 * 240) ∨
  (c.ValidLongTerm ∧ s.turned21 = true ∧ twoOverTenYears s.determined ∧ c.size < total s.determined)

/-- Čl. 53 st. 1 and st. 2 tač. b): 'više krivičnih djela za koja mu se istovremeno sudi'; 'ako je za krivična djela u sticaju
sud utvrdio kazne zatvora'. 'Sud će izreći': a duty. -/
def singleSentence : Norm Case Sentence :=
  { source := kz "čl. 53 st. 2 tač. b"
    scope := fun s => s.triedTogetherOrTakenOver = true ∧ 2 ≤ s.determined.length ∧
      ∀ t ∈ s.determined, t.ValidPrison
    exceptions :=
      [{ source := kz "čl. 54 st. 1", holds := fun s => s.continuedOffence = true },
       { source := kz "čl. 55 st. 2", holds := fun s => s.punishedIndependently = true }]
    deontic := .duty Complies }

def prison (months : Nat) : Sentence := { kind := .prison, months := months, days := 0 }

def two (a b : Nat) : Case :=
  { determined := [prison a, prison b], triedTogetherOrTakenOver := true, continuedOffence := false,
    punishedIndependently := false, turned21 := true }

theorem governs {a b : Nat} (ha : 1 ≤ a ∧ a ≤ 240) (hb : 1 ≤ b ∧ b ≤ 240) : singleSentence.applies (two a b) := by
  refine ⟨⟨rfl, by simp [two], ?_⟩, by simp [singleSentence, two]⟩
  intro t ht
  simp [two] at ht
  rcases ht with rfl | rfl <;> refine ⟨rfl, Or.inl ?_, ?_, Or.inl rfl⟩ <;> simp [prison, Sentence.size] <;> omega

/-- Twenty years and two years: more than twenty years is needed and forbidden; tač. c) needs two sentences over ten years. -/
theorem impossible_at_twenty_years : ImpossibleDutyAt singleSentence (two 240 24) := by
  refine ⟨governs (by omega) (by omega), ?_⟩
  intro c hc
  rcases hc with ⟨_, hgt, _, hmax⟩ | ⟨_, _, h2, _⟩
  · have := hgt (prison 240) (by simp [two])
    simp [prison, Sentence.size] at this hmax
    omega
  · revert h2
    simp [twoOverTenYears, two, prison, Sentence.size]

/-- One year and one month: the sentence must lie strictly between twelve and thirteen months, but above six months only
full months may be imposed (čl. 42 st. 2). -/
theorem impossible_at_one_month : ImpossibleDutyAt singleSentence (two 12 1) := by
  refine ⟨governs (by omega) (by omega), ?_⟩
  intro c hc
  rcases hc with ⟨⟨_, _, _, hd⟩, hgt, hsum, _⟩ | ⟨_, _, h2, _⟩
  · have := hgt (prison 12) (by simp [two])
    simp [total, two, prison, Sentence.size] at this hsum
    rcases hd with h | h <;> omega
  · revert h2
    simp [twoOverTenYears, two, prison, Sentence.size]

/-- One person is tried for two offences; twenty years and two years of prison are determined. Čl. 53 st. 2 tač. b) governs
the case and no sentence complies. -/
theorem defect : ImpossibleDuty singleSentence := ⟨_, impossible_at_twenty_years⟩

/-- Control: five years and two years. Six years comply, so the duty is not impossible as such. -/
theorem meetable_five_and_two : Complies (two 60 24) (prison 72) := by
  refine Or.inl ⟨⟨rfl, Or.inl ?_, ?_, Or.inl rfl⟩, ?_, ?_, ?_⟩ <;> simp [two, total, prison, Sentence.size]

/-- Control: twenty years and eleven years. Tač. c) opens long-term imprisonment, e.g. 25 years. -/
theorem meetable_two_over_ten : Complies (two 240 132) { kind := .longTerm, months := 300, days := 0 } := by
  refine Or.inr ⟨⟨rfl, rfl, 25, rfl, by omega, by omega⟩, rfl, ?_, ?_⟩ <;>
    simp [twoOverTenYears, two, total, prison, Sentence.size]

/-- Control: if 'veća' only meant 'not smaller', twenty years would answer the first witness. -/
theorem meetable_if_not_smaller :
    (prison 240).ValidPrison ∧ (∀ t ∈ (two 240 24).determined, t.size ≤ (prison 240).size) ∧
      (prison 240).size < total (two 240 24).determined := by
  refine ⟨⟨rfl, Or.inl ?_, ?_, Or.inl rfl⟩, ?_, ?_⟩ <;> simp [two, total, prison, Sentence.size]

end BihLaw.Findings.Bih3560CrossCheck
