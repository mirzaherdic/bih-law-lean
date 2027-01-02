import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2542: yearly allowances of a member of boards: at most 24, 18 or 12 average net salaries (decision 19/09 čl. 5) vs at most twelve monthly pay bases (pay law čl. 39 st. 5)

Formalized in MH-3884. Text of the law: the Parliamentary Assembly's unofficial consolidation to 30/25 with 41/26 applied in `corpus/`.

Decision of the Council of Ministers on allowances for boards (19/09, 10/12), čl. 5:
* st. 1: 'Ukupna godišnja naknada članu … iz člana 1. stav (1) tačka a) može iznositi maksimalno 24 prosječnih neto plaća isplaćenih u BiH u prethodnoj
  godini'; st. 2: item b), 18; st. 3: 'za jedno lice po osnovu imenovanja u radnim tijelima' of items c), d) and e), 12.
* st. 4: the limit 'ne može se prekoračiti niti učešćem u radu više i/ili različitih radnih organa'; the body ranked highest gives the limit.

Pay law čl. 39 st. 5 (88/15): 'Ukupna godišnja naknada članu upravnog odbora, nadzornog i drugog radnog tijela može iznositi maksimalno do visine 12
mjesečnih naknada utvrđenih u stavu (4) ovog člana i ona se ne može prekoračiti ni učešćem u radu više i/ili različitih radnih tijela.' St. 4: a monthly
allowance is at most the pay base. So the year's total is at most twelve bases.

**The decision's rule is a permission**: 'može iznositi maksimalno', beside the power of čl. 6 to set the amounts. An inference: as a bare upper limit it
leaves no collision (`no_collision_if_bare_limit`). **The decision is in force**: čl. 57a of the law orders the bylaws to be brought into line and ends
none; read as ended, it leaves none either (`no_collision_if_lapsed`).
-/

namespace BihLaw.Findings.Bih2542

open BihLaw

/-- The highest kind of body the person sits in (čl. 5 st. 4), by the paragraphs of čl. 5 of the decision. -/
inductive Highest where
  /-- čl. 1 a): formed under a law -/
  | byLaw
  /-- čl. 1 b): formed under a decision of the Council of Ministers -/
  | byCouncil
  /-- čl. 1 c), d), e) -/
  | other
  deriving Repr, DecidableEq

/-- One person's allowances in one calendar year for work in bodies financed from the budget of the institutions of BiH (law čl. 1, 2 a), outside čl. 39
st. 3 of the law, which denies some persons any allowance. Amounts in fening; one pay base for the year. -/
structure PersonYear where
  highest : Highest
  /-- all the person's bodies are under the decision: none of čl. 7, none of the Parliamentary Assembly (law čl. 39 st. 2) -/
  underDecision : Bool
  year : Nat
  /-- the average net salary paid in BiH in the previous year -/
  average : Nat
  /-- the pay base of the year -/
  base : Nat
  deriving Repr

/-- How many average net salaries čl. 5 allows. -/
def Highest.salaries : Highest → Nat
  | .byLaw => 24
  | .byCouncil => 18
  | .other => 12

/-- What the person is paid for the year, all bodies together, in fening. -/
abbrev Total := Nat

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o kriterijima za utvrđivanje novčane naknade za rad u upravnim odborima, nadzornim i drugim odborima i drugim radnim tijelima iz nadležnosti institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/09, 10/12", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

/-- Čl. 5 st. 1 to 4. Conditions: bodies under the decision; a year from 2009 (čl. 8). Allowed: any total up to the limit of the highest body. -/
def decision : Norm PersonYear Total :=
  { source := decisionSource "čl. 5 st. 1, 2, 3, 4"
    enacted := 20090205
    scope := fun p => p.underDecision = true ∧ 2009 ≤ p.year
    deontic := .permission fun p x => x ≤ p.highest.salaries * p.average }

/-- Čl. 39 st. 5 with st. 4. Conditions: a member of any board or working body; a full year under 88/15 (in force 25 November 2015). -/
def law : Norm PersonYear Total :=
  { source := lawSource "čl. 39 st. 5, 4"
    enacted := 20151125
    scope := fun p => 2016 ≤ p.year
    deontic := .duty fun p x => x ≤ 12 * p.base }

/-- They collide wherever both govern and the decision's limit is above twelve bases. -/
theorem collide_of_limit_above (p : PersonYear) (hd : decision.scope p) (hl : law.scope p)
    (h : 12 * p.base < p.highest.salaries * p.average) : Collide decision law p :=
  ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hl, _, Nat.le_refl _, Nat.not_le.2 h⟩

/-- So they do for every kind of body as soon as the average net salary is above the base. -/
theorem collide_of_average_above_base (p : PersonYear) (hd : decision.scope p) (hl : law.scope p) (h : p.base < p.average) :
    Collide decision law p := by
  refine collide_of_limit_above p hd hl ?_
  cases hk : p.highest <;> simp only [Highest.salaries] <;> omega

/-- A person in two bodies formed by law in 2026: base 690,86 KM (decision 48/25). The average net salary is put at twice the base, an assumed figure: by
čl. 7 st. 1 of the law the base is at least half of the average of two years before. -/
def witness : PersonYear := { highest := .byLaw, underDecision := true, year := 2026, average := 138172, base := 69086 }

theorem collide_witness : Collide decision law witness :=
  collide_of_average_above_base witness ⟨rfl, by decide⟩ (by show 2016 ≤ 2026; decide) (by decide)

/-- The decision allows 24 average net salaries for the year, for all bodies of the person together; the law stops at twelve bases, 8.290,32 KM. The person
is a member of bodies of čl. 1 a) of the decision and of čl. 39 of the law. A bylaw and its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_witness, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The sum named in the finding: 12.000 KM is allowed by the decision and above the law's limit. -/
theorem twelve_thousand : 1200000 ≤ witness.highest.salaries * witness.average ∧ ¬ 1200000 ≤ 12 * witness.base := by decide

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness :=
  (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) collide_witness.2.1 collide_witness.1).2

/-! ## Controls: the readings not taken -/

/-- The decision read as a bare upper limit. -/
def decisionLimit : Norm PersonYear Total := { decision with deontic := .duty fun p x => x ≤ p.highest.salaries * p.average }

theorem no_collision_if_bare_limit (p : PersonYear) : ¬ Collide decisionLimit law p :=
  fun h => h.2.2 0 ⟨Nat.zero_le _, Nat.zero_le _⟩

/-- The decision's limits read as ended by 88/15. -/
def decisionLapsed : Norm PersonYear Total :=
  { decision with exceptions := [{ source := lawSource "čl. 39 st. 5, 57a, read as ending the decision's limits", holds := law.scope }] }

theorem no_collision_if_lapsed (p : PersonYear) : ¬ Collide decisionLapsed law p :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

end BihLaw.Findings.Bih2542
