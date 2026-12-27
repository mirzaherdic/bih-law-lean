import BihLaw.Defeasible

/-!
# BIH-3568, blind cross-check (MH-2536)

Independent second formalization, from the claim and the corpus text only. State Krivični zakon: whoever kills an enemy who has laid down arms is
punished with one to ten years (čl. 177 st. 1); whoever kills a wounded person, with at least ten years or long-term imprisonment (čl. 174 tač. a).
A wounded enemy who has laid down arms is both. Neither article mentions the other.
-/

namespace BihLaw.Findings.Bih3568CrossCheck

/-- The Krivični zakon BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- What is done to the victim, as far as the two articles name it by the same or a neighbouring word. -/
inductive Act where
  /-- 'ubije' (čl. 177), 'lišenja drugih osoba života (ubistva)' (čl. 174 tač. a) -/
  | kills
  /-- 'rani' (čl. 177) with 'velikih patnji ili ozljeda tijela ili povreda zdravlja' (čl. 174 tač. b) -/
  | woundsGravely
  /-- 'rani' (čl. 177), without the great suffering or injury of čl. 174 tač. b -/
  | woundsLightly
  /-- torture, inhuman treatment, experiments, taking of tissue (čl. 174 tač. a), without a wound -/
  | otherIllTreatment
  deriving DecidableEq

/-- One act of one adult perpetrator against persons in the hands or in front of the perpetrator's side. -/
structure Situation where
  /-- 'kršeći pravila međunarodnog prava' (both) -/
  breaksInternationalLaw : Bool
  /-- 'za vrijeme rata ili oružanog sukoba' (both) -/
  warOrArmedConflict : Bool
  act : Act
  /-- the perpetrator does the act; otherwise only orders it ('naredi', čl. 174 alone) -/
  doesIt : Bool
  /-- 'neprijatelja' (čl. 177) -/
  enemy : Bool
  /-- 'odložio oružje' -/
  laidDownArms : Bool
  /-- 'bezuvjetno predao' -/
  surrendered : Bool
  /-- 'nema sredstava za odbranu' -/
  noMeansOfDefence : Bool
  /-- 'ranjenicima, bolesnicima, brodolomcima' (čl. 174) -/
  woundedSickOrShipwrecked : Bool
  /-- 'sanitetskom ili vjerskom osoblju' (čl. 174) -/
  medicalOrReligiousStaff : Bool
  victims : Nat
  /-- 'na svirep ili podmukao način, iz koristoljublja ili iz drugih niskih pobuda' (čl. 177 st. 2) -/
  cruelOrBaseMotive : Bool
  /-- a ground of mitigation of čl. 49 is met -/
  mitigation : Bool
  /-- age at the time of the act (čl. 42b st. 3) -/
  perpetratorAge : Nat

/-- The sentence the court fixes: prison in months (čl. 42) or long-term prison in years (čl. 42b). -/
inductive Sentence where
  | prison (months : Nat)
  | longTerm (years : Nat)
  deriving DecidableEq

/-- 'kaznom zatvora od jedne do deset godina'; with mitigation down to three months (čl. 50 st. 1 tač. d; tač. e, for the same minimum, says
thirty days, here one month: the lower of the two). -/
def BandOneToTen (s : Situation) : Sentence → Prop
  | .prison m => (12 ≤ m ∨ (s.mitigation = true ∧ 1 ≤ m)) ∧ m ≤ 120
  | .longTerm _ => False

/-- 'kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora': ten to twenty years (čl. 42 st. 1) or 21 to 45 years (čl. 42b st. 1),
the latter not for a perpetrator under 21 (čl. 42b st. 3); with mitigation down to five years (čl. 50 st. 1 tač. a). -/
def BandTenOrMore (s : Situation) : Sentence → Prop
  | .prison m => (120 ≤ m ∨ (s.mitigation = true ∧ 60 ≤ m)) ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45 ∧ 21 ≤ s.perpetratorAge

/-- Čl. 177 st. 2: 'Ako je ubistvo iz stava 1. ovog člana učinjeno na svirep ili podmukao način, iz koristoljublja ili iz drugih niskih pobuda, ili
ako je ubijeno više osoba'. It takes these killings out of the band of st. 1. -/
def graverForm : Exception Situation where
  source := kz "čl. 177 st. 2"
  holds s := s.act = .kills ∧ (s.cruelOrBaseMotive = true ∨ 2 ≤ s.victims)

/-- Čl. 177 st. 1: 'Ko kršeći pravila međunarodnog prava za vrijeme rata ili oružanog sukoba ubije ili rani neprijatelja koji je odložio oružje ili se
bezuvjetno predao ili nema sredstava za odbranu, kaznit će se kaznom zatvora od jedne do deset godina.' With čl. 48 st. 1 ('u granicama koje su
zakonom propisane za to krivično djelo') the court may fix any sentence in that range. -/
def killingEnemy : Norm Situation Sentence where
  source := kz "čl. 177 st. 1, čl. 48 st. 1"
  scope s := s.breaksInternationalLaw = true ∧ s.warOrArmedConflict = true ∧ s.doesIt = true ∧ s.act ≠ .otherIllTreatment ∧
    s.enemy = true ∧ (s.laidDownArms = true ∨ s.surrendered = true ∨ s.noMeansOfDefence = true) ∧ 1 ≤ s.victims
  exceptions := [graverForm]
  deontic := .permission BandOneToTen

