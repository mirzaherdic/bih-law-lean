import BihLaw.Defeasible

/-!
# BIH-2223, blind cross-check (MH-1957)

Independent second formalization, from the claim and the corpus text only. Čl. 222a st. 2 punishes incest with a child; čl. 210c st. 2
punishes intercourse with a child under 15 by a blood relative, and čl. 203 st. 4 intercourse without consent with a family member or
a child older than 15. Čl. 49 st. 1 binds the court to the band. The witness sentence breaks a ceiling, so mitigation (čl. 50, 51)
plays no part. The offender is an adult and acts with intent.
-/

namespace BihLaw.Findings.Bih2223CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- Consent in the sense of čl. 203 st. 7: 'svojom voljom odlučila stupiti u spolni odnošaj … i bila je sposobna donijeti i
izraziti takvu odluku'; it is absent 'osobito' where a position towards a dependent person is abused or a state is used in which the
person could not express refusal. -/
inductive Consent where
  | given
  /-- absent, and the offender knows it or accepts it -/
  | absent
  /-- absent, but the offender is 'u otklonjivoj zabludi u pogledu postojanja pristanka' (čl. 203 st. 2) -/
  | absentByMistake
  deriving DecidableEq

/-- What the offender is to the victim. -/
inductive Relation where
  /-- 'krvni srodnik u pravoj liniji' -/
  | directLine
  /-- 'brat ili sestra' -/
  | sibling
  /-- another blood relative 'u pobočnoj liniji zaključno s četvrtim stepenom' -/
  | collateral
  /-- step-parent, adopter, guardian, teacher, doctor, cleric or another person the child is entrusted to -/
  | carer
  /-- another 'član porodice' or 'bliska osoba' (čl. 2 st. 15, 16) -/
  | otherClose
  | stranger
  deriving DecidableEq

/-- One adult's sexual intercourse, or 's njim izjednačena spolna radnja', with one other person. The variants with a third person or
on the victim's own body, which čl. 222a lacks, are left out. -/
structure Situation where
  /-- the victim's completed years -/
  age : Nat
  relation : Relation
  consent : Consent
  /-- force, or a threat to attack life or body (čl. 203 st. 3) -/
  forced : Bool
  /-- a circumstance of čl. 210c st. 3 and 4 other than such force: another threat, use of helplessness, cruelty, several persons,
  severe injury or damage to health, pregnancy -/
  graverChildForm : Bool
  /-- a circumstance of čl. 203 st. 4 other than the victim's age or relation -/
  otherAggravation : Bool
  death : Bool
  /-- avoidable mistake about the child's age (čl. 210c st. 8) -/
  mistakenAboutAge : Bool

/-- Čl. 222a st. 2: 'kaznom zatvora od jedne do deset godina', in months. -/
def IncestBand (months : Nat) : Prop := 12 ≤ months ∧ months ≤ 120

/-- Čl. 210c st. 2 and čl. 203 st. 4 alike: 'kaznom zatvora od tri do 12 godina'. -/
def GraveBand (months : Nat) : Prop := 36 ≤ months ∧ months ≤ 144

/-- Čl. 222a st. 2: 'djelo iz stava (1)' (intercourse 's krvnim srodnikom u pravoj liniji ili s bratom ili sestrom') 's djetetom'.
A child is under 18 (čl. 2 st. 12). Nothing is said of consent. -/
def incest : Norm Situation Nat where
  source := kz "čl. 222a st. 2, st. 1, čl. 2 st. 12, čl. 49 st. 1"
  scope s := (s.relation = .directLine ∨ s.relation = .sibling) ∧ s.age < 18
  deontic := .duty fun _ m => IncestBand m

/-- Čl. 210c st. 2: 'djelo iz stava (1)' (intercourse 's djetetom mlađim od 15 godina') by a 'srodnik po krvi u pravoj liniji do bilo
kojeg stepena, u pobočnoj liniji zaključno s četvrtim stepenom', a step-parent, a guardian or another person of trust. St. 4 (force
and the other graver forms), st. 5 (death) and st. 8 (mistake about the age) have their own bands. -/
def childAbuse : Norm Situation Nat where
  source := kz "čl. 210c st. 2, st. 1, čl. 49 st. 1"
  scope s := s.age < 15 ∧
    (s.relation = .directLine ∨ s.relation = .sibling ∨ s.relation = .collateral ∨ s.relation = .carer)
  exceptions :=
    [{ source := kz "čl. 210c st. 4", holds := fun s => s.forced = true ∨ s.graverChildForm = true },
     { source := kz "čl. 210c st. 5", holds := fun s => s.death = true },
     { source := kz "čl. 210c st. 8", holds := fun s => s.mistakenAboutAge = true }]
  deontic := .permission fun _ m => GraveBand m

