import BihLaw.Findings.Bih2125

/-!
# BIH-2132: training for life and work of a child with a disability in Kanton Sarajevo, when it would take more than four years

* FZ čl. 29 st. 1: 'Osposobljavanje za život i rad ostvaruju djeca ometena u psihofizičkom razvoju i odrasla lica sa umanjenim psihofizičkim sposobnostima bez
  obzira na uzrok nastanka invalidnosti odnosno radne sposobnosti, ako to pravo ne mogu ostvariti po nekom drugom osnovu, a koja se prema psihofizičkim
  sposobnostima i godinama života, mogu osposobiti za rad.' (acts and gazettes: `BihLaw/Findings/Bih2125.lean`)
* KZ čl. 36 st. 1: 'Djeca ometena u fizičkom ili psihičkom razvoju sa navršenih 15 godina, odnosno 18 godina života, ostvaruju pravo na školovanje i
  osposobljavanje za samostalni život i rad kroz redovne srednje škole ili srednje škole specijalnog tipa …, ako su ispunjeni slijedeći uvjeti: – da je dijete
  završilo osnovno obrazovanje; – da postoji vjerovatnost da se dijete, …, može primjenom ovog prava osposobiti za samostalan život i rad; – da postoji
  vjerovatnoća da se osposobljavanje djeteta može postići u trajanju do četiri godine.'

**The reading of FZ čl. 19 st. 2** is the one of BIH-2125: čl. 29 itself says who has the right and on which conditions, so a cantonal condition of acquiring it that
takes the right from one of them is not covered. The article is worded less like a list than čl. 22 (it describes the group), so the reading is less certain here. That
the canton regulates the use of the right ('njihovo korištenje'), as how long a training is paid, does not reach the case: KZ čl. 36 makes the four years a condition of
the right ('ako su ispunjeni … uvjeti'), and a child who would need five gets none, not four. On the other reading nothing collides (`no_collision_if_minimum`).

**The condition of a finished primary school** is not part of the claim: a child of 15 to 18 who has not finished it because of the impairment has the right under KZ
čl. 35 st. 2 (primary schooling and training), encoded as an exception.
-/

namespace BihLaw.Findings.Bih2132

open BihLaw
open BihLaw.Findings.Bih2125 (federal cantonal)

/-- A young person with an impaired physical or mental development, resident in Kanton Sarajevo for over a year, for whom training for life and work is asked. -/
structure Trainee where
  /-- Completed years of age. -/
  age : Nat
  /-- A citizen of BiH (FZ čl. 7 st. 4, KZ čl. 6). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- 'ometen u psihofizičkom razvoju' (FZ čl. 29), 'ometen u fizičkom ili psihičkom razvoju' (KZ čl. 36), by the finding of the professional body. -/
  impaired : Bool
  /-- Can have the training on another ground (FZ čl. 29 st. 1, čl. 7 st. 2), e.g. under school or insurance law. -/
  otherGround : Bool
  /-- By abilities and age can be trained for work, and for an independent life (FZ čl. 29 st. 1, KZ čl. 36 st. 1 second indent), as found by the professional body. -/
  trainable : Bool
  /-- Finished primary education. -/
  primaryFinished : Bool
  /-- Could not finish it in time because of the impairment (KZ čl. 35 st. 2). -/
  primaryDelayedByImpairment : Bool
  /-- The years in which the training can probably be achieved, as found by the professional body (KZ čl. 36 st. 1 third indent, čl. 38). -/
  yearsNeeded : Nat

inductive Act where
  /-- The right to training for life and work is exercised. -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

/-- FZ čl. 29 st. 1 (quoted above), for children (under 18, FZ čl. 6 st. 1). Conditions encoded: impaired, no other ground, trainable; `extra` as in BIH-2125.
Exceptions: FZ čl. 7 st. 1 and 4 (st. 2 is the condition on another ground). -/
def trainingWith (extra : Trainee → Prop) : Norm Trainee Act :=
  { source := federal "čl. 29 st. 1"
    scope := fun s => (s.age < 18 ∧ s.impaired = true ∧ s.otherGround = false ∧ s.trainable = true) ∧ extra s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .exercise }

/-- The reading adopted: FZ čl. 29 regulates the conditions. -/
def training : Norm Trainee Act := trainingWith fun _ => True

/-- The three conditions of KZ čl. 36 st. 1. -/
def Conditions36 (s : Trainee) : Prop := s.primaryFinished = true ∧ s.trainable = true ∧ s.yearsNeeded ≤ 4

/-- KZ čl. 36 st. 1 (quoted above). Conditions encoded: an impaired child of 15 or more. Compliant: the right is exercised only if the three conditions are met.
Exceptions: KZ čl. 35 st. 2 (primary schooling and training up to 18) and čl. 37 (rehabilitation of adults). -/
def fourYears : Norm Trainee Act :=
  { source := cantonal "čl. 36 st. 1"
    scope := fun s => 15 ≤ s.age ∧ s.impaired = true
    exceptions :=
      [ { source := cantonal "čl. 35 st. 2",
          holds := fun s => s.age < 18 ∧ s.primaryFinished = false ∧ s.primaryDelayedByImpairment = true },
        { source := cantonal "čl. 37", holds := fun s => 18 ≤ s.age } ]
    deontic := .duty fun s a => a = .exercise → Conditions36 s }

/-- Witness: a child of 16 with an impaired development who finished primary school, has no other ground for the training, and can be trained for work and an
independent life, by the finding of the professional body probably in five years. -/
def witness : Trainee :=
  { age := 16, citizen := true, convictedOfListedCrime := false, impaired := true, otherGround := false, trainable := true, primaryFinished := true,
    primaryDelayedByImpairment := false, yearsNeeded := 5 }

/-- The federal law gives the child the training, because it can be trained; the canton refuses it, because it would take five years. -/
theorem conflict : GenuineConflict training fourYears := by
  refine ⟨witness, ⟨⟨⟨⟨by decide, rfl, rfl, rfl⟩, trivial⟩, ?_⟩, ⟨⟨by decide, rfl⟩, ?_⟩,
      .exercise, rfl, fun h => absurd (h rfl).2.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e h
    simp only [training, trainingWith, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h <;> subst h <;> simp [witness]
  · intro e h
    simp only [fourYears, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h <;> subst h <;> simp [witness]

/-- Control: if FZ čl. 29 only described the group and the canton could add conditions, nothing would collide. -/
theorem no_collision_if_minimum (s : Trainee) : ¬ Collide (trainingWith Conditions36) fourYears s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2

/-- Control: a child who finished primary school and can be trained within four years has the right under both laws. -/
theorem no_collision_within_four_years (s : Trainee) (h : Conditions36 s) : ¬ Collide training fourYears s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih2132
