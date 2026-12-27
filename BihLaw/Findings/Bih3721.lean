import BihLaw.Defeasible

/-!
# BIH-3721 (rejected): composition of the economic and social council of Kanton Sarajevo: by the founding agreement (Zakon o radu u Kantonu Sarajevo čl. 13 st. 2) or by a special law (FBiH Zakon o radu čl. 158 st. 4)

Formalized in MH-2460.

* KS čl. 13 st. 2: the council 'osniva se sporazumom zainteresiranih strana kojim se uređuje sastav i ovlaštenja, te druga pitanja od značaja za rad ovog vijeća.'
* FBiH čl. 158 st. 4: the council of st. 2 (of the Federation or a canton) 'osniva se sporazumom socijalnih partnera, a posebnim zakonom uređuje se sastav, nadležnost,
  ovlaštenja i druga pitanja od značaja za rad ovog vijeća.'

**Whom each binds.** Both have the council founded by an agreement. The second half of the federal sentence names a means only a lawmaker has, a special law, and so gives
the lawmaker a task (`docs/method/conflicts.md`, "'Propisima osigurat će se …'", BIH-3263). The cantonal sentence tells the Government, unions and employers what their
agreement is to contain. Nobody stands under both (`not_genuine`).

**An inference, not a clause**: 'uređuje se' has no subject. If it told the founders to leave the matter out of their agreement, the two would collide
(`conflict_if_founders_bound`). It is not cured, only no collision: while no special law for the canton exists, the federal task is not carried out; none is in the corpus,
and whether one exists was not established. Whether the cantonal law of 2000 still governs is open too and changes nothing here.
-/

namespace BihLaw.Findings.Bih3721

open BihLaw

/-- Who acts on the council of the canton. -/
inductive Actor where
  | founders
  | lawmaker
  deriving DecidableEq

/-- How the composition and powers of the council are laid down by the one who acts. -/
inductive Means where
  | agreement
  | specialLaw
  | notAtAll
  deriving DecidableEq

def cantonal : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o radu u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 19/00", article := "čl. 13 st. 2" }

def federal : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := "čl. 158 st. 4" }

/-- KS čl. 13 st. 2: the founders lay the composition and powers down in their agreement. -/
def byAgreement : Norm Actor Means :=
  { source := cantonal
    enacted := 20000922
    scope := fun a => a = .founders
    deontic := .duty fun _ m => m = .agreement }

/-- FBiH čl. 158 st. 4, second half: the lawmaker lays them down in a special law. -/
def bySpecialLaw : Norm Actor Means :=
  { source := federal
    enacted := 20160414
    scope := fun a => a = .lawmaker
    deontic := .duty fun _ m => m = .specialLaw }

/-- Nobody is addressed by both. -/
theorem no_collision (a : Actor) : ¬ Collide byAgreement bySpecialLaw a :=
  fun h => Actor.noConfusion ((show a = .founders from h.1.1).symm.trans (show a = .lawmaker from h.2.1.1))

theorem not_genuine : ¬ GenuineConflict byAgreement bySpecialLaw :=
  fun ⟨a, h, _⟩ => no_collision a h

/-- Reading not taken: the federal sentence also binds the founders, who must leave the matter to a law. -/
def notByAgreement : Norm Actor Means :=
  { bySpecialLaw with
    scope := fun _ => True
    deontic := .duty fun _ m => m ≠ .agreement }

theorem conflict_if_founders_bound : GenuineConflict byAgreement notByAgreement :=
  ⟨.founders, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, fun _ h => h.2 h.1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

end BihLaw.Findings.Bih3721
