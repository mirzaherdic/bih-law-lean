import BihLaw.Defects

/-!
# BIH-2166, cross-check (MH-1943)

Second formalization, written from the text of čl. 43, 43b, 54 and 55 without the first module. The single prison
sentence for joined offences must be heavier than each sentence determined, stay below their sum and not pass
twenty years. Item c) is part of the compliance condition, because it opens another single sentence.
-/

namespace BihLaw.Findings.Bih2166CrossCheck

open BihLaw

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article := article }

/-- A term of prison in full months and days. -/
structure Term where
  months : Nat
  days : Nat

/-- Its length in days, a month counted as 30: used only to order terms and to add them. -/
def Term.length (t : Term) : Nat := 30 * t.months + t.days

/-- Čl. 43 st. 1: "Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina."
St. 2: "Kazna zatvora izriče se na pune godine i mjesece, a do šest mjeseci i na pune dane." -/
def Term.Lawful (t : Term) : Prop :=
  30 ≤ t.length ∧ t.length ≤ 30 * 240 ∧ t.days < 30 ∧ (t.days = 0 ∨ t.months < 6)

/-- The single sentence the court pronounces: prison, or long-term imprisonment in full years
(čl. 43b st. 4: "izriče se samo na pune godine"). -/
inductive Sentence where
  | prison (t : Term)
  | longTerm (years : Nat)

/-- What the court has before it when it fixes the single sentence (čl. 54 st. 1). -/
structure Case where
  /-- the offences are tried at the same time ("za koja mu se istovremeno sudi") -/
  triedTogether : Bool
  /-- the prison sentences determined, one for each offence that got one -/
  prison : List Term
  /-- the sentences of long-term imprisonment determined, in years -/
  longTerm : List Nat
  /-- the offences form one continued offence (čl. 55 st. 2) -/
  continued : Bool

/-- Čl. 55 st. 1: "Odredbe ovog zakona o stjecaju krivičnih djela neće se primijeniti kad učinitelj učini
produženo krivično djelo." -/
def continuedOffence : Exception Case :=
  { source := source "čl. 55 st. 1", holds := fun s => s.continued = true }

/-- Two of the sentences are longer than ten years (item c: "za dva ili više krivičnih djela počinjenih u
sticaju utvrdio kazne zatvora u trajanju dužem od deset godina"). -/
def twoOverTenYears (s : Case) : Prop :=
  2 ≤ (s.prison.filter (fun t => decide (30 * 120 < t.length))).length

/-- The sum of the prison sentences determined. -/
def total (s : Case) : Nat := (s.prison.map Term.length).sum

/-- What complies. Prison under item b): "jedinstvena kazna zatvora mora biti veća od svake pojedine utvrđene
kazne, ali ne smije dostignuti zbir utvrđenih kazni niti prijeći dvadeset godina", in a term čl. 43 allows.
Long-term imprisonment under item c): "sud može izreći jedinstvenu kaznu dugotrajnog zatvora koja ne smije
dosegnuti zbir pojedinačnih kazni zatvora", of 21 to 45 years (čl. 43b st. 1). -/
def complies (s : Case) : Sentence → Prop
  | .prison t => t.Lawful ∧ (∀ u ∈ s.prison, u.length < t.length) ∧ t.length < total s ∧ t.length ≤ 30 * 240
  | .longTerm y => twoOverTenYears s ∧ 21 ≤ y ∧ y ≤ 45 ∧ 360 * y < total s

/-- Čl. 54 st. 1 and st. 2 item b): several offences tried at the same time, for which the court determined prison
sentences ("ako je za krivična djela u stjecaju sud utvrdio kazne zatvora") and no long-term imprisonment (item a).
Each sentence determined is itself one čl. 43 allows. Item d) (at most eight years where only up to three years
are laid down for every offence) would only narrow what complies; it does not reach the first witness. -/
def singlePrison : Norm Case Sentence :=
  { source := source "čl. 54 st. 2 tač. b"
    scope := fun s => s.triedTogether = true ∧ 2 ≤ s.prison.length ∧ s.longTerm = [] ∧
      ∀ t ∈ s.prison, t.Lawful
    exceptions := [continuedOffence]
    deontic := .duty complies }

/-- 20 years for the first offence and two years for the second. -/
def twentyAndTwo : Case :=
  { triedTogether := true, prison := [⟨240, 0⟩, ⟨24, 0⟩], longTerm := [], continued := false }

/-- One year for the first offence and one month for the second. -/
def yearAndMonth : Case :=
  { triedTogether := true, prison := [⟨12, 0⟩, ⟨1, 0⟩], longTerm := [], continued := false }

/-- Two offences tried together, 20 years and two years of prison. A prison sentence above 20 years passes the
limit of item b) and of čl. 43 st. 1; only one sentence is above ten years, so item c) opens nothing. -/
theorem defect_twenty : ImpossibleDutyAt singlePrison twentyAndTwo := by
  refine ⟨⟨by simp [singlePrison, twentyAndTwo, Term.Lawful, Term.length],
    by simp [singlePrison, continuedOffence, twentyAndTwo]⟩, ?_⟩
  intro c hc
  cases c with
  | prison t =>
    have h := hc.2.1 ⟨240, 0⟩ (by simp [twentyAndTwo])
    have h' := hc.2.2.2
    simp only [Term.length] at h h'
    omega
  | longTerm y =>
    have h := hc.1
    simp [twoOverTenYears, twentyAndTwo, Term.length] at h

/-- One year and one month: the single sentence must lie strictly between 12 and 13 months, and above six months
only full months can be pronounced (čl. 43 st. 2). -/
theorem defect_month : ImpossibleDutyAt singlePrison yearAndMonth := by
  refine ⟨⟨by simp [singlePrison, yearAndMonth, Term.Lawful, Term.length],
    by simp [singlePrison, continuedOffence, yearAndMonth]⟩, ?_⟩
  intro c hc
  cases c with
  | prison t =>
    have hl := hc.1
    have h := hc.2.1 ⟨12, 0⟩ (by simp [yearAndMonth])
    have h' := hc.2.2.1
    simp [total, yearAndMonth, Term.length] at h'
    simp only [Term.Lawful, Term.length] at h hl
    omega
  | longTerm y =>
    have h := hc.1
    simp [twoOverTenYears, yearAndMonth, Term.length] at h

theorem defect : ImpossibleDuty singlePrison := ⟨_, defect_twenty⟩

/-- Control: the duty can be met in ordinary cases (five and three years: seven years). -/
theorem meetable_five_three :
    complies { triedTogether := true, prison := [⟨60, 0⟩, ⟨36, 0⟩], longTerm := [], continued := false }
      (.prison ⟨84, 0⟩) := by
  simp [complies, Term.Lawful, Term.length, total]


end BihLaw.Findings.Bih2166CrossCheck
