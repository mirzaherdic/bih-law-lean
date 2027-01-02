import BihLaw.Findings.Bih4411

/-!
# BIH-4415: training for life and work in Kanton 10 after the age of 40, or for longer than four years

* FZ čl. 29 st. 1: 'Osposobljavanje za život i rad ostvaruju djeca ometena u psihofizičkom razvoju i odrasla lica sa umanjenim psihofizičkim sposobnostima bez
  obzira na uzrok nastanka invalidnosti odnosno radne sposobnosti, ako to pravo ne mogu ostvariti po nekom drugom osnovu, a koja se prema psihofizičkim
  sposobnostima i godinama života, mogu osposobiti za rad.'
* KZ čl. 69 st. 3: 'Pravo na osposobljavanje za život i rad imaju i odrasle osobe koje to pravo nisu mogle ostvariti u skladu sa stavkom 2.ovog članka ili kod kojih
  je onesposobljenost nastupila poslije 26 godina života, ako to pravo ne mogu ostvariti po nekom drugom osnovu a najkasnije do navršenih 40 godina života.'
* KZ čl. 69 st. 1: 'Djeca ometena u psihičkom ili fizičkom razvoju sa navršenih 15 godina, odnosno 18 godina života ostvaruju pravo na školovanje i osposobljavanje
  za samostalni život i rad kroz redovne srednje škole ili srednje škole specijalnog tipa …, ako su ispunjeni slijedeći uvjeti: - daje dijete završilo osnovno
  obrazovanje; - da postoji vjerojatnost da se dijete, …, može primjenom ovog prava osposobiti za samostalan život i rad; - da postoji vjerojatnost da se osposobljavanje
  djeteta može postići u trajanju od četiri godine.'

**The reading of FZ čl. 19 st. 2** is that of BIH-2125, as applied to FZ čl. 29 in BIH-2132: the article itself says who has the right and when, so the canton cannot
add a condition that takes it away.

**'Prema … godinama života, mogu osposobiti za rad'** asks about the single person: whether someone of that age, with those abilities, can be trained. It names no
age and leaves none to the canton. Where the federal legislator wants an age, it writes one: FBiH Zakon o penzijskom i invalidskom osiguranju čl. 54 st. 2 gives insured
persons retraining 'do navršenih 55 godina života'. This is an inference. If the words leave an age limit to the canton, nothing collides for the adult
(`no_collision_if_canton_sets_age`); the child's case is not touched by it.
-/

namespace BihLaw.Findings.Bih4415

open BihLaw
open BihLaw.Findings.Bih2125 (federal)
open BihLaw.Findings.Bih4411 (cantonal)

/-- A person resident in Kanton 10 for whom training for life and work is asked. -/
structure Trainee where
  /-- Completed years of age. -/
  age : Nat
  /-- A citizen of BiH (FZ čl. 7 st. 4, KZ čl. 15). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- A child with an impaired development or an adult with reduced abilities (FZ čl. 29 st. 1, KZ čl. 69), as found by the professional body. -/
  impaired : Bool
  /-- Completed years of age when the disability arose. -/
  impairedAt : Nat
  /-- Could not have the right as a young person under KZ čl. 69 st. 2. -/
  couldNotEarlier : Bool
  /-- Can have the training on another ground, such as insurance or school law (FZ čl. 29 st. 1, čl. 7 st. 2, KZ čl. 69 st. 3). -/
  otherGround : Bool
  /-- By abilities and age can be trained for work, as found by the professional body (FZ čl. 29 st. 1, KZ čl. 69 st. 1 second indent). -/
  trainable : Bool
  /-- Finished primary education (KZ čl. 69 st. 1 first indent). -/
  primaryFinished : Bool
  /-- Could not finish it in time because of the impairment (KZ čl. 68 st. 2). -/
  primaryDelayedByImpairment : Bool
  /-- The years in which the training can probably be achieved (KZ čl. 69 st. 1 third indent). -/
  yearsNeeded : Nat

inductive Act where
  /-- The right to training for life and work is exercised. -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

/-- FZ čl. 29 st. 1 (quoted above). Conditions encoded: impaired, no other ground, trainable; children and adults alike; `extra`, what the canton may add: nothing on the
reading adopted. Exceptions: FZ čl. 7 st. 1 and 4 (st. 2 is the condition on another ground). -/
def trainingWith (extra : Trainee → Prop) : Norm Trainee Act :=
  { source := federal "čl. 29 st. 1"
    scope := fun s => (s.impaired = true ∧ s.otherGround = false ∧ s.trainable = true) ∧ extra s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .exercise }

