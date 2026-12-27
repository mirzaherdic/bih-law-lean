import BihLaw.Defeasible

/-!
# BIH-3767, cross-check (MH-2564)

The term of a National Assembly of Republika Srpska chosen at early elections. Written from the claim and the articles, before the
first module was opened.
-/

namespace BihLaw.Findings.Bih3767CrossCheck

def ustavRs (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

def izborniZakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- One convocation of the National Assembly. Days are counted from the start of the term of the Assembly chosen at the last regular
elections. -/
structure Situation where
  /-- This convocation was chosen at early elections. -/
  early : Bool
  /-- The day its mandate began. -/
  start : Nat
  /-- The day the current term of the bodies chosen at the regular elections runs out. -/
  regularEnd : Nat
  /-- This convocation shortens its own term or is dissolved in its turn. -/
  cutShort : Bool
  /-- War or an immediate danger of war. -/
  war : Bool

/-- Čl. 72 st. 1: 'Narodni poslanici se biraju na četiri godine.' It has no other rule for deputies chosen at early elections, which st. 5 calls
'izbori za novu Narodnu skupštinu'. Its exceptions stand in the same article: the Assembly shortens its term (st. 2) or is dissolved (st. 7), and
the extension in war (st. 3). The conduct is the day treated as the end of the term (four years: 1461 days). -/
def fourYears : Norm Situation Nat where
  source := ustavRs "čl. 72 st. 1"
  scope _ := True
  exceptions :=
    [{ source := ustavRs "čl. 72 st. 2, st. 7", holds := fun s => s.cutShort = true },
     { source := ustavRs "čl. 72 st. 3", holds := fun s => s.war = true }]
  deontic := .duty fun s c => c = s.start + 1461

/-- Čl. 14.3 st. 4: 'Mandat članova organa izabranih na prijevremenim izborima traje do isteka tekućeg mandata organa izabranih na redovnim
izborima.' 'Organa' is any elected body (st. 1, 'neki izabrani organ'), so it takes in the National Assembly; within the election law it is the special
rule beside čl. 11.1 st. 4 (four years). A body dissolved again falls under st. 1 anew: an exception. -/
def restOfTerm : Norm Situation Nat where
  source := izborniZakon "čl. 14.3 st. 4"
  scope s := s.early = true
  exceptions := [{ source := izborniZakon "čl. 14.3 st. 1", holds := fun s => s.cutShort = true }]
  deontic := .duty fun s c => c = s.regularEnd

/-- The Assembly is dissolved in its second year; the one chosen at early elections begins on day 700 and is not cut short, in peace. -/
def witness : Situation := { early := true, start := 700, regularEnd := 1461, cutShort := false, war := false }

theorem unsettled : ¬ Settled fourYears restOfTerm ∧ ¬ Settled restOfTerm fourYears :=
  unsettled_of_order_ne (by simp [fourYears, restOfTerm, ustavRs, izborniZakon]) (fun h => h) (fun h => h)

/-- The Constitution of the entity has the term end on day 2161, the election law on day 1461. -/
theorem conflict : GenuineConflict fourYears restOfTerm := by
  refine ⟨witness, ⟨⟨trivial, by simp [fourYears, witness]⟩, ⟨rfl, by simp [restOfTerm, witness]⟩, ?_⟩, unsettled⟩
  intro c h
  have h1 : c = 700 + 1461 := h.1
  have h2 : c = 1461 := h.2
  omega

/-- Čl. 71 st. 4 ('Izbor i prestanak mandata narodnih poslanika … uređuju se zakonom') read as letting a law also shorten the four years of a whole
Assembly. -/
def fourYearsUnlessLaw : Norm Situation Nat :=
  { fourYears with exceptions := { source := ustavRs "čl. 71 st. 4", holds := restOfTerm.scope } :: fourYears.exceptions }

/-- Control: on that reading nothing collides. Not taken: čl. 71 st. 4 leaves to a law when a deputy's mandate ends, čl. 72 itself fixes how long the
Assembly's term is and who may cut it, and laws must agree with the Constitution (čl. 108 st. 1). An inference. -/
theorem no_collision_if_law_may_shorten : ¬ GenuineConflict fourYearsUnlessLaw restOfTerm := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self _ _, h.1.2.1.1⟩) h

/-- Control: were the four years only the longest term allowed, the rest of the current term would meet both rules. Not taken: čl. 72 lists itself how
the term is cut short. -/
theorem no_collision_if_ceiling : ∃ c : Nat, c ≤ witness.start + 1461 ∧ c = witness.regularEnd :=
  ⟨1461, by simp [witness], rfl⟩

end BihLaw.Findings.Bih3767CrossCheck
