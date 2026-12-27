import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3568: killing a wounded enemy who laid down arms: one to ten years (čl. 177 st. 1) vs at least ten years or long-term imprisonment (čl. 174 tač. a)

Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23;
37/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-2451.

The law: 'Ko kršeći pravila međunarodnog prava za vrijeme rata ili oružanog sukoba ubije ili rani neprijatelja koji je odložio oružje ili se bezuvjetno predao ili nema
sredstava za odbranu, kaznit će se kaznom zatvora od jedne do deset godina.' (čl. 177 st. 1). 'Ko kršeći pravila međunarodnog prava za vrijeme rata ili oružanog sukoba, prema
ranjenicima, bolesnicima, brodolomcima ili sanitetskom ili vjerskom osoblju naredi ili učini koje od ovih djela: a) lišenja drugih osoba života (ubistva), … kaznit će se
kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora.' (čl. 174).

Modelling choices.
* Situation: one person is killed by the offender's own hand. Wounding, torture and orders are left out of both norms (čl. 174 punishes the order itself, for čl. 177 it is in čl. 180 st. 1).
  The graver killings of čl. 177 st. 2 (cruel or insidious, from base motives, several victims) are an exception of st. 1.
* The victims of čl. 174 are different facts; the comparison is made for the wounded alone (`wounded`), which is the harder case for a conflict, and holds for the whole list too
  (`conflict_whole_list`).
* 'Ranjenicima': čl. 174 does not say that the wounded must be enemies, nor that they have laid down their arms. Were only disarmed enemies meant, čl. 174 would be the narrower rule and
  prevail: `settled_if_only_disarmed_enemies`. The words do not carry that limit.
* Čl. 177 is not limited to the moment of combat; the text does not say so. Were it limited to victims who are not wounded, nothing would collide: `no_collision_if_unwounded_only`.
* Čl. 175 (prisoners of war) is left out of the finding: in war a prisoner is always an enemy who surrendered, laid down arms or has no means of defence, so for a killing čl. 175 is
  the narrower rule and prevails: `prisoner_settled`. Only for a prisoner still held after the war does čl. 175, which names no time, reach further.
* One offence described twice: the same person, act, victim and harm (a life); the descriptions differ in which other victims each reaches ('docs/method/conflicts.md', "Two penalty bands
  for one act"). Were they two offences, each band would bound its own sentence: `no_collision_if_two`.
* Conduct: the punishment for the act. A band is read as in BIH-0096: a permission to impose any punishment within it and a duty to stay within it (čl. 48 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). Both directions are compared.
* Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: the case below a floor has no mitigating circumstances, and long-term imprisonment above a ceiling is not touched by it.
* One act of parliament: posterior does not order its provisions, and none of them names the other or yields to it.
-/

namespace BihLaw.Findings.Bih3568

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- The punishment for the act: prison in months (čl. 42: at most twenty years), or long-term imprisonment (čl. 42b). -/
inductive Punishment where
  | prison (months : Nat)
  | longTerm (years : Nat)

/-- Prison from `lo` to `hi` months; no long-term imprisonment. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .prison m => lo ≤ m ∧ m ≤ hi
  | .longTerm _ => False

/-- 'Kaznom zatvora najmanje … ili kaznom dugotrajnog zatvora': prison from `lo` months to twenty years, or long-term imprisonment. -/
def prisonOrLongTerm (lo : Nat) : Punishment → Prop
  | .prison m => lo ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

/-- The killing of one person. -/
structure Case where
  /-- 'Za vrijeme rata ili oružanog sukoba'. -/
  war : Bool
  /-- 'Kršeći pravila međunarodnog prava'. -/
  breach : Bool
  /-- The victim is an enemy of the offender ('neprijatelja', čl. 177). -/
  enemy : Bool
  /-- The victim laid down arms ('odložio oružje'). -/
  laidDownArms : Bool
  /-- The victim surrendered unconditionally ('bezuvjetno predao'). -/
  surrendered : Bool
  /-- The victim has no means of defence ('nema sredstava za odbranu'). -/
  defenceless : Bool
  /-- The victim is wounded ('ranjenicima', čl. 174). -/
  wounded : Bool
  /-- The victim is sick, shipwrecked, or medical or religious staff (čl. 174). -/
  otherProtected : Bool
  /-- The killing is of the kind of čl. 177 st. 2. -/
  graver : Bool

/-- The three descriptions of čl. 177 st. 1, joined by 'ili'. -/
def OutOfFight (s : Case) : Prop := s.laidDownArms = true ∨ s.surrendered = true ∨ s.defenceless = true

/-- Čl. 177 st. 1, conditions: war or armed conflict, breach of international law, an enemy who laid down arms, surrendered or has no means of defence. -/
def Scope177 (s : Case) : Prop := s.war = true ∧ s.breach = true ∧ s.enemy = true ∧ OutOfFight s

/-- Čl. 174 tač. a), conditions for the wounded: war or armed conflict, breach of international law, a wounded victim. -/
def Scope174 (s : Case) : Prop := s.war = true ∧ s.breach = true ∧ s.wounded = true