def training : Norm Trainee Act := trainingWith fun _ => True

theorem training_applies {s : Trainee} (hi : s.impaired = true) (ho : s.otherGround = false) (ht : s.trainable = true)
    (hc : s.convictedOfListedCrime = false) (hb : s.citizen = true) : training.applies s := by
  refine ⟨⟨⟨hi, ho, ht⟩, trivial⟩, ?_⟩
  intro e h
  simp only [training, trainingWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h <;> subst h <;> simp_all

/-- KZ čl. 69 st. 3 (quoted above). Conditions encoded: an adult who could not have the right as a young person or whose disability arose after 26, without another
ground. Compliant: the right is exercised only before the 40th birthday. -/
def untilForty : Norm Trainee Act :=
  { source := cantonal "čl. 69 st. 3"
    scope := fun s => 18 ≤ s.age ∧ s.impaired = true ∧ (s.couldNotEarlier = true ∨ 26 < s.impairedAt) ∧ s.otherGround = false
    deontic := .duty fun s a => a = .exercise → s.age < 40 }

/-- The three conditions of KZ čl. 69 st. 1. -/
def Conditions69 (s : Trainee) : Prop := s.primaryFinished = true ∧ s.trainable = true ∧ s.yearsNeeded ≤ 4

/-- KZ čl. 69 st. 1 (quoted above). Conditions encoded: an impaired child of 15 to 18. Compliant: the right is exercised only if the three conditions are met.
Exception: KZ čl. 68 st. 2 (primary schooling and training up to 18 for who could not finish it because of the impairment). -/
def fourYears : Norm Trainee Act :=
  { source := cantonal "čl. 69 st. 1"
    scope := fun s => 15 ≤ s.age ∧ s.age < 18 ∧ s.impaired = true
    exceptions := [{ source := cantonal "čl. 68 st. 2", holds := fun s => s.primaryFinished = false ∧ s.primaryDelayedByImpairment = true }]
    deontic := .duty fun s a => a = .exercise → Conditions69 s }

/-- Witness: a person of 42 from Kupres who lost a hand at 41, was not insured and has no such right on another ground; the professional institution finds that they
can be trained for another job within a year. -/
def adult : Trainee :=
  { age := 42, citizen := true, convictedOfListedCrime := false, impaired := true, impairedAt := 41, couldNotEarlier := true, otherGround := false,
    trainable := true, primaryFinished := true, primaryDelayedByImpairment := false, yearsNeeded := 1 }

/-- The federal law gives the adult the training, because they can be trained; the canton refuses it, because they are over 40. -/
theorem conflict : GenuineConflict training untilForty :=
  ⟨adult, ⟨training_applies rfl rfl rfl rfl rfl, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, .inl rfl, rfl⟩,
      .exercise, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Second case: a child of 16 with an impaired development who finished primary school, has no other ground, and can be trained, probably in five years. -/
def child : Trainee :=
  { age := 16, citizen := true, convictedOfListedCrime := false, impaired := true, impairedAt := 0, couldNotEarlier := false, otherGround := false,
    trainable := true, primaryFinished := true, primaryDelayedByImpairment := false, yearsNeeded := 5 }

/-- The federal law gives the child the training; the canton refuses it, because it would take five years. -/
theorem conflict_child : GenuineConflict training fourYears := by
  refine ⟨child, ⟨training_applies rfl rfl rfl rfl rfl, ⟨⟨by decide, by decide, rfl⟩, ?_⟩,
      .exercise, rfl, fun h => absurd (h rfl).2.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e h
  simp only [fourYears, List.mem_cons, List.not_mem_nil, or_false] at h
  subst h
  simp [child]

/-- Control: if the canton may set an age limit, as an added condition or because 'godinama života' leaves it one, nothing collides for the adult. -/
theorem no_collision_if_canton_sets_age (s : Trainee) : ¬ Collide (trainingWith fun s => s.age < 40) untilForty s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2

/-- Control: if FZ čl. 29 only described the group and the canton could add conditions, nothing would collide for the child. -/
theorem no_collision_if_minimum (s : Trainee) : ¬ Collide (trainingWith Conditions69) fourYears s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2

end BihLaw.Findings.Bih4415
