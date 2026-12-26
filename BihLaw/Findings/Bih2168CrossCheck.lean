import BihLaw.Defects

/-!
# BIH-2168, cross-check (MH-1943)

Second formalization, written from the text of čl. 128, 130, 135, 136 and 148 without the first module. Čl. 148 lets
the court fine a legal person up to ten (st. 1) or twenty times (st. 2) the damage or gain; čl. 136 limits every fine
of a legal person to 5,000,000 KM or, with damage or gain, twice the amount.

**What is compared.** Čl. 148 st. 1 and 2 divide all offences by the penalty laid down (up to three years; over three
years), so the two articles, each read whole, have the same conditions (`conflict`). Paragraph by paragraph, čl. 148
st. 1 and čl. 136 st. 2 cross (`conflict_paragraphs`). Only when the multiple in čl. 148 st. 1 is cut out as a rule of
its own is it narrower than čl. 136 (`settled_if_multiple_alone`); taken so for both paragraphs, *lex specialis* would
leave čl. 136 st. 2 without a single case (`nothing_left`), which speaks against that reading.
-/

namespace BihLaw.Findings.Bih2168CrossCheck

open BihLaw

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article := article }

/-- The heaviest penalty laid down for the offence. -/
inductive Penalty where
  | fine
  | prison (maxYears : Nat)
  | longTerm

/-- "s propisanom novčanom kaznom ili kaznom zatvora do tri godine" (čl. 148 st. 1). -/
def Penalty.UpToThree : Penalty → Prop
  | .fine => True
  | .prison y => y ≤ 3
  | .longTerm => False

/-- An offence for which a legal person is sentenced; amounts in whole KM. -/
structure Case where
  /-- the legal person answers for the offence (čl. 128) -/
  liable : Bool
  penalty : Penalty
  /-- property damage caused to another by the offence (0: none) -/
  damage : Nat
  /-- unlawful property gain obtained by it (0: none) -/
  gain : Nat
  /-- the legal person is in bankruptcy -/
  bankrupt : Bool

/-- Čl. 130 st. 1: "pravnoj osobi u stečaju ne izriče kazna, već se izriče sigurnosna mjera oduzimanja predmeta ili
se oduzima imovinska korist". -/
def bankruptcy : Exception Case :=
  { source := source "čl. 130 st. 1", holds := fun s => s.bankrupt = true }

/-- "Ako je krivičnim djelom pravne osobe drugom prouzrokovana imovinska šteta ili je pribavljena protupravna
imovinska korist" (čl. 136 st. 2). -/
def Harm (s : Case) : Prop := 0 < s.damage ∨ 0 < s.gain

/-- The fine is at most `k` times the damage or the gain. -/
def UpToMultiple (k : Nat) (s : Case) (fine : Nat) : Prop := fine ≤ k * s.damage ∨ fine ≤ k * s.gain

/-- Čl. 148 st. 1: "pravna će se osoba kazniti novčanom kaznom do 850.000 KM ili do deseterostrukog iznosa štete
prouzrokovane ili imovinske koristi pribavljene krivičnim djelom." St. 2, over three years: "novčanom kaznom
najmanje 2.500.000 KM ili do dvadeseterostrukog iznosa štete prouzrokovane ili imovinske koristi …". -/
def range148 (s : Case) (fine : Nat) : Prop :=
  (s.penalty.UpToThree ∧ (fine ≤ 850000 ∨ UpToMultiple 10 s fine)) ∨
  (¬ s.penalty.UpToThree ∧ (2500000 ≤ fine ∨ UpToMultiple 20 s fine))

/-- Čl. 136 st. 1: "Novčana kazna koja se izriče pravnoj osobi ne može biti manja od 5.000 KM niti veća od 5.000.000
KM." St. 2: with damage or gain "najveća mjera izrečene novčane kazne može iznositi dvostruki iznos te štete odnosno
koristi". Read generously: with damage or gain the higher of the two ceilings counts. -/
def limits136 (s : Case) (fine : Nat) : Prop :=
  5000 ≤ fine ∧ (fine ≤ 5000000 ∨ UpToMultiple 2 s fine)

/-- Čl. 148 st. 1 and 2, all offences for which a legal person answers. -/
def fineRange : Norm Case Nat :=
  { source := source "čl. 148 st. 1 i 2", scope := fun s => s.liable = true
    exceptions := [bankruptcy], deontic := .permission range148 }

/-- Čl. 136 st. 1 and 2, every fine imposed on a legal person. -/
def fineLimit : Norm Case Nat :=
  { source := source "čl. 136 st. 1 i 2", scope := fun s => s.liable = true
    exceptions := [bankruptcy], deontic := .duty limits136 }

