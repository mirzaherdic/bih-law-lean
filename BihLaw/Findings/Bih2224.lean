import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2224: grievous bodily injury of a family member: one to five years as domestic violence (čl. 222 st. 3) vs one to eight or two to ten years (čl. 172 st. 4)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1615.

The law: 'Ko fizičkim, seksualnim, psihičkim ili ekonomskim nasiljem ugrožava mir, tjelesnu, seksualnu, psihičku ili ekonomsku cjelovitost člana svoje porodice ili domaćinstva ili
bliske osobe …' (čl. 222 st. 1).
'Ako je krivičnim djelom iz st. (1) i (2) ovog člana, član porodice ili domaćinstva ili bliska osoba teško tjelesno ozlijeđena ili joj je
zdravlje teško narušeno ili ako je krivično djelo iz st. (1) i (2) ovog člana učinjeno prema djetetu, učinitelj će se kazniti kaznom zatvora od jedne do pet godina.' (čl. 222 st. 3).
'Ako je krivično djelo iz st. (1) do (3) ovog člana učinjeno prema djetetu ili trudnoj ženi ili članu porodice ili bliskoj osobi ili prema osobi posebno ranjivoj zbog
teže tjelesne ili duševne smetnje ili iz mržnje, kaznit će se za krivično djelo iz stava (1) ovog člana kaznom zatvora od jedne do osam godina, za krivično djelo iz stava
(2) ovog člana kaznom zatvora od dvije do deset godina …' (čl. 172 st. 4).

Modelling choices.
* This module decides the common question of BIH-2224 to 2227: which of čl. 222, 172 and 173, and 219 is special. None: their conditions cross.
* Victims are the same in both articles: čl. 2 st. 15 counts persons of one household among the 'članovi porodice' 'bez obzira na srodstvo', and
  st. 16 the partners among 'bliske osobe'. The words 'ili domaćinstva' in čl. 222 add no one.
* Injuries not intended. Čl. 35 st. 2 punishes negligence only where the law expressly says so. Čl. 222 st. 3 speaks of an injury the offence brings about
  ('Ako je krivičnim djelom … teško tjelesno ozlijeđen…'). Čl. 288 st. 2 and 289 st. 2 use the same formula and add 'neka osoba s umišljajem teško
  tjelesno ozlijeđena': where intent as to the injury is needed, the act says it. So the plain formula also covers an injury the offender did not
  intend; the violence or ill-treatment itself must be intended. Čl. 172 st. 4 refers to st. 1 to 3, the intended forms (negligence: st. 5).
  If intent were needed, čl. 222 would be narrower and prevail: `settled_if_intent_required`.
* Is every intended grievous injury 'nasilje'? Read as no: čl. 172 takes the injury however it is caused, also by omission (čl. 22 st. 2) or deceit,
  čl. 222 asks for physical, sexual, psychological or economic violence. If yes, čl. 172 st. 4 would be narrower and prevail:
  `settled_if_injury_is_always_violence`. With both other readings the conditions are equal and the conflict stands: `conflict_if_both`.
* Both articles list alternatives (which victim; injury or a child victim). The crossing cases concern an adult family member, so the conditions cross
  also when only 'family member' and 'grievous injury' are compared: `conflict_by_alternative`.
* Conduct: the prison sentence for the act, in months. A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to
  stay within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
  As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
* One offence described twice, or two (čl. 54)? The act has no test. Read as one: the same person, the same act, the same victim, and both ranges already weigh
  the grievous injury and the family tie, which two offences would count twice.
  Were they two, each range would bound its own sentence and nothing would collide: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to it.
* Added after the cross-check (MH-1955): for the offender's own child čl. 222 st. 3 applies already because the victim is a child, so the conflict there
  (`conflict_own_child`, the theorem the finding names) needs neither reading of intent. For an adult victim it rests on them.
* Left out of the situation: death (three to 15 years in both articles) and an act in a provoked rage (čl. 172 st. 6, BIH-2232).
-/

