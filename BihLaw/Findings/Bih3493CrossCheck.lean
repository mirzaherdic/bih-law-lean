import BihLaw.Defeasible

/-!
# BIH-3493, blind cross-check (MH-2553)

Independent second formalization, from the claim and the corpus text only. Čl. 339 st. 1 punishes whoever attacks a judge or public
prosecutor, or seriously threatens to, in connection with the duty; st. 2 whoever by force, threat of force or in another way hinders
or prevents them in the duty. Neither paragraph refers to the other. Čl. 52 st. 1 binds the court to 'granicama koje su zakonom
propisane za to krivično djelo'. One act, so no continued offence (čl. 57 st. 5). The witness sentence lies above a ceiling, so
mitigation (čl. 53, 54) does not matter.
-/

namespace BihLaw.Findings.Bih3493CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- One person's act towards one judge or public prosecutor. -/
structure Situation where
  /-- 'sudiju ili javnog tužioca' -/
  judgeOrProsecutor : Bool
  attacks : Bool
  /-- 'ozbiljno prijeti da će napasti' the judge or prosecutor -/
  seriouslyThreatensAttack : Bool
  /-- 'u vezi sa vršenjem sudijske ili tužilačke dužnosti' (st. 1) -/
  connectedWithDuty : Bool
  /-- 'primjenom sile' -/
  usesForce : Bool
  /-- 'prijetnjom upotrebe sile', against anyone or anything -/
  threatensForce : Bool
  /-- 'na drugi način' -/
  anotherWay : Bool
  /-- 'ometa ili spriječi … u vršenju sudijske ili tužilačke dužnosti' -/
  hindersOrPrevents : Bool
  /-- a ground of st. 3: serious injury, a threat of murder or kidnapping, use of weapons, or a group -/
  graver : Bool
  /-- st. 4: someone died -/
  death : Bool

/-- Čl. 339 st. 1: 'kaznom zatvora od jedne do osam godina', in months. -/
def AttackBand (m : Nat) : Prop := 12 ≤ m ∧ m ≤ 96

/-- Čl. 339 st. 2: 'kaznom zatvora od jedne do pet godina', in months. -/
def HinderingBand (m : Nat) : Prop := 12 ≤ m ∧ m ≤ 60

/-- St. 3 and 4 have their own ranges for the acts of both paragraphs. -/
def graverForms : List (Exception Situation) :=
  [{ source := kz "čl. 339 st. 3", holds := fun s => s.graver = true },
   { source := kz "čl. 339 st. 4", holds := fun s => s.death = true }]

/-- Čl. 339 st. 1: 'Ko napadne ili ozbiljno prijeti da će napasti sudiju ili javnog tužioca u vezi sa vršenjem sudijske ili tužilačke
dužnosti'. No effect on the duty is asked for. -/
def attack : Norm Situation Nat where
  source := kz "čl. 339 st. 1, čl. 52 st. 1"
  scope s := s.judgeOrProsecutor = true ∧ (s.attacks = true ∨ s.seriouslyThreatensAttack = true) ∧ s.connectedWithDuty = true
  exceptions := graverForms
  deontic := .permission fun _ m => AttackBand m

/-- Čl. 339 st. 2: 'Ko primjenom sile, prijetnjom upotrebe sile ili na drugi način ometa ili spriječi sudiju ili javnog tužioca u
vršenju sudijske ili tužilačke dužnosti'. -/
def hindering : Norm Situation Nat where
  source := kz "čl. 339 st. 2, čl. 52 st. 1"
  scope s := s.judgeOrProsecutor = true ∧ (s.usesForce = true ∨ s.threatensForce = true ∨ s.anotherWay = true) ∧
    s.hindersOrPrevents = true
  exceptions := graverForms
  deontic := .duty fun _ m => HinderingBand m

/-- Before a hearing a person tells the judge that the judge will be beaten if it goes on, and the judge breaks it off. -/
def witness : Situation :=
  { judgeOrProsecutor := true, attacks := false, seriouslyThreatensAttack := true, connectedWithDuty := true, usesForce := false
    threatensForce := true, anotherWay := false, hindersOrPrevents := true, graver := false, death := false }

/-- Only st. 1: the threat follows a judgment and hinders nothing. -/
def revengeThreat : Situation := { witness with hindersOrPrevents := false }

/-- Only st. 2: the threat is to break up the courtroom, not to attack the judge. -/
def threatToThings : Situation := { witness with seriouslyThreatensAttack := false }

/-- The conditions cross in one article with no clause on priority. -/
theorem unsettled : ¬ Settled attack hindering ∧ ¬ Settled hindering attack :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := revengeThreat)
      (by simp [attack, revengeThreat, witness]) (by simp [hindering, revengeThreat]))
    (not_moreSpecific_of (t := threatToThings)
      (by simp [hindering, threatToThings, witness]) (by simp [attack, threatToThings, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Before a hearing a person seriously tells the judge that the judge will be beaten if it goes on, and the judge breaks it off. No
weapon, no threat of murder or kidnapping, no group, nobody hurt. It is a serious threat of attack in connection with the duty (st. 1)
and a threat of force that hinders the judge in it (st. 2). Six years lie in the range of st. 1 and above the ceiling of st. 2. -/
theorem conflict : GenuineConflict attack hindering := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 72, ?_, ?_⟩, unsettled⟩
  · simp [attack, witness]
  · simp [attack, graverForms, witness]
  · simp [hindering, witness]
  · simp [hindering, graverForms, witness]
  · simp [AttackBand]
  · simp [HinderingBand]

/-- St. 2 only for hindering by a threat to attack the judge in connection with the duty. -/
def hinderingByThreatOfAttack : Norm Situation Nat :=
  { hindering with scope := fun s => hindering.scope s ∧ s.seriouslyThreatensAttack = true ∧ s.connectedWithDuty = true }

/-- Control: if every hindering by threat were a threat to attack the judge, that part of st. 2 would be the special rule and prevail,
with the milder range. The threat of force in st. 2 does not say against whom or what, so the conditions still cross. -/
theorem settled_if_threat_always_of_attack : Settled hinderingByThreatOfAttack attack :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, Or.inr h.2.1, h.2.2⟩,
      revengeThreat, by simp [attack, revengeThreat, witness],
      by simp [hinderingByThreatOfAttack, hindering, revengeThreat]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 56 st. 1), a sentence for each in its own range would honour both. The finding rests on
one offence described twice: the same threat to the same judge, and the same protected interest, the undisturbed judicial duty; the
hindering is only something one description adds. -/
theorem no_collision_if_two : ∃ a b : Nat, AttackBand a ∧ HinderingBand b :=
  ⟨72, 24, by simp [AttackBand], by simp [HinderingBand]⟩

end BihLaw.Findings.Bih3493CrossCheck
