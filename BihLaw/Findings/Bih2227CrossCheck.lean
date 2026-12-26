import BihLaw.Defeasible

/-!
# BIH-2227, blind cross-check (MH-1955)

Independent second formalization, from the claim and the corpus text only. Čl. 219 st. 3 punishes the parent, adopter, guardian or other
person whose neglect or ill-treatment grievously injures the child with three months to five years; čl. 172 st. 4 punishes intended grievous
injury of a child with one to eight years, and the graver form with two to ten. The court must keep to the band laid down for the offence
(čl. 49 st. 1). The witness uses a sentence above the ceiling of čl. 219, which mitigation (čl. 50, 51) never lifts.

Čl. 219 st. 3 names the injury as a consequence ('ako je krivičnim djelom … dijete teško tjelesno ozlijeđeno') and says nothing of intent as
to it. Its words cover the intended injury; were they limited to the unintended one, nothing would collide (`no_conflict_if_unintended_only`).
-/

namespace BihLaw.Findings.Bih2227CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- A sentence of imprisonment in full months, the only main punishment of the paragraphs compared ('kaznom zatvora'). -/
abbrev Months := Nat

/-- The bodily harm done, as čl. 172 and 173 grade it. The victim survives (death: čl. 172 st. 3, čl. 222 st. 4). -/
inductive Harm where
  | none
  /-- 'lahko tjelesno ozlijedi ili mu zdravlje lahko naruši' (čl. 173 st. 1) -/
  | light
  /-- 'teško tjelesno ozlijedi ili mu zdravlje teško naruši' (čl. 172 st. 1) -/
  | grave
  /-- the graver harm of čl. 172 st. 2 (life in danger, an important organ destroyed, disfigurement, …) -/
  | gravest
  deriving DecidableEq

/-- 'teško tjelesno ozlijeđen(a)' or health 'teško narušeno', in either degree. -/
def Harm.Grievous (h : Harm) : Prop := h = .grave ∨ h = .gravest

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
  /-- the child turned to begging, prostitution or other asocial conduct because of the offence (čl. 219 st. 3) -/
  asocial : Bool
  harm : Harm
  /-- the harm was intended, directly or eventually (čl. 37) -/
  harmIntended : Bool
  /-- 'na mah, doveden bez svoje krivnje u jaku razdraženost …' (čl. 172 st. 6) -/
  provoked : Bool

/-- Čl. 219 st. 3: 'kaznom zatvora od tri mjeseca do pet godina'. -/
def ChildBand (m : Months) : Prop := 3 ≤ m ∧ m ≤ 60

/-- Čl. 219 st. 3: 'Ako je krivičnim djelom iz st. (1) i (2) ovog člana dijete teško tjelesno ozlijeđeno ili mu je teško narušeno zdravlje
ili se zbog krivičnog djela … dijete odalo prosjačenju, prostituciji ili drugim oblicima asocijalnog ponašanja ili delikvenciji'. -/
def illTreatment : Norm Situation Months where
  source := kz "čl. 219 st. 3, čl. 219 st. 2, čl. 219 st. 1, čl. 49 st. 1"
  scope s := s.carer = true ∧ (s.neglects = true ∨ s.illTreats = true ∨ s.exploits = true) ∧ (s.harm.Grievous ∨ s.asocial = true)
  deontic := .duty fun _ m => ChildBand m

/-- Čl. 172 st. 4: for the offence of st. 1 'od jedne do osam godina', for that of st. 2 'od dvije do deset godina'. -/
def InjuryBand (h : Harm) (m : Months) : Prop :=
  match h with
  | .gravest => 24 ≤ m ∧ m ≤ 120
  | _ => 12 ≤ m ∧ m ≤ 96

/-- Čl. 172 st. 4: 'Ako je krivično djelo iz st. (1) do (3) ovog člana učinjeno prema djetetu'. Every victim here is a child, so the other
victims of st. 4 need no field. The injury is intended: the negligent one is st. 5. Exception: the provoked offence of st. 6. -/
def grievousInjury : Norm Situation Months where
  source := kz "čl. 172 st. 4, čl. 172 st. 1, čl. 172 st. 2, čl. 49 st. 1"
  scope s := s.harm.Grievous ∧ s.harmIntended = true
  exceptions := [{ source := kz "čl. 172 st. 6", holds := fun s => s.provoked = true }]
  deontic := .permission fun s m => InjuryBand s.harm m

