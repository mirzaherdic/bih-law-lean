import BihLaw.Defeasible

/-!
# BIH-3474: founding of the cantonal and municipal courts in Tuzlanski kanton: by a law of the canton (Constitution of the canton čl. 47 st. 2) vs by the Federation's courts law itself (FBiH Zakon o sudovima čl. 4, 22 st. 3, 25)

Formalized in MH-2505, which restated the finding from `competence` to `duty_conflict`, as was done for its twins BIH-3024, BIH-3267 and BIH-3277.

* Ustav Tuzlanskog kantona čl. 47 st. 1, 2: 'Sudsku vlast u Kantonu vrše Kantonalni sud i općinski sudovi.' 'Sudovi u Kantonu osnivaju se zakonom Kantona, a njihovo
  finansiranje će se vršiti iz budžeta Kantona.' So st. 2 covers both kinds of court. Čl. 58 st. 1 says of the municipal courts only 'osnivaju se zakonom';
  read with čl. 47 st. 2 that is the canton's law.
* čl. 14 st. 1: 'Kanton može prenijeti svoje nadležnosti na općinu i grad na svojoj teritoriji ili na federalnu vlast, na osnovu međusobnog dogovora i
  prihvatanja.' Written as an exception: a canton that had so transferred the founding of courts would ask for no law of its own. No such transfer is in
  the corpus, and čl. 4 of the federal law rests on none.
* FBiH Zakon o sudovima čl. 4: 'Sudovi se osnivaju i ukidaju ovim Zakonom.' Čl. 1: municipal, cantonal courts and the Supreme Court. Čl. 22 st. 3 names eight
  municipal courts 'u Tuzlanskom kantonu'; čl. 25 'Kantonalni sud u Tuzli za područje Tuzlanskog kantona'.
* Ustav Federacije BiH čl. VI.7 tač. 2: 'Općinski sudovi se osnivaju zakonom i finansira ih kantonalna vlast.' It does not say whose law; čl. V.11 tač. 1 does not say
  who founds the cantonal courts.

**Why a duty conflict and not only a question of competence.** Each text says by which law a court comes into being. A court is founded once, by one act: founded by
the federal law it is not founded by a law of the canton, and the reverse.

Modelling choices.
* Situation: a court to be founded. Conduct: the law that founds it (`Founding`).
* **Two laws together**: `no_collision_if_joint`, the reading not taken. Čl. 4 says 'ovim Zakonom', and a second law on a court that exists founds nothing.
* **Priority.** Čl. 80 st. 2 of the federal law puts it above 'drugim zakonima u Federaciji' and st. 4 has the cantonal legislatures align 'svoje zakone i druge
  propise'. Neither names a constitution, and an `overrides` clause works only inside one legal order. Two legal orders: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih3474

open BihLaw

inductive Level where
  | municipal
  | cantonal
  | supreme
  deriving Repr, DecidableEq

/-- A court of the Federation that is to be founded. -/
structure Court where
  level : Level
  /-- Its area lies in Tuzlanski kanton. -/
  inCanton : Bool
  /-- The canton has transferred the founding of courts to the federal authorities by agreement (čl. 14 st. 1). -/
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
  { jurisdiction := .canton "Tuzlanski", rank := .constitution, act := "Ustav Tuzlanskog kantona",
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 7/97, 3/99; Službene novine Tuzlanskog kantona 13/99, 10/00, 14/02, 6/04, 10/04",
    article }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 4" }

/-- Čl. 47 st. 2 with st. 1 (quoted above). Conditions encoded: a municipal or the cantonal court, in this canton. Exception: čl. 14 st. 1. -/
def cantonFounds : Norm Court Founding :=
  { source := cantonSource "čl. 47 st. 2"
    scope := fun c => (c.level = .municipal ∨ c.level = .cantonal) ∧ c.inCanton = true
    exceptions := [{ source := cantonSource "čl. 14 st. 1", holds := fun c => c.transferred = true }]
    deontic := .duty fun _ f => f = .lawOfCanton }

/-- Čl. 4 (quoted above). Condition encoded: none beyond the situation type; čl. 1 names all three levels. -/
def federationFounds : Norm Court Founding :=
  { source := federalSource
    scope := fun _ => True
    deontic := .duty fun _ f => f = .federalCourtsLaw }

/-- Every municipal and cantonal court of the canton is a genuine conflict, unless the canton has transferred the matter. -/
theorem genuine_at {c : Court} (h : cantonFounds.scope c) (ht : c.transferred = false) :
    GenuineConflictAt cantonFounds federationFounds c := by
  refine ⟨⟨⟨h, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, fun _ ⟨h1, h2⟩ => Founding.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he hh
  simp only [cantonFounds, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (ht.symm.trans hh)

/-- A municipal court is to be founded in Čelić, which the federal law now puts under the court in Tuzla. The canton's Constitution has it founded by a law of the
canton, čl. 4 of the federal law by that law itself; one founding cannot be both. -/
theorem conflict : GenuineConflict cantonFounds federationFounds :=
  ⟨{ level := .municipal, inCanton := true, transferred := false }, genuine_at ⟨.inl rfl, rfl⟩ rfl⟩

/-- The cantonal court in Tuzla (čl. 25 of the federal law): the same conflict. -/
theorem conflict_cantonal : GenuineConflict cantonFounds federationFounds :=
  ⟨{ level := .cantonal, inCanton := true, transferred := false }, genuine_at ⟨.inr rfl, rfl⟩ rfl⟩

/-- Control: had the canton transferred the founding of courts, its rule would ask for nothing. -/
theorem no_collision_if_transferred (c : Court) (h : c.transferred = true) : ¬ Collide cantonFounds federationFounds c :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-! ## The reading not taken -/

/-- The laws that take part in founding a court. -/
structure Joint where
  lawOfCanton : Bool
  federalCourtsLaw : Bool
  deriving Repr, DecidableEq

def cantonFoundsJoint : Norm Court Joint :=
  { cantonFounds with deontic := .duty fun _ j => j.lawOfCanton = true }

def federationFoundsJoint : Norm Court Joint :=
  { federationFounds with deontic := .duty fun _ j => j.federalCourtsLaw = true }

/-- Control: if one court could be founded by both laws together, nothing would collide. -/
theorem no_collision_if_joint (c : Court) : ¬ Collide cantonFoundsJoint federationFoundsJoint c :=
  fun ⟨_, _, h⟩ => h { lawOfCanton := true, federalCourtsLaw := true } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3474