/-- Čl. 174 tač. a and b: 'Ko kršeći pravila međunarodnog prava za vrijeme rata ili oružanog sukoba, prema ranjenicima, bolesnicima, brodolomcima ili
sanitetskom ili vjerskom osoblju naredi ili učini koje od ovih djela: a) lišenja drugih osoba života (ubistva), … kaznit će se kaznom zatvora najmanje
deset godina ili kaznom dugotrajnog zatvora.' With čl. 48 st. 1 the court must stay in that range. Whether the victim is an enemy is no condition.
Tač. c (medical stores) is about things and lies outside the situation type. -/
def warCrimeWounded : Norm Situation Sentence where
  source := kz "čl. 174, čl. 48 st. 1"
  scope s := s.breaksInternationalLaw = true ∧ s.warOrArmedConflict = true ∧ s.act ≠ .woundsLightly ∧
    (s.woundedSickOrShipwrecked = true ∨ s.medicalOrReligiousStaff = true) ∧ 1 ≤ s.victims
  deontic := .duty BandTenOrMore

/-- In an armed conflict a soldier of thirty shoots one enemy soldier who lies wounded and has put down the rifle. No cruelty, no base motive, no
mitigating ground. -/
def witness : Situation :=
  { breaksInternationalLaw := true, warOrArmedConflict := true, act := .kills, doesIt := true, enemy := true, laidDownArms := true
    surrendered := false, noMeansOfDefence := false, woundedSickOrShipwrecked := true, medicalOrReligiousStaff := false, victims := 1
    cruelOrBaseMotive := false, mitigation := false, perpetratorAge := 30 }

/-- Only čl. 177: the enemy who laid down arms is not wounded. -/
def unwounded : Situation := { witness with woundedSickOrShipwrecked := false }

/-- Only čl. 174: the wounded person is no enemy. -/
def woundedCivilian : Situation := { witness with enemy := false }

/-- The conditions cross. Both counterexamples are killings, of one who laid down arms and of a wounded person, so they still cross when each article's
alternatives are compared one by one. One act holds both articles and has no clause on priority between them. -/
theorem unsettled : ¬ Settled killingEnemy warCrimeWounded ∧ ¬ Settled warCrimeWounded killingEnemy :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := unwounded) (by simp [killingEnemy, unwounded, witness]) (by simp [warCrimeWounded, unwounded, witness]))
    (not_moreSpecific_of (t := woundedCivilian) (by simp [warCrimeWounded, woundedCivilian, witness]) (by simp [killingEnemy, woundedCivilian]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem killingEnemy_applies : killingEnemy.applies witness := by
  refine ⟨by simp [killingEnemy, witness], ?_⟩
  intro e he
  have he : e = graverForm := List.mem_singleton.1 he
  subst he
  simp [graverForm, witness]

theorem warCrimeWounded_applies : warCrimeWounded.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [warCrimeWounded, witness])

/-- The soldier who shoots the wounded enemy who laid down arms falls under both articles. Čl. 177 st. 1 lets the court fix four years; čl. 174 forbids
everything under ten. -/
theorem conflict : GenuineConflict killingEnemy warCrimeWounded :=
  ⟨witness, ⟨killingEnemy_applies, warCrimeWounded_applies, .prison 48, by simp [BandOneToTen], by simp [BandTenOrMore, witness]⟩, unsettled⟩

/-- Mitigation does not remove it: four years are also below the five to which čl. 50 st. 1 tač. a lets the minimum of čl. 174 go down. -/
theorem conflict_with_mitigation : GenuineConflictAt killingEnemy warCrimeWounded { witness with mitigation := true } := by
  refine ⟨⟨⟨by simp [killingEnemy, witness], ?_⟩, Norm.applies_of_no_exceptions rfl (by simp [warCrimeWounded, witness]),
    .prison 48, by simp [BandOneToTen], by simp [BandTenOrMore]⟩, unsettled⟩
  intro e he
  have he : e = graverForm := List.mem_singleton.1 he
  subst he
  simp [graverForm, witness]

/-- Čl. 177 st. 1 read as an exception for the wounded. -/
def killingEnemyUnlessWounded : Norm Situation Sentence :=
  { killingEnemy with exceptions := [graverForm, { source := kz "čl. 174", holds := warCrimeWounded.scope }] }

/-- Control: if čl. 174, for its protected persons, displaced čl. 177, nothing would collide. No words of either article say so. -/
theorem no_conflict_if_exception : ¬ GenuineConflict killingEnemyUnlessWounded warCrimeWounded := by
  intro ⟨s, hc, _⟩
  exact hc.1.2 { source := kz "čl. 174", holds := warCrimeWounded.scope } (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) hc.2.1.1

/-- Čl. 174 tač. a with its plural ('lišenja drugih osoba života (ubistva)') read as asking for more than one person killed. -/
def warCrimeWoundedPlural : Norm Situation Sentence :=
  { warCrimeWounded with scope := fun s => warCrimeWounded.scope s ∧ (s.act = .kills → 2 ≤ s.victims) }

/-- Control: on the plural reading no killing collides, since čl. 177 st. 2 then has the same band. Against it: 'koje od ovih djela' makes each act
enough, and the plural names kinds of acts. -/
theorem no_killing_collides_if_plural (s : Situation) (hk : s.act = .kills) : ¬ Collide killingEnemy warCrimeWoundedPlural s := by
  intro hc
  exact hc.1.2 graverForm (List.mem_singleton.2 rfl) ⟨hk, Or.inr (hc.2.1.1.2 hk)⟩

/-- Control: if the one killing were two offences (čl. 53), the court would fix a sentence for each, and both ranges could be kept. The same act, victim
and harm speak for one offence described twice. -/
theorem no_collision_if_two (s : Situation) : ∃ c : Sentence × Sentence, BandOneToTen s c.1 ∧ BandTenOrMore s c.2 :=
  ⟨(.prison 48, .prison 120), by simp [BandOneToTen], by simp [BandTenOrMore]⟩

end BihLaw.Findings.Bih3568CrossCheck
