import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2227: grievous bodily injury of a child by an ill-treating parent: three months to five years (čl. 219 st. 3) vs one to eight or two to ten years (čl. 172 st. 4)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1615.

The law: 'Roditelj, usvojitelj, staratelj ili druga osoba koja grubo zanemaruje svoje funkcije zbrinjavanja ili odgoja djeteta …' (čl. 219 st. 1); '… roditelj, usvojitelj, staratelj
ili druga osoba koja zlostavi dijete …' (st. 2). 'Ako je krivičnim djelom iz st. (1) i (2) ovog člana dijete teško tjelesno ozlijeđeno ili mu je teško narušeno zdravlje …
učinitelj će se kazniti kaznom zatvora od tri mjeseca do pet godina.' (st. 3).
'Ako je krivično djelo iz st. (1) do (3) ovog člana učinjeno prema djetetu ili trudnoj ženi ili članu porodice ili bliskoj osobi ili prema osobi posebno ranjivoj zbog
teže tjelesne ili duševne smetnje ili iz mržnje, kaznit će se za krivično djelo iz stava (1) ovog člana kaznom zatvora od jedne do osam godina, za krivično djelo iz stava
(2) ovog člana kaznom zatvora od dvije do deset godina …' (čl. 172 st. 4).

Modelling choices.
* Common question (which article is special): decided in `Bih2224`; none is.
* Injuries not intended. Čl. 35 st. 2 punishes negligence only where the law expressly says so. Čl. 219 st. 3 speaks of an injury the offence brings about
  ('Ako je krivičnim djelom … teško tjelesno ozlijeđen…'). Čl. 288 st. 2 and 289 st. 2 use the same formula and add 'neka osoba s umišljajem teško
  tjelesno ozlijeđena': where intent as to the injury is needed, the act says it. So the plain formula also covers an injury the offender did not
  intend; the violence or ill-treatment itself must be intended. Čl. 172 st. 4 refers to st. 1 to 3, the intended forms (negligence: st. 5).
  If intent were needed, čl. 219 would be narrower and prevail: `settled_if_intent_required`.
* Is every intended grievous injury of a child ill-treatment or neglect? Read as no: čl. 172 st. 6 lists attack and ill-treatment ('napadom, zlostavljanjem') apart, and
  čl. 277 st. 2 and 358 st. 2 list ill-treatment and bodily injury apart. If yes, čl. 172 st. 4 would be narrower and prevail:
  `settled_if_injury_is_always_ill_treatment`. With both other readings the conditions are equal and the conflict stands: `conflict_if_both`.
* The crossing cases concern a child, so the conditions cross also when only the alternative 'child' of čl. 172 st. 4 is compared: `conflict_child_alternative`.
  The other results of čl. 219 st. 3 (begging, prostitution, delinquency) are left out of the situation.
* Conduct: the prison sentence for the act, in months. A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to
  stay within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
  As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
* One offence described twice, or two (čl. 54)? The act has no test. Read as one: the same person, the same act, the same victim, and both ranges already weigh
  the grievous injury and that the victim is a child, which two offences would count twice.
  Were they two, each range would bound its own sentence and nothing would collide: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to it.
* Left out of the situation: death and an act in a provoked rage (čl. 172 st. 3, 6).
-/

namespace BihLaw.Findings.Bih2227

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
  /-- The victim is under 18 (čl. 2 st. 12). -/
  child : Bool
  /-- Another ground of čl. 172 st. 4: a family member, a close person, a pregnant woman, an especially vulnerable person, or hatred. -/
  otherGround : Bool
  /-- The offender ill-treats the victim ('zlostavi', čl. 219 st. 2). -/
  illTreats : Bool
  /-- The offender grossly neglects their duties of care or upbringing (čl. 219 st. 1). -/
  neglects : Bool
  injury : Injury
  /-- The offender intended the injury (čl. 37). -/
  injuryIntended : Bool

/-- čl. 172 st. 4, quoted above. Conditions encoded: a grievous injury, intended, of a victim on the list. The court may impose any sentence of the range. -/
def grievousInjury : Norm Case Months :=
  { source := kzSource "čl. 172 st. 4"
    scope := fun s => s.injury.serious ∧ s.injuryIntended = true ∧ (s.child = true ∨ s.otherGround = true)
    deontic := .permission fun s m => range172 s.injury m }