/-- A mother ill-treats her child and breaks its arm, as she meant to. -/
def mother : Situation :=
  { carer := true, neglects := false, illTreats := true, exploits := false, asocial := false, harm := .grave, harmIntended := true
    provoked := false }

/-- Only čl. 172: someone breaks a child's arm in a quarrel, with one blow and without care of the child. -/
def stranger : Situation := { mother with carer := false, illTreats := false }

/-- Only čl. 219 st. 3: ill-treatment with a grievous injury the parent did not intend. -/
def unintended : Situation := { mother with harmIntended := false }

/-- Only čl. 219 st. 3: the child runs away and turns to begging. -/
def begging : Situation := { mother with harm := .none, harmIntended := false, asocial := true }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled grievousInjury illTreatment ∧ ¬ Settled illTreatment grievousInjury :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stranger)
      (by simp [grievousInjury, stranger, mother, Harm.Grievous]) (by simp [illTreatment, stranger]))
    (not_moreSpecific_of (t := begging)
      (by simp [illTreatment, begging, mother]) (by simp [grievousInjury, begging]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The mother ill-treats her child, who is thereby grievously injured (čl. 219 st. 2 and 3); she intended the injury (čl. 172 st. 1 and 4).
A sentence of six years lies in the band of čl. 172 st. 4 and above the ceiling of čl. 219 st. 3. -/
theorem conflict : GenuineConflict grievousInjury illTreatment := by
  refine ⟨mother, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 72, ?_, ?_⟩, unsettled⟩ <;>
    simp [grievousInjury, illTreatment, mother, Harm.Grievous, InjuryBand, ChildBand]

/-- With the graver injury (čl. 172 st. 2) nine years are open under čl. 172 st. 4. -/
theorem conflict_graver : GenuineConflictAt grievousInjury illTreatment { mother with harm := .gravest } := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 108, ?_, ?_⟩, unsettled⟩ <;>
    simp [grievousInjury, illTreatment, mother, Harm.Grievous, InjuryBand, ChildBand]

/-! ## Controls on the readings -/

/-- Čl. 219 st. 3, the injury alternative alone. `anyone`: 'druga osoba' read as any person. -/
def illTreatmentWithInjury (anyone : Bool) : Norm Situation Months :=
  { illTreatment with
    scope := fun s => (anyone = true ∨ s.carer = true) ∧ (s.neglects = true ∨ s.illTreats = true ∨ s.exploits = true) ∧
      s.harm.Grievous }

/-- The injury alternative compared alone still crosses čl. 172 st. 4, whoever 'druga osoba' is: the unintended injury falls only under
čl. 219, the single blow only under čl. 172. -/
theorem conflict_injury_alternative (anyone : Bool) :
    GenuineConflictAt grievousInjury (illTreatmentWithInjury anyone) mother := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 72, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stranger) ?_ ?_) (not_moreSpecific_of (t := unintended) ?_ ?_) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩ <;>
    simp [grievousInjury, illTreatmentWithInjury, illTreatment, stranger, unintended, mother, Harm.Grievous, InjuryBand, ChildBand]

/-- Were the injury of čl. 219 st. 3 only the unintended one, no situation would fall under both. -/
theorem no_conflict_if_unintended_only :
    ¬ GenuineConflict grievousInjury
      { illTreatmentWithInjury false with
        scope := fun s => (illTreatmentWithInjury false).scope s ∧ s.harmIntended = false } := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.harmIntended = true := ha.1.2
  have h2 : s.harmIntended = false := hb.1.2
  rw [h1] at h2
  cases h2

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), the court would fix a sentence for each in its own
band, and a pair of sentences honours both. The finding rests on their being one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Months, InjuryBand .grave a ∧ ChildBand b :=
  ⟨72, 12, by simp [InjuryBand], by simp [ChildBand]⟩

end BihLaw.Findings.Bih2227CrossCheck