/-- 'Član porodice ili bliska osoba': relatives in the direct line and to the fourth degree always are (čl. 2 st. 15). A `carer` may
be none (a teacher), so that case is not counted. -/
def FamilyOrClose (s : Situation) : Prop :=
  s.relation = .directLine ∨ s.relation = .sibling ∨ s.relation = .collateral ∨ s.relation = .otherClose

/-- Čl. 203 st. 4: 'krivično djelo iz stava (1)' ('bez njezina pristanka') 'prema članu porodice ili bliskoj osobi … ili prema
djetetu starijem od 15 godina' or in another listed circumstance. St. 2 (mistake about consent), st. 5 (force) and st. 6 (death)
have their own bands. -/
def rape : Norm Situation Nat where
  source := kz "čl. 203 st. 4, st. 1, st. 7, čl. 2 st. 15, čl. 49 st. 1"
  scope s := s.consent ≠ .given ∧ (FamilyOrClose s ∨ (15 ≤ s.age ∧ s.age < 18) ∨ s.otherAggravation = true)
  exceptions :=
    [{ source := kz "čl. 203 st. 2", holds := fun s => s.consent = .absentByMistake },
     { source := kz "čl. 203 st. 5", holds := fun s => s.forced = true },
     { source := kz "čl. 203 st. 6", holds := fun s => s.death = true }]
  deontic := .permission fun _ m => GraveBand m

/-- A parent has intercourse with their child of 13, who does not resist; none of the graver forms of čl. 210c st. 3. -/
def child13 : Situation :=
  { age := 13, relation := .directLine, consent := .given, forced := false, graverChildForm := false
    otherAggravation := false, death := false, mistakenAboutAge := false }

/-- A parent has intercourse with their child of 16, who has said no; no force and no threat to life or body. -/
def child16 : Situation := { child13 with age := 16, consent := .absent }

/-- Under čl. 222a st. 2 only: the child is 16 and decided freely. -/
def consenting16 : Situation := { child13 with age := 16 }

/-- Under čl. 210c st. 2 only: the offender is a step-parent. -/
def stepParent : Situation := { child13 with relation := .carer }

/-- Under čl. 203 st. 4 only: the victim is another member of the family. -/
def spouse : Situation := { child16 with age := 30, relation := .otherClose }

theorem unsettled_child : ¬ Settled childAbuse incest ∧ ¬ Settled incest childAbuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stepParent) (by simp [childAbuse, stepParent, child13]) (by simp [incest, stepParent]))
    (not_moreSpecific_of (t := consenting16) (by simp [incest, consenting16, child13]) (by simp [childAbuse, consenting16]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_rape : ¬ Settled rape incest ∧ ¬ Settled incest rape :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := spouse) (by simp [rape, FamilyOrClose, spouse, child16]) (by simp [incest, spouse]))
    (not_moreSpecific_of (t := consenting16) (by simp [incest, consenting16, child13])
      (by simp [rape, consenting16, child13]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A parent has intercourse with their child of 13. The victim is a child and a blood relative in the direct line (čl. 222a st. 2);
it is under 15 and the offender is such a relative (čl. 210c st. 2). A sentence of 11 years lies in the band of čl. 210c st. 2 and
above the ceiling of čl. 222a st. 2. Both articles name the kinship and the childhood of the victim, so neither takes in a fact
the other leaves out except the lower age. -/
theorem conflict : GenuineConflict childAbuse incest :=
  ⟨child13, ⟨⟨by simp [childAbuse, child13], by simp [childAbuse, child13]⟩,
    ⟨by simp [incest, child13], by simp [incest]⟩, 132, by simp [GraveBand], by simp [IncestBand]⟩, unsettled_child⟩

/-- A parent has intercourse with their child of 16, who has said no: čl. 203 st. 4 allows 11 years, čl. 222a st. 2 does not. -/
theorem conflict_without_consent : GenuineConflict rape incest :=
  ⟨child16, ⟨⟨by simp [rape, FamilyOrClose, child16, child13], by simp [rape, child16, child13]⟩,
    ⟨by simp [incest, child16, child13], by simp [incest]⟩, 132, by simp [GraveBand], by simp [IncestBand]⟩, unsettled_rape⟩

/-- Control: were the one act two offences (čl. 54 st. 1; čl. 222a stands in the chapter on marriage, family and youth), each would
have its own sentence and both bands could be kept. -/
theorem no_collision_if_two : ∃ a b : Nat, GraveBand a ∧ IncestBand b :=
  ⟨132, 60, by simp [GraveBand], by simp [IncestBand]⟩

end BihLaw.Findings.Bih2223CrossCheck
