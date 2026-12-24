import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1450: competence of municipal bodies by the council's decisions (ZOTU čl. 5 st. 1) and their scope of work by the mayor's decision (čl. 45 st. 3, 46 st. 4): two different acts, no conflict

Rejected in MH-1043.

Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 9/06, 6/20):
* čl. 5 st. 1: 'Nadležnost županijskih tijela uprave i upravnih organizacija utvrđuje se zakonom kojim se uređuje određena upravna
  oblast, a nadležnost gradskih i općinskih tijela uprave utvrđuje se odlukama gradskog, odnosno općinskog vijeća kojima se uređuju
  poslovi lokalne samouprave grada, odnosno općine.'
* čl. 35: 'Županijska tijela uprave … osnivaju se i ukidaju i njihov djelokrug se utvrđuje županijskim zakonom o organizaciji i djelokrugu
  županijskih tijela uprave …'
* čl. 45 st. 3 (6/20): 'Gradska tijela uprave i gradske upravne organizacije osniva i njihov djelokrug utvrđuje gradonačelnik odlukom o
  organizaciji i djelokrugu gradskih tijela uprave i upravnih organizacija.' Čl. 46 st. 4: the same for the općinski načelnik.

**Why 'nadležnost' (čl. 5) and 'djelokrug' (čl. 45, 46) are read as two things.**
* For the canton's own bodies the act sets the 'nadležnost' by one kind of law, the one regulating an administrative field (čl. 5 st. 1),
  and the 'djelokrug' by another, the law on organisation and scope (čl. 35). Were the words one, those two provisions, both of 2006,
  would clash as well.
* Čl. 5 st. 1 names the council's decisions by their subject: those 'kojima se uređuju poslovi lokalne samouprave', which regulate the
  affairs, not the bodies. Čl. 45 and 46 name another act, the decision 'o organizaciji i djelokrugu'.
* So the council's decisions say what the administration is competent for, and the mayor's says which body does it. The FBiH Zakon o
  principima lokalne samouprave (49/06, 51/09) čl. 13 and 15 divides the two organs in the same way.

Modelling choices. Conduct: the organ whose decision determines each of the two matters. `collide_if_same` shows what the rejection
rests on: were the two words one matter, the provisions would collide, and *lex posterior* would not order them, as they stand in one act.
-/

namespace BihLaw.Findings.Bih1450

open BihLaw

inductive Unit where
  | city
  | municipality
  deriving Repr, DecidableEq

inductive Organ where
  | council
  | mayor
  deriving Repr, DecidableEq

/-- Who decides on a body of the local administration. -/
structure Decisions where
  /-- 'nadležnost': the decisions regulating the affairs of local self-government -/
  competence : Organ
  /-- 'djelokrug': the decision on organisation and scope of work -/
  scopeOfWork : Organ
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article }

/-- Čl. 5 st. 1 (quoted above). Conditions: a city or municipal body (the situation type). -/
def competenceByCouncil : Norm Unit Decisions :=
  { source := src "čl. 5 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ d => d.competence = .council }

/-- Čl. 45 st. 3 (quoted above). Condition: a city body. -/
def cityScopeByMayor : Norm Unit Decisions :=
  { source := src "čl. 45 st. 3"
    scope := fun u => u = .city
    deontic := .duty fun _ d => d.scopeOfWork = .mayor }

/-- Čl. 46 st. 4 (quoted above). Condition: a municipal body. -/
def municipalScopeByMayor : Norm Unit Decisions :=
  { source := src "čl. 46 st. 4"
    scope := fun u => u = .municipality
    deontic := .duty fun _ d => d.scopeOfWork = .mayor }

/-- The council determines the competence and the mayor the scope of work: both provisions are honoured, in a city … -/
theorem compatible_city (u : Unit) : ¬ Collide competenceByCouncil cityScopeByMayor u :=
  fun h => h.2.2 ⟨.council, .mayor⟩ ⟨rfl, rfl⟩

/-- … and in a municipality. -/
theorem compatible (u : Unit) : ¬ Collide competenceByCouncil municipalScopeByMayor u :=
  fun h => h.2.2 ⟨.council, .mayor⟩ ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict competenceByCouncil municipalScopeByMayor :=
  fun ⟨u, h⟩ => compatible u h.1

theorem not_genuine_city : ¬ GenuineConflict competenceByCouncil cityScopeByMayor :=
  fun ⟨u, h⟩ => compatible_city u h.1

/-- The reading not taken: 'nadležnost' in čl. 5 means the scope of work too. -/
def competenceAsScope : Norm Unit Decisions :=
  { competenceByCouncil with deontic := .duty fun _ d => d.competence = .council ∧ d.scopeOfWork = .council }

/-- On that reading the two collide in every municipality: the rejection rests on the act's own use of the two words. -/
theorem collide_if_same : Collide competenceAsScope municipalScopeByMayor .municipality := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro d ⟨h₁, h₂⟩
  have a : d.scopeOfWork = .council := h₁.2
  have b : d.scopeOfWork = .mayor := h₂
  rw [a] at b
  cases b

end BihLaw.Findings.Bih1450
