import BihLaw.Findings.Bih4326

/-!
# BIH-4328: training for life and work of a child with developmental difficulties in Zeničko-dobojski kanton, when it would take more than four years

* FZ čl. 29 st. 1: 'Osposobljavanje za život i rad ostvaruju djeca ometena u psihofizičkom razvoju i odrasla lica sa umanjenim psihofizičkim sposobnostima bez
  obzira na uzrok nastanka invalidnosti odnosno radne sposobnosti, ako to pravo ne mogu ostvariti po nekom drugom osnovu, a koja se prema psihofizičkim
  sposobnostima i godinama života, mogu osposobiti za rad.' (acts and gazettes: `BihLaw/Findings/Bih4326.lean`)
* KZ čl. 40 st. 1: 'Dijete sa teškoćama u razvoju sa navršenih 15, odnosno 18 godina života, ostvaruje pravo na osposobljavanje za samostalan život i rad u
  srednjoj školi …, ako su ispunjeni slijedeći uvjeti: a) da postoji vjerovatnoća da se dijete … može primjenom ovog prava osposobiti za samostalan život i rad,
  b) da je dijete završilo osnovno obrazovanje i odgoj u ustanovama namijenjenim djeci i odraslim licima sa smetnjama u psiho-fizičkom razvoju ili u posebnim
  odgojnim grupama u odgovarajućim ustanovama za osnovno obrazovanje, c) da postoji vjerovatnoća da se osposobljavanje djeteta, …, može postići u roku od
  najviše četiri godine.'

**The reading of FZ čl. 19 st. 2** is the one of BIH-2132 (`BihLaw/Findings/Bih4326.lean`): čl. 29 itself says who has the right, so a cantonal condition that
takes the right from one of them is not covered. The article describes a group rather than counting conditions, so the reading is less certain here. The use of the
right ('korištenje'), which is left to the canton, does not reach the case: item c) is a condition of the right, and a child who would need five years gets none,
not four. FZ čl. 27 st. 2 points the same way: for these children the cantons set 'povoljniji uvjeti u sticanju prava'. On the other reading nothing collides
(`no_collision_if_minimum`).

**KZ čl. 40 st. 2** ('Izuzetno, pravo … obezbjeđuje se i djetetu do navršene 21. godine života') moves the age only. Every child of st. 1 is under 21, so an
exception from all of st. 1 would leave its three conditions without a case (`st2_would_empty_st1`).

**Another ground.** The canton's Zakon o srednjoj školi (9/17) gives children with difficulties a secondary school of 'dvije do četiri godine' (čl. 72 st. 2),
so a child who would need five years has no ground there that would cover the training. The child of item b) is a weaker case: that school also enrols those who finished an ordinary primary
school by an individual programme (čl. 73 st. 1), so only a child who has neither that programme nor a place in an ordinary secondary school is left
(`conflict_ordinary_school`).
-/

namespace BihLaw.Findings.Bih4328

open BihLaw
open BihLaw.Findings.Bih4326 (federal cantonal)

/-- A young person with difficulties in development, resident in Zeničko-dobojski kanton, for whom training for life and work is asked. -/
structure Trainee where
  /-- Completed years of age. -/
  age : Nat
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- 'ometen u psihofizičkom razvoju' (FZ čl. 29), 'sa teškoćama u razvoju' (KZ čl. 13, 40), by the finding of the professional body. -/
  impaired : Bool
  /-- Can have the training on another ground (FZ čl. 29 st. 1, čl. 7 st. 2), e.g. under school law. -/
  otherGround : Bool
  /-- By abilities and age can be trained for work and an independent life (FZ čl. 29 st. 1, KZ čl. 40 st. 1 a), as found by the professional body. -/
  trainable : Bool
  /-- Finished primary education in an institution or a special group for children with difficulties (KZ čl. 40 st. 1 b). -/
  specialPrimaryFinished : Bool
  /-- Could not finish the training at primary level in time because of the abilities (KZ čl. 39 st. 2). -/
  primaryDelayed : Bool
  /-- The years in which the training can probably be achieved, as found by the professional body (KZ čl. 40 st. 1 c). -/
  yearsNeeded : Nat

inductive Act where
  /-- The right to training for life and work is exercised. -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

/-- FZ čl. 29 st. 1 (quoted above), for children (under 18, FZ čl. 6 st. 1). Conditions encoded: impaired, no other ground, trainable; `extra`, the conditions a
canton may add. Exceptions: FZ čl. 7 st. 1 and 4 (st. 2 is the condition on another ground). -/
def trainingWith (extra : Trainee → Prop) : Norm Trainee Act :=
  { source := federal "čl. 29 st. 1"
    scope := fun s => (s.age < 18 ∧ s.impaired = true ∧ s.otherGround = false ∧ s.trainable = true) ∧ extra s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .exercise }

