import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0921 (rejected): who may be the cantonal pharmaceutical inspector in the Županija Zapadnohercegovačka: a degree 'zdravstvenog usmjerenja' (ŽZH Zakon o ljekarničkoj djelatnosti čl. 57 st. 3) vs a degree 'farmaceutske struke' and the special exam (FBiH Zakon o apotekarskoj djelatnosti čl. 59 st. 4)

Formalized in MH-884.

**Why the finding is rejected.** The candidate read the cantonal sentence as a permission for everybody it describes and
the federal sentence as a bar on everybody it does not. Both sentences have the same form ('Poslove … inspektora može
obavljati osoba / lice s …'), and each states what a person must have to do the work. Read alike, they are two sets of
required qualifications, and both are met by appointing a pharmacist with the special exam (`no_collision`).

The cantonal legal order says itself that the list of čl. 57 st. 3 is not complete:
* Zakon o inspekcijama Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 4/09, 12/25) čl. 33 st. 3:
  'Pored uvjeta iz stavka (1) ovog članka županijski inspektor mora imati najmanje tri godine radnog staža u struci … i
  druge uvjete ukoliko je to posebnim propisom predviđeno.' The cantonal pharmaceutical inspector is one of these
  inspectors (čl. 36 tač. p). The federal pharmacy law is a special regulation that sets such conditions for exactly this
  inspector ('federalnog i kantonalnog farmaceutskog inspektora').
* The same law čl. 33 st. 1, with Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj
  (16/08, 7/09, 8/12, 8/13) čl. 28: the general conditions of the civil service (citizenship, age, health, no dismissal, no
  confirmed indictment …), which čl. 57 st. 3 does not mention and which apply to the inspector all the same.
Neither law was in the corpus when the candidate was recorded.

So even if čl. 57 st. 3 is read as a permission, it permits only persons who also meet the conditions of special
regulations, and nobody it permits is barred by the federal law (`no_collision_permission`). The two collide only if the
cantonal list is taken as complete (`collide_if_complete`), which čl. 33 excludes.

The candidate's argument was that 'zdravstvenog usmjerenja' would have no effect if only pharmacists were admitted. It
keeps an effect: it is the cantonal minimum, which the narrower federal condition satisfies (a pharmacy faculty is a health
faculty, ŽZH Zakon o zdravstvenoj zaštiti čl. 115 st. 2). Contrast BIH-0799, where a cantonal article regulates
the case the federal law forbids.

What the rejection rests on: 'posebnim propisom' in čl. 33 st. 3 includes a federal regulation. The text does not limit
it to cantonal ones. If it were so limited, `no_collision_permission` would not apply, and `no_collision` still would.

Modelling choices.
* Situation: the post to be filled. Conduct: the person who does the work, described by the qualifications the articles name.
* The cantonal inspections law is written into the permission reading only; its own conditions are met by the person of
  `both` as well (`both_meets_inspections_law`).
-/

namespace BihLaw.Findings.Bih0921

/-- The field of a person's education. -/
inductive Field where
  /-- Pharmacy: 'farmaceutske struke'. -/
  | pharmacy
  /-- Medicine, dentistry or health studies. -/
  | otherHealth
  | notHealth
  deriving DecidableEq, Repr

/-- 'zdravstvenog usmjerenja': pharmacy included (ŽZH Zakon o zdravstvenoj zaštiti čl. 115 st. 2). -/
def Field.isHealth : Field → Bool
  | .notHealth => false
  | _ => true

/-- The inspector's post. -/
inductive Post where
  /-- Pharmaceutical inspector of the Županija Zapadnohercegovačka. -/
  | zzh
  | otherCanton
  | federal
  deriving DecidableEq, Repr

/-- The person who does the inspector's work. -/
structure Person where
  field : Field
  /-- 'visoka stručna sprema'. -/
  universityDegree : Bool
  /-- 'položen stručni ispit' in the profession. -/
  professionalExam : Bool
  /-- 'položen ispit za državne službenike'. -/
  civilServiceExam : Bool
  /-- Years of work in the profession. -/
  years : Nat
  /-- 'poseban stručni ispit za farmaceutskog inspektora'. -/
  inspectorExam : Bool
  /-- The general conditions of the cantonal civil service law čl. 28. -/
  generalConditions : Bool
  deriving DecidableEq, Repr

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o ljekarničkoj djelatnosti",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21", article := "čl. 57 st. 3" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o apotekarskoj djelatnosti",
    gazette := "Službene novine Federacije BiH 40/10", article := "čl. 59 st. 4" }

