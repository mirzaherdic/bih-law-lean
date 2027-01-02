import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4086: who adopts the yearly work programme of a private preschool institution in Brčko: the founder (Zakon o predškolskom vaspitanju i obrazovanju čl. 15 st. 3) or the governing board (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 27 st. 2)

Formalized in MH-3553.

* District law (13/07 to 31/25) čl. 15 st. 2: in a public institution the governing board adopts the programme; st. 3: 'Godišnji program
  rada privatne predškolske ustanove donosi osnivač.' Čl. 35 st. 1: the governing board 'je organ upravljanja u predškolskoj ustanovi';
  st. 3: 'Članove upravnog odbora privatne predškolske ustanove imenuje osnivač.'
* Framework law (88/07) čl. 27 st. 1: 'Predškolske ustanove obavezne su donositi godišnje programe rada.' st. 2: 'Godišnje programe rada,
  na prijedlog stručnog vijeća, usvaja upravni odbor predškolske ustanove i dostavlja do kraja septembra tekuće godine nadležnim
  obrazovnim vlastima i osnivaču.' Čl. 53 st. 2: 'Odredbe ovog zakona odnose se i na privatne predškolske ustanove.'

**Private institutions under the framework.** Čl. 53 st. 2 extends čl. 27 to them. Where the framework wants the founder to act in a private
institution it says so (čl. 37 st. 4, the director); čl. 27 has no such rule, and has the board send the programme *to* the founder. The
doubt is čl. 36 st. 1, which names the board as the organ of public institutions: čl. 27 st. 2 may presuppose a board a private
institution need not have. In the District it has one by the District's own law (čl. 35 st. 1, 3). On the reading that čl. 27 st. 2
speaks of public institutions only, nothing collides (`apart_if_public_only`).

**Conduct**: which organ adopts the programme. 'Donosi' and 'usvaja' are one act (framework čl. 27 st. 1 and 2 use both for it), and each
law gives it to one organ. If each law asked only that its own organ adopt the programme too, both could do so
(`compatible_if_both_may_adopt`). An inference; it is not taken, since the programme would then have two authors who may disagree.

**Inside the District law** čl. 36 st. 1 tač. d gives the board the adoption in general; čl. 15 st. 3 is the special rule for private
institutions and prevails (`founder_rule_is_special`), so the District norm is the founder's.

**Priority.** Two legal orders, no clause gives way. Framework čl. 3 and 51 bind the District by name, and the Statut čl. 1 st. 4 has
District laws conform to state laws; that does not settle a collision. The State's power in preschool education is not decided here.
-/

namespace BihLaw.Findings.Bih4086

/-- A registered preschool institution in the District that has to have a yearly programme. -/
structure Institution where
  isPrivate : Bool
  deriving Repr

inductive Organ where
  | founder
  | board
  deriving DecidableEq, Repr

def districtSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25",
    article := article }

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := "čl. 27 st. 2" }

/-- District čl. 15 st. 3 (quoted above). Conditions: a private institution. Compliant: the founder adopts the programme. -/
def founderAdopts : Norm Institution Organ :=
  (fixes (districtSource "čl. 15 st. 3") (fun i => i.isPrivate = true) Organ.founder).toNorm

/-- Framework čl. 27 st. 2 with čl. 53 st. 2 (quoted above). Conditions: a preschool institution, public or private. Compliant: the
governing board adopts the programme. -/
def boardAdopts : Norm Institution Organ :=
  (fixes frameworkSource (fun _ => True) Organ.board).toNorm

/-- A private kindergarten in Brčko, founded by a company, whose programme for the new year is to be adopted. -/
def witness : Institution := { isPrivate := true }

/-- The kindergarten is private (District čl. 15 st. 3: the founder adopts) and a preschool institution to which the framework law
applies too (čl. 27 st. 2, 53 st. 2: the board adopts). No adoption honours both. -/
theorem conflict : GenuineConflict founderAdopts boardAdopts :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨h1, h2⟩ => Organ.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: in a public institution the District rule for the founder does not apply. -/
theorem no_collision_public : ¬ Collide founderAdopts boardAdopts { isPrivate := false } :=
  fun ⟨h, _⟩ => Bool.noConfusion h.1

/-! ## The other readings -/

/-- Framework čl. 27 st. 2 read, through čl. 36 st. 1, as speaking of public institutions only. -/
def boardAdoptsInPublic : Norm Institution Organ :=
  (fixes frameworkSource (fun i => i.isPrivate = false) Organ.board).toNorm

theorem apart_if_public_only : ¬ GenuineConflict founderAdopts boardAdoptsInPublic :=
  fun ⟨_, h⟩ => Bool.noConfusion (h.1.1.1.symm.trans h.1.2.1.1)

/-- Conduct on the other reading: the organs that have adopted the programme. -/
structure Adoptions where
  byFounder : Bool
  byBoard : Bool
  deriving Repr

def founderAlso : Norm Institution Adoptions :=
  { source := founderAdopts.source
    scope := founderAdopts.scope
    deontic := .duty fun _ a => a.byFounder = true }

def boardAlso : Norm Institution Adoptions :=
  { source := boardAdopts.source
    scope := boardAdopts.scope
    deontic := .duty fun _ a => a.byBoard = true }

/-- If each law only asked that its own organ adopt the programme too, both adopting it would honour both. -/
theorem compatible_if_both_may_adopt (i : Institution) : ¬ Collide founderAlso boardAlso i :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- District čl. 36 st. 1 tač. d: the board, 'na prijedlog vijeća odgojitelja, donosi godišnji program rada predškolske ustanove'. -/
def districtBoardAdopts : Norm Institution Organ :=
  (fixes (districtSource "čl. 36 st. 1 tač. d") (fun _ => True) Organ.board).toNorm

/-- Within the District law the founder's rule is the special one. -/
theorem founder_rule_is_special : Settled founderAdopts districtBoardAdopts :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { isPrivate := false }, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4086
