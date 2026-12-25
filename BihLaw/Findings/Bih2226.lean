import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2226: ill-treatment of a child by a parent: three months to three years, or to five with grievous injury (čl. 219 st. 2, 3) vs one to five years as domestic violence against a child (čl. 222 st. 3)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1615.

The law: 'Kaznom iz stava (1) ovog člana kaznit će se roditelj, usvojitelj, staratelj ili druga osoba koja zlostavi dijete …' (čl. 219 st. 2); st. 1: '… kaznom zatvora od tri
mjeseca do tri godine'. 'Ako je krivičnim djelom iz st. (1) i (2) ovog člana dijete teško tjelesno ozlijeđeno ili mu je teško narušeno zdravlje … učinitelj će se kazniti
kaznom zatvora od tri mjeseca do pet godina.' (čl. 219 st. 3). 'Ko fizičkim, seksualnim, psihičkim ili ekonomskim nasiljem ugrožava mir, tjelesnu, seksualnu, psihičku ili ekonomsku cjelovitost člana svoje porodice ili domaćinstva ili
bliske osobe …' (čl. 222 st. 1).
'Ako je krivičnim djelom iz st. (1) i (2) ovog člana, član porodice ili domaćinstva ili bliska osoba teško tjelesno ozlijeđena ili joj je
zdravlje teško narušeno ili ako je krivično djelo iz st. (1) i (2) ovog člana učinjeno prema djetetu, učinitelj će se kazniti kaznom zatvora od jedne do pet godina.' (čl. 222 st. 3).

Modelling choices.
* Common question (which article is special): decided in `Bih2224`; none is.
* Who: čl. 219 names 'roditelj, usvojitelj, staratelj ili druga osoba', so anyone, a teacher too; čl. 222 only the child's family and close persons.
* What: 'zlostavi' and 'nasilje' are two words for the act: čl. 362 st. 1 lists 'zlostavljanjem drugog, nasiljem prema drugom' side by side, and čl. 222 st. 1 with
  čl. 2 st. 40 also takes economic violence and threats. So čl. 222 st. 3 has cases without ill-treatment. If it had none, it would be narrower
  (family only) and prevail: `settled_if_violence_is_ill_treatment`. If čl. 219 were a rule for the family only, and all ill-treatment were violence, čl. 219
  would prevail: `settled_if_family_only`; its words 'ili druga osoba' exclude that.
* The other acts of čl. 219 (neglect, forced work, begging) are left out of the situation.
* Conduct: the prison sentence for the act, in months. A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to
  stay within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
  As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling. With a grievous injury the ceilings agree
  and only the floors differ: `conflict_grievous` uses six months and supposes a case without a ground for mitigation.
* One offence described twice, or two (čl. 54)? The act has no test. Read as one: the same person, the same act, the same victim, and the same good:
  both articles stand in the chapter on marriage, family and youth, and both set the sentence for hurting a child.
  Were they two, each range would bound its own sentence and nothing would collide: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih2226

/-- Conduct: the prison sentence determined for the act, in months. -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }
/-- An act against one person. -/
structure Case where
  /-- The victim is under 18 (čl. 2 st. 12). -/
  child : Bool
  /-- The victim is a family member (persons of one household included) or a close person of the offender (čl. 2 st. 15, 16). -/
  family : Bool
  /-- The offender ill-treats the victim ('zlostavi', čl. 219 st. 2). -/
  illTreats : Bool
  /-- The act is physical, sexual, psychological or economic violence that endangers the victim's peace or integrity (čl. 222 st. 1). -/
  violence : Bool
  /-- The victim is grievously injured by it, or their health grievously harmed (čl. 219 st. 3, čl. 222 st. 3). -/
  grievous : Bool

/-- The range of čl. 219: st. 2 with st. 1, or st. 3 where the child is grievously injured. -/
def range219 (s : Case) (m : Months) : Prop := 3 ≤ m ∧ m ≤ if s.grievous then 60 else 36

