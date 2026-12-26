import BihLaw.Defeasible

/-!
# BIH-3007, second formalization (MH-2380)

Written from the claim and the articles alone. Zakon o lokalnoj samoupravi (Kanton Sarajevo) čl. 28 st. 1 has the
municipal council elect the municipal mayor; Ustav Kantona Sarajevo čl. 37 st. 3 has the voters elect the mayor in
direct and secret elections.
-/

namespace BihLaw.Findings.Bih3007CrossCheck

/-- Whose head of the executive is elected. The City of Sarajevo is a unit of local self-government of its own (law
čl. 2 st. 2) with a mayor ("gradonačelnik") whom the city council elects (Constitution čl. 4c st. 2). -/
inductive Unit where
  | municipality
  | city
  deriving Repr, DecidableEq

/-- Why there is an election: the term of four years has run out, or the office fell vacant earlier. -/
inductive Occasion where
  | endOfTerm
  | vacancy
  deriving Repr, DecidableEq

structure Situation where
  /-- The unit lies in Kanton Sarajevo (law čl. 1). -/
  inKantonSarajevo : Bool
  unit : Unit
  occasion : Occasion
  /-- Number of elected councillors ("izabranih općinskih vijećnika"). -/
  councillors : Nat
  deriving Repr, DecidableEq

/-- Whose votes make the mayor. "Bira" names the one that decides, so an election has one elector. -/
inductive Elector where
  | council
  | voters
  deriving Repr, DecidableEq

/-- How the mayor is elected. -/
structure Election where
  elector : Elector
  /-- Votes for the elected candidate. -/
  votesFor : Nat
  /-- The voters vote themselves, without an intermediary ("neposrednim"). -/
  direct : Bool
  secret : Bool
  /-- Held over the whole municipality ("na cijelom području općine"). -/
  wholeTerritory : Bool
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o lokalnoj samoupravi"
    gazette := "Službene novine Kantona Sarajevo 22/00 – prečišćeni tekst (19/97, 14/00)"
    article := "čl. 28 st. 1" }

def constitutionSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17"
    article := "čl. 37 st. 3" }

/-- Zakon o lokalnoj samoupravi čl. 28 st. 1: "Općinskog načelnika bira Općinsko vijeće većinom glasova izabranih
općinskih vijećnika, na način i po postupku utvrđenom poslovnikom vijeća, u skladu sa statutom općine." The rules of
procedure and the statute settle the manner, not who elects. Čl. 33 st. 1 repeats the rule for a vacancy ("Općinsko
vijeće izabrat će novog općinskog načelnika"). Čl. 54 applies the law to the City only where the Constitution does not
provide otherwise; the City is left out here. No clause gives way to the Constitution or to another law. -/
def byCouncil : Norm Situation Election :=
  { source := lawSource
    scope := fun s => s.inKantonSarajevo = true ∧ s.unit = .municipality
    deontic := .duty fun s c => c.elector = .council ∧ s.councillors < 2 * c.votesFor }

/-- Ustav Kantona Sarajevo čl. 37 st. 3: "Općinske vijećnike i općinskog načelnika biraju, demokratskim putem, birači
na neposrednim i tajnim izborima na cijelom području općine, na način utvrđen zakonom." The law it refers to settles
the manner ("na način"), not the elector, so the reference is no clause that gives way to čl. 28. -/
def byVoters : Norm Situation Election :=
  { source := constitutionSource
    scope := fun s => s.inKantonSarajevo = true ∧ s.unit = .municipality
    deontic := .duty fun _ c =>
      c.elector = .voters ∧ c.direct = true ∧ c.secret = true ∧ c.wholeTerritory = true }

/-- A municipality of Kanton Sarajevo with 31 councillors whose mayor's term has run out. -/
def witness : Situation :=
  { inKantonSarajevo := true, unit := .municipality, occasion := .endOfTerm, councillors := 31 }

/-- In every election of a municipal mayor in the canton, also after a vacancy, the two collide and nothing settles it. -/
theorem genuineAt (s : Situation) (hk : s.inKantonSarajevo = true) (hu : s.unit = .municipality) :
    GenuineConflictAt byCouncil byVoters s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hk, hu⟩, Norm.applies_of_no_exceptions rfl ⟨hk, hu⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h1 : c.elector = .council := h.1.1
  have h2 : c.elector = .voters := h.2.1
  rw [h1] at h2
  cases h2

/-- **BIH-3007.** The witness is a municipality of Kanton Sarajevo electing its mayor at the end of the term. Čl. 28
st. 1 of the law has the council elect the mayor, čl. 37 st. 3 of the Constitution the voters: one mayor cannot be
elected by both. The law is below the Constitution, which decides what to apply but does not cure the law. -/
theorem conflict : GenuineConflict byCouncil byVoters := ⟨witness, genuineAt witness rfl rfl⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails byVoters byCouncil witness :=
  (superior_beats_posterior (a := byVoters) (b := byCouncil) (s := witness) (by rfl) (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)).2

/-- FBiH Zakon o principima lokalne samouprave (49/06) čl. 58 st. 4: "Stupanjem na snagu ovog zakona prestaju da važe
odredbe kantonalnih zakona o lokalnoj samoupravi … koje su u suprotnosti sa odredbama ovog zakona." No article of that
law says who elects the mayor (čl. 13 st. 2 does not list it among the council's tasks, but leaves room for others set
by law), so čl. 28 st. 1 is not read as contrary to it. This is the reading not taken. -/
def endedByFederalLaw : Exception Situation :=
  { source := { jurisdiction := .fbih, rank := .law
                act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
                gazette := "Službene novine Federacije BiH 49/06", article := "čl. 58 st. 4" }
    holds := fun _ => True }

/-- Control: were čl. 28 st. 1 ended by the federal law, nothing would collide. -/
theorem no_conflict_if_ended :
    ¬ GenuineConflict { byCouncil with exceptions := [endedByFederalLaw] } byVoters := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨endedByFederalLaw, by simp, trivial⟩) h

end BihLaw.Findings.Bih3007CrossCheck
