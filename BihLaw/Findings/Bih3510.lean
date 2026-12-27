import BihLaw.Defeasible

/-!
# BIH-3510: founding of the cantonal and municipal courts in Bosansko-podrinjski kanton: by the Assembly, by a law of the canton (Constitution of the canton čl. 38, 57 st. 2, 23 tač. g) vs by the Federation's courts law itself (FBiH Zakon o sudovima čl. 4, 22 st. 5, 25)

Formalized in MH-2427, as its twins BIH-3024 (Srednjobosanski kanton) and BIH-3267 (Kanton 10).

* Ustav Bosansko-podrinjskog kantona Goražde čl. 57 st. 2: 'Općinski sudovi se osnivaju Zakonom Bosansko-podrinjskog kantona Goražde i finansira ih Kantonalna
  vlast.' Čl. 38: 'Kantonalni sudovi osnivaju se zakonom Kantona.' Čl. 23 tač. g: the Assembly 'osniva kantonalne i opštinske sudove i utvrđuje njihove
  nadležnosti'; it does so by law, as čl. 38 and 57 say, so it is no norm of its own here. The jurisdiction it sets is not claimed.
* FBiH Zakon o sudovima čl. 4: 'Sudovi se osnivaju i ukidaju ovim Zakonom.'
  Čl. 1: the law covers municipal courts, cantonal courts and the Supreme Court.
  Čl. 22 st. 5: 'Općinski sud u Bosanskopodrinjskom kantonu – Goražde je Općinski sud u Goraždu …'. Čl. 25 tač. 5: 'Kantonalni sud u Goraždu za područje
  Bosanskopodrinjskog kantona - Goražde'.
* Ustav Federacije BiH čl. VI.7 tač. 2: 'Općinski sudovi se osnivaju zakonom i finansira ih kantonalna vlast.' It does not say whose law.
  Čl. V.11 tač. 1 gives the cantons cantonal courts and does not say who founds them.

Text of the canton's Constitution: no official consolidated text of today; the canton's web copies, amendments applied in this project.

**Why a duty conflict and not only a question of competence.** Neither text speaks of a general power to regulate courts. Each says by which law a court
comes into being. A court is founded once, by one act: founded by the federal law it is not founded by a law of the canton, and the reverse. No founding
honours both. The number of judges differs: two bodies can set the same number.

Modelling choices.
* Situation: a court to be founded. Conduct: the law that founds it (`Founding`).
* **Two laws together.** If a court could be founded by both laws at once, nothing would collide (`no_collision_if_joint`). This is the reading not taken:
  čl. 4 says 'ovim Zakonom', and a second law on a court that exists founds nothing.
* **Priority.** Čl. 80 st. 2 of the federal law puts it above 'drugim zakonima u Federaciji' and st. 4 has the cantonal legislatures align 'svoje zakone i druge
  propise'. Neither names a constitution, and an `overrides` clause works only inside one legal order. Two legal orders: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih3510

open BihLaw

inductive Level where
  | municipal
  | cantonal
  | supreme
  deriving Repr, DecidableEq

/-- A court of the Federation that is to be founded. -/
structure Court where
  level : Level
  /-- Its area lies in Bosansko-podrinjski kanton. -/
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
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution, act := "Ustav Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04",
    article }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 4" }

/-- Čl. 57 st. 2 (quoted above). Conditions encoded: a municipal court, in this canton. -/
def cantonFounds : Norm Court Founding :=
  { source := cantonSource "čl. 57 st. 2"
    scope := fun c => c.level = .municipal ∧ c.inCanton = true
    deontic := .duty fun _ f => f = .lawOfCanton }

/-- Čl. 4 (quoted above). Condition encoded: none beyond the situation type; čl. 1 names all three levels. -/
def federationFounds : Norm Court Founding :=
  { source := federalSource
    scope := fun _ => True
    deontic := .duty fun _ f => f = .federalCourtsLaw }

/-- The municipal court in Goražde (čl. 22 st. 5 of the federal law). -/
def witness : Court := { level := .municipal, inCanton := true }

/-- Every municipal court of the canton is a collision, those that čl. 22 lists included. -/
theorem collide {c : Court} (h : c.level = .municipal ∧ c.inCanton = true) : Collide cantonFounds federationFounds c :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => Founding.noConfusion (h1.symm.trans h2)⟩

/-- The municipal court in Goražde is to be founded. The canton's Constitution has it founded by a law of the canton, čl. 4 of the federal law by that law
itself; one founding cannot be both. -/
theorem conflict : GenuineConflict cantonFounds federationFounds :=
  ⟨witness, collide ⟨rfl, rfl⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## The cantonal court -/

/-- Čl. 38, second sentence (quoted above). Conditions encoded: a cantonal court, in this canton. -/
def cantonFoundsCantonal : Norm Court Founding :=
  { source := cantonSource "čl. 38"
    scope := fun c => c.level = .cantonal ∧ c.inCanton = true
    deontic := .duty fun _ f => f = .lawOfCanton }

/-- The cantonal court in Goražde (čl. 25 tač. 5 of the federal law). -/
def cantonalCourt : Court := { level := .cantonal, inCanton := true }

/-- The same conflict for the cantonal court. -/
theorem conflict_cantonal : GenuineConflict cantonFoundsCantonal federationFounds :=
  ⟨cantonalCourt, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => Founding.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## The reading not taken -/

/-- The laws that take part in founding a court. -/
structure Joint where
  lawOfCanton : Bool
  federalCourtsLaw : Bool
  deriving Repr, DecidableEq

def cantonFoundsJoint : Norm Court Joint :=
  { source := cantonFounds.source, scope := cantonFounds.scope, deontic := .duty fun _ j => j.lawOfCanton = true }

def federationFoundsJoint : Norm Court Joint :=
  { source := federalSource, scope := federationFounds.scope, deontic := .duty fun _ j => j.federalCourtsLaw = true }

/-- Control: if one court could be founded by both laws together, nothing would collide. -/
theorem no_collision_if_joint (c : Court) : ¬ Collide cantonFoundsJoint federationFoundsJoint c :=
  fun ⟨_, _, h⟩ => h { lawOfCanton := true, federalCourtsLaw := true } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3510
