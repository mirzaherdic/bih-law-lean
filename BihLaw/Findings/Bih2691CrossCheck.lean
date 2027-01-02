import BihLaw.Defeasible

/-!
# BIH-2691, second formalization (MH-3950)

Written from the claim and the articles alone. FBiH Zakon o pravima branilaca i članova njihovih porodica: a soldier fell ill in
wartime service, was never wounded or injured, and the illness damaged the body by at least 20 %. Čl. 3 st. 1 says that this person
is a war invalid. Čl. 9 st. 3 says that the status can be acquired only through damage from a wound or injury that left visible
traces.

What the theorem depends on: čl. 3 st. 1 is compared with čl. 9 st. 3 whole, with its four causes (wound, injury, illness,
worsening of an illness). Then the conditions cross. Two other readings are proved as controls:

* `settled_if_illness_compared_alone`: the words on illness are taken as a rule of their own. That rule is narrower than the ban
  and prevails; the ban then keeps the wounds and injuries without visible traces. For it speak the articles of the same act that
  count on a status through illness: čl. 9 st. 2, čl. 11, čl. 45 and čl. 49 st. 1 ('ukoliko to pravo koristi po osnovu oboljenja').
* `no_conflict_if_ban_limits`: čl. 9 st. 3 is an exception of čl. 3. Against it speaks that the words on illness in čl. 3 st. 1 and
  in the articles just named would then have no case for a war invalid who was not also wounded.

No clause of the act chooses between them.

Left out, since they touch the rights and the proof and not who has the status: čl. 35 (the rights lapse after three years), čl. 36
(who cannot exercise the rights), čl. 45 (who establishes the illness).
-/

namespace BihLaw.Findings.Bih2691CrossCheck

/-- A person whose status as a war invalid is decided. -/
structure Situation where
  /-- 'državljanin Bosne i Hercegovine' -/
  citizen : Bool
  /-- 'vršeći vojne dužnosti, druge dužnosti za ciljeve odbrane u sastavu Oružanih snaga, učestvujući u odbrani Bosne i
  Hercegovine' -/
  onDutyInArmedForces : Bool
  /-- 'u periodu i pod uvjetima i okolnostima iz člana 2. stav 1.': 18. 9. 1991 to 23. 12. 1996, or the end of the immediate
  danger of war. -/
  periodAndCircumstances : Bool
  /-- 'zadobio ranu' -/
  wound : Bool
  /-- 'povredu' -/
  injury : Bool
  /-- 'bolest' -/
  illness : Bool
  /-- 'vršenje dužnosti uticalo na pogoršanje bolesti' -/
  illnessWorsened : Bool
  /-- The damage to the body these caused, in percent. -/
  damagePercent : Nat
  /-- The wound or injury itself caused damage to the body. -/
  damageFromWoundOrInjury : Bool
  /-- The wound or injury 'je ostavila vidne tragove': clearly visible traces on the surface of the body, or visible damage of
  inner organs found by diagnostic methods (čl. 9 st. 4). -/
  visibleTraces : Bool
  deriving Repr, DecidableEq

/-- The decision on the status. -/
inductive Decision where
  | recognized
  | refused
  deriving Repr, DecidableEq

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

/-- In the service and the circumstances of čl. 3 st. 1. -/
def inService (s : Situation) : Prop :=
  s.onDutyInArmedForces = true ∧ s.periodAndCircumstances = true

/-- Čl. 3 st. 1: "Ratni vojni invalid je državljanin Bosne i Hercegovine koji je, vršeći vojne dužnosti, druge dužnosti za ciljeve
odbrane u sastavu Oružanih snaga, učestvujući u odbrani Bosne i Hercegovine u periodu i pod uvjetima i okolnostima iz člana 2. stav
1. ovog zakona, zadobio ranu, povredu, bolest ili je vršenje dužnosti uticalo na pogoršanje bolesti, pa je zbog toga nastupilo
oštećenje njegovog organizma najmanje za 20%." Whoever meets it has the status. -/
def isWarInvalid : Norm Situation Decision :=
  { source := source "čl. 3 st. 1"
    scope := fun s => s.citizen = true ∧ inService s ∧
      (s.wound = true ∨ s.injury = true ∨ s.illness = true ∨ s.illnessWorsened = true) ∧ 20 ≤ s.damagePercent
    deontic := .duty fun _ c => c = .recognized }

/-- The basis čl. 9 st. 3 asks for. -/
def visibleWoundBasis (s : Situation) : Prop :=
  inService s ∧ (s.wound = true ∨ s.injury = true) ∧ s.damageFromWoundOrInjury = true ∧ s.visibleTraces = true

