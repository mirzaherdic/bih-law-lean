import BihLaw.Defeasible

/-!
# BIH-1881, cross-check (MH-1709)

Second, independent formalization, written from the claim and the articles alone.

* Zakon o putnim ispravama BiH čl. 22 st. 1 tač. a: who is refused a travel document by a competent authority of
  BiH appeals to the Council of Ministers.
* Pravilnik (55/09) čl. 4: an appeal against the Ministry's decision goes to the Appeals Council at the Council of
  Ministers.

The two are different bodies. Zakon o upravnom postupku (29/02 … 53/16) names them apart: čl. 215 st. 1 has the
Appeals Council decide on appeals, čl. 214 st. 4 speaks of decisions of the Council of Ministers itself.

**Čl. 215 st. 1 of that law** sends appeals against decisions of BiH administrative authorities to the Appeals
Council, as the rulebook does. It does not take the place of čl. 22: čl. 214 st. 3 leaves the appeal body to the
sector's law ("Zakonima iz st. 1. ovog člana određuje se i organ koji će rješavati po žalbi"), and čl. 3 applies
the procedure law only to "pitanja koja nisu uređena posebnim zakonom". `appealsCouncilByZup` and
`passport_law_over_zup` record this.
-/

namespace BihLaw.Findings.Bih1881CrossCheck

/-- The authority that decided on the application (law čl. 13 st. 1). -/
inductive Authority where
  | entityOrBrcko
  | civilAffairs
  | foreignAffairs
  | security
  deriving DecidableEq

/-- An appeal against a first-instance decision on a travel document. -/
structure Situation where
  /-- Who decided. -/
  decidedBy : Authority
  /-- 'odbijen zahtjev za izdavanje putne isprave' (čl. 22 st. 1). -/
  refused : Bool
  /-- 'državljaninu … kojemu pasoš nije izdao entitet' (law čl. 14; rulebook čl. 1 and 2). -/
  citizenWithoutEntityPassport : Bool
  /-- The application is for a passport ('pasoš', law čl. 14; rulebook čl. 1). -/
  forPassport : Bool

/-- The body that decides on the appeal. -/
inductive AppealBody where
  | councilOfMinisters
  | appealsCouncil
  deriving DecidableEq

def law (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o putnim ispravama Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13"
  article := article

def rulebook (article : String) : Source where
  jurisdiction := .state
  rank := .bylaw
  act := "Pravilnik o postupku izdavanja pasoša državljaninu kojemu pasoš nije izdao entitet"
  gazette := "Službeni glasnik BiH 55/09"
  article := article

def zup (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o upravnom postupku"
  gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16"
  article := article

/-- Čl. 22 st. 1 tač. a: "Lice kojem je odbijen zahtjev za izdavanje putne isprave u smislu člana 21. ovog zakona
ili iz drugih razloga ima pravo da: a) se žali Vijeću ministara Bosne i Hercegovine ako je o odbijanju zahtjeva
odlučio nadležni organ Bosne i Hercegovine". Whatever the reason of the refusal. -/
def toCouncilOfMinisters : Norm Situation AppealBody where
  source := law "čl. 22 st. 1 tač. a"
  scope s := s.refused = true ∧ s.decidedBy ≠ .entityOrBrcko
  deontic := .duty fun _ b => b = .councilOfMinisters

/-- Čl. 4: "Na Odluku Ministarstva civilnih poslova Bosne i Hercegovine može se izjaviti žalba, Žalbenom vijeću pri
Vijeću ministara Bosne i Hercegovine." In the procedure of čl. 1 and 2: a passport for a citizen to whom an entity
issued none. -/
def toAppealsCouncil : Norm Situation AppealBody where
  source := rulebook "čl. 4"
  scope s :=
    s.decidedBy = .civilAffairs ∧ s.citizenWithoutEntityPassport = true ∧ s.forPassport = true
  deontic := .duty fun _ b => b = .appealsCouncil

/-- An entity finally refused a citizen a passport; the citizen applied to the Ministry of Civil Affairs of BiH,
which refused too, and the citizen appeals. -/
def witness : Situation where
  decidedBy := .civilAffairs
  refused := true
  citizenWithoutEntityPassport := true
  forPassport := true

theorem law_applies : toCouncilOfMinisters.applies witness := by
  simp [Norm.applies, toCouncilOfMinisters, witness]

theorem rulebook_applies : toAppealsCouncil.applies witness := by
  simp [Norm.applies, toAppealsCouncil, witness]

/-- In `witness` the law gives the appeal to the Council of Ministers and the rulebook to the Appeals Council; one
appeal cannot be decided by both. A bylaw does not displace its law by being narrower or later. -/
theorem conflict : GenuineConflict toCouncilOfMinisters toAppealsCouncil :=
  ⟨witness,
    ⟨law_applies, rulebook_applies, fun _ h => AppealBody.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by simp [toCouncilOfMinisters, toAppealsCouncil, law, rulebook]) id id⟩

/-- Zakon o upravnom postupku čl. 215 st. 1: "O žalbi protiv prvostepenih rješenja organa uprave Bosne i
Hercegovine odlučuje Žalbeno vijeće pri Vijeću ministara Bosne i Hercegovine." It yields to the travel documents
law: čl. 3 ("U upravnim oblastima za koje je zakonom propisan poseban postupak, postupa se po odredbama tog
zakona") and čl. 214 st. 3. -/
def appealsCouncilByZup : Norm Situation AppealBody where
  source := zup "čl. 215 st. 1"
  scope s := s.decidedBy ≠ .entityOrBrcko
  yields := fun src => src.act = "Zakon o putnim ispravama Bosne i Hercegovine" ∧ src.rank = .law
  deontic := .duty fun _ b => b = .appealsCouncil

/-- By the procedure law's own words čl. 22 prevails over its čl. 215 st. 1. -/
theorem passport_law_over_zup : PrevailsBy .express toCouncilOfMinisters appealsCouncilByZup :=
  Or.inl ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1881CrossCheck