/-- An offence with prison up to three years that caused damage of 3,000,000 KM and brought no gain. -/
def witness : Case :=
  { liable := true, penalty := .prison 3, damage := 3000000, gain := 0, bankrupt := false }

/-- The same with prison up to ten years laid down (čl. 148 st. 2). -/
def witnessOverThree : Case := { witness with penalty := .prison 10 }

theorem unsettled : ¬ Settled fineRange fineLimit ∧ ¬ Settled fineLimit fineRange :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A fine of 10,000,000 KM is within ten times the damage (30,000,000 KM), but above 5,000,000 KM and above twice
the damage (6,000,000 KM). -/
theorem conflict : GenuineConflict fineRange fineLimit := by
  refine ⟨witness, ⟨?_, ?_, 10000000, ?_, ?_⟩, unsettled⟩
  · simp [Norm.applies, fineRange, bankruptcy, witness]
  · simp [Norm.applies, fineLimit, bankruptcy, witness]
  · exact Or.inl ⟨by simp [witness, Penalty.UpToThree], Or.inr (Or.inl (by simp [witness]))⟩
  · simp [limits136, UpToMultiple, witness]

/-- The same under čl. 148 st. 2: 50,000,000 KM is within twenty times the damage. -/
theorem conflict_over_three : GenuineConflictAt fineRange fineLimit witnessOverThree := by
  refine ⟨⟨?_, ?_, 50000000, ?_, ?_⟩, unsettled⟩
  · simp [Norm.applies, fineRange, bankruptcy, witnessOverThree, witness]
  · simp [Norm.applies, fineLimit, bankruptcy, witnessOverThree, witness]
  · exact Or.inr ⟨by simp [witnessOverThree, witness, Penalty.UpToThree],
      Or.inr (Or.inl (by simp [witnessOverThree, witness]))⟩
  · simp [limits136, UpToMultiple, witnessOverThree, witness]

/-! ## Paragraph by paragraph -/

/-- Čl. 148 st. 1 alone, with its own condition. -/
def par148_1 : Norm Case Nat :=
  { fineRange with source := source "čl. 148 st. 1"
                   scope := fun s => s.liable = true ∧ s.penalty.UpToThree }

/-- Čl. 136 st. 2 alone, with its own condition. -/
def par136_2 : Norm Case Nat :=
  { fineLimit with source := source "čl. 136 st. 2"
                   scope := fun s => s.liable = true ∧ Harm s }

/-- The conditions cross: čl. 148 st. 1 also covers offences without damage or gain, čl. 136 st. 2 also offences
with more than three years. -/
theorem conflict_paragraphs : GenuineConflict par148_1 par136_2 := by
  refine ⟨witness, ⟨?_, ?_, 10000000, ?_, ?_⟩, ?_⟩
  · simp [Norm.applies, par148_1, fineRange, bankruptcy, witness, Penalty.UpToThree]
  · simp [Norm.applies, par136_2, fineLimit, bankruptcy, witness, Harm]
  · exact Or.inl ⟨by simp [witness, Penalty.UpToThree], Or.inr (Or.inl (by simp [witness]))⟩
  · simp [limits136, UpToMultiple, witness]
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with damage := 0 }) ?_ ?_)
      (not_moreSpecific_of (t := witnessOverThree) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · simp [par148_1, witness, Penalty.UpToThree]
    · simp [par136_2, witness, Harm]
    · simp [par136_2, witnessOverThree, witness, Harm]
    · simp [par148_1, witnessOverThree, witness, Penalty.UpToThree]

/-! ## The reading not taken -/

/-- The multiple of čl. 148 st. 1 cut out as a rule of its own for offences with damage or gain. -/
def multipleAlone : Norm Case Nat :=
  { fineRange with source := source "čl. 148 st. 1"
                   scope := fun s => s.liable = true ∧ s.penalty.UpToThree ∧ Harm s }

/-- So read, it is strictly narrower than čl. 136 st. 2 and would prevail. -/
theorem settled_if_multiple_alone : Settled multipleAlone par136_2 := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun t h => ⟨h.1, h.2.2⟩, witnessOverThree, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · simp [par136_2, witnessOverThree, witness, Harm]
  · simp [multipleAlone, witnessOverThree, witness, Penalty.UpToThree]

/-- But with the multiple of st. 2 read alike, every case of čl. 136 st. 2 falls under one of the two: the ceiling of
twice the amount would never apply. -/
theorem nothing_left (s : Case) (h : par136_2.scope s) :
    multipleAlone.scope s ∨ (s.liable = true ∧ ¬ s.penalty.UpToThree ∧ Harm s) := by
  by_cases hp : s.penalty.UpToThree
  · exact Or.inl ⟨h.1, hp, h.2⟩
  · exact Or.inr ⟨h.1, hp, h.2⟩


end BihLaw.Findings.Bih2168CrossCheck
