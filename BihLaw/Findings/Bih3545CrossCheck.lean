import BihLaw.Defeasible

/-!
# BIH-3545, blind cross-check (MH-2549)

Independent second formalization, from the claim and the corpus text only. Čl. 165 st. 2 punishes forced intercourse with a child
over fifteen, čl. 173 st. 1 intercourse of a carer with such a child. The court keeps to the range of the offence (čl. 52 st. 1). The
sentence used lies above a ceiling, so mitigation (čl. 53, 54) does not matter.
-/

namespace BihLaw.Findings.Bih3545CrossCheck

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
  /-- 's njom izjednačena polna radnja' -/
  | equated
  /-- 'neka druga polna radnja' (čl. 171, čl. 173 st. 4) -/
  | other
  deriving DecidableEq

structure Situation where
  act : SexualAct
  /-- completed years of the victim; a 'dijete' has not completed eighteen (čl. 123 st. 1 tač. 7) -/
  age : Nat
  /-- 'prinudi … upotrebom sile ili prijetnje da će neposredno napasti na život ili tijelo tog ili njemu bliskog lica' -/
  forced : Bool
  /-- another ground of čl. 165 st. 2: cruel or degrading manner, several persons, hatred, grievous injury, grave harm to health, pregnancy -/
  otherGround : Bool
  /-- the victim died of the act (čl. 165 st. 3) -/
  death : Bool
  /-- the perpetrator is one of the persons of čl. 173 st. 1 and the child is entrusted to them for learning, upbringing, care -/
  entrusted : Bool
  /-- čl. 173 st. 3: position abused towards a dependent child, or its mental disorder or helpless state exploited -/
  positionAbused : Bool

/-- 'dijete starije od petnaest godina' (čl. 165), 'dijete koje je navršilo petnaest godina' (čl. 173) -/
def Situation.childOverFifteen (s : Situation) : Prop := 15 ≤ s.age ∧ s.age < 18

/-- Čl. 165 st. 1 and 2: 'Ko drugog prinudi na obljubu ili s njom izjednačenu polnu radnju upotrebom sile ili prijetnje …'; 'Ako je
djelo iz stava 1. ovog člana izvršeno prema djetetu starijem od petnaest godina, ili na naročito svirep … način, ili od strane više lica,
ili iz mržnje, ili … , učinilac će se kazniti kaznom zatvora od pet do petnaest godina.' Death goes to st. 3. -/
def rape : Norm Situation Penalty where
  source := kz "čl. 165 st. 2 (st. 1), čl. 52 st. 1"
  scope s := s.act ≠ .other ∧ s.forced = true ∧ (s.childOverFifteen ∨ s.otherGround = true)
  exceptions := [{ source := kz "čl. 165 st. 3", holds := fun s => s.death = true }]
  deontic := .permission fun _ p => Prison 60 180 p

/-- Čl. 173 st. 1: 'Srodnik po krvi …, očuh, maćeha, usvojilac, staralac, nastavnik, … ili drugo lice koje izvrši obljubu ili sa njom
izjednačenu polnu radnju sa djetetom koje je navršilo petnaest godina koje mu je povjereno radi učenja, vaspitanja, čuvanja, staranja ili
njege, kazniće se kaznom zatvora od dvije do osam godina.' It says nothing of force or consent. St. 3 takes the abuse of position. -/
def carer : Norm Situation Penalty where
  source := kz "čl. 173 st. 1, čl. 52 st. 1"
  scope s := s.act ≠ .other ∧ s.childOverFifteen ∧ s.entrusted = true
  exceptions := [{ source := kz "čl. 173 st. 3", holds := fun s => s.positionAbused = true }]
  deontic := .duty fun _ p => Prison 24 96 p

/-- Čl. 173 st. 3, on the ground of st. 1: 'kaznom zatvora od dvije do deset godina'. -/
def carerGraver : Norm Situation Penalty where
  source := kz "čl. 173 st. 3, čl. 52 st. 1"
  scope s := s.act ≠ .other ∧ s.childOverFifteen ∧ s.entrusted = true ∧ s.positionAbused = true
  deontic := .duty fun _ p => Prison 24 120 p

/-- A stepfather forces the sixteen-year-old child in his care to intercourse. -/
def witness : Situation :=
  { act := .intercourse, age := 16, forced := true, otherGround := false, death := false, entrusted := true, positionAbused := false }

/-- Only čl. 165: the perpetrator is a stranger. -/
def stranger : Situation := { witness with entrusted := false }

/-- Only čl. 173: no force and no threat. -/
def noForce : Situation := { witness with forced := false }

theorem unsettled : ¬ Settled rape carer ∧ ¬ Settled carer rape :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stranger)
      (by simp [rape, stranger, witness, Situation.childOverFifteen]) (by simp [carer, stranger, witness]))
    (not_moreSpecific_of (t := noForce)
      (by simp [carer, noForce, witness, Situation.childOverFifteen]) (by simp [rape, noForce, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Forced intercourse with a child over fifteen (čl. 165 st. 2) by the person it is entrusted to (čl. 173 st. 1). Twelve years lie in the
range of čl. 165 st. 2 and above that of čl. 173 st. 1. -/
theorem conflict : GenuineConflict rape carer := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 144, ?_, ?_⟩, unsettled⟩ <;>
    simp [rape, carer, witness, Situation.childOverFifteen, Prison]

/-- The same if the court finds the position abused: twelve years are also above the ten of čl. 173 st. 3. -/
theorem conflict_st3 : GenuineConflict rape carerGraver := by
  refine ⟨{ witness with positionAbused := true }, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 144, ?_, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := stranger)
        (by simp [rape, stranger, witness, Situation.childOverFifteen]) (by simp [carerGraver, stranger, witness]))
      (not_moreSpecific_of (t := { noForce with positionAbused := true })
        (by simp [carerGraver, noForce, witness, Situation.childOverFifteen]) (by simp [rape, noForce, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩ <;>
    simp [rape, carerGraver, witness, Situation.childOverFifteen, Prison]

/-- Control, the other reading of the silence of čl. 173: a forced act belongs to čl. 165 alone. Then nothing collides. No clause says so. -/
def carerWithoutForce : Norm Situation Penalty :=
  { carer with exceptions := { source := kz "čl. 165 st. 2", holds := fun s => s.forced = true } :: carer.exceptions }

theorem no_conflict_if_force_excluded : ¬ GenuineConflict rape carerWithoutForce := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact hb.2 _ (List.mem_cons_self _ _) ha.1.2.1

/-- Control: were the act two offences (čl. 56 st. 1), a sentence in each range would honour both. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 60 180 a ∧ Prison 24 96 b :=
  ⟨.prison 144, .prison 60, by simp [Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3545CrossCheck
