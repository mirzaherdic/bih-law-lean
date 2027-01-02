import BihLaw.Defeasible

/-!
# BIH-2542, second formalization (MH-3979)

Written from the claim and the articles alone. The Council of Ministers' decision of 2009 lets the yearly allowance of a member of boards and
working bodies reach 24, 18 or 12 average net salaries (čl. 5 st. 1, 2, 3). The state pay law, since 88/15, caps it at twelve monthly allowances
of its čl. 39 st. 4, each at most one pay base (čl. 39 st. 5).

What the result rests on:

* **The decision gives a power up to its limit** (čl. 5 'može iznositi maksimalno' with čl. 6, the Council sets the amounts). As a bare limit it
  would stand beside the law's (`no_collision_if_bare_limit`).
* **The '12 mjesečnih naknada utvrđenih u stavu (4)' are twelve of the highest amounts of st. 4**, so twelve pay bases.
* **Several bodies**: both acts count the year's total over all bodies (decision čl. 5 st. 4, with the limit of the highest class; law čl. 39
  st. 5). The class in the situation is the highest one.
* **Čl. 57a** orders the bylaws to be aligned and ends none.
* The pay base is the same all year in the model. Where a late budget changes it in the year, the law's sum is at most twelve of the higher base.
* The average net salary of 2025 in the witness, 1.500,00 KM, is an assumed figure; the clash is there whenever the limit is above twelve bases
  (`clash_of_lt`).
-/

namespace BihLaw.Findings.Bih2542CrossCheck

/-- The class of bodies of čl. 1 of the decision (the highest one where the member sits in several). -/
inductive Body where
  /-- čl. 1 a) -/
  | byLaw
  /-- čl. 1 b) -/
  | byCouncilDecision
  /-- čl. 1 c), d), e) -/
  | other
  deriving Repr, DecidableEq

/-- Average net salaries a year: čl. 5 st. 1 "maksimalno 24", st. 2 "maksimalno 18", st. 3 "maksimalno 12". -/
def salaries : Body → Nat
  | .byLaw => 24
  | .byCouncilDecision => 18
  | .other => 12

/-- One member's allowances of one calendar year. Amounts in fening. -/
structure Situation where
  /-- The bodies are those of institutions financed from the budget of the institutions of BiH (law čl. 1, 2 tač. a). -/
  budgetInstitution : Bool
  /-- Working bodies of the Parliamentary Assembly (law čl. 39 st. 2). -/
  parliamentary : Bool
  body : Body
  /-- One of the three bodies of decision čl. 7. -/
  exemptBody : Bool
  /-- Employed in an institution paid from a public budget and working in the bodies during working hours (law čl. 39 st. 3). -/
  employedAndInWorkingHours : Bool
  averageNet : Nat
  payBase : Nat
  deriving Repr, DecidableEq

def payLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

