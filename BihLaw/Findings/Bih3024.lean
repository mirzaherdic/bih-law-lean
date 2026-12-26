import BihLaw.Defeasible

/-!
# BIH-3024: founding of the municipal courts in Srednjobosanski kanton: by a law of the canton (Constitution of the canton čl. 84 st. 1) vs by the Federation's courts law itself (FBiH Zakon o sudovima čl. 4, 22 st. 6)

Formalized in MH-2102, which restated the finding from `competence` to `duty_conflict`.

* Ustav Srednjobosanskog kantona čl. 84 st. 1: 'Općinski sudovi osnivaju se zakonom Kantona.' Čl. 85: a court is founded for one municipality, or one for
  two or more.
* FBiH Zakon o sudovima čl. 4: 'Sudovi se osnivaju i ukidaju ovim Zakonom.' Čl. 1: the law covers municipal, cantonal courts and the Supreme Court.
  Čl. 22 st. 6: 'Općinski sudovi u Srednjobosanskom kantonu su: …' (Travnik, Bugojno, Kiseljak, Jajce).
* Ustav Federacije BiH čl. VI.7 tač. 2: 'Općinski sudovi se osnivaju zakonom i finansira ih kantonalna vlast.' It does not say whose law.

**Why a duty conflict and not only a question of competence.** Neither text speaks of a general power to regulate courts. Each says by which law a municipal
court comes into being. A court is founded once, by one act: founded by the federal law it is not founded by a law of the canton, and the reverse. No founding
honours both. The number of judges (BIH-3025) differs: two bodies can set the same number.

Modelling choices.
* Situation: a court to be founded. Conduct: the law that founds it (`Founding`).
* **Two laws together.** If a court could be founded by both laws at once, nothing would collide (`no_collision_if_joint`). This is the reading not taken:
  čl. 4 says 'ovim Zakonom', and a second law on a court that exists founds nothing.
* **Priority.** Čl. 80 st. 2 of the federal law puts it above 'drugim zakonima u Federaciji' and st. 4 has the cantonal legislatures align 'svoje zakone i druge
  propise'. Neither names a constitution, and an `overrides` clause works only inside one legal order. Two legal orders: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih3024

open BihLaw

inductive Level where
  | municipal
  | cantonal
  | supreme
  deriving Repr, DecidableEq

/-- A court of the Federation that is to be founded. -/
structure Court where
  level : Level
  /-- Its area lies in Srednjobosanski kanton. -/
  inCanton : Bool
  deriving Repr, DecidableEq

/-- The law that founds the court. -/
inductive Founding where
  | lawOfCanton
  /-- The Zakon o sudovima u Federaciji BiH itself. -/
  | federalCourtsLaw
  | otherAct
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .constitution, act := "Ustav Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
    article := "čl. 84 st. 1" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 4" }

/-- Čl. 84 st. 1 (quoted above). Conditions encoded: a municipal court, in this canton. -/
def cantonFounds : Norm Court Founding :=
  { source := cantonSource
    scope := fun c => c.level = .municipal ∧ c.inCanton = true
    deontic := .duty fun _ f => f = .lawOfCanton }

/-- Čl. 4 (quoted above). Condition encoded: none beyond the situation type; čl. 1 names all three levels. -/
def federationFounds : Norm Court Founding :=
  { source := federalSource
    scope := fun _ => True
    deontic := .duty fun _ f => f = .federalCourtsLaw }

/-- A municipal court in Vitez, where the federal law now has only a department of the court in Travnik. -/
def witness : Court := { level := .municipal, inCanton := true }

/-- Every municipal court of the canton is a collision, the four that čl. 22 st. 6 lists included. -/
theorem collide {c : Court} (h : c.level = .municipal ∧ c.inCanton = true) : Collide cantonFounds federationFounds c :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => Founding.noConfusion (h1.symm.trans h2)⟩

/-- A municipal court is to be founded in Vitez. The canton's Constitution has it founded by a law of the canton, čl. 4 of the federal law by that law
itself; one founding cannot be both. -/
theorem conflict : GenuineConflict cantonFounds federationFounds :=
  ⟨witness, collide ⟨rfl, rfl⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The laws that take part in founding a court, on the reading not taken. -/
structure Joint where
  lawOfCanton : Bool
  federalCourtsLaw : Bool
  deriving Repr, DecidableEq

def cantonFoundsJoint : Norm Court Joint :=
  { source := cantonSource, scope := cantonFounds.scope, deontic := .duty fun _ j => j.lawOfCanton = true }

def federationFoundsJoint : Norm Court Joint :=
  { source := federalSource, scope := federationFounds.scope, deontic := .duty fun _ j => j.federalCourtsLaw = true }

/-- Control: if one court could be founded by both laws together, nothing would collide. -/
theorem no_collision_if_joint (c : Court) : ¬ Collide cantonFoundsJoint federationFoundsJoint c :=
  fun ⟨_, _, h⟩ => h { lawOfCanton := true, federalCourtsLaw := true } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3024
