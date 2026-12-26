import BihLaw.Defeasible

/-!
# BIH-2225, blind cross-check (MH-1955)

Independent second formalization, from the claim and the corpus text only. Čl. 173 st. 2 punishes light bodily injury of a member of the
family or a child with up to three years; čl. 222 st. 3 punishes violence in the family against a child with one to five. The court must
keep to the band laid down for the offence (čl. 49 st. 1). The witness uses a sentence above the ceiling of čl. 173, which mitigation
(čl. 50, 51) never lifts.
-/

namespace BihLaw.Findings.Bih2225CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- A sentence of imprisonment in full months, the only main punishment of the paragraphs compared ('kaznom zatvora'). -/
abbrev Months := Nat

/-- One act of an adult against one victim. -/
structure Situation where
  /-- 'fizičkim, seksualnim, psihičkim ili ekonomskim nasiljem ugrožava mir, tjelesnu, … cjelovitost' of the victim (čl. 222 st. 1),
  with or without a weapon (st. 2) -/
  violence : Bool
  /-- 'član porodice' or 'domaćinstva' or 'bliska osoba' (čl. 2 st. 15, 16; own children are family) -/
  close : Bool
  /-- 'dijete': under 18 (čl. 2 st. 12) -/
  child : Bool
  /-- 'trudna žena', a person 'posebno ranjiva', or an act 'iz mržnje' -/
  otherGround : Bool
  /-- 'lahko tjelesno ozlijedi ili mu zdravlje lahko naruši', with intent (čl. 35) -/
  lightInjury : Bool
  /-- the victim is grievously injured, or their health grievously impaired -/
  grievousInjury : Bool

/-- Čl. 173 st. 2: 'kaznom zatvora do tri godine'; not under 30 days (čl. 43 st. 1). -/
def InjuryBand (m : Months) : Prop := 1 ≤ m ∧ m ≤ 36

/-- Čl. 173 st. 2: 'Ko krivično djelo iz stava (1) ovog člana učini prema članu porodice ili bliskoj osobi ili prema djetetu ili trudnoj
ženi ili osobi posebno ranjivoj … ili iz mržnje'. An injury that is grievous is not this offence. -/
def lightInjuryOffence : Norm Situation Months where
  source := kz "čl. 173 st. 2, čl. 173 st. 1, čl. 49 st. 1"
  scope s := s.lightInjury = true ∧ s.grievousInjury = false ∧ (s.close = true ∨ s.child = true ∨ s.otherGround = true)
  deontic := .duty fun _ m => InjuryBand m

/-- Čl. 222 st. 3: 'kaznom zatvora od jedne do pet godina'. -/
def ViolenceBand (m : Months) : Prop := 12 ≤ m ∧ m ≤ 60

/-- Čl. 222 st. 3: the offence of st. 1 or 2 with a grievous injury, 'ili ako je krivično djelo iz st. (1) i (2) ovog člana učinjeno prema
djetetu'. -/
def domesticViolence : Norm Situation Months where
  source := kz "čl. 222 st. 3, čl. 222 st. 1, čl. 49 st. 1"
  scope s := s.violence = true ∧ s.close = true ∧ (s.grievousInjury = true ∨ s.child = true)
  deontic := .permission fun _ m => ViolenceBand m

/-- A mother beats her ten-year-old child, which is left with bruises. -/
def ownChild : Situation :=
  { violence := true, close := true, child := true, otherGround := false, lightInjury := true, grievousInjury := false }

/-- Only čl. 222: threats that terrorise the child, without bodily harm. -/
def threats : Situation := { ownChild with lightInjury := false }

/-- Only čl. 173: a stranger bruises a child. -/
def stranger : Situation := { ownChild with violence := false, close := false }

/-- Čl. 173 st. 2, not čl. 222 st. 3: a husband bruises his wife. -/
def wife : Situation := { ownChild with child := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled domesticViolence lightInjuryOffence ∧ ¬ Settled lightInjuryOffence domesticViolence :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := threats) (by simp [domesticViolence, threats, ownChild]) (by simp [lightInjuryOffence, threats]))
    (not_moreSpecific_of (t := stranger)
      (by simp [lightInjuryOffence, stranger, ownChild]) (by simp [domesticViolence, stranger, ownChild]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The child is family (čl. 2 st. 15) and hurt by physical violence (čl. 222 st. 1 and 3); the bruises are a light bodily injury of a
family member and child (čl. 173 st. 2). A sentence of four years lies in the band of čl. 222 st. 3 and above the ceiling of čl. 173
st. 2. -/
theorem conflict : GenuineConflict domesticViolence lightInjuryOffence := by
  refine ⟨ownChild, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 48, ?_, ?_⟩, unsettled⟩ <;>
    simp [domesticViolence, lightInjuryOffence, ownChild, ViolenceBand, InjuryBand]

/-! ## The alternatives compared one by one -/

/-- Čl. 222 st. 3, the child alternative alone. -/
def violenceToChild : Norm Situation Months :=
  { domesticViolence with scope := fun s => s.violence = true ∧ s.close = true ∧ s.child = true }

/-- Čl. 173 st. 2, the child alternative alone. -/
def injuryOfChild : Norm Situation Months :=
  { lightInjuryOffence with scope := fun s => s.lightInjury = true ∧ s.grievousInjury = false ∧ s.child = true }

/-- Čl. 173 st. 2, the alternative 'članu porodice ili bliskoj osobi' alone. -/
def injuryOfClose : Norm Situation Months :=
  { lightInjuryOffence with scope := fun s => s.lightInjury = true ∧ s.grievousInjury = false ∧ s.close = true }

/-- Child against child: čl. 173 reaches a stranger's child, čl. 222 violence without injury. -/
theorem conflict_child_alternative : GenuineConflictAt violenceToChild injuryOfChild ownChild := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 48, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := threats) ?_ ?_) (not_moreSpecific_of (t := stranger) ?_ ?_) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩ <;>
    simp [violenceToChild, injuryOfChild, domesticViolence, lightInjuryOffence, threats, stranger, ownChild, ViolenceBand, InjuryBand]

/-- Child against family: čl. 173 reaches an injured wife, čl. 222 violence without injury. -/
theorem conflict_family_alternative : GenuineConflictAt violenceToChild injuryOfClose ownChild := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 48, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := threats) ?_ ?_) (not_moreSpecific_of (t := wife) ?_ ?_) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩ <;>
    simp [violenceToChild, injuryOfClose, domesticViolence, lightInjuryOffence, threats, wife, ownChild, ViolenceBand, InjuryBand]

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), the court would fix a sentence for each in its own
band, and a pair of sentences honours both. The finding rests on their being one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Months, ViolenceBand a ∧ InjuryBand b :=
  ⟨48, 6, by simp [ViolenceBand], by simp [InjuryBand]⟩

end BihLaw.Findings.Bih2225CrossCheck
