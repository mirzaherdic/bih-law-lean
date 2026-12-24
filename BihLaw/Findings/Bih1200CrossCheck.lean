import BihLaw.Defeasible

/-!
# BIH-1200, cross-check (MH-1252)

Who may be director of a preschool institution in Kanton Sarajevo. Written from the claim and the articles only,
without the first module.

* Kanton Sarajevo, Zakon o predškolskom odgoju i obrazovanju, čl. 48 st. 4 and 5: a person with a degree of level VII
  in preschool education, of a faculty of humanities, or of a faculty of social sciences, with the experience of st. 5.
* State, Okvirni zakon o predškolskom odgoju i obrazovanju, čl. 37 st. 2: a degree in preschool education, pedagogy,
  special pedagogy or psychology; exceptionally an outstanding preschool teacher.
-/

namespace BihLaw.Findings.Bih1200CrossCheck

/-- What the candidate's degree is in, as far as the two provisions tell degrees apart. The humanities and social
sciences rows are the faculties of these fields whose degree is in none of the four fields of čl. 37 st. 2. -/
inductive Oblast where
  | predskolskiOdgoj
  | pedagogija
  | specijalnaPedagogija
  | psihologija
  | drugaHumanisticka
  | drugaDrustvena
  | ostalo
  deriving DecidableEq

/-- The appointment of a given candidate as director of a preschool institution. -/
structure Imenovanje where
  /-- The institution is registered for preschool education in Kanton Sarajevo (KS čl. 3; state čl. 3). -/
  registriranaUKantonuSarajevo : Bool
  /-- Public institution; otherwise private (state čl. 18 st. 1, čl. 53 st. 2; KS čl. 19). -/
  javna : Bool
  /-- 'osim općih uslova' (KS čl. 48 st. 4). -/
  opciUslovi : Bool
  /-- Level of the degree (7 = VII stepen). -/
  stepen : Nat
  oblast : Oblast
  /-- Years of work in upbringing and education with level VII or VI (KS čl. 48 st. 5). -/
  godineRadaUOdgojuIObrazovanju : Nat
  /-- 'položen stručni ispit za obavljanje odgojno-obrazovnog rada' (KS čl. 48 st. 5). -/
  strucniIspit : Bool
  /-- The candidate is a teacher of preschool education ('nastavnik predškolskog odgoja i obrazovanja'). -/
  nastavnikPredskolskogOdgoja : Bool

/-- Whether the candidate is appointed director. -/
inductive Postupak where
  | imenovan
  | nijeImenovan
  deriving DecidableEq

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

/-- KS čl. 48 st. 5: 'a naročito se ističe svojim radom u organizaciji odgojno-obrazovne djelatnosti, pedagoškoj
teoriji i praksi'. -/
def narocitoSeIstice : OpenTerm Imenovanje where
  term := "naročito se ističe svojim radom u organizaciji odgojno-obrazovne djelatnosti, pedagoškoj teoriji i praksi"
  source := ksIzvor "čl. 48 st. 5"
  decidedBy := "the governing board (upravni odbor) that appoints the director"
  why := "an evaluation of the candidate's work; the law gives no measure"

/-- State čl. 37 st. 2, second sentence: 'istaknuti, u praksi dokazani'. -/
def istaknutiDokazani : OpenTerm Imenovanje where
  term := "istaknuti, u praksi dokazani"
  source := bihIzvor "čl. 37 st. 2"
  decidedBy := "the body that appoints the director"
  why := "an evaluation of the teacher's work; the law gives no measure"

/-- Degrees KS čl. 48 st. 4 accepts: 'iz oblasti predškolskog odgoja i obrazovanja, fakultet humanističkog smjera ili
fakultet društvenog smjera'. The three are alternatives. Pedagogy, special pedagogy and psychology are read as
humanities or social sciences, which favours agreement. -/
def Oblast.ksPriznata : Oblast → Prop
  | .ostalo => False
  | _ => True

