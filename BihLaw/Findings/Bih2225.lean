import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2225: light bodily injury of one's own child: up to three years (čl. 173 st. 2) vs one to five years as domestic violence (čl. 222 st. 3)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1615.

The law: 'Ko drugog lahko tjelesno ozlijedi ili mu zdravlje lahko naruši …' (čl. 173 st. 1). 'Ko krivično djelo iz stava (1) ovog člana učini prema članu porodice ili
bliskoj osobi ili prema djetetu ili trudnoj ženi ili osobi posebno ranjivoj zbog njezine teže tjelesne ili duševne smetnje ili iz mržnje, kaznit će se kaznom zatvora do
tri godine.' (čl. 173 st. 2). 'Ko fizičkim, seksualnim, psihičkim ili ekonomskim nasiljem ugrožava mir, tjelesnu, seksualnu, psihičku ili ekonomsku cjelovitost člana svoje porodice ili domaćinstva ili
bliske osobe …' (čl. 222 st. 1).
'Ako je krivičnim djelom iz st. (1) i (2) ovog člana, član porodice ili domaćinstva ili bliska osoba teško tjelesno ozlijeđena ili joj je
zdravlje teško narušeno ili ako je krivično djelo iz st. (1) i (2) ovog člana učinjeno prema djetetu, učinitelj će se kazniti kaznom zatvora od jedne do pet godina.' (čl. 222 st. 3).

Modelling choices.
* Common question (which article is special): decided in `Bih2224`; none is.
* The blow is violence that endangers the child's bodily integrity (čl. 222 st. 1): it has injured it. Čl. 2 st. 40 counts as violence every act of violence
  that has or will probably have bodily harm as its result. No article asks for repetition.
* Čl. 173 st. 2 names a family member and a child as two alternatives. Each crosses with 'violence against a child of the family': the first has the adult
  relative, the second the child of strangers, and čl. 222 st. 3 has violence without injury (`conflict_family_alternative`, `conflict_child_alternative`).
  Only a rule 'light injury of a child of the family by violence', which the article does not state, would be narrower: `settled_if_joined`.
* 'Do tri godine' starts at 30 days (čl. 43 st. 1), written as one month.
* Conduct: the prison sentence for the act, in months. A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to
  stay within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
  As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
* One offence described twice, or two (čl. 54)? The act has no test. Read as one: the same person, the same act, the same victim, and both ranges already weigh
  the harm to the child's body and its tie to the offender.
  Were they two, each range would bound its own sentence and nothing would collide: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to it.
* It would be odd if čl. 173 decided: the same parent would face a floor of one year for violence that leaves no injury and none for violence that does.
-/

namespace BihLaw.Findings.Bih2225

/-- Conduct: the prison sentence determined for the act, in months. -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }
/-- An act against one person that causes no grievous injury. -/
structure Case where
  /-- The victim is a family member (persons of one household included) or a close person (čl. 2 st. 15, 16). -/
  family : Bool
  /-- The victim is under 18 (čl. 2 st. 12). -/
  child : Bool
  /-- The victim is a pregnant woman or especially vulnerable, or the act is done out of hatred (čl. 173 st. 2). -/
  otherGround : Bool
  /-- The act is physical, sexual, psychological or economic violence that endangers the victim's peace or integrity (čl. 222 st. 1). -/
  violence : Bool
  /-- The victim is lightly injured, and the offender intended it (čl. 173 st. 1, čl. 35). -/
  lightInjury : Bool

/-- čl. 222 st. 3, last alternative, quoted above. Conditions encoded: violence against a family member or close person who is a child. The court may impose any
sentence of the range. -/
def violenceAgainstChild : Norm Case Months :=
  { source := kzSource "čl. 222 st. 3"
    scope := fun s => s.violence = true ∧ s.family = true ∧ s.child = true
    deontic := .permission fun _ m => 12 ≤ m ∧ m ≤ 60 }

/-- čl. 173 st. 2, quoted above. Conditions encoded: an intended light injury of a victim on the list. The court must stay within the range. -/
def lightInjury : Norm Case Months :=
  { source := kzSource "čl. 173 st. 2"
    scope := fun s => s.lightInjury = true ∧ (s.family = true ∨ s.child = true ∨ s.otherGround = true)
    deontic := .duty fun _ m => 1 ≤ m ∧ m ≤ 36 }

/-- Witness: a father hits his son of ten and leaves him with a cut lip. -/
def witness : Case := { family := true, child := true, otherGround := false, violence := true, lightInjury := true }

/-- He threatens the boy with a beating and does not touch him: čl. 222 st. 3 only. -/
def noInjury : Case := { witness with lightInjury := false }

/-- He hits a neighbour's child: čl. 173 st. 2 only. -/
def strangersChild : Case := { witness with family := false }

/-- He hits his grown brother: čl. 173 st. 2, and čl. 222 st. 1, but not its st. 3. -/
def adultRelative : Case := { witness with child := false }

/-- The witness in words: a father hits his son of ten and cuts his lip. That is violence against a child of the family (čl. 222 st. 3), for which the court may impose
four years, and a light injury of a child and family member (čl. 173 st. 2), for which it may not go above three. -/
theorem conflict : GenuineConflict violenceAgainstChild lightInjury :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
      48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noInjury) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := strangersChild) ⟨rfl, Or.inr (Or.inl rfl)⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The alternatives of čl. 173 st. 2 one by one -/

/-- čl. 173 st. 2, only 'family member or close person'. -/
def lightInjuryOfFamily : Norm Case Months :=
  { lightInjury with scope := fun s => s.lightInjury = true ∧ s.family = true }

/-- čl. 173 st. 2, only 'child'. -/
def lightInjuryOfChild : Norm Case Months :=
  { lightInjury with scope := fun s => s.lightInjury = true ∧ s.child = true }

theorem conflict_family_alternative : GenuineConflict violenceAgainstChild lightInjuryOfFamily :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noInjury) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := adultRelative) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem conflict_child_alternative : GenuineConflict violenceAgainstChild lightInjuryOfChild :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noInjury) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := strangersChild) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A rule the article does not state: a light injury, by violence, of a child of the family. -/
def joined : Norm Case Months :=
  { lightInjury with scope := fun s => s.lightInjury = true ∧ s.violence = true ∧ s.family = true ∧ s.child = true }

/-- Not taken: such a rule would be narrower than čl. 222 st. 3 and prevail. -/
theorem settled_if_joined : Settled joined violenceAgainstChild :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, noInjury, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  months : Months

/-- `violenceAgainstChild`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := violenceAgainstChild.source
    scope := violenceAgainstChild.scope
    deontic := .permission fun _ f => f.first = true ∧ 12 ≤ f.months ∧ f.months ≤ 60 }

/-- `lightInjury`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := lightInjury.source
    scope := lightInjury.scope
    deontic := .duty fun _ f => f.first = false → 1 ≤ f.months ∧ f.months ≤ 36 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2225
