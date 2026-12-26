import BihLaw.Defeasible

/-!
# BIH-2226, blind cross-check (MH-1955)

Independent second formalization, from the claim and the corpus text only. Čl. 219 punishes a parent, adopter, guardian or other person who
ill-treats a child with three months to three years (st. 2), and up to five years where the child is grievously injured or turns to begging
and the like (st. 3); čl. 222 st. 3 punishes violence in the family against a child with one to five years. The court must keep to the band
laid down for the offence (čl. 49 st. 1). The main witness uses a sentence above the ceiling of čl. 219 st. 2, which mitigation never lifts;
the one for st. 3 lies below the floor of čl. 222, so there mitigation (čl. 50) is an exception.

'Druga osoba' is read with the list it closes and st. 1 ('svoje funkcije zbrinjavanja ili odgoja djeteta'): a person who cares for the
child. The other reading, anyone, is a control.
-/

namespace BihLaw.Findings.Bih2226CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- A sentence of imprisonment in full months, the only main punishment of the paragraphs compared ('kaznom zatvora'). -/
abbrev Months := Nat

/-- One act or course of conduct of an adult towards one child ('dijete': under 18, čl. 2 st. 12), who survives. -/
structure Situation where
  /-- parent, adopter, guardian 'ili druga osoba' who cares for or brings up the child -/
  carer : Bool
  /-- 'grubo zanemaruje svoje funkcije zbrinjavanja ili odgoja djeteta' (čl. 219 st. 1) -/
  neglects : Bool
  /-- 'zlostavi dijete' (čl. 219 st. 2) -/
  illTreats : Bool
  /-- forces the child to unfit or excessive work or to beg, or leads it for gain to harmful conduct (čl. 219 st. 2) -/
  exploits : Bool
  /-- the child is grievously injured, its health grievously impaired, or it turned to begging, prostitution or other asocial conduct
  because of the offence (čl. 219 st. 3) -/
  graveConsequence : Bool
  /-- 'fizičkim, seksualnim, psihičkim ili ekonomskim nasiljem ugrožava mir, tjelesnu, … cjelovitost' of the child (čl. 222 st. 1) -/
  violence : Bool
  /-- the child is of the offender's family or household or a close person (čl. 2 st. 15, 16; guardianship makes family) -/
  close : Bool
  /-- the law allows a milder punishment, or the court finds 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigation : Bool

/-- Čl. 219: st. 2 with st. 1 'od tri mjeseca do tri godine'; st. 3 'od tri mjeseca do pet godina'. -/
def ChildBand (grave : Bool) (m : Months) : Prop := 3 ≤ m ∧ m ≤ if grave then 60 else 36

/-- Čl. 222 st. 3: 'kaznom zatvora od jedne do pet godina'. -/
def ViolenceBand (m : Months) : Prop := 12 ≤ m ∧ m ≤ 60

/-- Čl. 219 st. 2: 'roditelj, usvojitelj, staratelj ili druga osoba koja zlostavi dijete, prisili ga na rad koji ne odgovara njegovoj
životnoj dobi ili na pretjerani rad ili na prosjačenje ili ga iz koristoljublja navodi na ponašanje koje je štetno za njegov razvoj';
st. 3: the consequence of 'krivičnim djelom iz st. (1) i (2)'. -/
def ChildScope (s : Situation) : Prop :=
  s.carer = true ∧ (s.illTreats = true ∨ s.exploits = true ∨ (s.neglects = true ∧ s.graveConsequence = true))

/-- Čl. 219 as the limit of the sentence. -/
def illTreatment : Norm Situation Months where
  source := kz "čl. 219 st. 2, čl. 219 st. 1, čl. 219 st. 3, čl. 49 st. 1"
  scope := ChildScope
  deontic := .duty fun s m => ChildBand s.graveConsequence m

/-- Čl. 219 as the sentence it opens. -/
def illTreatmentAllows : Norm Situation Months :=
  { illTreatment with deontic := .permission fun s m => ChildBand s.graveConsequence m }

/-- Čl. 222 st. 3: 'ako je krivično djelo iz st. (1) i (2) ovog člana učinjeno prema djetetu'. Every victim here is a child. As the sentence
it opens. -/
def domesticViolence : Norm Situation Months where
  source := kz "čl. 222 st. 3, čl. 222 st. 1, čl. 49 st. 1"
  scope s := s.violence = true ∧ s.close = true
  deontic := .permission fun _ m => ViolenceBand m