/-- čl. 219 st. 3 with st. 1 and 2, quoted above. Conditions encoded: anyone who ill-treats or grossly neglects a child and thereby grievously injures it. The court
must stay within three months to five years. -/
def illTreatment : Norm Case Months :=
  { source := kzSource "čl. 219 st. 2, st. 3"
    scope := fun s => s.child = true ∧ (s.illTreats = true ∨ s.neglects = true) ∧ s.injury.serious
    deontic := .duty fun _ m => 3 ≤ m ∧ m ≤ 60 }

/-- Witness: a father who torments his son breaks the boy's arm on purpose. -/
def witness : Case :=
  { child := true, otherGround := true, illTreats := true, neglects := false, injury := .grievous, injuryIntended := true }

/-- The same with an injury that endangers the child's life. -/
def graverWitness : Case := { witness with injury := .graver }

/-- He shakes the boy, who falls and breaks his arm, which the father did not intend: čl. 219 st. 3 only. -/
def unintended : Case := { witness with injuryIntended := false }

/-- A youth stabs another of 17 in a single attack: čl. 172 st. 4 only. -/
def singleAttack : Case := { witness with otherGround := false, illTreats := false }

theorem unsettled : ¬ Settled grievousInjury illTreatment ∧ ¬ Settled illTreatment grievousInjury :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := singleAttack) ⟨Or.inl rfl, rfl, Or.inl rfl⟩
      (fun h => h.2.1.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
    (not_moreSpecific_of (t := unintended) ⟨rfl, Or.inl rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a father who torments his son breaks the boy's arm on purpose. That is a grievous injury of a child (čl. 172 st. 4), for which the court may impose
seven years, and ill-treatment of a child by which it was grievously injured (čl. 219 st. 3), for which it may not go above five. -/
theorem conflict : GenuineConflict grievousInjury illTreatment :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, Or.inl rfl⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-- The same for the graver injury of čl. 172 st. 2 (two to ten years). -/
theorem conflict_graver : GenuineConflictAt grievousInjury illTreatment graverWitness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, Or.inr rfl⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-! ## The other readings -/

/-- čl. 172 st. 4, only its alternative 'child'. -/
def injuryOfChild : Norm Case Months :=
  { grievousInjury with scope := fun s => s.injury.serious ∧ s.injuryIntended = true ∧ s.child = true }

/-- Compared only with the alternative 'child' the conditions still cross. -/
theorem conflict_child_alternative : GenuineConflict injuryOfChild illTreatment :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, Or.inl rfl⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := singleAttack) ⟨Or.inl rfl, rfl, rfl⟩
        (fun h => h.2.1.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (not_moreSpecific_of (t := unintended) ⟨rfl, Or.inl rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 219 st. 3 if the injury had to be intended. -/
def illTreatmentIntended : Norm Case Months :=
  { illTreatment with
    scope := fun s => s.child = true ∧ (s.illTreats = true ∨ s.neglects = true) ∧ s.injury.serious ∧ s.injuryIntended = true }

/-- Not taken: with intent required, čl. 219 st. 3 would be the narrower rule and prevail. -/
theorem settled_if_intent_required : Settled illTreatmentIntended injuryOfChild :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.1, h.2.2.2, h.1⟩, singleAttack, ⟨Or.inl rfl, rfl, rfl⟩,
      fun h => h.2.1.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 219 st. 3 if every intended grievous injury of a child were ill-treatment. -/
def illTreatmentOrIntendedInjury : Norm Case Months :=
  { illTreatment with
    scope := fun s => s.child = true ∧ (s.illTreats = true ∨ s.neglects = true ∨ s.injuryIntended = true) ∧ s.injury.serious }

/-- Not taken: if every intended grievous injury of a child were ill-treatment, čl. 172 st. 4 would be the narrower rule and prevail. -/
theorem settled_if_injury_is_always_ill_treatment : Settled injuryOfChild illTreatmentOrIntendedInjury :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2, Or.inr (Or.inr h.2.1), h.1⟩, unintended, ⟨rfl, Or.inl rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 219 st. 3 on both of these readings at once. -/
def intendedInjuryAsIllTreatment : Norm Case Months :=
  { illTreatment with scope := fun s => s.child = true ∧ s.injuryIntended = true ∧ s.injury.serious }

/-- On both together the conditions are the same, and the conflict stands. -/
theorem conflict_if_both : GenuineConflict injuryOfChild intendedInjuryAsIllTreatment :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨h.2.2, h.2.1, h.1⟩, fun h => ⟨h.2.2, h.2.1, h.1⟩⟩)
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

/-- `illTreatment`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := illTreatment.source
    scope := illTreatment.scope
    deontic := .duty fun _ f => f.first = false → 3 ≤ f.months ∧ f.months ≤ 60 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2227