/-- Degrees state čl. 37 st. 2 accepts: 'iz oblasti predškolskog odgoja, pedagogije, specijalne pedagogije ili
psihologije'. -/
def Oblast.okvirnoPriznata : Oblast → Prop
  | .predskolskiOdgoj | .pedagogija | .specijalnaPedagogija | .psihologija => True
  | _ => False

/-- KS čl. 48 st. 4: 'Za direktora predškolske ustanove može biti imenovano lice koje, osim općih uslova, ima najmanje
VII stepen stručne spreme iz oblasti predškolskog odgoja i obrazovanja, fakultet humanističkog smjera ili fakultet
društvenog smjera.' St. 5: 'mora imati najmanje 5 godina radnog iskustva, a naročito se ističe … Potrebno radno
iskustvo podrazumijeva rad na poslovima odgoja i obrazovanja sa VII ili VI stepenom stručne spreme i položen stručni
ispit za obavljanje odgojno-obrazovnog rada.' Public and private institutions alike. -/
def ks : Norm Imenovanje Postupak where
  source := ksIzvor "čl. 48 st. 4 i 5"
  enacted := 20080801
  scope := fun s =>
    s.registriranaUKantonuSarajevo = true ∧ s.opciUslovi = true ∧ 7 ≤ s.stepen ∧ s.oblast.ksPriznata ∧
      5 ≤ s.godineRadaUOdgojuIObrazovanju ∧ s.strucniIspit = true ∧ narocitoSeIstice.Holds s
  deontic := .permission fun _ c => c = .imenovan

/-- State čl. 37 st. 2: 'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja,
pedagogije, specijalne pedagogije ili psihologije.' Exception, second sentence: 'Izuzetno, za direktora predškolske
ustanove može biti imenovan istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja.' It binds the
canton's institutions (čl. 3 'ustanove koje su … registrirane … obavezni su primjenjivati i poštivati principe i norme
utvrđene ovim zakonom'; čl. 51), private ones too (čl. 53 st. 2). -/
def okvirni : Norm Imenovanje Postupak where
  source := bihIzvor "čl. 37 st. 2"
  enacted := 20071121
  scope := fun s => s.registriranaUKantonuSarajevo = true
  exceptions := [{
    source := bihIzvor "čl. 37 st. 2, druga rečenica"
    holds := fun s => s.nastavnikPredskolskogOdgoja = true ∧ istaknutiDokazani.Holds s }]
  deontic := .duty fun s c => c = .imenovan → 7 ≤ s.stepen ∧ s.oblast.okvirnoPriznata

/-- A graduate of a faculty of social sciences (sociology, say) with eight years as a school teacher. -/
def sociolog : Imenovanje where
  registriranaUKantonuSarajevo := true
  javna := true
  opciUslovi := true
  stepen := 7
  oblast := .drugaDrustvena
  godineRadaUOdgojuIObrazovanju := 8
  strucniIspit := true
  nastavnikPredskolskogOdgoja := false

/-- Witness: a public preschool institution in Kanton Sarajevo and a sociology graduate with level VII, the
professional exam and eight years of teaching in a school, whose work the board finds outstanding. KS čl. 48 st. 4 and 5
allow the appointment. The degree is in none of the fields of state čl. 37 st. 2, and the candidate is no preschool
teacher, so the exception does not help: the state law forbids it. The laws belong to different legal orders and neither
yields to the other. -/
theorem conflict (h : Determined [narocitoSeIstice] sociolog) : GenuineConflict ks okvirni := by
  refine ⟨sociolog, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, by decide, trivial, by decide, rfl, h _ (List.mem_singleton.2 rfl)⟩
  · refine ⟨rfl, ?_⟩
    intro e he
    have := List.mem_singleton.1 he
    subst this
    intro hh
    exact absurd hh.1 (by decide)
  · exact ⟨.imenovan, rfl, fun hd => (hd rfl).2⟩

end BihLaw.Findings.Bih1200CrossCheck
