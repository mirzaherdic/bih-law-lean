import BihLaw.Defects

/-!
# BIH-3524: the single prison sentence for joined offences must exceed thirty years and may not exceed thirty years

Krivični zakonik Republike Srpske (64/17 to 78/26, all gazettes in `src`; no official consolidated text, composed in corpus/rs/krivicni-zakonik-republike-srpske).
Formalized in MH-2473.

Čl. 56 st. 2 tač. 3: 'ako je za krivična djela u sticaju utvrdio kazne zatvora, jedinstvena kazna mora biti veća od svake pojedinačno utvrđene kazne, ali ne smije
dostići zbir utvrđenih kazni niti preći trideset godina zatvora'. Thirty years is also the longest prison sentence there is (čl. 46 st. 1), so a court may have
determined it for one of the offences. Then more than thirty years is required and forbidden.

* Life imprisonment is no way out: tač. 1 needs life determined for one of the offences, tač. 2 thirty years for two or more offences that carry life.
* 'Mora biti veća' is a command. If the heaviest sentence could absorb the others, thirty years would do (`absorption_possible`); the words do not allow it.
* It happens only at the maximum: for two shorter sentences there is always one that complies (`below_max_possible`). The second case of the FBiH pair (BIH-2166, a year and one
  month) does not exist here, because prison lasts at least three months (čl. 46 st. 1).
* A sentence imposed earlier and not yet served counts as determined (čl. 58 st. 1), so the case also arises for a prisoner serving thirty years who is tried for an older offence.
-/

namespace BihLaw.Findings.Bih3524

open BihLaw

/-- A prison sentence in months and days. A year is 12 months. -/
structure Term where
  months : Nat
  days : Nat
  deriving DecidableEq, Repr

/-- Length in days, a month counted as 30. -/
def Term.len (t : Term) : Nat := t.months * 30 + t.days

def years (n : Nat) : Term := ⟨12 * n, 0⟩

/-- čl. 46 st. 1: 'Kazna zatvora ne može biti kraća od tri mjeseca, ni duža od trideset godina.' -/
def InLimits (t : Term) : Prop := 90 ≤ t.len ∧ t.len ≤ (years 30).len

/-- čl. 46 st. 2: 'Kazna zatvora izriče se na pune godine i mjesece, a do šest mjeseci i na pune dane.' -/
def FullUnits (t : Term) : Prop := t.days < 30 ∧ (t.days = 0 ∨ t.months < 6)

/-- One of the joined offences. -/
structure Offence where
  /-- The prison sentence determined for it (čl. 56 st. 1), or imposed for it earlier (čl. 58 st. 1). -/
  determined : Term
  /-- The code lays down life imprisonment for it (tač. 2). -/
  carriesLife : Bool
  deriving Repr

/-- 'Zbir utvrđenih kazni'. -/
def total : List Offence → Nat
  | [] => 0
  | o :: os => o.determined.len + total os

/-- One person sentenced for several offences. Prison was determined for each: with life for one of them tač. 1 applies, with fines tač. 5 and 6. -/
structure Joinder where
  offences : List Offence
  /-- Joined into one continuing offence (čl. 57 st. 1). -/
  continuing : Bool
  /-- Committed in prison and sentenced independently, because joinder would not serve the purpose of punishment (čl. 58 st. 2). -/
  independent : Bool
  /-- A minor offence committed in prison, met with a disciplinary measure (čl. 58 st. 3). -/
  disciplinary : Bool
  /-- The earlier sentence was served before the new trial (čl. 58 st. 4). -/
  servedBefore : Bool
  /-- For all the offences the code lays down prison of up to three years (tač. 4). -/
  allUpToThree : Bool
  deriving Repr

/-- The single sentence. -/
inductive Single where
  | prison (t : Term)
  | life
  deriving DecidableEq, Repr

/-- For how many offences that carry life thirty years were determined (tač. 2). -/
def thirtyWithLife (os : List Offence) : Nat := (os.filter fun o => o.carriesLife && decide (o.determined = years 30)).length

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- What tač. 3, with tač. 4 and the limits of čl. 46, asks of the single sentence; `form` is the rule on its form. -/
def Complies (form : Term → Prop) (s : Joinder) : Single → Prop
  | .prison t => (∀ o ∈ s.offences, o.determined.len < t.len) ∧ t.len < total s.offences ∧ InLimits t ∧ form t ∧
      (s.allUpToThree = true → t.len ≤ (years 10).len)
  | .life => False

/-- čl. 56 st. 2 tač. 3, quoted above.

