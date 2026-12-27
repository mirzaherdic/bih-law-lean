import BihLaw.Defeasible

/-!
# BIH-3269, cross-check (MH-2416): the term of municipal councillors in Kanton 10, two years or four

Second, independent formalization, written from the claim and the articles in `corpus/` only.

The Zakon o lokalnoj samoupravi is still printed so and was not amended on this point. The FBiH framework law 49/06, čl. 58 st. 4, ended
the provisions of cantonal laws on local self-government 'koje su u suprotnosti sa odredbama ovog zakona'. Its own articles say nothing on
the length of a councillor's term, so nothing in it is contrary to this provision and it did not end it.
Čl. 14 st. 1 of the law sends the election of councillors to the Constitution, but st. 2 fixes the term itself and does not give way.
The conduct is the length of the term, in years.
-/

namespace BihLaw.Findings.Bih3269CrossCheck

structure Situation where
  /-- The councillor sits in the council of a municipality of the canton. -/
  councillorInCanton : Bool
  /-- The councillor is one of the first members of the council ('prvi članovi općinskog vijeća'). -/
  firstCouncil : Bool
  deriving Repr, DecidableEq

def art14 : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o lokalnoj samoupravi"
    gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05"
    article := "čl. 14 st. 2" }

def art60 : Source :=
  { jurisdiction := .canton "10", rank := .constitution
    act := "Ustav Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)"
    article := "čl. 60" }

/-- Čl. 14 st. 2: 'Mandat općinskih vijećnika je dvije godine s tim da mandat prvih članova općinskog vijeća traje jednu godinu.' The first
members are taken out of the two years by the same sentence. In force since 4 April 1998. -/
def twoYears : Norm Situation Nat where
  source := art14
  enacted := 19980404
  scope := fun s => s.councillorInCanton = true
  exceptions := [{ source := art14, holds := fun s => s.firstCouncil = true }]
  deontic := .duty fun _ years => years = 2

/-- Čl. 60 (as replaced by Amendment II, 9/04): 'Mandat članova Općinskog vijeća je četiri godine.' No condition and no exception. -/
def fourYears : Norm Situation Nat where
  source := art60
  scope := fun s => s.councillorInCanton = true
  deontic := .duty fun _ years => years = 4

/-- A councillor of a later council than the first. -/
def witness : Situation := { councillorInCanton := true, firstCouncil := false }

/-- Witness: any councillor of a municipality of the canton elected after the first council. The law ends the term after two years, the
constitution after four. The constitution ranks higher, which does not settle the pair but makes the law's rule unconstitutional. -/
theorem conflict : GenuineConflict twoYears fourYears := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  · intro e he hs
    cases he with
    | head => cases hs
    | tail _ h => cases h
  · intro years h
    have h1 : years = 2 := h.1
    have h2 : years = 4 := h.2
    omega

/-- Control: for the first council the two-year rule does not apply, so it is no part of the conflict. -/
theorem not_first_council (s : Situation) (h : s.firstCouncil = true) : ¬ Collide twoYears fourYears s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih3269CrossCheck
