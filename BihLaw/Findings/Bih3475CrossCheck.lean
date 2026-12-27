import BihLaw.Defeasible

/-!
# BIH-3475: second, independent formalization (MH-2550)

Čl. 360 st. 3 and čl. 411 st. 4 describe the same act in the same words: 'ko izradi, pribavi, proda ili da na korištenje uputstvo ili
sredstvo koje je namijenjeno za ulaženje u kompjuterski sistem'. The first takes the penalty of its st. 2, the second that of its st. 1.
The court must set the sentence 'u granicama koje su zakonom propisane za to krivično djelo' (čl. 52 st. 1). One act described twice in the
same words is read as one offence, although the articles stand in different chapters (public order; computer data).
-/

namespace BihLaw.Findings.Bih3475CrossCheck

open BihLaw

/-- Krivični zakonik Republike Srpske, consolidated text. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := article }

/-- A main sentence (čl. 44 st. 4: only one of the penalties laid down may be the main one): a fine, or prison in months. -/
inductive Penalty where
  | fine
  | prison (months : Nat)
  deriving Repr, DecidableEq

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from three months (čl. 46 st. 1) to `hi` months. -/
def FineOrPrison (hi : Nat) : Penalty → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

/-- 'Kaznom zatvora od … do …', in months. -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- The four ways of acting both articles list. -/
inductive Act where
  | makes | obtains | sells | givesForUse | other
  deriving Repr, DecidableEq

/-- One act of one person. -/
structure Situation where
  act : Act
  /-- 'uputstvo ili sredstvo' -/
  instructionOrMeans : Bool
  /-- 'namijenjeno za ulaženje u kompjuterski sistem' -/
  forEnteringComputerSystem : Bool
  /-- He knows that it is meant for committing an offence: written in čl. 360 st. 1 and 2, not in st. 3 nor in čl. 411 st. 4. -/
  knowsMeantForOffence : Bool
  /-- With intent (čl. 28 st. 2: negligence only where the law says so). -/
  intent : Bool
  /-- A continued offence, whose ceiling is half higher (čl. 57 st. 5). -/
  continued : Bool

/-- The ceiling in months, half higher for a continued offence. -/
def ceiling (s : Situation) (m : Nat) : Nat := if s.continued then m + m / 2 else m

/-- The words the two paragraphs share. -/
def Described (s : Situation) : Prop :=
  s.act ≠ .other ∧ s.instructionOrMeans = true ∧ s.forEnteringComputerSystem = true ∧ s.intent = true

/-- Čl. 360 st. 3: 'Kaznom iz stava 2. ovog člana kazniće se ko izradi, pribavi, proda ili da na korištenje uputstvo ili sredstvo koje je
namijenjeno za ulaženje u kompjuterski sistem.' St. 2: 'novčanom kaznom ili kaznom zatvora do dvije godine'. -/
def publicOrder : Norm Situation Penalty where
  source := kz "čl. 360 st. 3 i 2, čl. 52 st. 1"
  scope := Described
  deontic := .permission fun s p => FineOrPrison (ceiling s 24) p

/-- Čl. 411 st. 4: 'Kaznom iz stava 1. ovog člana kazniće se i ko izradi, pribavi, proda ili da na korištenje uputstvo ili sredstvo koje je
namijenjeno za ulaženje u kompjuterski sistem.' St. 1: 'novčanom kaznom ili kaznom zatvora do šest mjeseci'. -/
def computerData : Norm Situation Penalty where
  source := kz "čl. 411 st. 4 i 1, čl. 52 st. 1"
  scope := Described
  deontic := .duty fun s p => FineOrPrison (ceiling s 6) p

/-- Someone makes, on purpose, a program meant for entering computer systems, knowing that it will be used for an offence. -/
def witness : Situation :=
  { act := .makes, instructionOrMeans := true, forEnteringComputerSystem := true, knowsMeantForOffence := true, intent := true
    continued := false }

/-- The conditions are the same and no clause gives one article priority. -/
theorem unsettled : ¬ Settled publicOrder computerData ∧ ¬ Settled computerData publicOrder :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The maker of the program falls under both paragraphs. One year of prison lies in the range of čl. 360 and above that of čl. 411. -/
theorem conflict : GenuineConflict publicOrder computerData := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 12, ?_, ?_⟩, unsettled⟩
  · simp [publicOrder, Described, witness]
  · simp [computerData, Described, witness]
  · simp [ceiling, witness, FineOrPrison]
  · simp [ceiling, witness, FineOrPrison]

/-- They collide in every case both describe, also for a continued offence. -/
theorem collide_always (s : Situation) (h : Described s) : Collide publicOrder computerData s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, .prison 12, ?_, ?_⟩
  · cases hc : s.continued <;> simp [ceiling, hc, FineOrPrison]
  · cases hc : s.continued <;> simp [ceiling, hc, FineOrPrison]

/-- The reading not taken: čl. 360 st. 3 with the knowledge of st. 1 and 2 (and of the heading, 'namijenjenih za izvršenje krivičnih djela')
read into it. St. 3 takes from st. 2 only the penalty. -/
def publicOrderWithKnowledge : Norm Situation Penalty :=
  { publicOrder with scope := fun s => Described s ∧ s.knowsMeantForOffence = true }

/-- Control: with that knowledge read into čl. 360 alone, it would be the narrower rule and prevail. -/
theorem settled_if_knowledge_read_in : Settled publicOrderWithKnowledge computerData := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, { witness with knowsMeantForOffence := false }, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · simp [computerData, Described, witness]
  · simp [publicOrderWithKnowledge, witness]

/-- Control: were the act two offences (čl. 56 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b : Penalty, FineOrPrison 24 a ∧ FineOrPrison 6 b :=
  ⟨.prison 12, .prison 6, by simp [FineOrPrison], by simp [FineOrPrison]⟩

end BihLaw.Findings.Bih3475CrossCheck
