import BihLaw.Defeasible

/-!
# BIH-1201, cross-check (MH-1252)

Who appoints the director of a private preschool institution in Kanton Sarajevo. Written from the claim and the articles
only, without the first module.

* Kanton Sarajevo, Zakon o predškolskom odgoju i obrazovanju, čl. 48 st. 1: the governing board, after a public
  competition, with the founder's consent.
* State, Okvirni zakon o predškolskom odgoju i obrazovanju, čl. 37 st. 4: the founder.
-/

namespace BihLaw.Findings.Bih1201CrossCheck

/-- How the institution was founded (KS čl. 19). -/
inductive Oblik where
  /-- St. 1: 'Predškolsku ustanovu kao ustanovu … može osnovati domaće i strano pravno i fizičko lice'. -/
  | kaoUstanova
  /-- St. 2: 'Predškolska ustanova kao javna ustanova', by a municipal council, the City Council or the Assembly. -/
  | kaoJavnaUstanova
  deriving DecidableEq

/-- The appointment of a director of a preschool institution. -/
structure Imenovanje where
  /-- The institution is registered for preschool education in Kanton Sarajevo (KS čl. 3; state čl. 3). -/
  registriranaUKantonuSarajevo : Bool
  oblik : Oblik
  /-- Private in the sense of state čl. 18 st. 3: founded by a domestic or foreign natural or legal person, and not by
  the competent education authorities (st. 2). -/
  privatna : Bool

inductive Organ where
  | upravniOdbor
  | osnivac
  | drugi
  deriving DecidableEq

/-- How the director is appointed: the body whose act the appointment is, and what precedes it. -/
structure Postupak where
  imenuje : Organ
  javniKonkurs : Bool
  saglasnostOsnivaca : Bool

def ksIzvor (article : String) : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .law
  act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo"
  gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22"
  article := article

def bihIzvor (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
  gazette := "Službeni glasnik BiH 88/07"
  article := article

/-- KS čl. 48 st. 1: 'Direktora predškolske ustanove kao ustanove, imenuje i razrješava upravni odbor predškolske
ustanove, na osnovu javnog konkursa uz saglasnost osnivača.' 'Kao ustanove' is the form of čl. 19 st. 1; public
institutions fall under st. 2 (the board, on the Ministry's proposal, with the Government's consent). -/
def ks : Norm Imenovanje Postupak where
  source := ksIzvor "čl. 48 st. 1"
  enacted := 20080801
  scope := fun s => s.registriranaUKantonuSarajevo = true ∧ s.oblik = .kaoUstanova
  deontic := .duty fun _ c =>
    c.imenuje = .upravniOdbor ∧ c.javniKonkurs = true ∧ c.saglasnostOsnivaca = true

/-- State čl. 37 st. 4: 'Direktora privatne predškolske ustanove imenuje osnivač.' The special rule beside st. 1 (the
board appoints, by a procedure the cantons set), whose reference to cantonal rules st. 4 does not repeat. It binds the
canton and its institutions (čl. 3, čl. 51), private ones expressly (čl. 53 st. 2: 'Odredbe ovog zakona odnose se i na
privatne predškolske ustanove'). -/
def okvirni : Norm Imenovanje Postupak where
  source := bihIzvor "čl. 37 st. 4"
  enacted := 20071121
  scope := fun s => s.registriranaUKantonuSarajevo = true ∧ s.privatna = true
  deontic := .duty fun _ c => c.imenuje = .osnivac

/-- Witness: a kindergarten a natural person founded in Kanton Sarajevo under čl. 19 st. 1. It is an 'ustanova' that is
not a public one, so KS čl. 48 st. 1 has its board appoint the director; it is private, so state čl. 37 st. 4 has the
founder do so. The founder's consent to the board's decision is not the founder's appointment, and one appointment has
one appointing body. The laws belong to different legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict ks okvirni := by
  refine ⟨⟨true, .kaoUstanova, true⟩, ⟨?_, ?_, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · intro c hc
    have h : Organ.upravniOdbor = Organ.osnivac := Eq.trans (Eq.symm hc.1.1) hc.2
    cases h

end BihLaw.Findings.Bih1201CrossCheck
