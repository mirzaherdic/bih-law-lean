import BihLaw.Defeasible

/-!
# BIH-3268, cross-check (MH-2416): the council elects the mayor by law, the voters by the Constitution of Kanton 10

Second, independent formalization, written from the claim and the articles in `corpus/` only.

The Zakon o lokalnoj samoupravi is still printed so and was not amended on this point. The FBiH framework law 49/06, čl. 58 st. 4, ended
the provisions of cantonal laws on local self-government 'koje su u suprotnosti sa odredbama ovog zakona'. Its own articles say nothing on
who elects the mayor (čl. 12 to 23 name the mayor's tasks and relations with the council only), so nothing in it is contrary to this provision and it did not end it.
The FBiH law 19/08 (čl. 4 st. 1) has the mayor elected directly too; it repeals no cantonal law (čl. 13).

Čl. 62 c) of the same constitution also gives the election to the council (BIH-3252). It supports the law's rule but does not remove
čl. 67: the law can follow only one of the two, and against čl. 67 it collides.
-/

namespace BihLaw.Findings.Bih3268CrossCheck

/-- Who elects. -/
inductive Elector where
  | council
  | voters
  deriving Repr, DecidableEq

/-- How a mayor is elected. -/
structure Election where
  by_ : Elector
  direct : Bool
  secret : Bool
  /-- Two thirds of the elected councillors voted for the mayor. -/
  twoThirds : Bool
  deriving Repr, DecidableEq

/-- The election of a mayor. Every condition the articles write is here: a unit of local self-government of the canton that is an
'općina'. A regular election and one after a vacancy are treated alike by both. -/
structure Situation where
  /-- An 'općina' in the territory of the canton (a 'grad' has a 'gradonačelnik', whom the articles do not name). -/
  municipalityOfCanton : Bool
  /-- The office was vacant before the end of a term. -/
  afterVacancy : Bool
  deriving Repr, DecidableEq

def art21 : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o lokalnoj samoupravi"
    gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05"
    article := "čl. 21 st. 2" }

def art67 : Source :=
  { jurisdiction := .canton "10", rank := .constitution
    act := "Ustav Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)"
    article := "čl. 67" }

/-- Čl. 21 st. 2: 'Općinskog načelnika bira općinsko vijeće dvotrećinskom većinom glasova izabranih općinskih vijećnika, na način i po
postupku utvrđenom poslovnikom vijeća u skladu sa statutom općine.' Čl. 22 item 2 and, for a vacancy, čl. 21 st. 4 say the same. The
manner set by the rules of procedure adds nothing on who elects. In force since 4 April 1998. -/
def byCouncil : Norm Situation Election where
  source := art21
  enacted := 19980404
  scope := fun s => s.municipalityOfCanton = true
  deontic := .duty fun _ e => e.by_ = .council ∧ e.twoThirds = true

/-- Čl. 67 (as replaced by Amendment IV, 9/04): 'Općinskog načelnika biraju demokratskim putem, birači na neposrednim i tajnim izborima na
način utvrđen zakonom.' The law sets the manner of the election by the voters; it is not left to the law who elects, so this is no
`yields`. -/
def byVoters : Norm Situation Election where
  source := art67
  scope := fun s => s.municipalityOfCanton = true
  deontic := .duty fun _ e => e.by_ = .voters ∧ e.direct = true ∧ e.secret = true

/-- A regular election of the mayor in a municipality of the canton. -/
def witness : Situation := { municipalityOfCanton := true, afterVacancy := false }

/-- Witness: the election of the mayor of any municipality of the canton. The law has the council elect by two thirds, the constitution
the voters in direct and secret elections. The constitution ranks higher, which does not settle the pair but makes the law's rule
unconstitutional. -/
theorem conflict : GenuineConflict byCouncil byVoters := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  intro e h
  have h1 : e.by_ = .council := h.1.1
  have h2 : e.by_ = .voters := h.2.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3268CrossCheck
