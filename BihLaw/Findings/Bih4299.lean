import BihLaw.Defeasible

/-!
# BIH-4299: spa treatment to continue the treatment of a wound outside hospital: a right (čl. 19 st. 1, 2, čl. 20 st. 1) vs only after hospital (čl. 19 st. 4), Unsko-sanski kanton

Law: Zakon o dopunskim pravima branilaca i članova njihovih porodica (Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23,
15/25, 13/26), consolidated by the project, not an official text. Formalized in MH-3740.

Proved on a reading the text leaves open. The paragraphs stand in one article since 31/20.

The readings, each a control:
* St. 4 gives a further right, after any hospital treatment. Čl. 20 st. 1 speaks for it: for the persons of 'stav (2) i (4)' it names the continued
  treatment of a wound 'ili' the continuation of hospital treatment. Nothing collides (`no_collision_if_further_right`,
  `no_collision_if_other_cases`). Against it: 'isključivo', and st. 4 names the same persons without saying for which illness.
* St. 4 is the rule for the spa resort within the cases of st. 2, which keeps the other institutions: it prevails (`settled_if_limit_within_st2`).
* The right of st. 2 in a spa resort compared alone: it prevails (`settled_if_right_in_spa_alone`).
No words choose between them.

Modelling choice: war invalids are left out of the situations, since st. 3 has their own rule 'bez obzira na medicinske indikacije'.
-/

namespace BihLaw.Findings.Bih4299

/-- A provision of the cantonal law on the supplementary rights of veterans. -/
def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica",
    gazette := "Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26", article }

/-- Where the treatment is carried out (čl. 19 st. 2, 4). -/
inductive Place where
  /-- 'banjsko lječilište', an institution that uses a natural factor -/
  | spaResort
  /-- 'ustanove i privredna društva osnovana za liječenje (medicinska rehabilitacija)' -/
  | otherInstitution
  deriving DecidableEq, Repr

/-- A person of čl. 2 or 3, not a war invalid, who asks for spa treatment (medical rehabilitation). -/
structure Patient where
  /-- It is necessary 'kao nastavak liječenja od zadobijene rane, povrede, ozljede ili bolesti' that is a listed indication. -/
  continuesWoundTreatment : Bool
  /-- It continues treatment in hospital. -/
  continuesHospital : Bool
  /-- A specialist has recommended it and the minister's commission has decided for it (st. 5). -/
  recommended : Bool
  /-- The person can have the treatment on another ground. -/
  otherGround : Bool
  place : Place
  deriving Repr

inductive Decision where
  | granted
  | refused
  deriving DecidableEq, Repr

/-- Čl. 45 st. 1: "Prava utvrđena ovim Zakonom, ne mogu ostvariti osobe kojima je ostvarivanje istih omogućeno po drugom pravnom osnovu." -/
def otherGroundBar : Exception Patient :=
  { source := lawSrc "čl. 45 st. 1", holds := fun s => s.otherGround = true }

/-- The cases of st. 2, decided under st. 5. -/
def WoundCase (s : Patient) : Prop := s.continuesWoundTreatment = true ∧ s.recommended = true

/-- Čl. 19 st. 1, 2: "Lice iz člana 2. i 3. ovog Zakona, na način propisan ovim Zakonom, ima pravo na banjsko liječenje (medicinska
rehabilitacija)." "Banjsko liječenje (medicinska rehabilitacija) prema ovom Zakonu, podrazumijeva liječenje koje je neophodno kao nastavak
liječenja od zadobijene rane, povrede, ozljede ili bolesti koje su propisane kao indikacije za to liječenje …" Čl. 20 st. 1 repeats it
beside 'ili kao nastavak bolničkog liječenja'. -/
def spaRight (scope : Patient → Prop) : Norm Patient Decision :=
  { source := lawSrc "čl. 19 st. 1 i 2, čl. 20 st. 1", scope, exceptions := [otherGroundBar]
    deontic := .permission fun _ c => c = .granted }

