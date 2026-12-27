import BihLaw.Defeasible

/-!
# BIH-3252, cross-check (MH-2416): who elects the municipal mayor, čl. 62 c) against čl. 67 of the Constitution of Kanton 10

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Čl. 62 has stood unchanged since 1996. Amendment IV (9/04) replaced čl. 67, which now has the voters elect the mayor, and left čl. 62 c)
as it was. Both are provisions of one act, so the later amendment does not order them by *lex posterior*.

Reading of čl. 62: 'odgovorno je za … c) izbor i smjenjivanje općinskog načelnika'. The council elects; it does not only organise an
election. Item b) says 'organiziranje izbora' where organising is meant (for the president of the council), and c) names the election
together with the dismissal, a decision of the council. `no_collision_if_organising` shows that the conflict rests on this reading.
-/

namespace BihLaw.Findings.Bih3252CrossCheck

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

def art62 : Source :=
  { jurisdiction := .canton "10", rank := .constitution
    act := "Ustav Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)"
    article := "čl. 62 tač. c" }

def art67 : Source :=
  { jurisdiction := .canton "10", rank := .constitution
    act := "Ustav Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)"
    article := "čl. 67" }

/-- Čl. 62 tač. c: 'Općinsko vijeće odgovorno je za: … c) izbor i smjenjivanje općinskog načelnika'. No condition beyond the
municipality, no majority named. -/
def byCouncil : Norm Situation Election where
  source := art62
  scope := fun s => s.municipalityOfCanton = true
  deontic := .duty fun _ e => e.by_ = .council

/-- Čl. 67 (as replaced by Amendment IV, 9/04): 'Općinskog načelnika biraju demokratskim putem, birači na neposrednim i tajnim izborima na
način utvrđen zakonom.' The law sets the manner of the election by the voters; it is not left to the law who elects, so this is no
`yields`. -/
def byVoters : Norm Situation Election where
  source := art67
  scope := fun s => s.municipalityOfCanton = true
  deontic := .duty fun _ e => e.by_ = .voters ∧ e.direct = true ∧ e.secret = true

/-- A regular election of the mayor in a municipality of the canton. -/
def witness : Situation := { municipalityOfCanton := true, afterVacancy := false }

/-- Witness: the election of the mayor of any municipality of the canton. Čl. 62 c) gives it to the council, čl. 67 to the voters. The
conditions are the same, the act is the same, and no clause says which article applies. -/
theorem conflict : GenuineConflict byCouncil byVoters := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩
  intro e h
  have h1 : e.by_ = .council := h.1
  have h2 : e.by_ = .voters := h.2.1
  rw [h1] at h2
  cases h2

def fbihArt : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08 (amendments I–CIX; 18/03's Amendment LXXXVIII was deleted by Amendment XC, 63/03); not applied: 32/07 (correction of čl. VI.C st. 7), amendments CX–CXXX (79/22, correction 80/22) and CXXXI (31/23), ingested as their own acts)"
    article := "čl. VI.3 st. 3" }

/-- FBiH Constitution čl. VI.3 st. 3: 'Općinske vijećnike i općinskog načelnika biraju, demokratskim putem, birači na neposrednim i tajnim
izborima na cijelom području općine na način utvrđen zakonom.' It says for every municipality of the Federation what čl. 67 says
for the canton. -/
def fbihByVoters : Norm Situation Election where
  source := fbihArt
  scope := fun s => s.municipalityOfCanton = true
  deontic := .duty fun _ e => e.by_ = .voters ∧ e.direct = true ∧ e.secret = true

/-- Čl. 62 c) collides with the FBiH Constitution in the same case. -/
theorem conflict_fbih : GenuineConflict byCouncil fbihByVoters := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro e h
  have h1 : e.by_ = .council := h.1
  have h2 : e.by_ = .voters := h.2.1
  rw [h1] at h2
  cases h2

/-- The reading not taken: čl. 62 c) only makes the council see to it that an election is held, whoever votes. -/
def organising : Norm Situation Election := { byCouncil with deontic := .duty fun _ _ => True }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_organising (s : Situation) : ¬ Collide organising byVoters s := fun hc =>
  hc.2.2 { by_ := .voters, direct := true, secret := true, twoThirds := false } ⟨trivial, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih3252CrossCheck
