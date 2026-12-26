import BihLaw.Defeasible

/-!
# BIH-3267: founding of the cantonal and municipal courts in Kanton 10: by a law of the canton (Constitution of the canton čl. 48, 70 st. 1) vs by the Federation's courts law itself (FBiH Zakon o sudovima čl. 4, 22 st. 10)

Formalized in MH-2265, which restated the finding from `competence` to `duty_conflict`, as MH-2102 did for its twin BIH-3024 (Srednjobosanski kanton).

* Ustav Hercegbosanske županije čl. 70 st. 1: 'Općinski sudovi osnivaju se zakonom Županije.' Čl. 48: 'Županijski sudovi osnivaju se zakonom Županije.'
  Čl. 71: a court is founded for one municipality, or one for two or more.
* FBiH Zakon o sudovima čl. 4: 'Sudovi se osnivaju i ukidaju ovim Zakonom.' Čl. 1: the law covers municipal, cantonal courts and the Supreme Court.
  Čl. 22 st. 10: 'Općinski sudovi u Kantonu 10 su:' Livno and Tomislavgrad. Čl. 25 tač. 10: 'Kantonalni sud u Livnu za područje Kantona 10.'
* Ustav Federacije BiH čl. VI.7 tač. 2: 'Općinski sudovi se osnivaju zakonom i finansira ih kantonalna vlast.' It does not say whose law. Čl. V.11 tač. 1 gives the cantons
  cantonal courts and does not say who founds them.

Text of the canton's Constitution: 3/96, transcribed by eye from the scan of the gazette, with the later amendments applied in this project.

**Why a duty conflict and not only a question of competence.** Neither text speaks of a general power to regulate courts. Each says by which law a court
comes into being. A court is founded once, by one act: founded by the federal law it is not founded by a law of the canton, and the reverse. No founding
honours both.

Modelling choices.
* Situation: a court to be founded. Conduct: the law that founds it (`Founding`).
* **Two laws together.** If a court could be founded by both laws at once, nothing would collide (`no_collision_if_joint`). This is the reading not taken:
  čl. 4 says 'ovim Zakonom', and a second law on a court that exists founds nothing.
* **Priority.** Čl. 80 st. 2 of the federal law puts it above 'drugim zakonima u Federaciji' and st. 4 has the cantonal legislatures align 'svoje zakone i druge
  propise'. Neither names a constitution, and an `overrides` clause works only inside one legal order. Two legal orders: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih3267

open BihLaw

inductive Level where
  | municipal
  | cantonal
  | supreme
  deriving Repr, DecidableEq

/-- A court of the Federation that is to be founded. -/
structure Court where
  level : Level
  /-- Its area lies in Kanton 10. -/
  inCanton : Bool
  deriving Repr, DecidableEq

/-- The law that founds the court. -/
inductive Founding where
  | lawOfCanton
  /-- The Zakon o sudovima u Federaciji BiH itself. -/
  | federalCourtsLaw
  | otherAct
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
    article }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 4" }

/-- Čl. 70 st. 1 (quoted above). Conditions encoded: a municipal court, in this canton. -/
def cantonFounds : Norm Court Founding :=
  { source := cantonSource "čl. 70 st. 1"
    scope := fun c => c.level = .municipal ∧ c.inCanton = true
    deontic := .duty fun _ f => f = .lawOfCanton }

/-- Čl. 4 (quoted above). Condition encoded: none beyond the situation type; čl. 1 names all three levels. -/
def federationFounds : Norm Court Founding :=
  { source := federalSource
    scope := fun _ => True
    deontic := .duty fun _ f => f = .federalCourtsLaw }

/-- The municipal court in Tomislavgrad, which čl. 22 st. 11 of the federal law has begin its work once the conditions for it are met. -/
def witness : Court := { level := .municipal, inCanton := true }

/-- Every municipal court of the canton is a collision. -/
theorem collide {c : Court} (h : c.level = .municipal ∧ c.inCanton = true) : Collide cantonFounds federationFounds c :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => Founding.noConfusion (h1.symm.trans h2)⟩

/-- A municipal court is to be founded in Tomislavgrad. The canton's Constitution has it founded by a law of the canton, čl. 4 of the federal law by that law
itself; one founding cannot be both. -/
theorem conflict : GenuineConflict cantonFounds federationFounds :=
  ⟨witness, collide ⟨rfl, rfl⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## The cantonal court -/

/-- Čl. 48 (quoted above). Conditions encoded: a cantonal court, in this canton. -/
def cantonFoundsCantonal : Norm Court Founding :=
  { source := cantonSource "čl. 48"
    scope := fun c => c.level = .cantonal ∧ c.inCanton = true
    deontic := .duty fun _ f => f = .lawOfCanton }

/-- The cantonal court in Livno (čl. 25 tač. 10 of the federal law). -/
def livno : Court := { level := .cantonal, inCanton := true }

/-- The same conflict for the cantonal court. -/
theorem conflict_cantonal : GenuineConflict cantonFoundsCantonal federationFounds :=
  ⟨livno, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => Founding.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## The reading not taken -/

/-- The laws that take part in founding a court. -/
structure Joint where
  lawOfCanton : Bool
  federalCourtsLaw : Bool
  deriving Repr, DecidableEq

def cantonFoundsJoint : Norm Court Joint :=
  { source := cantonSource "čl. 70 st. 1", scope := cantonFounds.scope, deontic := .duty fun _ j => j.lawOfCanton = true }

def federationFoundsJoint : Norm Court Joint :=
  { source := federalSource, scope := federationFounds.scope, deontic := .duty fun _ j => j.federalCourtsLaw = true }

/-- Control: if one court could be founded by both laws together, nothing would collide. -/
theorem no_collision_if_joint (c : Court) : ¬ Collide cantonFoundsJoint federationFoundsJoint c :=
  fun ⟨_, _, h⟩ => h { lawOfCanton := true, federalCourtsLaw := true } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3267