def boardDecision (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o kriterijima za utvrđivanje novčane naknade za rad u upravnim odborima, nadzornim i drugim odborima i drugim radnim tijelima iz nadležnosti institucija Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 19/09, 10/12", article }

/-- Čl. 7: "Odredbe ove Odluke se ne primjenjuju na Komisiju za očuvanje nacionalnih spomenika BiH, Upravni odbor Uprave za indirektno
oporezivanje BiH i Komisiju za polaganje pravosudnog ispita na nivou Bosne i Hercegovine." -/
def exemptBodies : Exception Situation :=
  { source := boardDecision "čl. 7", holds := fun s => s.exemptBody = true }

/-- Law čl. 39 st. 3: members employed in publicly financed institutions "nemaju pravo na naknadu" for work in working hours. -/
def noAllowance : Exception Situation :=
  { source := payLaw "čl. 39 st. 3", holds := fun s => s.employedAndInWorkingHours = true }

def within (s : Situation) (total : Nat) : Prop := total ≤ salaries s.body * s.averageNet

/-- Čl. 5 st. 1 to 3: "Ukupna godišnja naknada članu … može iznositi maksimalno 24 [18; 12] prosječnih neto plaća isplaćenih u BiH u prethodnoj
godini." St. 4: the limit "ne može se prekoračiti niti učešćem u radu više i/ili različitih radnih organa", at the limit of the highest class.
Čl. 6: the Council of Ministers sets the amounts. -/
def yearlyUpTo : Norm Situation Nat :=
  { source := boardDecision "čl. 5 st. 1, 2, 3", enacted := 20090205
    scope := fun s => s.budgetInstitution = true ∧ s.parliamentary = false
    exceptions := [exemptBodies, noAllowance]
    deontic := .permission within }

/-- Čl. 39 st. 5: "Ukupna godišnja naknada članu upravnog odbora, nadzornog i drugog radnog tijela može iznositi maksimalno do visine 12
mjesečnih naknada utvrđenih u stavu (4) ovog člana i ona se ne može prekoračiti ni učešćem u radu više i/ili različitih radnih tijela."
St. 4: a monthly allowance is at most "do visine osnovice za obračun plaće". In force 25 November 2015 (88/15). -/
def atMostTwelveBases : Norm Situation Nat :=
  { source := payLaw "čl. 39 st. 5; čl. 39 st. 4", enacted := 20151125
    scope := fun s => s.budgetInstitution = true
    deontic := .duty fun s total => total ≤ 12 * s.payBase }

theorem unsettled : ¬ Settled yearlyUpTo atMostTwelveBases ∧ ¬ Settled atMostTwelveBases yearlyUpTo :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem yearly_applies {s : Situation} (h : yearlyUpTo.scope s) (he : s.exemptBody = false)
    (hw : s.employedAndInWorkingHours = false) : yearlyUpTo.applies s := by
  refine ⟨h, ?_⟩
  intro e hm hs
  simp only [yearlyUpTo, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl
  · simp [exemptBodies, he] at hs
  · simp [noAllowance, hw] at hs

/-- The clash is there for every class whose yearly limit is above twelve pay bases. -/
theorem clash_of_lt (s : Situation) (h : 12 * s.payBase < salaries s.body * s.averageNet) :
    Deontic.Clash yearlyUpTo.deontic atMostTwelveBases.deontic s :=
  ⟨salaries s.body * s.averageNet, Nat.le_refl _, Nat.not_le.2 h⟩

/-- A member from outside the public service who sits all through 2026: base 690,86 KM, average net salary of 2025 taken as 1.500,00 KM. -/
def witness (b : Body) : Situation :=
  { budgetInstitution := true, parliamentary := false, body := b, exemptBody := false, employedAndInWorkingHours := false
    averageNet := 150000, payBase := 69086 }

theorem genuineAt (b : Body) : GenuineConflictAt yearlyUpTo atMostTwelveBases (witness b) := by
  refine ⟨⟨yearly_applies ⟨rfl, rfl⟩ rfl rfl, Norm.applies_of_no_exceptions rfl rfl, clash_of_lt _ ?_⟩, unsettled⟩
  cases b <;> decide

/-- A member, not employed in the public service, of a board formed under a law, twelve months of 2026: the decision allows up to 24 average net
salaries (36.000,00 KM), the law at most twelve bases (8.290,32 KM). Both articles speak of the same yearly total. -/
theorem conflict : GenuineConflict yearlyUpTo atMostTwelveBases := ⟨witness .byLaw, genuineAt _⟩

/-- St. 2, 18 average salaries. -/
theorem conflict_st2 : GenuineConflictAt yearlyUpTo atMostTwelveBases (witness .byCouncilDecision) := genuineAt _

/-- St. 3, 12 average salaries. -/
theorem conflict_st3 : GenuineConflictAt yearlyUpTo atMostTwelveBases (witness .other) := genuineAt _

/-- The law is the norm to apply. -/
theorem law_prevails (b : Body) : Prevails atMostTwelveBases yearlyUpTo (witness b) :=
  (superior_beats_posterior (a := atMostTwelveBases) (b := yearlyUpTo) rfl (by decide) (fun h => h) (fun h => h) (genuineAt b).1.2.1 (genuineAt b).1.1).2

/-- Control: čl. 5 read as a bare limit. -/
def bareLimit : Norm Situation Nat := { yearlyUpTo with deontic := .duty within }

theorem no_collision_if_bare_limit (s : Situation) : ¬ Collide bareLimit atMostTwelveBases s :=
  fun ⟨_, _, h⟩ => h 0 ⟨Nat.zero_le _, Nat.zero_le _⟩

end BihLaw.Findings.Bih2542CrossCheck
