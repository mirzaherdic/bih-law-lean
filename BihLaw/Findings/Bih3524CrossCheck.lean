import BihLaw.Defects

/-!
# BIH-3524, cross-check (MH-2560)

Second formalization, written without reading `BihLaw.Findings.Bih3524` or the finding's explanation
(`docs/method/cross-check.md`). Krivični zakonik Republike Srpske:

* čl. 56 st. 1: for several offences tried together the court "će prethodno utvrditi kazne za svako od tih djela, pa će …
  za sva ta djela izreći jedinstvenu kaznu".
* čl. 56 st. 2 tač. 3: "ako je za krivična djela u sticaju utvrdio kazne zatvora, jedinstvena kazna mora biti veća od
  svake pojedinačno utvrđene kazne, ali ne smije dostići zbir utvrđenih kazni niti preći trideset godina zatvora".
* tač. 1: life for one of them gives life; tač. 2: "ako je za dva ili više krivičnih djela za koja je propisana kazna
  doživotnog zatvora utvrdio kazne zatvora u trajanju od trideset godina, sud može izreći jedinstvenu kaznu doživotnog
  zatvora".
* čl. 46 st. 1: "Kazna zatvora ne može biti kraća od tri mjeseca, ni duža od trideset godina."; st. 2: full years and
  months (days only up to six months, which plays no part near thirty years), so sentences are counted in months.

Thirty years can be determined for one offence: čl. 125 st. 1 prescribes "najmanje deset godina" with no upper limit but
čl. 46 st. 1. With one such sentence tač. 2 (two or more) gives no way out, and no other point allows life.
-/

namespace BihLaw.Findings.Bih3524CrossCheck

open BihLaw

/-- A sentence, prison in months or life. -/
inductive Sentence where
  | prison (months : Nat)
  | life
  deriving Repr, DecidableEq

/-- One of the joined offences and the sentence determined for it. -/
structure Offence where
  lifePrescribed : Bool
  determined : Sentence
  deriving Repr, DecidableEq

/-- A lawful prison sentence of the given months (čl. 46 st. 1). -/
def LawfulPrison (o : Offence) : Prop := ∃ m, o.determined = .prison m ∧ 3 ≤ m ∧ m ≤ 360

/-- The offences tried together. -/
abbrev Joinder := List Offence

def months : Sentence → Nat
  | .prison m => m
  | .life => 0

def total (s : Joinder) : Nat := (s.map fun o => months o.determined).foldr (· + ·) 0

def code (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- tač. 2: two or more offences punishable with life for each of which thirty years were determined. -/
def TwoThirties (s : Joinder) : Prop :=
  2 ≤ (s.filter fun o => o.lifePrescribed && o.determined == .prison 360).length

/-- čl. 56 st. 2 tač. 3: two or more offences tried together, a prison sentence determined for each. The single sentence
is prison, more than each, less than their sum, and at most thirty years. tač. 2 is kept as an exception. -/
def singleSentence : Norm Joinder Sentence where
  source := code "čl. 56 st. 2 tač. 3"
  scope s := 2 ≤ s.length ∧ ∀ o ∈ s, LawfulPrison o
  exceptions := [{ source := code "čl. 56 st. 2 tač. 2", holds := TwoThirties }]
  deontic := .duty fun s c => ∃ m, c = .prison m ∧ (∀ o ∈ s, months o.determined < m) ∧ m < total s ∧ m ≤ 360

/-- Thirty years for an aggravated murder and five for a second offence. -/
def witness : Joinder :=
  [{ lifePrescribed := true, determined := .prison 360 }, { lifePrescribed := false, determined := .prison 60 }]

/-- With thirty years determined for one offence, no single sentence complies. -/
theorem unmeetable_of_thirty (s : Joinder) (o : Offence) (ho : o ∈ s) (h : o.determined = .prison 360) :
    singleSentence.deontic.Unmeetable s := by
  intro c hc
  obtain ⟨m, _, hall, _, hmax⟩ := hc
  have := hall o ho
  rw [h] at this
  simp only [months] at this
  omega

theorem witness_applies : singleSentence.applies witness := by
  refine ⟨⟨by decide, ?_⟩, ?_⟩
  · intro o ho
    simp only [witness, List.mem_cons, List.not_mem_nil, or_false] at ho
    rcases ho with rfl | rfl
    · exact ⟨360, rfl, by decide, by decide⟩
    · exact ⟨60, rfl, by decide, by decide⟩
  · intro e he
    simp only [singleSentence, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    show ¬ (2 ≤ _)
    decide

/-- The single sentence would have to be longer than thirty years and may not be. -/
theorem defect : ImpossibleDuty singleSentence :=
  ⟨witness, witness_applies, unmeetable_of_thirty witness _ (List.mem_cons_self ..) rfl⟩

/-- Control: ten and five years leave room (twelve years), so the duty is not impossible in general. -/
theorem meetable_below_thirty :
    ¬ singleSentence.deontic.Unmeetable
      [{ lifePrescribed := false, determined := .prison 120 }, { lifePrescribed := false, determined := .prison 60 }] := by
  intro h
  refine h (.prison 144) ⟨144, rfl, ?_, by decide, by decide⟩
  decide

end BihLaw.Findings.Bih3524CrossCheck