def woundRight : Norm Patient Decision := spaRight WoundCase

/-- Čl. 19 st. 4: "Lice iz člana 2. i 3. ovog Zakona, ima pravo na medicinsku rehaliblitaciju u banjskom lječilištu isključivo kao nastavak
bolničkog liječenja, pod uslovom da to pravo ne može ostvariti po drugom osnovu." Read as the rule for every stay in a spa resort. -/
def hospitalOnly (scope : Patient → Prop) : Norm Patient Decision :=
  { source := lawSrc "čl. 19 st. 4", scope
    deontic := .duty fun s c => c = .granted → s.continuesHospital = true ∧ s.otherGround = false }

def InSpa (s : Patient) : Prop := s.place = .spaResort

def witness : Patient := ⟨true, false, true, false, .spaResort⟩

/-- The witness in words: a demobilised veteran, not a recognised invalid, whose war wound is treated by a specialist outside hospital; the
specialist recommends a spa resort and the commission agrees. The treatment continues the treatment of a wound, so st. 1 and 2 give it;
it does not continue a stay in hospital, so st. 4 does not let it be given in a spa resort. St. 2 also covers other institutions and st. 4
also other illnesses, so neither is the narrower rule. -/
theorem conflict : GenuineConflict woundRight (hospitalOnly InSpa) := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, .granted, rfl, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false, true, false, .otherInstitution⟩) ⟨rfl, rfl⟩ (by intro h; cases h))
      (not_moreSpecific_of (t := ⟨false, false, true, false, .spaResort⟩) rfl (fun h => absurd h.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro e he
    cases he with
    | head => intro h; cases h
    | tail _ h => cases h
  · intro h
    exact absurd (h rfl).1 (by decide)

/-! ## Controls -/

/-- After a stay in hospital nothing collides. -/
theorem no_collision_after_hospital (s : Patient) (h : s.continuesHospital = true) :
    ¬ Collide woundRight (hospitalOnly InSpa) s := by
  intro ⟨ha, _, _, _, hn⟩
  refine hn fun _ => ⟨h, ?_⟩
  cases ho : s.otherGround with
  | false => rfl
  | true => exact absurd ho (ha.2 otherGroundBar (List.Mem.head _))

/-- St. 4 as a further right beside st. 2. -/
def furtherRight : Norm Patient Decision :=
  { source := lawSrc "čl. 19 st. 4", scope := fun s => s.continuesHospital = true ∧ s.otherGround = false ∧ InSpa s
    deontic := .permission fun _ c => c = .granted }

theorem no_collision_if_further_right (s : Patient) : ¬ Collide woundRight furtherRight s := fun h => h.2.2

/-- St. 4 as a limit only for treatment that does not continue the treatment of a wound (the two limbs of čl. 20 st. 1). -/
theorem no_collision_if_other_cases (s : Patient) :
    ¬ Collide woundRight (hospitalOnly fun s => InSpa s ∧ s.continuesWoundTreatment = false) s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.continuesWoundTreatment = true := ha.1.1
  have h2 : s.continuesWoundTreatment = false := hb.1.2
  rw [h1] at h2; cases h2

/-- St. 4 as the rule for the spa resort within st. 2: narrower, so it prevails. -/
theorem settled_if_limit_within_st2 : Settled (hospitalOnly fun s => WoundCase s ∧ InSpa s) woundRight :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, false, true, false, .otherInstitution⟩, ⟨rfl, rfl⟩, by intro h; exact absurd h.2 (by intro h; cases h)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The right of st. 2 in a spa resort, compared alone: narrower than st. 4 on every illness, so it prevails. -/
theorem settled_if_right_in_spa_alone : Settled (spaRight fun s => WoundCase s ∧ InSpa s) (hospitalOnly InSpa) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ⟨false, false, true, false, .spaResort⟩, rfl, fun h => absurd h.1.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4299