/-- Čl. 9 st. 3: "Svojstvo ratnog vojnog invalida može se steći samo na osnovu oštećenja organizma koje je nastalo usljed rane ili
povrede zadobijene pod okolnostima iz člana 3. ovog Zakona koja je ostavila vidne tragove." Whoever lacks that basis does not get
the status. -/
def onlyByVisibleWound : Norm Situation Decision :=
  { source := source "čl. 9 st. 3"
    scope := fun s => ¬ visibleWoundBasis s
    deontic := .duty fun _ c => c ≠ .recognized }

/-- A soldier who fell ill in service in the war, was never wounded or injured, and whose illness damaged the body by 40 %. -/
def witness : Situation :=
  { citizen := true, onDutyInArmedForces := true, periodAndCircumstances := true, wound := false, injury := false
    illness := true, illnessWorsened := false, damagePercent := 40, damageFromWoundOrInjury := false, visibleTraces := false }

/-- A soldier with a visible wound: čl. 3 st. 1 applies and the ban does not. -/
def wounded : Situation :=
  { witness with wound := true, illness := false, damageFromWoundOrInjury := true, visibleTraces := true }

/-- An illness with 10 % of damage: the ban applies and čl. 3 st. 1 does not. -/
def slightIllness : Situation := { witness with damagePercent := 10 }

/-- Wherever both apply they collide. -/
theorem collide (s : Situation) (ha : isWarInvalid.scope s) (hb : onlyByVisibleWound.scope s) :
    Collide isWarInvalid onlyByVisibleWound s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, fun _ ⟨h, h'⟩ => h' h⟩

theorem witness_in_both : isWarInvalid.scope witness ∧ onlyByVisibleWound.scope witness :=
  ⟨⟨rfl, ⟨rfl, rfl⟩, Or.inr (Or.inr (Or.inl rfl)), by decide⟩,
    fun h => h.2.1.elim (fun h => by cases h) (fun h => by cases h)⟩

/-- **BIH-2691.** The soldier who fell ill is a war invalid by čl. 3 st. 1, and by čl. 9 st. 3 cannot become one. The conditions of
the two cross (`wounded`, `slightIllness`) and both stand in one act, so no rule decides. -/
theorem conflict : GenuineConflict isWarInvalid onlyByVisibleWound :=
  ⟨witness, collide witness witness_in_both.1 witness_in_both.2,
    unsettled_within_act_of_incomparable rfl
      (fun h => h.1 wounded ⟨rfl, ⟨rfl, rfl⟩, Or.inl rfl, by decide⟩ ⟨⟨rfl, rfl⟩, Or.inl rfl, rfl, rfl⟩)
      (fun h => absurd (h.1 slightIllness (fun h => h.2.1.elim (fun h => by cases h) (fun h => by cases h))).2.2.2
        (by decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The words of čl. 3 st. 1 on illness alone, for a person who was neither wounded nor injured. -/
def isWarInvalidByIllness : Norm Situation Decision :=
  { isWarInvalid with
    scope := fun s => s.citizen = true ∧ inService s ∧ (s.illness = true ∨ s.illnessWorsened = true) ∧
      s.wound = false ∧ s.injury = false ∧ 20 ≤ s.damagePercent }

/-- Control: taken as a rule of their own, the words on illness are the narrower rule and prevail over the ban. -/
theorem settled_if_illness_compared_alone : Settled isWarInvalidByIllness onlyByVisibleWound := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, slightIllness, ?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨_, _, _, hw, hi, _⟩ hb
    exact hb.2.1.elim (fun h => by rw [hw] at h; cases h) (fun h => by rw [hi] at h; cases h)
  · exact fun h => h.2.1.elim (fun h => by cases h) (fun h => by cases h)
  · exact fun h => absurd h.2.2.2.2.2 (by decide)

/-- The ban still has a case of its own on that reading: a wound without visible traces. -/
theorem ban_keeps_wounds_without_traces :
    ∃ s : Situation, s.wound = true ∧ 20 ≤ s.damagePercent ∧ onlyByVisibleWound.scope s ∧ ¬ isWarInvalidByIllness.scope s :=
  ⟨{ wounded with visibleTraces := false }, rfl, by decide, fun h => (by cases h.2.2.2), fun h => (by cases h.2.2.2.1)⟩

/-- Control: if čl. 9 st. 3 were an exception of čl. 3 st. 1, nothing would collide. -/
theorem no_conflict_if_ban_limits :
    ¬ GenuineConflict
      { isWarInvalid with exceptions := [{ source := source "čl. 9 st. 3", holds := onlyByVisibleWound.scope }] }
      onlyByVisibleWound := by
  intro ⟨_, hg⟩
  exact hg.1.1.2 _ (List.Mem.head _) hg.1.2.1.1

end BihLaw.Findings.Bih2691CrossCheck
