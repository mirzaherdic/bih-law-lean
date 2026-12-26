import BihLaw.Defeasible

/-!
# BIH-2233, blind cross-check (MH-1961)

Independent second formalization, from the claim and the corpus text only. Čl. 166 st. 2 tač. f (murder of a family member
or close person) and čl. 167 (killing in a provoked rage) both cover the provoked killing of a family member. The offender is an
adult who kills with intent (negligence is čl. 168). Čl. 49 st. 1 binds the court to the bands; mitigation (čl. 50, 51) lowers floors
only, and the witness sentence breaks a ceiling.
-/

namespace BihLaw.Findings.Bih2233CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The offender's state of mind when acting. 'Doveden … u jaku razdraženost ili prepast': either is enough. -/
structure Provocation where
  /-- 'namah', 'na mah' -/
  atOnce : Bool
  strongAgitation : Bool
  /-- 'prepast' -/
  fright : Bool
  /-- 'bez svoje krivnje' -/
  withoutOwnFault : Bool
  /-- caused by the victim's attack or ill-treatment -/
  byAttackOrIllTreatment : Bool
  /-- caused by the victim's grave insult ('teškim vrijeđanjem') -/
  byGraveInsult : Bool

/-- All the conditions of the provoked rage. -/
def Provocation.Met (p : Provocation) : Prop :=
  p.atOnce = true ∧ (p.strongAgitation = true ∨ p.fright = true) ∧ p.withoutOwnFault = true ∧
    (p.byAttackOrIllTreatment = true ∨ p.byGraveInsult = true)

/-- Attacked by the victim, the offender strikes back at once, enraged and frightened. No graded word ('jaka', 'teško') decides:
fright is enough, and so is an attack. -/
def provoked : Provocation :=
  { atOnce := true, strongAgitation := true, fright := true, withoutOwnFault := true, byAttackOrIllTreatment := true
    byGraveInsult := false }

/-- No provocation at all. -/
def calm : Provocation :=
  { atOnce := false, strongAgitation := false, fright := false, withoutOwnFault := false, byAttackOrIllTreatment := false
    byGraveInsult := false }

/-- Who is killed (čl. 2 st. 15, 16). -/
inductive Victim where
  | familyMember
  /-- 'bliska osoba' who is no family member -/
  | closePerson
  | other
  deriving DecidableEq

structure Situation where
  victim : Victim
  provocation : Provocation
  /-- a mother kills her child during or directly after birth (čl. 169) -/
  infanticide : Bool
  /-- 'rodno zasnovano ubistvo ženske osobe' (čl. 166a) -/
  genderBased : Bool

inductive Penalty where
  /-- 'kazna zatvora', in years, at most 20 (čl. 43 st. 1) -/
  | prison (years : Nat)
  /-- 'kazna dugotrajnog zatvora', 21 to 45 years (čl. 43b st. 1) -/
  | longTerm (years : Nat)
  deriving DecidableEq

/-- Čl. 166 st. 2: 'Kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora'. -/
def MurderBand : Penalty → Prop
  | .prison y => 10 ≤ y ∧ y ≤ 20
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

/-- Čl. 167: 'kaznom zatvora od jedne do deset godina'. -/
def ProvokedBand : Penalty → Prop
  | .prison y => 1 ≤ y ∧ y ≤ 10
  | .longTerm _ => False

/-- Čl. 166 st. 2 tač. f: 'ko usmrti člana porodice ili blisku osobu'. Čl. 166a and 169 have their own bands and are
taken out here; the witness is neither. -/
def familyMurder : Norm Situation Penalty where
  source := kz "čl. 166 st. 2 tač. f, čl. 49 st. 1"
  scope s := s.victim = .familyMember ∨ s.victim = .closePerson
  exceptions :=
    [{ source := kz "čl. 166a st. 1", holds := fun s => s.genderBased = true },
     { source := kz "čl. 169", holds := fun s => s.infanticide = true }]
  deontic := .permission fun _ p => MurderBand p

/-- Čl. 167: 'Ko drugoga usmrti namah, doveden bez svoje krivnje u jaku razdraženost ili prepast njegovim napadom, zlostavljanjem
ili teškim vrijeđanjem'. 'Drugoga' is anyone, a family member too. -/
def provokedKilling : Norm Situation Penalty where
  source := kz "čl. 167, čl. 49 st. 1"
  scope s := s.provocation.Met
  exceptions := [{ source := kz "čl. 169", holds := fun s => s.infanticide = true }]
  deontic := .duty fun _ p => ProvokedBand p

/-- A person attacked by their brother strikes back at once in rage and fright and kills him. -/
def witness : Situation :=
  { victim := .familyMember, provocation := provoked, infanticide := false, genderBased := false }

/-- The conditions cross, and neither article speaks of the other. -/
theorem unsettled : ¬ Settled familyMurder provokedKilling ∧ ¬ Settled provokedKilling familyMurder :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with provocation := calm })
      (by simp [familyMurder, witness]) (by simp [provokedKilling, Provocation.Met, calm]))
    (not_moreSpecific_of (t := { witness with victim := .other })
      (by simp [provokedKilling, Provocation.Met, provoked, witness]) (by simp [familyMurder]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness: a person attacked by their brother strikes back at once, in rage and fright, and kills him with intent. The
brother is a 'član porodice' (čl. 2 st. 15), so čl. 166 st. 2 tač. f applies; the killing is 'namah' after the victim's attack, so
čl. 167 does. Fifteen years are within the first band and above the ceiling of the second. -/
theorem conflict : GenuineConflict familyMurder provokedKilling := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 15, ?_, ?_⟩, unsettled⟩
  · simp [familyMurder, witness]
  · simp [familyMurder, witness]
  · simp [provokedKilling, Provocation.Met, provoked, witness]
  · simp [provokedKilling, witness]
  · simp [MurderBand]
  · simp [ProvokedBand]

/-- The bands meet in one sentence only, ten years of prison: this is no conflict of duties, but the court that finds čl. 167 may
go down to one year and the court that finds čl. 166 st. 2 up to 45. -/
theorem only_ten_years_honours_both (p : Penalty) (h : MurderBand p ∧ ProvokedBand p) : p = .prison 10 := by
  cases p with
  | prison y =>
    simp only [MurderBand, ProvokedBand] at h
    have : y = 10 := by omega
    rw [this]
  | longTerm y => exact h.2.elim

/-- Control: were čl. 167 an exception to every form of murder, čl. 166 st. 2 included, nothing would collide. No words of
either article say it. -/
theorem no_conflict_if_murder_yields_to_rage (s : Situation) :
    ¬ GenuineConflictAt
      { familyMurder with exceptions := [{ source := kz "čl. 167", holds := fun t => t.provocation.Met }] }
      provokedKilling s :=
  fun h => h.1.1.2 _ (List.mem_singleton.2 rfl) h.1.2.1.1

end BihLaw.Findings.Bih2233CrossCheck