Conditions: two or more offences, prison within čl. 46 st. 1 determined for each. Exceptions: a continuing offence (čl. 57 st. 1), the three cases of čl. 58 st. 2 to 4, and
tač. 2, which only permits life imprisonment ('može') and is counted as an exception so that the witness does not depend on it. -/
def single (form : Term → Prop) : Norm Joinder Single :=
  { source := src "čl. 56 st. 2 tač. 3"
    scope := fun s => 2 ≤ s.offences.length ∧ ∀ o ∈ s.offences, InLimits o.determined
    exceptions := [
      { source := src "čl. 57 st. 1", holds := fun s => s.continuing = true },
      { source := src "čl. 58 st. 2", holds := fun s => s.independent = true },
      { source := src "čl. 58 st. 3", holds := fun s => s.disciplinary = true },
      { source := src "čl. 58 st. 4", holds := fun s => s.servedBefore = true },
      { source := src "čl. 56 st. 2 tač. 2", holds := fun s => 2 ≤ thirtyWithLife s.offences }]
    deontic := .duty (Complies form) }

/-- Two offences tried together, nothing special about them. -/
def two (a b : Offence) : Joinder := ⟨[a, b], false, false, false, false, false⟩

theorem two_applies (form : Term → Prop) (a b : Offence) (ha : InLimits a.determined) (hb : InLimits b.determined)
    (h : thirtyWithLife [a, b] < 2) : (single form).applies (two a b) := by
  refine ⟨⟨Nat.le_refl 2, ?_⟩, ?_⟩
  · intro o ho
    simp only [two, List.mem_cons, List.not_mem_nil, or_false] at ho
    rcases ho with rfl | rfl <;> assumption
  · intro e he
    simp only [single, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl | rfl
    · exact Bool.false_ne_true
    · exact Bool.false_ne_true
    · exact Bool.false_ne_true
    · exact Bool.false_ne_true
    · exact Nat.not_le_of_lt h

/-- Aggravated murder: thirty years determined; the code lays down life for it (čl. 125 st. 1). -/
def murder : Offence := ⟨years 30, true⟩

/-- Another offence: five years determined. -/
def other : Offence := ⟨years 5, false⟩

theorem witness_applies (form : Term → Prop) : (single form).applies (two murder other) :=
  two_applies form _ _ (by unfold InLimits; decide) (by unfold InLimits; decide) (by decide)

/-- Impossible whatever the rule on the form of a sentence. -/
theorem impossible_whatever_form (form : Term → Prop) : ImpossibleDuty (single form) := by
  refine ⟨two murder other, witness_applies form, ?_⟩
  intro c hc
  cases c with
  | life => exact hc
  | prison t =>
    obtain ⟨h, _, hl, _⟩ := hc
    exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (h murder (List.mem_cons_self ..)) hl.2)

/-- The duty as the code has it. Witness: a court determines thirty years for a murder and five years for another offence. Tač. 1 and 2 do not apply, so tač. 3 governs: the single
sentence would have to be longer than thirty years and not longer. -/
theorem defect : ImpossibleDuty (single FullUnits) := impossible_whatever_form FullUnits

/-! ## Controls -/

/-- Two sentences in whole months, each at least three months and under thirty years, always leave room: one month more than the longer. -/
theorem below_max_possible (a b : Nat) (la lb : Bool) (ha : 3 ≤ a ∧ a < 360) (hb : 3 ≤ b ∧ b < 360) :
    ∃ c, Complies FullUnits (two ⟨⟨a, 0⟩, la⟩ ⟨⟨b, 0⟩, lb⟩) c := by
  refine ⟨.prison ⟨max a b + 1, 0⟩, ?_, ?_, ?_, ?_, ?_⟩
  · intro o ho
    simp only [two, List.mem_cons, List.not_mem_nil, or_false] at ho
    rcases ho with rfl | rfl <;> simp only [Term.len] <;> omega
  · simp only [two, total, Term.len]; omega
  · simp only [InLimits, years, Term.len]; omega
  · exact ⟨Nat.zero_lt_succ 29, Or.inl rfl⟩
  · intro h; exact Bool.noConfusion h

/-- If the single sentence had only to be no shorter than each sentence (absorption), thirty years would do. -/
theorem absorption_possible : (∀ o ∈ [murder, other], o.determined.len ≤ (years 30).len) ∧ (years 30).len < total [murder, other] ∧
    InLimits (years 30) ∧ FullUnits (years 30) :=
  ⟨by decide, by decide, by unfold InLimits; decide, by unfold FullUnits; decide⟩

/-- With thirty years for two offences that carry life, tač. 2 opens life imprisonment, and the case is left out. -/
theorem life_route : ¬ (single FullUnits).applies (two murder murder) :=
  Norm.not_applies_of_defeated ⟨_, List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)))), by
    show 2 ≤ thirtyWithLife [murder, murder]
    decide⟩

end BihLaw.Findings.Bih3524