/-- čl. 222 st. 3, quoted above. Conditions encoded: violence against a family member or close person that grievously injures them, or whose victim is a child.
The court may impose any sentence of the range. -/
def domesticViolence : Norm Case Months :=
  { source := kzSource "čl. 222 st. 1, st. 3"
    scope := fun s => s.violence = true ∧ s.family = true ∧ (s.grievous = true ∨ s.child = true)
    deontic := .permission fun _ m => 12 ≤ m ∧ m ≤ 60 }

/-- čl. 219 st. 2 and 3, quoted above. Conditions encoded: anyone who ill-treats a child. The court must stay within the range. -/
def illTreatment : Norm Case Months :=
  { source := kzSource "čl. 219 st. 1, st. 2, st. 3"
    scope := fun s => s.child = true ∧ s.illTreats = true
    deontic := .duty range219 }

/-- Witness: a mother beats and humiliates her daughter of eight. -/
def witness : Case := { child := true, family := true, illTreats := true, violence := true, grievous := false }

/-- A teacher ill-treats a pupil: čl. 219 only. -/
def teacher : Case := { witness with family := false }

/-- A father keeps from his son of 17 the wages the boy has earned: economic violence that is no ill-treatment, čl. 222 only. -/
def economic : Case := { witness with illTreats := false }

theorem unsettled : ¬ Settled domesticViolence illTreatment ∧ ¬ Settled illTreatment domesticViolence :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := economic) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (t := teacher) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a mother beats and humiliates her daughter of eight. That is violence in the family against a child (čl. 222 st. 3), for which the court may impose
four years, and ill-treatment of a child by a parent (čl. 219 st. 2), for which it may not go above three. -/
theorem conflict : GenuineConflict domesticViolence illTreatment :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-- The same act with a grievous injury. -/
def grievousWitness : Case := { witness with grievous := true }

/-- čl. 219 st. 3 as the permission. -/
def illTreatmentAllows : Norm Case Months := { illTreatment with deontic := .permission range219 }

/-- čl. 222 st. 3 as the duty. -/
def domesticViolenceBinds : Norm Case Months := { domesticViolence with deontic := .duty fun _ m => 12 ≤ m ∧ m ≤ 60 }

/-- With a grievous injury čl. 219 st. 3 allows six months, čl. 222 st. 3 no less than one year (no ground for mitigation supposed). -/
theorem conflict_grievous : GenuineConflictAt illTreatmentAllows domesticViolenceBinds grievousWitness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
      6, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := teacher) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := economic) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other readings -/

/-- čl. 222 st. 3, only its alternative of a child victim. -/
def violenceAgainstChild : Norm Case Months :=
  { domesticViolence with scope := fun s => s.violence = true ∧ s.family = true ∧ s.child = true }

/-- Compared only with the alternative of a child victim the conditions still cross. -/
theorem conflict_child_alternative : GenuineConflict violenceAgainstChild illTreatment :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := economic) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := teacher) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 219 if all violence against a child were ill-treatment. -/
def illTreatmentOrViolence : Norm Case Months :=
  { illTreatment with scope := fun s => s.child = true ∧ (s.illTreats = true ∨ s.violence = true) }

/-- Not taken: then čl. 222 st. 3 (family only) would be the narrower rule and prevail. -/
theorem settled_if_violence_is_ill_treatment : Settled violenceAgainstChild illTreatmentOrViolence :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2, Or.inr h.1⟩, teacher, ⟨rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 219 if it bound only the child's family and all its ill-treatment were violence. -/
def illTreatmentInFamily : Norm Case Months :=
  { illTreatment with scope := fun s => s.child = true ∧ s.illTreats = true ∧ s.family = true ∧ s.violence = true }

/-- Not taken: then čl. 219 would be the narrower rule and prevail. -/
theorem settled_if_family_only : Settled illTreatmentInFamily violenceAgainstChild :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.2, h.2.2.1, h.1⟩, economic, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  months : Months

/-- `domesticViolence`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := domesticViolence.source
    scope := domesticViolence.scope
    deontic := .permission fun _ f => f.first = true ∧ 12 ≤ f.months ∧ f.months ≤ 60 }

/-- `illTreatment`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := illTreatment.source
    scope := illTreatment.scope
    deontic := .duty fun s f => f.first = false → range219 s f.months }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2226