/-- Čl. 222 st. 3 as the limit of the sentence, with the exception of čl. 50 for its floor. -/
def domesticViolenceLimit : Norm Situation Months :=
  { domesticViolence with
    exceptions := [{ source := kz "čl. 50", holds := fun s => s.mitigation = true }]
    deontic := .duty fun _ m => ViolenceBand m }

/-- A father beats and humiliates his child, without grievous injury. -/
def father : Situation :=
  { carer := true, neglects := false, illTreats := true, exploits := false, graveConsequence := false, violence := true, close := true
    mitigation := false }

/-- Only čl. 219: a child-minder outside the family ill-treats the child. -/
def childMinder : Situation := { father with close := false }

/-- Only čl. 222: an uncle who has no care of the child threatens it. -/
def uncle : Situation := { father with carer := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled domesticViolence illTreatment ∧ ¬ Settled illTreatment domesticViolence :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := uncle) (by simp [domesticViolence, uncle, father]) (by simp [illTreatment, ChildScope, uncle]))
    (not_moreSpecific_of (t := childMinder)
      (by simp [illTreatment, ChildScope, childMinder, father]) (by simp [domesticViolence, childMinder]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The father ill-treats his child (čl. 219 st. 2) by physical and psychological violence against a member of his family who is a child
(čl. 222 st. 1 and 3). A sentence of four years lies in the band of čl. 222 st. 3 and above the ceiling of čl. 219 st. 2. -/
theorem conflict : GenuineConflict domesticViolence illTreatment := by
  refine ⟨father, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 48, ?_, ?_⟩, unsettled⟩ <;>
    simp [domesticViolence, illTreatment, ChildScope, father, ViolenceBand, ChildBand]

theorem unsettled_limit : ¬ Settled illTreatmentAllows domesticViolenceLimit ∧ ¬ Settled domesticViolenceLimit illTreatmentAllows :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := childMinder)
      (by simp [illTreatmentAllows, illTreatment, ChildScope, childMinder, father])
      (by simp [domesticViolenceLimit, domesticViolence, childMinder]))
    (not_moreSpecific_of (t := uncle)
      (by simp [domesticViolenceLimit, domesticViolence, uncle, father])
      (by simp [illTreatmentAllows, illTreatment, ChildScope, uncle]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With grievous injury (čl. 219 st. 3) the ceilings meet and the floors do not: six months are open under čl. 219 st. 3 and below the floor
of čl. 222 st. 3, without mitigating circumstances. -/
theorem conflict_grievous :
    GenuineConflictAt illTreatmentAllows domesticViolenceLimit { father with graveConsequence := true } := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 6, ?_, ?_⟩, unsettled_limit⟩ <;>
    simp [domesticViolenceLimit, domesticViolence, illTreatmentAllows, illTreatment, ChildScope, father, ViolenceBand, ChildBand]

/-! ## Controls on the readings -/

/-- 'Druga osoba' read as anyone, and only the alternative 'zlostavi dijete'. -/
def illTreatmentByAnyone : Norm Situation Months := { illTreatment with scope := fun s => s.illTreats = true }

/-- Economic violence: a father keeps his child without means to break its mother, and does not ill-treat it. -/
def economic : Situation := { father with illTreats := false }

/-- The conflict stands on that reading too, as long as some violence is not ill-treatment. -/
theorem conflict_if_anyone : GenuineConflictAt domesticViolence illTreatmentByAnyone father := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 48, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := economic) ?_ ?_) (not_moreSpecific_of (t := childMinder) ?_ ?_) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩ <;>
    simp [domesticViolence, illTreatmentByAnyone, illTreatment, economic, childMinder, father, ViolenceBand, ChildBand]

/-- Were 'druga osoba' anyone and all violence against a child ill-treatment, čl. 222 st. 3 would be the narrower and prevail. -/
theorem settled_if_violence_is_illTreatment :
    Settled domesticViolence { illTreatment with scope := fun s => s.illTreats = true ∨ s.violence = true } :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h.1, childMinder, by simp [childMinder, father], by simp [domesticViolence, childMinder]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), the court would fix a sentence for each in its own
band, and a pair of sentences honours both. The finding rests on their being one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Months, ViolenceBand a ∧ ChildBand false b :=
  ⟨48, 12, by simp [ViolenceBand], by simp [ChildBand]⟩

end BihLaw.Findings.Bih2226CrossCheck