namespace BihLaw.Findings.Bih2224

/-- Conduct: the prison sentence determined for the act, in months. -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }
/-- The bodily injury (or harm to health) that came of the act. -/
inductive Injury where
  | none
  | light
  /-- 'teško tjelesno ozlijedi ili mu zdravlje teško naruši' (čl. 172 st. 1). -/
  | grievous
  /-- The graver kind: danger to life, loss of an organ, lasting harm, disfigurement (čl. 172 st. 2). -/
  | graver
  deriving DecidableEq, Repr

/-- Grievous in either degree. -/
def Injury.serious (i : Injury) : Prop := i = .grievous ∨ i = .graver

/-- The two ranges of čl. 172 st. 4: one to eight years for st. 1, two to ten for st. 2. -/
def range172 : Injury → Months → Prop
  | .grievous, m => 12 ≤ m ∧ m ≤ 96
  | .graver, m => 24 ≤ m ∧ m ≤ 120
  | _, _ => False

/-- An act against one person. -/
structure Case where
  /-- The victim is a family member (persons of one household included) or a close person (čl. 2 st. 15, 16). -/
  family : Bool
  /-- The victim is under 18 (čl. 2 st. 12). -/
  child : Bool
  /-- The victim is a pregnant woman or especially vulnerable, or the act is done out of hatred (čl. 172 st. 4). -/
  otherGround : Bool
  /-- The act is physical, sexual, psychological or economic violence that endangers the victim's peace or integrity (čl. 222 st. 1). -/
  violence : Bool
  injury : Injury
  /-- The offender intended the injury (čl. 37). -/
  injuryIntended : Bool

/-- čl. 172 st. 4, quoted above. Conditions encoded: a grievous injury, intended, of a victim on the list. The court may impose any sentence of the range. -/
def grievousInjury : Norm Case Months :=
  { source := kzSource "čl. 172 st. 4"
    scope := fun s => s.injury.serious ∧ s.injuryIntended = true ∧ (s.family = true ∨ s.child = true ∨ s.otherGround = true)
    deontic := .permission fun s m => range172 s.injury m }

/-- čl. 222 st. 3, quoted above. Conditions encoded: violence against a family member or close person that grievously injures them, or whose victim is a child.
The court must stay within one to five years. -/
def domesticViolence : Norm Case Months :=
  { source := kzSource "čl. 222 st. 3"
    scope := fun s => s.violence = true ∧ s.family = true ∧ (s.injury.serious ∨ s.child = true)
    deontic := .duty fun _ m => 12 ≤ m ∧ m ≤ 60 }

/-- Witness: a man beats his wife and means to break her arm, and does. -/
def witness : Case :=
  { family := true, child := false, otherGround := false, violence := true, injury := .grievous, injuryIntended := true }

/-- The same with an injury that endangers her life. -/
def graverWitness : Case := { witness with injury := .graver }

/-- He pushes his wife; she falls and breaks her hip, which he did not intend: čl. 222 st. 3, not čl. 172 st. 4. -/
def unintended : Case := { witness with injuryIntended := false }

/-- He conceals from his wife an illness he means to let ruin her health: grievous harm without violence, čl. 172 st. 4 only. -/
def withoutViolence : Case := { witness with violence := false }