/-- Čl. 177 st. 2: 'Ako je ubistvo iz stava 1. ovog člana učinjeno na svirep ili podmukao način, iz koristoljublja ili iz drugih niskih pobuda, ili ako je ubijeno više osoba …'. -/
def graverKilling : Exception Case := { source := kzSource "čl. 177 st. 2", holds := fun s => s.graver = true }

/-- Čl. 177 st. 1: the court may impose any punishment from one to ten years. -/
def enemyMay : Norm Case Punishment :=
  { source := kzSource "čl. 177 st. 1", scope := Scope177, exceptions := [graverKilling], deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Čl. 177 st. 1: the court must stay between one and ten years. -/
def enemyMust : Norm Case Punishment :=
  { enemyMay with deontic := .duty fun _ p => prisonFromTo 12 120 p }

/-- Čl. 174 tač. a), the wounded: the court must impose at least ten years or long-term imprisonment. -/
def woundedMust : Norm Case Punishment :=
  { source := kzSource "čl. 174", scope := Scope174, deontic := .duty fun _ p => prisonOrLongTerm 120 p }

/-- Čl. 174 tač. a), the wounded: the court may impose any of these punishments. -/
def woundedMay : Norm Case Punishment :=
  { woundedMust with deontic := .permission fun _ p => prisonOrLongTerm 120 p }

/-- Witness: an enemy soldier, badly wounded, has thrown his rifle away and is shot. -/
def witness : Case :=
  { war := true, breach := true, enemy := true, laidDownArms := true, surrendered := false, defenceless := true, wounded := true, otherProtected := false, graver := false }

/-- An unhurt enemy who laid down arms: čl. 177 only. -/
def unhurt : Case := { witness with wounded := false }

/-- A wounded person who is no enemy: čl. 174 only. -/
def woundedNoEnemy : Case := { witness with enemy := false }

theorem enemy_applies : enemyMay.applies witness :=
  ⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, fun e he h => by
    rw [List.mem_singleton.mp he] at h
    exact Bool.noConfusion (show false = true from h)⟩

theorem collide : Collide enemyMay woundedMust witness :=
  ⟨enemy_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .prison 60, ⟨by decide, by decide⟩, fun h => absurd (show 120 ≤ 60 ∧ 60 ≤ 240 from h).1 (by decide)⟩

