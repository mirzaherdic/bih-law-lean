import BihLaw.Defeasible

/-!
# BIH-3000, cross-check (MH-2373)

Whose two-thirds majority makes an act of the Assembly of Kanton Sarajevo a matter of vital interest when only one member
of the chair claims it: that of one constituent people's club 'i kluba Ostalih' (Ustav Kantona Sarajevo čl. 21a st. 4,
21b st. 1), or that of one constituent people's club (Ustav Federacije BiH čl. V.7a tač. 4, V.7b st. 1).

'I kluba Ostalih' can mean that both clubs must decide, or that the club of the Others may decide as each of the peoples'
clubs may. The conflict is proved on each reading.

Written from the articles in `corpus/` and the claim only.
-/

namespace BihLaw.Findings.Bih3000CrossCheck

/-- Ustav Kantona Sarajevo, the 1996 text with its amendments to 31/17 applied. -/
def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution
    act := "Ustav Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17"
    article := article }

/-- Ustav Federacije BiH, Amendments I–CIX; 79/22 (Amendment CXXVI) changes only the reference in čl. V.7b st. 3. -/
def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom.' The federal constitution has priority over
the constitution of a canton. -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "Sarajevo" ∧ src.rank = .constitution

inductive Group where
  | bosniaks
  | croats
  | serbs
  | others
  deriving DecidableEq

/-- 'konstitutivni narod': Bosniaks, Croats and Serbs, not the Others. -/
def Group.constituent : Group → Bool
  | .others => false
  | _ => true

/-- An act before a cantonal assembly that exactly one member of the chair ('samo jedan predsjedavajući ili zamjenik
predsjedavajućeg') claims to be on the list of vital interests. -/
structure Claim where
  kantonSarajevo : Bool
  /-- The group of the member who claims it. -/
  claimant : Group
  /-- Two thirds of the group's club declared it a matter of vital interest. -/
  declared : Group → Bool

/-- The vote by which the act is adopted: with the separate majorities in the clubs, or the ordinary majority. -/
inductive Procedure where
  | clubMajorities
  | ordinaryMajority
  deriving DecidableEq

/-- How 'jednog od konstitutivnih naroda i kluba Ostalih' is read. -/
inductive Reading where
  /-- One constituent people's club and also the club of the Others. -/
  | both
  /-- Any one of the four clubs. -/
  | either

/-- The clubs' declaration under the canton's constitution. 'Odgovarajućeg kluba' (čl. 21a st. 4): the club of the member
who claims; where both must decide and the claimant is of the Others, any constituent people's club. -/
def cantonDeclared : Reading → Claim → Prop
  | .both, c => c.declared .others = true ∧
      ∃ g : Group, g.constituent = true ∧ c.declared g = true ∧ (c.claimant = g ∨ c.claimant = .others)
  | .either, c => c.declared c.claimant = true

/-- The declaration under the federal constitution: the corresponding club, of a constituent people. -/
def federalDeclared (c : Claim) : Prop :=
  c.claimant.constituent = true ∧ c.declared c.claimant = true

/-- Čl. 21a st. 4: 'Ako samo jedan predsjedavajući ili zamjenik predsjedavajućeg tvrdi … dvotrećinska većina
odgovarajućeg kluba jednog od konstitutivnih naroda i kluba Ostalih Skupštine može proglasiti da je riječ o pitanju sa
liste vitalnih nacionalnih interesa'; čl. 21b st. 1: 'U slučaju da dvotrećinska većina jednog od klubova konstitutivnih
naroda i kluba Ostalih u Skupštini odluči …, za usvajanje … potrebna je većina glasova unutar svakog kluba'. The
separate majorities are needed when so declared, and otherwise the ordinary one (čl. 21 st. 2) is enough. -/
def cantonRule (r : Reading) : Norm Claim Procedure :=
  { source := cantonSource "čl. 21a st. 4; čl. 21b st. 1"
    scope := fun c => c.kantonSarajevo = true
    deontic := .duty fun c p => p = .clubMajorities ↔ cantonDeclared r c }

/-- Čl. V.7a tač. 4: 'Ako samo jedan predsjedavajući ili zamjenik predsjedavajućeg tvrdi … dvotrećinska većina
odgovarajućeg kluba jednog od konstitutivnih naroda datog zakonodavnog organa može proglasiti …'; čl. V.7b st. 1: 'U
slučaju da dvotrećinska većina jednog od klubova konstitutivnih naroda … odluči …, za usvajanje … potrebna je većina
glasova unutar svakog kluba konstitutivnih naroda'. Every cantonal assembly. -/
def federalRule : Norm Claim Procedure :=
  { source := federalSource "čl. V.7a tač. 4; čl. V.7b st. 1"
    scope := fun _ => True
    outranks := overCantonConstitution
    deontic := .duty fun c p => p = .clubMajorities ↔ federalDeclared c }

/-- `both`: the Bosniak member claims, the Bosniak club declares, the club of the Others does not. `either`: the member
of the Others claims and only the club of the Others declares. -/
def witness : Reading → Claim
  | .both => { kantonSarajevo := true, claimant := .bosniaks, declared := fun g => decide (g = .bosniaks) }
  | .either => { kantonSarajevo := true, claimant := .others, declared := fun g => decide (g = .others) }

/-- On either reading the constitutions name different majorities for the act of the witness. If both clubs must decide,
the Bosniak club alone starts the procedure only under the federal constitution; if any club may, the club of the
Others alone starts it only under the canton's. -/
theorem conflict (r : Reading) : GenuineConflict (cantonRule r) federalRule := by
  refine ⟨witness r, ⟨Norm.applies_of_no_exceptions rfl (by cases r <;> rfl),
    Norm.applies_of_no_exceptions rfl trivial, ?_⟩, ?_⟩
  · intro p ⟨ha, hb⟩
    cases r with
    | both =>
      have h := ha.1 (hb.2 ⟨rfl, by decide⟩)
      exact absurd h.1 (by decide)
    | either =>
      have h := hb.1 (ha.2 (show decide (Group.others = Group.others) = true by decide))
      exact absurd h.1 (by decide)
  · exact unsettled_of_order_ne (by simp [cantonRule, federalRule, cantonSource, federalSource]) id id

/-- On the reading `both` the collision does not rest on the ordinary majority being enough under the federal
constitution: the federal text itself demands the procedure the canton's does not start. -/
theorem federal_demands_more :
    federalDeclared (witness .both) ∧ ¬ cantonDeclared .both (witness .both) :=
  ⟨⟨rfl, by decide⟩, fun h => absurd h.1 (by decide)⟩

end BihLaw.Findings.Bih3000CrossCheck
