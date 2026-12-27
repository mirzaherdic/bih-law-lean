import BihLaw.Defeasible

/-!
# BIH-3527, blind cross-check (MH-2549)

Independent second formalization, from the claim and the corpus text only. Čl. 193 punishes intercourse with a blood relative in the
direct line, čl. 173 st. 1 and čl. 172 st. 2 and 3 intercourse of relatives and carers with a child. The court keeps to the range of the
offence (čl. 52 st. 1). The sentences used lie above a ceiling, so mitigation does not matter.
-/

namespace BihLaw.Findings.Bih3527CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The main punishment for one offence (čl. 44 st. 4). -/
inductive Penalty where
  /-- 'novčana kazna' -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- A range of prison, in months. A limit the article does not name is that of čl. 46 st. 1: 'Kazna zatvora ne može biti kraća od tri
mjeseca, ni duža od trideset godina.' -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

inductive SexualAct where
  /-- 'obljuba' -/
  | intercourse
  /-- 's njom izjednačena polna radnja', not named in čl. 193 -/
  | equated
  deriving DecidableEq

inductive Tie where
  /-- 'srodnik po krvi u pravoj liniji' -/
  | directLine
  /-- 'brat, odnosno sestra' -/
  | sibling
  /-- another blood relative in the collateral line up to the fourth degree -/
  | collateral
  /-- 'očuh, maćeha, usvojilac, staralac, nastavnik, vaspitač, ljekar, vjerski službenik ili drugo lice' to whom the child is entrusted -/
  | carer
  | none
  deriving DecidableEq

structure Situation where
  act : SexualAct
  tie : Tie
  /-- completed years of the other person -/
  age : Nat
  /-- the child is entrusted to the perpetrator for learning, upbringing, keeping, care or nursing -/
  entrusted : Bool
  /-- čl. 173 st. 3: position abused towards a dependent child, or its disorder or helpless state exploited -/
  positionAbused : Bool
  /-- čl. 172 st. 3: force, threat, cruelty, several persons, grievous injury, …, or 'velika nesrazmjera u zrelosti i uzrastu' -/
  graver : Bool
  /-- čl. 172 st. 4: the child died -/
  death : Bool
  /-- čl. 172 st. 5: avoidable mistake about the child's age -/
  mistakenAge : Bool

/-- Čl. 193: 'Ko izvrši obljubu sa srodnikom po krvi u pravoj liniji ili sa bratom, odnosno sestrom, kazniće se kaznom zatvora od jedne do
pet godina.' The age of the relative does not matter. -/
def incest : Norm Situation Penalty where
  source := kz "čl. 193, čl. 52 st. 1"
  scope s := s.act = .intercourse ∧ (s.tie = .directLine ∨ s.tie = .sibling)
  deontic := .duty fun _ p => Prison 12 60 p

/-- Čl. 173 st. 1: 'Srodnik po krvi u pravoj liniji do bilo kojeg stepena, a u pobočnoj liniji zaključno sa četvrtim stepenom, očuh, maćeha,
… ili drugo lice koje izvrši obljubu ili sa njom izjednačenu polnu radnju sa djetetom koje je navršilo petnaest godina koje mu je povjereno
radi učenja, vaspitanja, čuvanja, staranja ili njege, kazniće se kaznom zatvora od dvije do osam godina.' The words on entrusting are read
with every person named, the narrower reading. -/
def olderChild : Norm Situation Penalty where
  source := kz "čl. 173 st. 1, čl. 52 st. 1"
  scope s := (15 ≤ s.age ∧ s.age < 18) ∧ s.tie ≠ .none ∧ s.entrusted = true
  exceptions := [{ source := kz "čl. 173 st. 3", holds := fun s => s.positionAbused = true }]
  deontic := .permission fun _ p => Prison 24 96 p

/-- Čl. 172 st. 2: 'Ako djelo iz stava 1. ovog člana [obljuba ili s njom izjednačena polna radnja sa djetetom mlađim od petnaest godina] izvrši
srodnik po krvi u pravoj liniji …, očuh, … ili drugo lice kojem je dijete povjereno …, kazniće se … od pet do petnaest godina.'
St. 3, 4 and 5 have their own ranges. -/
def youngerChild : Norm Situation Penalty where
  source := kz "čl. 172 st. 2, čl. 52 st. 1"
  scope s := s.age < 15 ∧ s.tie ≠ .none ∧ (s.tie = .carer → s.entrusted = true)
  exceptions :=
    [{ source := kz "čl. 172 st. 3", holds := fun s => s.graver = true },
     { source := kz "čl. 172 st. 4", holds := fun s => s.death = true },
     { source := kz "čl. 172 st. 5", holds := fun s => s.mistakenAge = true }]
  deontic := .permission fun _ p => Prison 60 180 p

