import BihLaw.Defeasible

/-!
# BIH-1030, cross-check: who may be director of a preschool institution (Goražde)

Second formalization, written from the claim and the articles only (MH-1212).
-/

namespace BihLaw.Findings.Bih1030CrossCheck

/-- Where the institution works. The state law binds every education authority and every registered
institution in BiH (čl. 3), the cantonal law the area of the canton (čl. 1 st. 1). -/
inductive Place where
  | bpkGorazde
  | elsewhereInBiH
  | abroad
  deriving DecidableEq

/-- The field of the candidate's degree. -/
inductive Field where
  | preschoolEducation
  | pedagogy
  | specialPedagogy
  | psychology
  /-- a faculty of the humanities in none of the four fields above -/
  | otherHumanities
  /-- a faculty of the social sciences in none of the four fields above -/
  | otherSocial
  | other
  deriving DecidableEq

/-- A proposed appointment of a director of a preschool institution, public or private (state law
čl. 53 st. 2, cantonal law čl. 76 st. 2). -/
structure Appointment where
  place : Place
  /-- 'opći uvjeti' of employment are met -/
  generalConditions : Bool
  /-- VII stupanj stručne spreme, or the II or III Bologna cycle -/
  degreeVIIorSecondCycle : Bool
  field : Field
  /-- full years of work after the degree -/
  yearsAfterDegree : Nat
  /-- 'položen stručni ispit za obavljanje odgojno-obrazovnog rada' -/
  professionalExam : Bool
  /-- the candidate is a teacher of preschool education ('nastavnik predškolskog odgoja i obrazovanja') -/
  preschoolTeacher : Bool

inductive Conduct where
  | appoint
  | refuse
  deriving DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14"
    article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07"
    article }

/-- Cantonal čl. 57 st. 3: the person 'naročito se ističe svojim radom …'. -/
def outstandingWork : OpenTerm Appointment :=
  { term := "naročito se ističe svojim radom u organizaciji odgojno-obrazovne djelatnosti, pedagoškoj teoriji i praksi"
    source := cantonSource "čl. 57 st. 3"
    decidedBy := "the governing board that appoints the director (čl. 58 st. 3), or the founder of a private institution (čl. 57 st. 4)"
    why := "an evaluation of the candidate's work, for which the law gives no measure" }

/-- State čl. 37 st. 2, second sentence: 'istaknuti, u praksi dokazani nastavnik'. -/
def outstandingTeacher : OpenTerm Appointment :=
  { term := "istaknuti, u praksi dokazani"
    source := stateSource "čl. 37 st. 2"
    decidedBy := "the governing board (čl. 37 st. 1), or the founder of a private institution (čl. 37 st. 4)"
    why := "an evaluation of the teacher's work, for which the law gives no measure" }

/-- Cantonal law čl. 57 st. 2: 'Za direktora predškolske ustanove može biti imenovana osoba koja osim općih
uvjeta, ima najmanje VII stupanj stručne spreme, odnosno II ili III ciklus bolonjskog visokoobrazovnog procesa i
ispunjava uvjete iz oblasti predškolskog odgoja i obrazovanja, fakultet humanističkog smijera ili fakultet
društvenog smjera'; st. 3: 'mora imati najmanje 5 godina radnog iskustva nakon sticanja odgovarajuće stručne
spreme, a naročito se ističe svojim radom … i ima položen stručni ispit za obavljanje odgojno-obrazovnog rada'.
The three fields are read as alternatives, joined by the comma and 'ili'. The day of entry into force is that of
7/14, which wrote the article (8. 5. 2014). -/
def canton : Norm Appointment Conduct :=
  { source := cantonSource "čl. 57 st. 2"
    enacted := 20140508
    scope := fun s => s.place = .bpkGorazde ∧ s.generalConditions = true ∧ s.degreeVIIorSecondCycle = true ∧
      s.field ≠ .other ∧ 5 ≤ s.yearsAfterDegree ∧ s.professionalExam = true ∧ outstandingWork.Holds s
    deontic := .permission fun _ c => c = .appoint }

/-- State law čl. 37 st. 2: 'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti
predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije.' Exception, second sentence: 'Izuzetno, za
direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani nastavnik predškolskog odgoja i
obrazovanja.' It binds the cantons' authorities and the institutions (čl. 3: 'obavezni su primjenjivati i
poštivati principe i norme utvrđene ovim zakonom'), and the cantons had to align their laws (čl. 51). -/
def state : Norm Appointment Conduct :=
  { source := stateSource "čl. 37 st. 2"
    enacted := 20071121
    scope := fun s => s.place ≠ .abroad
    exceptions := [{ source := stateSource "čl. 37 st. 2"
                     holds := fun s => s.preschoolTeacher = true ∧ outstandingTeacher.Holds s }]
    deontic := .duty fun s c => c = .appoint →
      s.degreeVIIorSecondCycle = true ∧
        (s.field = .preschoolEducation ∨ s.field = .pedagogy ∨ s.field = .specialPedagogy ∨
          s.field = .psychology) }

/-- A graduate of a social sciences faculty (say, a social worker employed as a professional associate, cantonal
čl. 47 st. 2), six years after the degree and with the professional examination, who is not a preschool teacher. -/
def witness : Appointment :=
  { place := .bpkGorazde, generalConditions := true, degreeVIIorSecondCycle := true, field := .otherSocial
    yearsAfterDegree := 6, professionalExam := true, preschoolTeacher := false }

/-- If the board finds that the candidate stands out by their work (cantonal čl. 57 st. 3), the cantonal law lets it
appoint the social worker of `witness`. The state law forbids it: the degree is in none of its four fields, and the
exception is for preschool teachers only. No clause gives way: čl. 3 of the cantonal law names the framework law
as a basis of the authorities' work and does not say that the cantonal norm yields where the two differ. -/
theorem conflict (h : Determined [outstandingWork] witness) : GenuineConflict canton state := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, rfl, by decide, by decide, rfl, h _ (List.mem_singleton.2 rfl)⟩
  · refine ⟨by show witness.place ≠ .abroad; decide, ?_⟩
    intro e he hh
    cases List.mem_singleton.1 he
    exact absurd hh.1 (by decide)
  · exact ⟨.appoint, rfl, fun hd => absurd (hd rfl).2 (by decide)⟩

end BihLaw.Findings.Bih1030CrossCheck
