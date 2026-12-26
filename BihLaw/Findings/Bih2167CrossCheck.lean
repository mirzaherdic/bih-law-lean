import BihLaw.Defects

/-!
# BIH-2167, cross-check (MH-1943)

Second formalization, written from the text of čl. 43, 43b, 54 and 55 without the first module. The single
sentence of long-term imprisonment must be heavier than each sentence determined and may not pass 45 years, which
is also the longest long-term imprisonment a single offence can carry.
-/

namespace BihLaw.Findings.Bih2167CrossCheck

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

/-- Čl. 43b st. 1: "kazna dugotrajnog zatvora u trajanju od 21 do 45 godina". -/
def LawfulLongTerm (y : Nat) : Prop := 21 ≤ y ∧ y ≤ 45

/-- What complies: "jedinstvena kazna dugotrajnog zatvora mora biti veća od svake pojedine utvrđene kazne, ali ne
smije prijeći 45 godina". The single sentence is one of long-term imprisonment; ordinary prison (at most 20 years,
čl. 43 st. 1) is not what item a) orders. -/
def complies (s : Case) : Sentence → Prop
  | .prison _ => False
  | .longTerm y => LawfulLongTerm y ∧ (∀ x ∈ s.longTerm, x < y) ∧
      (∀ t ∈ s.prison, t.length < 360 * y) ∧ y ≤ 45

/-- Čl. 54 st. 1 and st. 2 item a): several offences tried at the same time, for which the court determined
"kazne dugotrajnog zatvora ili dugotrajnog zatvora i zatvora"; each sentence is one čl. 43 and 43b allow. -/
def singleLongTerm : Norm Case Sentence :=
  { source := source "čl. 54 st. 2 tač. a"
    scope := fun s => s.triedTogether = true ∧ 2 ≤ s.longTerm.length + s.prison.length ∧ s.longTerm ≠ [] ∧
      (∀ x ∈ s.longTerm, LawfulLongTerm x) ∧ ∀ t ∈ s.prison, t.Lawful
    exceptions := [continuedOffence]
    deontic := .duty complies }

/-- 45 years of long-term imprisonment for the first offence and five years of prison for the second. -/
def witness : Case :=
  { triedTogether := true, prison := [⟨60, 0⟩], longTerm := [45], continued := false }

/-- Any single sentence that complies would be longer than 45 years and not longer than 45 years. This holds for
every case of the scope with a sentence of 45 years, whatever the others are. -/
theorem impossible_with_45 (s : Case) (h : 45 ∈ s.longTerm) (c : Sentence) : ¬ complies s c := by
  intro hc
  cases c with
  | prison t => exact hc
  | longTerm y =>
    have h1 := hc.2.1 45 h
    have h2 := hc.2.2.2
    omega

/-- Two offences tried together, 45 years of long-term imprisonment and five years of prison. -/
theorem defect : ImpossibleDuty singleLongTerm := by
  refine ⟨witness, ⟨by simp [singleLongTerm, witness, LawfulLongTerm, Term.Lawful, Term.length],
    by simp [singleLongTerm, continuedOffence, witness]⟩, ?_⟩
  exact impossible_with_45 witness (by simp [witness])

/-- Control: with 30 years and five years the court can pronounce 31. -/
theorem meetable_thirty_five :
    complies { triedTogether := true, prison := [⟨60, 0⟩], longTerm := [30], continued := false }
      (.longTerm 31) := by
  simp [complies, LawfulLongTerm, Term.length]


end BihLaw.Findings.Bih2167CrossCheck
