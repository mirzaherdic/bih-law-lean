import BihLaw.Defeasible

/-!
# BIH-1958: the body that arbitrates over a municipal budget in Zapadnohercegovački kanton: formed by the canton's Ministry of Finance (ŽZH Zakon o lokalnoj samoupravi čl. 27 st. 2) vs by the Federal Ministry of Finance (FBiH Zakon o principima lokalne samouprave čl. 19 st. 2)

Formalized in MH-1407.

Modelling choices.
* Situation: a request for arbitration over an adopted budget of a municipality or city in the canton. Conduct: which ministry forms the body
  that arbitrates. Both laws know one arbitration with one binding finding ('tijelo … čiji je nalaz obavezujući'), so one ministry forms it.
* The federal law binds the canton: it speaks of every municipality and city of the Federation (čl. 3), orders the cantons to bring their laws
  into line (čl. 58 st. 2) and leaves nothing in čl. 19 to cantonal law. Its čl. 58 st. 4 ended only provisions standing on 7. 9. 2006; the
  cantonal one is of 2009.
* Laws of two legal orders: neither the later nor the special one prevails, and neither yields.
-/

namespace BihLaw.Findings.Bih1958

open BihLaw

/-- Who asks for the arbitration. -/
inductive Requester where
  | mayor
  | council
  /-- `n` councillors of a council of `total` -/
  | councillors (n total : Nat)
  deriving Repr

/-- An adopted budget of a municipality or city in the canton over which arbitration is asked for. -/
structure Request where
  by_ : Requester
  /-- they hold that a position of the budget may endanger the unit's work ('smatraju da … može ugroziti funkcioniranje') -/
  holdsItEndangers : Bool
  /-- days from the adoption of the budget to the request -/
  day : Nat
  deriving Repr

/-- St. 1 of both articles, in the same words: the mayor, the council or a third of the councillors, holding that a position of the adopted
budget may endanger the work of the unit, may ask for arbitration within seven days. What counts is what they hold ('smatraju'), so no body
has to determine the danger first. -/
def Valid (r : Request) : Prop :=
  r.holdsItEndangers = true ∧ r.day ≤ 7 ∧
    match r.by_ with
    | .mayor => True
    | .council => True
    | .councillors n total => total ≤ 3 * n

inductive Ministry where
  | federal
  | cantonal
  deriving Repr, DecidableEq

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/09, 18/11, 11/17", article }

/-- Federal čl. 19 st. 2: "Arbitražu će u roku od mjesec dana vršiti tijelo koje će formirati Federalno ministarstvo finansija, čiji je nalaz
obavezujući." Conditions: st. 1 (`Valid`). -/
def fbihForms : Norm Request Ministry :=
  { source := fbih "čl. 19 st. 2"
    enacted := 20060907
    scope := Valid
    deontic := .duty fun _ m => m = .federal }

/-- Cantonal čl. 27 st. 2: "Arbitražu će u roku od mjesec dana obavljati tijelo koje će formirati Ministarstvo financija Županije, čiji je nalaz
obvezujući." Conditions: st. 1 (`Valid`). -/
def cantonForms : Norm Request Ministry :=
  { source := canton "čl. 27 st. 2"
    enacted := 20090311
    scope := Valid
    deontic := .duty fun _ m => m = .cantonal }

/-- Every request made in time collides, whoever makes it. -/
theorem collide {r : Request} (h : Valid r) : Collide fbihForms cantonForms r :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    fun _ hm => Ministry.noConfusion (hm.1.symm.trans hm.2)⟩

/-- Nine of 25 councillors, on the third day. -/
def witness : Request := { by_ := .councillors 9 25, holdsItEndangers := true, day := 3 }

/-- The witness in words: three days after the budget of a municipality in the canton is adopted, nine of its 25 councillors ask for arbitration
because they hold that one position endangers the municipality's work. St. 1 of both articles is met. The federal law has the Federal Ministry
of Finance form the body, the cantonal law the canton's Ministry. -/
theorem conflict : GenuineConflict fbihForms cantonForms :=
  ⟨witness, collide ⟨rfl, by decide, by show 25 ≤ 3 * 9; decide⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1958
