import BihLaw.Defeasible

/-!
# BIH-2275, blind cross-check (MH-2686)

Second formalization, from the claim and the corpus text only.

The law of Kanton 10 on local self-government gives municipal councillors a term of two years, and the first council one year (čl. 14 st. 2).
The Constitution of the Federation gives them four years (čl. VI.3 st. 2), and so does the election law of BiH for the council (čl. 13.11).
-/

namespace BihLaw.Findings.Bih2275CrossCheck

/-- The council whose term is asked about. -/
structure Situation where
  /-- the municipality lies in Kanton 10 (Hercegbosanska županija) -/
  inKanton10 : Bool
  inFederation : Bool
  /-- a municipal council ('općinsko vijeće'), not a city council -/
  municipalCouncil : Bool
  /-- the 'prvi članovi općinskog vijeća' of the cantonal law -/
  firstCouncil : Bool
  /-- elected at early elections, for the rest of the current term (election law čl. 14.3 st. 4) -/
  earlyElection : Bool
  deriving DecidableEq, Repr

/-- The length of the term the councillors are elected for, in years. How long one of them in fact serves (resignation, recall: election law čl. 1.10) is another matter. -/
structure Term where
  years : Nat
  deriving DecidableEq, Repr

/-- The cantonal law, čl. 14 st. 2. -/
def zls : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi"
    gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article := "čl. 14 st. 2" }

/-- Canton, čl. 14 st. 2: 'Mandat općinskih vijećnika je dvije godine s tim da mandat prvih članova općinskog vijeća traje jednu godinu.' The first members
are an exception. The law covers the municipalities of the canton (čl. 1). St. 1 has the election, not the term, follow 'Ustavom, Zakonom i
statutom općine', so `yields` stays empty. In force since 4 April 1998; 13/00 and 10/05 left the article alone. The federal law 49/06 (čl. 58 st. 4)
ended only what is contrary to itself, and it says nothing of the councillors' term. -/
def twoYears : Norm Situation Term where
  source := zls
  enacted := 19980404
  scope s := s.inKanton10 = true ∧ s.municipalCouncil = true
  exceptions := [{ source := zls, holds := fun s => s.firstCouncil = true }]
  deontic := .duty fun _ t => t.years = 2

/-- Constitution of the Federation, čl. VI.3 st. 2: 'Mandat članova općinskog vijeća i općinskog načelnika je četiri godine.' No exception is written. The
date of the amendment is not given (`enacted` 0); nothing depends on it. -/
def fourYears : Norm Situation Term where
  source :=
    { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
      article := "čl. VI.3 st. 2" }
  scope s := s.inFederation = true ∧ s.municipalCouncil = true
  deontic := .duty fun _ t => t.years = 4

/-- The election law of BiH, at the article given. -/
def izborni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article }

/-- Election law, čl. 13.11: 'Mandat općinskog vijeća, skupštine općine, gradskog vijeća, skupštine grada, odnosno kantonalne skupštine traje četiri (4)
godine.' Čl. 1.3a st. 2 says the same of the members of representative bodies elected at regular elections; those elected at early elections serve the rest of
the current term (čl. 14.3 st. 4). The law binds every level of government (čl. 1.1), so the scope is all municipal councils; the city councils and
cantonal assemblies are left out, as the cantonal norm does not reach them. -/
def fourYearsByElectionLaw : Norm Situation Term where
  source := izborni "čl. 13.11"
  scope s := s.municipalCouncil = true
  exceptions := [{ source := izborni "čl. 14.3 st. 4", holds := fun s => s.earlyElection = true }]
  deontic := .duty fun _ t => t.years = 4

theorem unsettled : ¬ Settled twoYears fourYears ∧ ¬ Settled fourYears twoYears :=
  unsettled_of_order_ne (by simp [twoYears, zls, fourYears]) (fun h => h) (fun h => h)

theorem unsettled_election_law : ¬ Settled twoYears fourYearsByElectionLaw ∧ ¬ Settled fourYearsByElectionLaw twoYears :=
  unsettled_of_order_ne (by simp [twoYears, zls, fourYearsByElectionLaw, izborni]) (fun h => h) (fun h => h)

theorem two_not_four (t : Term) : ¬ (t.years = 2 ∧ t.years = 4) := by omega

/-- Every municipal council in Kanton 10 but the first falls under both norms. -/
theorem collides_always (s : Situation) (hk : s.inKanton10 = true) (hf : s.inFederation = true) (hc : s.municipalCouncil = true)
    (h1 : s.firstCouncil = false) : GenuineConflictAt twoYears fourYears s :=
  ⟨⟨⟨⟨hk, hc⟩, by simp [twoYears, h1]⟩, Norm.applies_of_no_exceptions rfl ⟨hf, hc⟩, two_not_four⟩, unsettled⟩

/-- A municipal council in Kanton 10, not the first one, elected at regular elections. -/
def witness : Situation :=
  { inKanton10 := true, inFederation := true, municipalCouncil := true, firstCouncil := false, earlyElection := false }

/-- **BIH-2275.** In `witness` the cantonal law gives the councillors two years and the Constitution of the Federation four; no one term is both. The municipality
lies in the canton and in the Federation, and the council is not the first. The norms belong to different legal orders and ranks and neither gives way by
its words: the cantonal rule is unlawful, and no rule reconciles the two. -/
theorem conflict : GenuineConflict twoYears fourYears :=
  ⟨witness, collides_always witness rfl rfl rfl rfl⟩

/-- The same against the election law of BiH. -/
theorem conflict_election_law : GenuineConflict twoYears fourYearsByElectionLaw :=
  ⟨witness, ⟨⟨by simp [twoYears, witness], by simp [twoYears, witness]⟩,
    ⟨by simp [fourYearsByElectionLaw, witness], by simp [fourYearsByElectionLaw, witness]⟩, two_not_four⟩, unsettled_election_law⟩

/-- Control: the first council is outside the two-year rule (its term is one year), so this pair does not collide there. -/
theorem no_conflict_for_first_council (s : Situation) (h : s.firstCouncil = true) : ¬ GenuineConflictAt twoYears fourYears s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h⟩)

/-- The four years read only as a ceiling. -/
def atMostFourYears : Norm Situation Term := { fourYears with deontic := .duty fun _ t => t.years ≤ 4 }

/-- Control: on that reading two years would honour both. The text does not support it: 'je četiri godine' fixes the term. -/
theorem no_conflict_if_ceiling : ¬ GenuineConflict twoYears atMostFourYears := fun ⟨_, h⟩ =>
  h.1.2.2 ⟨2⟩ ⟨rfl, by simp⟩

end BihLaw.Findings.Bih2275CrossCheck