/-- The qualifications of cantonal čl. 57 st. 3. -/
def MeetsCantonal (p : Person) : Prop :=
  p.universityDegree = true ∧ p.field.isHealth = true ∧ p.professionalExam = true ∧ p.civilServiceExam = true ∧
    3 ≤ p.years

/-- The qualifications of federal čl. 59 st. 4. -/
def MeetsFederal (p : Person) : Prop :=
  p.universityDegree = true ∧ p.field = .pharmacy ∧ p.professionalExam = true ∧ 3 ≤ p.years ∧ p.inspectorExam = true

/-- Cantonal čl. 57 st. 3: 'Poslove županijskog farmaceutskog inspektora može obavljati osoba s visokom stručnom spremom
zdravstvenog usmjerenja, položenim stručnim ispitom u struci, položenim ispitom za državne službenike i tri godine radnog
staža u struci.' Read as the qualifications the person must have. -/
def cantonalQualifications : Norm Post Person :=
  { source := cantonSource
    enacted := 20210408
    scope := fun s => s = .zzh
    deontic := .duty fun _ p => MeetsCantonal p }

/-- Federal čl. 59 st. 4: 'Poslove federalnog i kantonalnog farmaceutskog inspektora može obavljati lice s visokom stručnom
spremom farmaceutske struke, položenim stručnim ispitom, tri godine radnog iskustva u struci, te položenim posebnim
stručnim ispitom za farmaceutskog inspektora.' For the federal post and every cantonal one. -/
def federalQualifications : Norm Post Person :=
  { source := fbihSource
    enacted := 20100722
    scope := fun _ => True
    deontic := .duty fun _ p => MeetsFederal p }

/-- A pharmacist with every exam, three years of work and the general conditions. -/
def both : Person :=
  { field := .pharmacy, universityDegree := true, professionalExam := true, civilServiceExam := true, years := 3,
    inspectorExam := true, generalConditions := true }

/-- The conditions of the cantonal inspections law čl. 33 st. 1 and 3: those of the civil service law, three years in the
profession, and those of special regulations, here federal čl. 59 st. 4. -/
def MeetsInspectionsLaw (p : Person) : Prop :=
  p.generalConditions = true ∧ 3 ≤ p.years ∧ MeetsFederal p

theorem both_meets_inspections_law : MeetsInspectionsLaw both := by
  simp [MeetsInspectionsLaw, MeetsFederal, both]

/-- Appointing that pharmacist honours both laws, whatever the post. -/
theorem no_collision (s : Post) : ¬ Collide cantonalQualifications federalQualifications s :=
  fun ⟨_, _, h⟩ => h both ⟨by simp [MeetsCantonal, Field.isHealth, both], by simp [MeetsFederal, both]⟩

/-- So no situation is a genuine conflict: the rejection of BIH-0921. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt cantonalQualifications federalQualifications s :=
  fun s h => no_collision s h.1

/-- Both norms govern the cantonal post (the theorem above is not vacuous). -/
theorem both_apply : cantonalQualifications.applies .zzh ∧ federalQualifications.applies .zzh :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial⟩

/-- Čl. 57 st. 3 read as a permission, together with the inspections law čl. 33: it permits a person who meets its own
list and the further conditions čl. 33 st. 1 and 3 require. -/
def cantonalPermission : Norm Post Person :=
  { cantonalQualifications with deontic := .permission fun _ p => MeetsCantonal p ∧ MeetsInspectionsLaw p }

/-- On the permission reading too, everybody the canton admits is admitted by the federal law. -/
theorem no_collision_permission (s : Post) : ¬ Collide cantonalPermission federalQualifications s :=
  fun ⟨_, _, _, ⟨_, hi⟩, hn⟩ => hn hi.2.2

/-- The candidate's reading, not taken: čl. 57 st. 3 permits everybody who meets its list, and nothing else is asked. -/
def cantonalCompleteList : Norm Post Person :=
  { cantonalQualifications with deontic := .permission fun _ p => MeetsCantonal p }

/-- A doctor of medicine without the special exam. -/
def doctor : Person :=
  { both with field := .otherHealth, inspectorExam := false }

/-- What the rejection rests on: were the cantonal list complete, the doctor would be admitted by one law and barred by
the other. -/
theorem collide_if_complete : Collide cantonalCompleteList federalQualifications .zzh :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, doctor,
    by simp [MeetsCantonal, Field.isHealth, doctor, both], fun h => Field.noConfusion h.2.1⟩

end BihLaw.Findings.Bih0921