/-- Čl. 172 st. 3: 'Ako je djelo iz stava 1. ovog člana izvršeno upotrebom sile …, ili postoji velika nesrazmjera u zrelosti i uzrastu između
učinioca i žrtve, …, učinilac će se kazniti kaznom zatvorom najmanje osam godina.' Anyone may be the perpetrator. -/
def youngerChildGraver : Norm Situation Penalty where
  source := kz "čl. 172 st. 3, čl. 52 st. 1"
  scope s := s.age < 15 ∧ s.graver = true
  exceptions := [{ source := kz "čl. 172 st. 4", holds := fun s => s.death = true }]
  deontic := .duty fun _ p => Prison 96 360 p

/-- A parent has intercourse with their own sixteen-year-old child, who lives with them in their care. -/
def witness : Situation :=
  { act := .intercourse, tie := .directLine, age := 16, entrusted := true, positionAbused := false, graver := false, death := false
    mistakenAge := false }

/-- The same with a child of ten; `g`: whether the court finds a ground of čl. 172 st. 3, as the great disparity. -/
def witnessYoung (g : Bool) : Situation := { witness with age := 10, graver := g }

/-- Only čl. 193: both are adults. -/
def adults : Situation := { witness with age := 30, entrusted := false }

/-- Only čl. 172 or 173: a stepparent. -/
def stepparent (age : Nat) : Situation := { witness with tie := .carer, age := age, graver := true }

theorem unsettled : ¬ Settled olderChild incest ∧ ¬ Settled incest olderChild :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stepparent 16)
      (by simp [olderChild, stepparent, witness]) (by simp [incest, stepparent, witness]))
    (not_moreSpecific_of (t := adults) (by simp [incest, adults, witness]) (by simp [olderChild, adults, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Intercourse with a relative in the direct line (čl. 193) who is a child over fifteen in the parent's care (čl. 173 st. 1). Seven years lie
in the range of čl. 173 st. 1, and of st. 3 if the court finds the position abused, and above that of čl. 193. -/
theorem conflict : GenuineConflict olderChild incest := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, Norm.applies_of_no_exceptions rfl ?_, .prison 84, ?_, ?_⟩, unsettled⟩ <;>
    simp [olderChild, incest, witness, Prison]

/-- With a child of ten, without a ground of čl. 172 st. 3: ten years lie in the range of čl. 172 st. 2 only. -/
theorem conflict_younger : GenuineConflictAt youngerChild incest (witnessYoung false) := by
  refine ⟨⟨⟨?_, ?_⟩, Norm.applies_of_no_exceptions rfl ?_, .prison 120, ?_, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := stepparent 10)
        (by simp [youngerChild, stepparent, witness]) (by simp [incest, stepparent, witness]))
      (not_moreSpecific_of (t := adults) (by simp [incest, adults, witness]) (by simp [youngerChild, adults, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩ <;>
    simp [youngerChild, incest, witnessYoung, witness, Prison]

/-- With a ground of čl. 172 st. 3: at least eight years and at most five, so no sentence meets both. -/
theorem conflict_younger_graver : GenuineConflictAt youngerChildGraver incest (witnessYoung true) := by
  refine ⟨⟨⟨?_, ?_⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := stepparent 10)
        (by simp [youngerChildGraver, stepparent, witness]) (by simp [incest, stepparent, witness]))
      (not_moreSpecific_of (t := adults)
        (by simp [incest, adults, witness]) (by simp [youngerChildGraver, adults, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [youngerChildGraver, witnessYoung, witness]
  · simp [youngerChildGraver, witnessYoung, witness]
  · simp [incest, witnessYoung, witness]
  · intro p
    cases p with
    | fine => simp [Prison]
    | prison m => simp [Prison]; omega

/-- Control: čl. 173 st. 1 split into its persons and acts, and only the relative in the direct line with intercourse taken. That part is
strictly narrower than čl. 193 and would prevail. The list ends with 'ili drugo lice' and one condition for all, so it is read as one class. -/
def olderChildDirectLine : Norm Situation Penalty :=
  { olderChild with scope := fun s => olderChild.scope s ∧ s.tie = .directLine ∧ s.act = .intercourse }

theorem settled_if_split : Settled olderChildDirectLine incest := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, adults, ?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t h
    exact ⟨h.2.2, Or.inl h.2.1⟩
  · simp [incest, adults, witness]
  · simp [olderChildDirectLine, olderChild, adults, witness]

/-- Control: were the act two offences (čl. 56 st. 1), against the family and against the child, a sentence in each range would honour both. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 24 96 a ∧ Prison 12 60 b :=
  ⟨.prison 84, .prison 36, by simp [Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3527CrossCheck