/-- The witness in words: in an armed conflict a soldier shoots an enemy who lies wounded and has thrown his rifle away. The victim is an enemy who laid down arms (čl. 177 st. 1) and a
wounded person (čl. 174). Five years of prison are within the first band and below the floor of the second. Each norm has cases the other lacks (an unhurt enemy who laid down arms; a wounded
person who is no enemy), and no clause orders them. -/
theorem conflict : GenuineConflict enemyMay woundedMust :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unhurt) ⟨rfl, rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := woundedNoEnemy) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other direction, which mitigation does not touch: long-term imprisonment is allowed by čl. 174 and unknown to čl. 177 st. 1. -/
theorem conflict_ceiling : GenuineConflict woundedMay enemyMust :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, enemy_applies, .longTerm 25, ⟨by decide, by decide⟩, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := woundedNoEnemy) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (not_moreSpecific_of (t := unhurt) ⟨rfl, rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 174 with its whole list of victims. -/
def anyVictimMust : Norm Case Punishment :=
  { woundedMust with scope := fun s => s.war = true ∧ s.breach = true ∧ (s.wounded = true ∨ s.otherProtected = true) }

/-- The result is the same when the whole list is compared. -/
theorem conflict_whole_list : GenuineConflict enemyMay anyVictimMust :=
  ⟨witness,
    ⟨enemy_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
      .prison 60, ⟨by decide, by decide⟩, fun h => absurd (show 120 ≤ 60 ∧ 60 ≤ 240 from h).1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unhurt) ⟨rfl, rfl, rfl, Or.inl rfl⟩ (fun h => h.2.2.elim Bool.noConfusion Bool.noConfusion))
      (not_moreSpecific_of (t := woundedNoEnemy) ⟨rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Čl. 174 if its wounded were only enemies already out of the fight. -/
def disarmedWoundedMust : Norm Case Punishment :=
  { woundedMust with scope := fun s => Scope174 s ∧ s.enemy = true ∧ OutOfFight s }

/-- Then čl. 174 would be the narrower rule and prevail. -/
theorem settled_if_only_disarmed_enemies : Settled disarmedWoundedMust enemyMay :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.1.2.1, h.2.1, h.2.2⟩, unhurt, ⟨rfl, rfl, rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.1.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 177 if it left the wounded to čl. 174. -/
def unwoundedMay : Norm Case Punishment :=
  { enemyMay with exceptions := [graverKilling, { source := kzSource "čl. 174", holds := fun s => s.wounded = true }] }

/-- Then nothing would collide. -/
theorem no_collision_if_unwounded_only (s : Case) : ¬ Collide unwoundedMay woundedMust s := fun h =>
  h.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl)) h.2.1.1.2.2

/-! ## Prisoners of war (čl. 175) -/

/-- A killing, with whether the victim is a prisoner of war. In war a prisoner is an enemy out of the fight (`captured`). -/
structure PrisonerCase where
  killing : Case
  prisoner : Bool
  inWar : killing.war = true
  captured : prisoner = true → killing.enemy = true ∧ OutOfFight killing

/-- Čl. 177 st. 1 over these cases. -/
def enemyMayP : Norm PrisonerCase Punishment :=
  { source := kzSource "čl. 177 st. 1", scope := fun s => Scope177 s.killing, deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Čl. 175 tač. a): 'Ko kršeći pravila međunarodnog prava, prema ratnim zarobljenicima naredi ili učini koje od ovih djela: a) lišenja drugih osoba života (ubistva) …'. -/
def prisonerMust : Norm PrisonerCase Punishment :=
  { source := kzSource "čl. 175", scope := fun s => s.killing.breach = true ∧ s.prisoner = true, deontic := .duty fun _ p => prisonOrLongTerm 120 p }

/-- For a killing in war čl. 175 is the narrower rule and prevails, so čl. 175 is no part of the finding. -/
theorem prisoner_settled : Settled prisonerMust enemyMayP :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s h => ⟨s.inWar, h.1, (s.captured h.2).1, (s.captured h.2).2⟩,
      { killing := unhurt, prisoner := false, inWar := rfl, captured := fun h => Bool.noConfusion h },
      ⟨rfl, rfl, rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The first band, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := enemyMay.source, scope := enemyMay.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 120 f.punishment }

/-- The second band, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := woundedMust.source, scope := woundedMust.scope
    deontic := .duty fun _ f => f.first = false → prisonOrLongTerm 120 f.punishment }

/-- On that reading nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3568
