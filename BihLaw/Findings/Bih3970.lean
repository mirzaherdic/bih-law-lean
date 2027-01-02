import BihLaw.Defeasible

/-!
# BIH-3970: founding of the cantonal court in Zapadnohercegovački kanton: by a law of the canton (Constitution of the canton čl. 49) vs by the Federation's courts law itself (FBiH Zakon o sudovima čl. 4, 25 tač. 8)

Formalized in MH-2940, as its twins BIH-3277 (Posavina canton) and BIH-3267 (Kanton 10) in MH-2265.

* Ustav Županije Zapadnohercegovačke čl. 49: 'Županijski sud osniva se zakonom Županije.' Čl. 71 st. 1 has the municipal courts founded 'zakonom', without
  saying whose, so they are no part of this finding. Amendment XLVI (10/04) took the word 'Županije' out of čl. 71 and left it in čl. 49.
* FBiH Zakon o sudovima čl. 4: 'Sudovi se osnivaju i ukidaju ovim Zakonom.' Čl. 1: the law covers municipal, cantonal courts and the Supreme Court. Čl. 25
  tač. 8: 'Kantonalni sud u Širokom Brijegu za područje Zapadnohercegovačkog kantona'.
* Ustav Federacije BiH čl. V.11 tač. 1: 'Kantoni imaju sudove …' It does not say who founds them.

Text of the canton's Constitution: the Constitution of 1996 with its amendments applied in this project; no official consolidated text.

**Why a duty conflict and not only a question of competence.** Neither text speaks of a general power to regulate courts. Each says by which law a court
comes into being. A court is founded once, by one act: founded by the federal law it is not founded by a law of the canton, and the reverse. No founding
honours both.

Modelling choices.
* Situation: a court to be founded. Conduct: the law that founds it (`Founding`).
* **Two laws together.** If a court could be founded by both laws at once, nothing would collide (`no_collision_if_joint`). This is the reading not taken: čl.
  4 says 'ovim Zakonom', and a second law on a court that exists founds nothing.
* **Transfer of powers.** Čl. 17 st. 1: 'Županija može, sukladno Ustavu Federacije, zakonom prenijeti dio svojih ovlasti na općine u svom teritoriju ili na
  federalnu vlast.' Written as an exception of the canton's rule in favour of the federal law: with such a law nothing collides
  (`no_collision_if_transferred`). It does not settle the pair: the transfer is the canton's own choice, čl. 4 of the federal law does not rest on one, and no
  such law of the canton is in the corpus.
* **Priority.** Čl. 80 st. 2 of the federal law puts it above 'drugim zakonima u Federaciji' and st. 4 has the cantonal legislatures align 'svoje zakone i
  druge propise'. Neither names a constitution, and an `overrides` clause works only inside one legal order. Two legal orders: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih3970

open BihLaw

inductive Level where
  | municipal
  | cantonal
  | supreme
  deriving Repr, DecidableEq

/-- A court of the Federation that is to be founded. -/
structure Court where
  level : Level
  /-- Its area lies in Zapadnohercegovački kanton. -/
  inCanton : Bool
  /-- The canton has transferred the founding of this court to the federal authorities by a law of its own. -/
  transferred : Bool
  deriving Repr, DecidableEq

/-- The law that founds the court. -/
inductive Founding where
  | lawOfCanton
  /-- The Zakon o sudovima u Federaciji BiH itself. -/
  | federalCourtsLaw
  | otherAct
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution, act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11",
    article }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 4" }

/-- Čl. 49 (quoted above). Conditions encoded: a cantonal court, in this canton. Exception: čl. 17 st. 1, a transfer of the power to the Federation. -/
def cantonFounds : Norm Court Founding :=
  { source := cantonSource "čl. 49"
    scope := fun c => c.level = .cantonal ∧ c.inCanton = true
    exceptions := [{ source := cantonSource "čl. 17 st. 1", holds := fun c => c.transferred = true }]
    deontic := .duty fun _ f => f = .lawOfCanton }

/-- Čl. 4 (quoted above). Condition encoded: none beyond the situation type; čl. 1 names all three levels. -/
def federationFounds : Norm Court Founding :=
  { source := federalSource
    scope := fun _ => True
    deontic := .duty fun _ f => f = .federalCourtsLaw }

/-- The cantonal court in Široki Brijeg (čl. 25 tač. 8 of the federal law). -/
def sirokiBrijeg : Court := { level := .cantonal, inCanton := true, transferred := false }

theorem canton_applies {c : Court} (h : c.level = .cantonal ∧ c.inCanton = true) (ht : c.transferred = false) : cantonFounds.applies c := by
  refine ⟨h, ?_⟩
  intro e he hh
  simp only [cantonFounds, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (ht.symm.trans hh)

/-- Every cantonal court of the canton is a collision, unless the canton gave the matter to the Federation. -/
theorem collide {c : Court} (h : c.level = .cantonal ∧ c.inCanton = true) (ht : c.transferred = false) :
    Collide cantonFounds federationFounds c :=
  ⟨canton_applies h ht, Norm.applies_of_no_exceptions rfl trivial, fun _ ⟨h1, h2⟩ => Founding.noConfusion (h1.symm.trans h2)⟩

/-- The cantonal court in Široki Brijeg: the canton's Constitution has it founded by a law of the canton, čl. 4 of the federal law by that law itself; one
founding cannot be both. -/
theorem conflict : GenuineConflict cantonFounds federationFounds :=
  ⟨sirokiBrijeg, collide ⟨rfl, rfl⟩ rfl, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: where the canton has transferred the matter to the Federation, its rule asks for nothing. -/
theorem no_collision_if_transferred (c : Court) (h : c.transferred = true) : ¬ Collide cantonFounds federationFounds c :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-! ## The reading not taken -/

/-- The laws that take part in founding a court. -/
structure Joint where
  lawOfCanton : Bool
  federalCourtsLaw : Bool
  deriving Repr, DecidableEq

def cantonFoundsJoint : Norm Court Joint :=
  { source := cantonFounds.source, scope := cantonFounds.scope, exceptions := cantonFounds.exceptions, deontic := .duty fun _ j => j.lawOfCanton = true }

def federationFoundsJoint : Norm Court Joint :=
  { source := federalSource, scope := federationFounds.scope, deontic := .duty fun _ j => j.federalCourtsLaw = true }

/-- Control: if one court could be founded by both laws together, nothing would collide. -/
theorem no_collision_if_joint (c : Court) : ¬ Collide cantonFoundsJoint federationFoundsJoint c :=
  fun ⟨_, _, h⟩ => h { lawOfCanton := true, federalCourtsLaw := true } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3970
