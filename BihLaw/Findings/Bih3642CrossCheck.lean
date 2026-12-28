import BihLaw.Defeasible

/-!
# BIH-3642, blind cross-check (MH-2723)

Independent second formalization, from the claim and the corpus text only. Čl. 164 punishes a killing 'na mah', provoked by the victim; čl. 163 st. 2
tač. 6 the killing of a child, čl. 218 st. 6 the killing of a family member the killer had abused.

The one death is the only harm in each description, so this is one offence described more than once. Long-term prison is 21 to 45 years
(čl. 43b).

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'; prison lasts from 30 days to 20 years
(čl. 43 st. 1). With 'naročito olakšavajuće okolnosti' the court may go below a minimum (čl. 50, 51), never above a maximum. Sentences
are counted in full months; 30 days are written as one month. The code has no clause that orders these articles.
-/

namespace BihLaw.Findings.Bih3642CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from ten years down to five years (a), from three years to
one (b), from two years to six months (c), from one year to three months (d), below one year to 30 days (e). A minimum between
these steps goes with the step below it. -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi`, with the minimum lowered where čl. 50 is met. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- One killing with intent. -/
structure Situation where
  /-- the victim's age in full years; 'dijete' is a person under 18 (čl. 2 st. 13) -/
  victimAge : Nat
  /-- the killer knows, or accepts as possible, that the victim is under 18 -/
  knowsChild : Bool
  /-- 'žensko lice za koje zna da je trudno' -/
  knownPregnant : Bool
  /-- a family member (čl. 2 st. 26) -/
  family : Bool
  /-- 'kojeg je prethodno zlostavljao' -/
  abusedBefore : Bool
  /-- 'na mah' -/
  onImpulse : Bool
  /-- 'doveden … u jaku razdraženost ili prepast njegovim napadom, zlostavljanjem ili teškim vrijeđanjem' -/
  provokedByVictim : Bool
  /-- 'bez svoje krivnje' -/
  withoutFault : Bool
  /-- a mother during or just after birth, in the disturbance birth caused (čl. 166) -/
  childbirth : Bool
  /-- the killer's age: no long-term prison under 21 (čl. 43b tač. 3) -/
  killerAge : Nat
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- 'Kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora'. -/
def Aggravated (s : Situation) (p : Nat) : Prop :=
  InRange s.mitigating 120 240 p ∨ (21 ≤ s.killerAge ∧ 252 ≤ p ∧ p ≤ 540)

/-- Čl. 164: 'Ko drugog liši života na mah, doveden bez svoje krivnje u jaku razdraženost ili prepast njegovim napadom, zlostavljanjem ili teškim
vrijeđanjem, kaznit će se kaznom zatvora od jedne do deset godina.' -/
def provoked : Norm Situation Nat where
  source := kz "čl. 164, čl. 49 st. 1"
  scope s := s.onImpulse = true ∧ s.provokedByVictim = true ∧ s.withoutFault = true
  deontic := .permission fun s p => InRange s.mitigating 12 120 p

/-- Čl. 163 st. 2 tač. 6: 'Kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora kaznit će se: … ko liši života dijete ili žensko lice
za koje zna da je trudno.' It has no words on a provoked killing. -/
def childVictim : Norm Situation Nat where
  source := kz "čl. 163 st. 2 tač. 6, čl. 2 st. 13, čl. 43b, čl. 49 st. 1"
  scope s := (s.victimAge < 18 ∧ s.knowsChild = true) ∨ s.knownPregnant = true
  exceptions := [{ source := kz "čl. 166", holds := fun s => s.childbirth = true }]
  deontic := .duty Aggravated

/-- Čl. 218 st. 6: 'Ko usmrti člana porodice kojeg je prethodno zlostavljao, kaznit će se kaznom zatvora najmanje deset godina ili kaznom
dugotrajnog zatvora.' -/
def abusedFamily : Norm Situation Nat where
  source := kz "čl. 218 st. 6, čl. 2 st. 26, čl. 43b, čl. 49 st. 1"
  scope s := s.family = true ∧ s.abusedBefore = true
  exceptions := [{ source := kz "čl. 166", holds := fun s => s.childbirth = true }]
  deontic := .duty Aggravated

/-- A son of 17 suddenly attacks his father, who has given him no cause; the father, in a rage, kills him on the spot. -/
def witness : Situation :=
  { victimAge := 17, knowsChild := true, knownPregnant := false, family := true, abusedBefore := false, onImpulse := true
    provokedByVictim := true, withoutFault := true, childbirth := false, killerAge := 45, mitigating := false }

/-- A grown son, beaten by his father years ago, attacks him over money without cause and is killed in the same way. -/
def abusedWitness : Situation := { witness with victimAge := 25, knowsChild := false, abusedBefore := true }

/-- Only čl. 164: the victim is an unrelated adult. -/
def stranger : Situation := { witness with victimAge := 40, knowsChild := false, family := false }

/-- Only the graver rules: nobody provoked the killer. -/
def unprovoked : Situation := { witness with onImpulse := false, provokedByVictim := false, abusedBefore := true }

/-- The conditions cross: provocation on one side, the person of the victim on the other. -/
theorem conflict : GenuineConflict provoked childVictim := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 60, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stranger) (by simp [provoked, stranger, witness]) (by simp [childVictim, stranger, witness]))
    (not_moreSpecific_of (t := unprovoked) (by simp [childVictim, unprovoked, witness]) (by simp [provoked, unprovoked, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [provoked, witness]
  · simp [provoked]
  · simp [childVictim, witness]
  · simp [childVictim, witness]
  · simp [InRange, witness]
  · simp [Aggravated, InRange, witness]

/-- The grown son once abused by his father: five years are allowed by čl. 164 and forbidden by čl. 218 st. 6. -/
theorem conflict_family : GenuineConflict provoked abusedFamily := by
  refine ⟨abusedWitness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 60, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stranger) (by simp [provoked, stranger, witness]) (by simp [abusedFamily, stranger, witness]))
    (not_moreSpecific_of (t := unprovoked) (by simp [abusedFamily, unprovoked, witness]) (by simp [provoked, unprovoked, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [provoked, abusedWitness, witness]
  · simp [provoked]
  · simp [abusedFamily, abusedWitness, witness]
  · simp [abusedFamily, abusedWitness, witness]
  · simp [InRange, abusedWitness, witness]
  · simp [Aggravated, InRange, abusedWitness, witness]

/-- Control: exactly ten years honour both. So the collision is that čl. 164 allows sentences the other rules forbid, not that no
sentence meets both. -/
theorem ten_years_honour_both : InRange false 12 120 120 ∧ Aggravated witness 120 := by
  simp [InRange, Aggravated, witness]

/-- Čl. 163 st. 2 tač. 6 with a provoked killing taken out, which its text does not say. -/
def childVictimUnlessProvoked : Norm Situation Nat :=
  { childVictim with exceptions := { source := kz "čl. 164", holds := fun s => provoked.scope s } :: childVictim.exceptions }

/-- Control: were čl. 164 an exception of every form of murder, nothing would collide. No words of the code say so. -/
theorem not_genuine_if_exception (s : Situation) : ¬ GenuineConflictAt provoked childVictimUnlessProvoked s := by
  rintro ⟨⟨ha, hb, _⟩, _⟩
  exact hb.2 _ (List.Mem.head _) ha.1

/-- Control: if someone who once abused the victim is never 'bez svoje krivnje', čl. 218 st. 6 meets no case of čl. 164. The
conflict with čl. 163 st. 2 tač. 6 does not depend on this. -/
theorem no_family_case_if_abuse_is_fault (s : Situation) (h : s.abusedBefore = true → s.withoutFault = false) :
    ¬ (provoked.applies s ∧ abusedFamily.applies s) := by
  rintro ⟨⟨⟨_, _, hw⟩, _⟩, ⟨⟨_, hb⟩, _⟩⟩
  rw [h hb] at hw; cases hw

end BihLaw.Findings.Bih3642CrossCheck
