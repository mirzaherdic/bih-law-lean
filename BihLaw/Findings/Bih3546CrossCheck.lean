import BihLaw.Defeasible

/-!
# BIH-3546, blind cross-check (MH-2549)

Independent second formalization, from the claim and the corpus text only. Čl. 171 punishes another sexual act under the conditions of
čl. 165 to 168 (force among them), čl. 173 st. 4 another sexual act under the conditions of čl. 173 st. 1 to 3 (the carer among them). The
court keeps to the range of the offence (čl. 52 st. 1). The sentence used lies above a ceiling, so mitigation does not matter.
-/

namespace BihLaw.Findings.Bih3546CrossCheck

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

structure Situation where
  /-- 'neka druga polna radnja': neither intercourse nor an act equated with it -/
  otherSexualAct : Bool
  /-- completed years of the victim; a 'dijete' has not completed eighteen (čl. 123 st. 1 tač. 7) -/
  age : Nat
  /-- čl. 165: force, or a threat to attack life or body at once -/
  forced : Bool
  /-- čl. 166: a threat to disclose something harmful to honour, or of another grave evil -/
  blackmailed : Bool
  /-- čl. 167: 'iskoristivši duševno oboljenje, … nemoć ili kakvo drugo stanje'; the same ground in čl. 173 st. 3 -/
  helplessnessExploited : Bool
  /-- čl. 168: a dependent or subordinate person brought to the act by abuse of position; the same ground in čl. 173 st. 3 -/
  positionAbused : Bool
  /-- čl. 173 st. 1: one of the persons named there, and the child is entrusted to them -/
  entrusted : Bool
  /-- čl. 173 st. 2: immaturity or thoughtlessness exploited, or a great disparity in maturity or age -/
  immaturityOrDisparity : Bool

/-- Čl. 171: 'Ko pod uslovima iz čl. 165, 166, 167. i 168. ovog zakonika izvrši neku drugu polnu radnju kazniće se kaznom zatvora do tri
godine.' The conditions of the four articles are alternatives: no act meets all four. The victim may be anyone. -/
def lewdAct : Norm Situation Penalty where
  source := kz "čl. 171, čl. 52 st. 1"
  scope s := s.otherSexualAct = true ∧
    (s.forced = true ∨ s.blackmailed = true ∨ s.helplessnessExploited = true ∨ s.positionAbused = true)
  deontic := .duty fun _ p => Prison 3 36 p

/-- Čl. 173 st. 4: 'Ako je pod uslovima iz st. 1, 2. i 3. ovog člana izvršena neka druga polna radnja, učinilac će se kazniti kaznom zatvora
od šest mjeseci do pet godina.' St. 3 needs st. 1 or 2 and adds nothing to the scope, so abuse of position leaves this range as it is. -/
def childAbuse : Norm Situation Penalty where
  source := kz "čl. 173 st. 4 (st. 1, 2, 3), čl. 52 st. 1"
  scope s := s.otherSexualAct = true ∧ (15 ≤ s.age ∧ s.age < 18) ∧ (s.entrusted = true ∨ s.immaturityOrDisparity = true)
  deontic := .permission fun _ p => Prison 6 60 p

/-- A guardian forces the sixteen-year-old in their care to endure a sexual act other than intercourse. -/
def witness : Situation :=
  { otherSexualAct := true, age := 16, forced := true, blackmailed := false, helplessnessExploited := false, positionAbused := false
    entrusted := true, immaturityOrDisparity := false }

/-- Only čl. 171: the victim is an adult. -/
def adult : Situation := { witness with age := 30, entrusted := false }

/-- Only čl. 173 st. 4: no force, threat or abuse. -/
def noForce : Situation := { witness with forced := false }

theorem unsettled : ¬ Settled childAbuse lewdAct ∧ ¬ Settled lewdAct childAbuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noForce) (by simp [childAbuse, noForce, witness]) (by simp [lewdAct, noForce, witness]))
    (not_moreSpecific_of (t := adult) (by simp [lewdAct, adult, witness]) (by simp [childAbuse, adult, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The act was forced (čl. 171 with čl. 165) and done by the carer of a child over fifteen (čl. 173 st. 4 with st. 1). Four years lie in the
range of čl. 173 st. 4 and above that of čl. 171. -/
theorem conflict : GenuineConflict childAbuse lewdAct := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 48, ?_, ?_⟩, unsettled⟩ <;>
    simp [childAbuse, lewdAct, witness, Prison]

/-- Control: a forced act left to čl. 171 alone. Nothing collides then, but force would lower the ceiling of the carer from five years to
three. No clause says so. -/
def childAbuseWithoutForce : Norm Situation Penalty :=
  { childAbuse with exceptions := [{ source := kz "čl. 171", holds := fun s => s.forced = true }] }

theorem no_conflict_if_force_excluded : ¬ GenuineConflictAt childAbuseWithoutForce lewdAct witness := by
  apply not_genuine_of_defeated
  exact Or.inl ⟨_, List.mem_singleton.2 rfl, rfl⟩

/-- Control: were the act two offences (čl. 56 st. 1), a sentence in each range would honour both. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 6 60 a ∧ Prison 3 36 b :=
  ⟨.prison 48, .prison 24, by simp [Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3546CrossCheck
