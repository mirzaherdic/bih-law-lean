import BihLaw.Defeasible

/-!
# BIH-3632, blind cross-check (MH-2724)

Independent second formalization, from the claim and the corpus text only.

The perpetrator is a parent, the child their own: a member of the family as 'krvni srodnik u pravoj liniji' (čl. 2 st. 26). 'Zlostavi' (čl. 216 st. 2) has no
definition; the witness beats the child, which is ill-treatment and 'nasilje' (čl. 218 st. 1) on any reading.

Prison lasts from 30 days to 20 years (čl. 43 st. 1), which fills in a missing maximum. Sentences are counted in months.
-/

namespace BihLaw.Findings.Bih3632CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least sentence, in months, once čl. 51 st. 1 is applied to a minimum of `m` months: ten years go down to five years (a), three years to
one (b), two years to six months (c), one year to three months (d), less than a year to 30 days, written as one month (e). -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi` (čl. 49 st. 1), the minimum lowered where čl. 50 is met. No rule lifts a maximum. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

structure Situation where
  /-- 'roditelj, usvojilac, staralac ili drugo lice' of čl. 216, one who has the child in their care -/
  carer : Bool
  /-- 'član porodice' (čl. 2 st. 26) -/
  family : Bool
  /-- the victim is under 18 (čl. 2 st. 13) -/
  child : Bool
  /-- 'grubo zanemaruje svoje dužnosti zbrinjavanja ili odgoja' (čl. 216 st. 1) -/
  neglects : Bool
  /-- 'zlostavi dijete' -/
  illTreats : Bool
  /-- forces it to unsuitable or excessive work or to begging, or for gain leads it to harmful conduct -/
  exploits : Bool
  /-- violence, insolent or reckless conduct that endangers peace, body or mind (čl. 218 st. 1) -/
  violence : Bool
  economicHarm : Bool
  /-- grievous injury or grievous harm to health -/
  grievous : Bool
  /-- the child took to begging, prostitution or other asocial conduct because of it -/
  asocial : Bool
  death : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 216 st. 2: 'Kaznom iz stava 1 ovoga člana kaznit će se roditelj, usvojilac, staralac ili drugo lice koje zlostavi dijete, prisili ga na rad koji ne
odgovara njegovoj životnoj dobi, ili na pretjerani rad, ili na prosjačenje, ili ga iz koristoljublja navodi na ponašanje koje je štetno za njegov
razvoj.' St. 1: three months to three years. St. 3 takes the graver results. -/
def illTreatment : Norm Situation Nat where
  source := kz "čl. 216 st. 2, čl. 216 st. 1"
  scope s := s.carer = true ∧ s.child = true ∧ (s.illTreats = true ∨ s.exploits = true)
  exceptions := [{ source := kz "čl. 216 st. 3", holds := fun s => s.grievous = true ∨ s.asocial = true }]
  deontic := .permission fun s p => InRange s.mitigating 3 36 p

/-- Čl. 216 st. 3: 'Ako je krivičnim djelom iz stavova 1 i 2 ovoga člana dijete teško tjelesno ozlijeđen, ili mu je teško narušeno zdravlje, ili se …
dijete odao prosjačenju, prostituciji ili drugim oblicima asocijalnog ponašanja ili delinkvenciji, učinilac će se kazniti kaznom zatvora od tri mjeseca do
pet godina.' -/
def illTreatmentGrave : Norm Situation Nat where
  source := kz "čl. 216 st. 3, čl. 216 st. 1, 2"
  scope s := s.carer = true ∧ s.child = true ∧ (s.neglects = true ∨ s.illTreats = true ∨ s.exploits = true) ∧ (s.grievous = true ∨ s.asocial = true)
  deontic := .permission fun s p => InRange s.mitigating 3 60 p

/-- Čl. 218 st. 1: 'Ko nasiljem, drskim ili bezobzirnim ponašanjem ugrožava mir, tjelesnu cjelovitost ili duševno zdravlje člana svoje porodice, ili mu
nanosi ekonomsku štetu'. St. 2 and 3 only add a common household, a weapon or a child who sees it. -/
def DomesticViolence (s : Situation) : Prop :=
  s.family = true ∧ (s.violence = true ∨ s.economicHarm = true)

/-- Čl. 218 st. 4: 'Ako je krivičnim djelom iz stavova od 1 do 3 ovoga člana član porodice teško tjelesno ozlijeđen ili mu je zdravlje teško narušeno,
ili ako je krivično djelo iz stavova od 1 do 3 ovoga člana počinjeno prema djetetu, učinilac će se kazniti kaznom zatvora od jedne do pet godina.' St. 5
takes the case with a death. -/
def domestic : Norm Situation Nat where
  source := kz "čl. 218 st. 4, čl. 218 st. 1, čl. 2 st. 13, 26"
  scope s := DomesticViolence s ∧ (s.child = true ∨ s.grievous = true)
  exceptions := [{ source := kz "čl. 218 st. 5", holds := fun s => s.death = true }]
  deontic := .duty fun s p => InRange s.mitigating 12 60 p

/-- A parent beats their own child. -/
def witness : Situation :=
  { carer := true, family := true, child := true, neglects := false, illTreats := true, exploits := false, violence := true, economicHarm := false
    grievous := false, asocial := false, death := false, mitigating := false }

/-- The beating injures the child grievously. -/
def injured : Situation := { witness with grievous := true }

/-- Only čl. 216: a guardian outside the family. -/
def guardian : Situation := { witness with family := false }
def guardianInjured : Situation := { injured with family := false }

/-- Only čl. 218: a family member does the child economic harm and does not ill-treat it. -/
def economic : Situation := { witness with illTreats := false, violence := false, economicHarm := true }

theorem unsettled : ¬ Settled illTreatment domestic ∧ ¬ Settled domestic illTreatment :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := guardian) (by simp [illTreatment, guardian, witness, DomesticViolence]) (by simp [domestic, guardian, witness, DomesticViolence]))
    (not_moreSpecific_of (t := economic) (by simp [domestic, economic, witness, DomesticViolence]) (by simp [illTreatment, economic, witness, DomesticViolence]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_injured : ¬ Settled illTreatmentGrave domestic ∧ ¬ Settled domestic illTreatmentGrave :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := guardianInjured) (by simp [illTreatmentGrave, guardianInjured, injured, witness, DomesticViolence]) (by simp [domestic, guardianInjured, injured, witness, DomesticViolence]))
    (not_moreSpecific_of (t := economic) (by simp [domestic, economic, injured, witness, DomesticViolence]) (by simp [illTreatmentGrave, economic, injured, witness, DomesticViolence]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The beaten child. Čl. 216 st. 2 allows six months, below the one year of čl. 218 st. 4. -/
theorem conflict : GenuineConflict illTreatment domestic := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 6, ?_, ?_⟩, unsettled⟩
  all_goals simp [illTreatment, domestic, witness, InRange, DomesticViolence]

/-- The grievously injured child. Čl. 216 st. 3 still allows six months. -/
theorem conflict_injured : GenuineConflict illTreatmentGrave domestic := by
  refine ⟨injured, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 6, ?_, ?_⟩, unsettled_injured⟩
  all_goals simp [illTreatmentGrave, domestic, injured, InRange, witness, DomesticViolence]

/-- The maximums of čl. 216 st. 2 and čl. 218 st. 4 part as well: four years. This does not depend on mitigation. -/
theorem ceiling (m : Bool) : InRange m 12 60 48 ∧ ¬ InRange m 3 36 48 := by cases m <;> simp [InRange, mitigatedFloor]

/-- Čl. 216 st. 2 for a family member who ill-treats the child with violence, and nothing else. -/
def familyIllTreatment : Norm Situation Nat :=
  { illTreatment with scope := fun s => s.carer = true ∧ s.child = true ∧ s.illTreats = true ∧ s.family = true ∧ s.violence = true }

/-- Control, and the main doubt: if the parent who ill-treats is taken out of the two lists of čl. 216 st. 2 and every ill-treatment is violence, that case
is narrower than čl. 218 st. 4 and the milder rule prevails. -/
theorem settled_if_parent_alone : Settled familyIllTreatment domestic :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro t h; simp [familyIllTreatment, domestic, witness, DomesticViolence] at h ⊢; simp [h],
     economic, by simp [domestic, economic, witness, DomesticViolence], by simp [familyIllTreatment, economic, witness, DomesticViolence]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: if the act were two offences (čl. 54 st. 1), each range would bound its own sentence and both could be kept. -/
theorem no_collision_if_two : ∃ c : Nat × Nat, InRange false 3 36 c.1 ∧ InRange false 12 60 c.2 := ⟨(6, 12), by simp [InRange]⟩

end BihLaw.Findings.Bih3632CrossCheck
