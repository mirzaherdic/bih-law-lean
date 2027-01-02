import BihLaw.Defeasible

/-!
# BIH-4478: a year of residence reached between the opening of the leave and the birth, Zapadnohercegovački kanton (rejected)

Law ("FL"): Zakon o zaštiti obitelji s djecom, 22/22, 14/23, 2/25. Instruction ("N"): Naputak o postupku ostvarivanja prava iz Zakona o zaštiti
obitelji s djecom, 24/22, 16/23.

* FL čl. 30 st. 4: 'Novčanu potporu … može ostvariti žena-majka ako ona i otac djeteta imaju prebivalište u Županiji najmanje godinu dana prije rođenja
  djeteta.' St. 5 asks a lone mother for no proof on the father; st. 6 lets the mother's residence be shorter if the father has the year.
* N čl. 15 st. 2 to 4: the same three sentences, 'najmanje godinu dana prije rođenja djeteta'.
* N čl. 16 st. 2 tač. b: to the request is enclosed 'dokaz o prebivalištu žene-majke i bračnog druga, odnosno oca djeteta, na području Županije najmanje
  godinu dana prije otvaranja porodiljnog dopusta'.

**The condition stands in N čl. 15, and it is the law's.** N says itself who has the right, in the law's words and counted from the birth; čl. 16 is headed
'Postupak' and lists what proves it. So item b) is read as the proof of the condition of čl. 15 st. 2. A centre that refused a mother who meets
čl. 15 st. 2 would act against the instruction itself. Two signs: čl. 15 st. 3 and 4 (the lone mother, the father's year alone) are not repeated
in item b), which would otherwise shut them out; and most of these mothers are in no employment (čl. 15 st. 1), so they open no leave. This is an
inference, not a clause: 'prije otvaranja porodiljnog dopusta' is then a slip. It differs from BIH-4477, where no article of N states the law's condition
in full and item f) has a test of its own.

On the reading taken nothing collides in any situation (`not_genuine`); if item b) set a condition of its own, the conflict would be genuine
(`conflict_if_own_condition`).
-/

namespace BihLaw.Findings.Bih4478

open BihLaw

/-- A mother with less than nine months of service or in no employment who asks for the support. Days counted back from the birth. -/
structure Mother where
  /-- Citizen with residence in the canton (FL čl. 4 st. 1). -/
  citizenResident : Bool
  /-- In no employment (FL čl. 30 st. 1), or employed with less than nine months of service (čl. 21 st. 3; N čl. 9 st. 2). -/
  entitledClass : Bool
  /-- A lone mother (FL čl. 30 st. 5; N čl. 15 st. 3). -/
  lone : Bool
  /-- The request was filed within 60 days of the birth (FL čl. 30 st. 3; N čl. 16 st. 1). -/
  inTime : Bool
  /-- Uses the same right under other rules (FL čl. 4 st. 5). -/
  sameRightElsewhere : Bool
  /-- Days of residence of the mother and of the father before the birth. -/
  motherDays : Nat
  fatherDays : Nat
  /-- Days between the opening of the leave and the birth. -/
  leaveBefore : Nat
  deriving Repr

structure Decision where
  grants : Bool
  deriving Repr

/-- FL čl. 30 st. 4 to 6 and N čl. 15 st. 2 to 4: the father has the year (then the mother's may be shorter), or the mother is alone and has it herself. -/
def YearBeforeBirth (m : Mother) : Prop := 365 ≤ m.fatherDays ∨ (m.lone = true ∧ 365 ≤ m.motherDays)

/-- The same test counted back from the opening of the leave. -/
def YearBeforeLeave (m : Mother) : Prop :=
  365 + m.leaveBefore ≤ m.fatherDays ∨ (m.lone = true ∧ 365 + m.leaveBefore ≤ m.motherDays)

def lawSource (art : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25", article := art }

def instructionSource (art : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Naputak o postupku ostvarivanja prava iz Zakona o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 24/22, 16/23", article := art }

/-- FL čl. 30 st. 1, 3 to 6 with čl. 4 st. 1 and 21 st. 3. Exception: čl. 4 st. 5. Compliant: the centre grants the support. -/
def support : Norm Mother Decision :=
  { source := lawSource "čl. 30 st. 4"
    scope := fun m => m.citizenResident = true ∧ m.entitledClass = true ∧ m.inTime = true ∧ YearBeforeBirth m
    exceptions := [{ source := lawSource "čl. 4 st. 5", holds := fun m => m.sameRightElsewhere = true }]
    deontic := .duty fun _ d => d.grants = true }

/-- N čl. 16 st. 2 tač. b as read here: proof of the condition of čl. 15 st. 2 to 4. Without that condition the support is not granted. -/
def proof : Norm Mother Decision :=
  { source := instructionSource "čl. 16 st. 2 tač. b"
    scope := fun m => m.entitledClass = true ∧ ¬ YearBeforeBirth m
    deontic := .duty fun _ d => d.grants = false }

/-- No situation falls under both: whoever lacks the year before the birth has no right under the law either. -/
theorem not_genuine : ¬ GenuineConflict support proof :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.1.2 ha.1.2.2.2

/-- Item b) under the reading **not** taken: a condition of its own, the year before the opening of the leave. -/
def ownCondition : Norm Mother Decision :=
  { proof with scope := fun m => m.entitledClass = true ∧ ¬ YearBeforeLeave m }

/-- Both parents moved to the canton 375 days before the birth; the leave opened 28 days before it. -/
def witness : Mother :=
  { citizenResident := true, entitledClass := true, lone := false, inTime := true, sameRightElsewhere := false,
    motherDays := 375, fatherDays := 375, leaveBefore := 28 }

/-- Control: on that reading the mother of the witness has the right under the law and not under the instruction. -/
theorem conflict_if_own_condition : GenuineConflict support ownCondition := by
  refine ⟨witness, ⟨⟨by simp [support, witness, YearBeforeBirth], ?_⟩,
    Norm.applies_of_no_exceptions rfl (by simp [ownCondition, witness, YearBeforeLeave]), ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [support, List.mem_singleton] at he
    subst he
    simp [witness]
  · intro d ⟨h1, h2⟩
    exact Bool.noConfusion (h1.symm.trans h2)

end BihLaw.Findings.Bih4478
