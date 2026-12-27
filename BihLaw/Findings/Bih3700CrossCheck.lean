import BihLaw.Defeasible

/-!
# BIH-3700, cross-check (MH-2540)

RS Porodični zakon čl. 292 st. 1: a floor for each maintained person and a ceiling for all of them together.
Written from the articles and the claim only, before the first formalization was opened.

What the model rests on:

* Čl. 292 st. 1 speaks of an amount 'određen u skladu sa odredbama ovog zakona': both limits bind whenever a court
  sets maintenance under the act. A person whose claim is refused has no amount set and is not counted. So the
  situation counts the persons for whom maintenance has to be set.
* The court cannot escape by leaving a minor child out: parents 'su prvenstveno obavezni da izdržavaju maloljetnu
  djecu i u izvršavanju te obaveze moraju da iskoriste sve svoje mogućnosti' (čl. 265 st. 2), and the court decides
  on it 'po službenoj dužnosti' (čl. 295 st. 1). Čl. 287 (parents who together cannot meet the child's needs) makes
  the court tell the guardianship body; it does not lift either limit.
* Čl. 285 st. 3 (the payer's means, needs and other duties) guides the amount between the limits and names no
  exception to them.
-/

namespace BihLaw.Findings.Bih3700CrossCheck

def art (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Porodični zakon",
    gazette := "Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25", article }

/-- A court decides on maintenance owed by one payer. Money is in fening a month. -/
structure Case where
  /-- Maintenance is set under the act ('određen u skladu sa odredbama ovog zakona'). -/
  setUnderAct : Bool
  /-- The case falls under the earlier law (čl. 343, 344). -/
  earlierLaw : Bool
  /-- Persons who seek maintenance from the payer and for whom it has to be set. -/
  persons : Nat
  /-- 'prosječna mjesečna neto plata u Republici Srpskoj' -/
  averageWage : Nat
  /-- 'ukupni mjesečni prihodi davaoca izdržavanja' -/
  income : Nat

/-- The fixed monthly amount (čl. 291 st. 1) set for each person, one entry per person. -/
abbrev Amounts := List Nat

def total : Amounts → Nat
  | [] => 0
  | a :: rest => a + total rest

/-- Čl. 343: 'U predmetima u kojima do dana stupanja na snagu ovog zakona nije donesena pravosnažna odluka, a koji
se odnose na … izdržavanje, primjenjuju se odredbe ranije važećeg zakona.' Čl. 344 says the same of cases with a
final decision from before that day. -/
def earlier : Exception Case := { source := art "čl. 343, 344", holds := fun s => s.earlierLaw = true }

/-- Čl. 292 st. 1, first limit: 'Iznos izdržavanja određen u skladu sa odredbama ovog zakona ne može biti manji od
15% od prosječne mjesečne neto plate u Republici Srpskoj za svako izdržavano lice'. -/
def floor : Norm Case Amounts :=
  { source := art "čl. 292 st. 1", enacted := 20230901, scope := fun s => s.setUnderAct = true,
    exceptions := [earlier],
    deontic := .duty fun s c => c.length = s.persons ∧ ∀ a ∈ c, 15 * s.averageWage ≤ 100 * a }

/-- Čl. 292 st. 1, second limit: 'niti veći od 50% od ukupnih mjesečnih prihoda davaoca izdržavanja za sva lica koja
traže izdržavanje'. -/
def ceiling : Norm Case Amounts :=
  { source := art "čl. 292 st. 1", enacted := 20230901, scope := fun s => s.setUnderAct = true,
    exceptions := [earlier],
    deontic := .duty fun s c => c.length = s.persons ∧ 100 * total c ≤ 50 * s.income }

theorem total_ge (w : Nat) : ∀ c : Amounts, (∀ a ∈ c, w ≤ 100 * a) → c.length * w ≤ 100 * total c
  | [], _ => by simp [total]
  | a :: rest, h => by
    have h₁ := h a (List.mem_cons_self _ _)
    have h₂ := total_ge w rest fun b hb => h b (List.mem_cons_of_mem _ hb)
    simp only [List.length_cons, total, Nat.succ_mul]
    omega

/-- The two limits exclude each other whenever the floors together exceed half the income. -/
theorem clash_of_low_income (s : Case) (h : 50 * s.income < s.persons * (15 * s.averageWage)) :
    Deontic.Clash floor.deontic ceiling.deontic s := by
  intro c ⟨⟨hl, hf⟩, _, hc⟩
  have := total_ge _ c hf
  rw [hl] at this
  omega

theorem unsettled : ¬ Settled floor ceiling ∧ ¬ Settled ceiling floor :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Two minor children; an average net wage of 1.400 KM and a payer with 700 KM a month (illustrative figures, not
official ones). -/
def witness : Case :=
  { setUnderAct := true, earlierLaw := false, persons := 2, averageWage := 140000, income := 70000 }

/-- A parent with 700 KM a month owes maintenance to two minor children, set by a court under the act. Each child
must get at least 210 KM (15 % of 1.400 KM), together 420 KM; both together may get at most 350 KM. Both limits
stand in one sentence with the same conditions, so no priority rule chooses. -/
theorem conflict : GenuineConflict floor ceiling :=
  ⟨witness,
    ⟨⟨rfl, by intro e he; simp [floor] at he; subst he; simp [earlier, witness]⟩,
     ⟨rfl, by intro e he; simp [ceiling] at he; subst he; simp [earlier, witness]⟩,
     clash_of_low_income witness (by decide)⟩,
    unsettled⟩

/-- Not only a very low income: with four children it happens to a payer who earns the average wage. -/
theorem clash_average_wage :
    Deontic.Clash floor.deontic ceiling.deontic { witness with persons := 4, income := 140000 } :=
  clash_of_low_income _ (by decide)

/-- Control: with an income of 1.400 KM the same two children can get 210 KM each. -/
theorem no_clash_enough_income :
    ¬ Deontic.Clash floor.deontic ceiling.deontic { witness with income := 140000 } := by
  intro h
  exact h [21000, 21000] ⟨⟨rfl, by decide⟩, rfl, by decide⟩

end BihLaw.Findings.Bih3700CrossCheck