/-- The reading adopted: FZ čl. 29 regulates who has the right. -/
def training : Norm Trainee Act := trainingWith fun _ => True

/-- The three conditions of KZ čl. 40 st. 1; 'ako su ispunjeni slijedeći uvjeti' asks for all of them. -/
def Conditions40 (s : Trainee) : Prop := s.trainable = true ∧ s.specialPrimaryFinished = true ∧ s.yearsNeeded ≤ 4

/-- KZ čl. 40 st. 1 (quoted above). Conditions encoded: a child with difficulties of 15 or more. Compliant: the right is exercised only if the three conditions are
met. Exception: KZ čl. 39 st. 2 (the training at primary level, up to 18, of a child who could not finish it in time). -/
def secondaryLevel : Norm Trainee Act :=
  { source := cantonal "čl. 40 st. 1"
    scope := fun s => 15 ≤ s.age ∧ s.impaired = true
    exceptions := [{ source := cantonal "čl. 39 st. 2", holds := fun s => s.age < 18 ∧ s.primaryDelayed = true }]
    deontic := .duty fun s a => a = .exercise → Conditions40 s }

/-- Witness: a child of 16 with difficulties in development who finished a special primary school, has no other ground for the training, and can be trained for work
and an independent life, by the finding of the professional body probably in five years. -/
def witness : Trainee :=
  { age := 16, citizen := true, convictedOfListedCrime := false, impaired := true, otherGround := false, trainable := true, specialPrimaryFinished := true,
    primaryDelayed := false, yearsNeeded := 5 }

/-- Both norms govern a child of 16 like the witness who fails one of the three conditions, and collide there. -/
theorem genuine_of {s : Trainee} (h15 : 15 ≤ s.age) (h18 : s.age < 18) (hi : s.impaired = true) (ho : s.otherGround = false)
    (ht : s.trainable = true) (hc : s.convictedOfListedCrime = false) (hb : s.citizen = true) (hd : s.primaryDelayed = false)
    (hn : ¬ Conditions40 s) : GenuineConflict training secondaryLevel := by
  refine ⟨s, ⟨⟨⟨⟨h18, hi, ho, ht⟩, trivial⟩, ?_⟩, ⟨⟨h15, hi⟩, ?_⟩, .exercise, rfl, fun h => hn (h rfl)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e h
    simp only [training, trainingWith, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h <;> subst h <;> simp [hc, hb]
  · intro e h
    cases List.mem_singleton.1 h
    simp [hd]

/-- The federal law gives the child the training, because it can be trained; the canton refuses it, because it would take five years. -/
theorem conflict : GenuineConflict training secondaryLevel :=
  genuine_of (s := witness) (by decide) (by decide) rfl rfl rfl rfl rfl rfl fun h => absurd h.2.2 (by decide)

/-- Item b): a child who can be trained in three years but finished an ordinary primary school, in the case left by the canton's school law (see above). -/
theorem conflict_ordinary_school : GenuineConflict training secondaryLevel :=
  genuine_of (s := { witness with specialPrimaryFinished := false, yearsNeeded := 3 }) (by decide) (by decide) rfl rfl rfl rfl rfl rfl
    fun h => Bool.noConfusion h.2.1

/-- Control: if FZ čl. 29 only described the group and the canton could add conditions, nothing would collide. -/
theorem no_collision_if_minimum (s : Trainee) : ¬ Collide (trainingWith Conditions40) secondaryLevel s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2

/-- Control: a child who meets the three conditions has the right under both laws. -/
theorem no_collision_if_conditions_met (s : Trainee) (h : Conditions40 s) : ¬ Collide training secondaryLevel s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- KZ čl. 40 st. 1 with st. 2 read as an exception from all its conditions for whoever is under 21. -/
def secondaryLevelSt2 : Norm Trainee Act :=
  { secondaryLevel with exceptions := secondaryLevel.exceptions ++ [{ source := cantonal "čl. 40 st. 2", holds := fun s => s.age < 21 }] }

/-- On that reading st. 1 would govern no child (KZ čl. 5 st. 1: a person under 18), so it is not taken. -/
theorem st2_would_empty_st1 (s : Trainee) (h : s.age < 18) : ¬ secondaryLevelSt2.applies s :=
  fun ha => ha.2 _ (List.mem_append_right _ (List.Mem.head _)) (Nat.lt_trans h (by decide))

end BihLaw.Findings.Bih4328