theorem unsettled : ¬ Settled grievousInjury domesticViolence ∧ ¬ Settled domesticViolence grievousInjury :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := withoutViolence) ⟨Or.inl rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := unintended) ⟨rfl, rfl, Or.inl (Or.inl rfl)⟩ (fun h => Bool.noConfusion h.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a man beats his wife and breaks her arm on purpose. That is a grievous injury of a family member (čl. 172 st. 4), for which the court
may impose seven years, and violence in the family by which she was grievously injured (čl. 222 st. 3), for which it may not go above five. -/
theorem conflict : GenuineConflict grievousInjury domesticViolence :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (Or.inl rfl)⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-- The same for the graver injury of čl. 172 st. 2 (two to ten years). -/
theorem conflict_graver : GenuineConflictAt grievousInjury domesticViolence graverWitness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (Or.inr rfl)⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-- Added in MH-1955. Witness: a father beats his son of ten and means to break his arm, and does. -/
def childWitness : Case := { witness with child := true }

/-- He threatens the boy and does not touch him: čl. 222 st. 3 (violence against a child), not čl. 172. -/
def childThreatened : Case := { childWitness with injury := .none, injuryIntended := false }

/-- čl. 222 st. 3, only its alternative of a child victim. -/
def violenceAgainstChild : Norm Case Months :=
  { domesticViolence with scope := fun s => s.violence = true ∧ s.family = true ∧ s.child = true }

/-- The witness in words: a father breaks the arm of his son of ten on purpose. The court may impose seven years for the grievous injury of a child (čl. 172
st. 4) and may not go above five for violence against a child of the family (čl. 222 st. 3), whether or not that paragraph also reaches intended
injuries by its first alternative. -/
theorem conflict_own_child : GenuineConflict grievousInjury violenceAgainstChild :=
  ⟨childWitness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := withoutViolence) ⟨Or.inl rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := childThreatened) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other readings -/

/-- čl. 172 st. 4, only its alternative 'family member or close person'. -/
def injuryOfFamily : Norm Case Months :=
  { grievousInjury with scope := fun s => s.injury.serious ∧ s.injuryIntended = true ∧ s.family = true }

/-- čl. 222 st. 3, only its alternative of a grievous injury. -/
def violenceWithInjury : Norm Case Months :=
  { domesticViolence with scope := fun s => s.violence = true ∧ s.family = true ∧ s.injury.serious }

/-- Compared alternative by alternative the conditions still cross. -/
theorem conflict_by_alternative : GenuineConflict injuryOfFamily violenceWithInjury :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := withoutViolence) ⟨Or.inl rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := unintended) ⟨rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 222 st. 3 (grievous injury) if the injury had to be intended. -/
def violenceWithIntendedInjury : Norm Case Months :=
  { domesticViolence with scope := fun s => s.violence = true ∧ s.family = true ∧ s.injury.serious ∧ s.injuryIntended = true }

/-- Not taken: with intent required, čl. 222 st. 3 would be the narrower rule and prevail. -/
theorem settled_if_intent_required : Settled violenceWithIntendedInjury injuryOfFamily :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.1, h.2.2.2, h.2.1⟩, withoutViolence, ⟨Or.inl rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 222 st. 3 (grievous injury) if every intended grievous injury were violence. -/
def violenceOrIntendedInjury : Norm Case Months :=
  { domesticViolence with
    scope := fun s => (s.violence = true ∨ s.injuryIntended = true) ∧ s.family = true ∧ s.injury.serious }

/-- Not taken: if every intended grievous injury were violence, čl. 172 st. 4 would be the narrower rule and prevail. -/
theorem settled_if_injury_is_always_violence : Settled injuryOfFamily violenceOrIntendedInjury :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inr h.2.1, h.2.2, h.1⟩, unintended, ⟨Or.inl rfl, rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 222 st. 3 on both of these readings at once. -/
def intendedInjuryAsViolence : Norm Case Months :=
  { domesticViolence with scope := fun s => s.injuryIntended = true ∧ s.family = true ∧ s.injury.serious }

/-- On both together the conditions are the same, and the conflict stands. -/
theorem conflict_if_both : GenuineConflict injuryOfFamily intendedInjuryAsViolence :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨h.2.1, h.2.2, h.1⟩, fun h => ⟨h.2.2, h.1, h.2.1⟩⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  months : Months

/-- `grievousInjury`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := grievousInjury.source
    scope := grievousInjury.scope
    deontic := .permission fun s f => f.first = true ∧ range172 s.injury f.months }

/-- `domesticViolence`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := domesticViolence.source
    scope := domesticViolence.scope
    deontic := .duty fun _ f => f.first = false → 12 ≤ f.months ∧ f.months ≤ 60 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2224
