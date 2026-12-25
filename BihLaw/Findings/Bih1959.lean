import BihLaw.Defeasible

/-!
# BIH-1959: members of the body that arbitrates over a municipal budget in Zapadnohercegovački kanton: three, from the canton's Ministry of Finance, the council and the mayor (ŽZH Zakon o lokalnoj samoupravi čl. 27 st. 3) vs also the Federal Ministry of Finance, an independent expert and the association of municipalities and cities (FBiH Zakon o principima lokalne samouprave čl. 19 st. 3)

Formalized in MH-1407.

Modelling choices.
* Situation: a request for arbitration over an adopted budget of a municipality or city in the canton. Conduct: the members of the body.
* 'Arbitražno tijelo činit će' says in both laws of whom the body consists. The cantonal list is complete: it counts its members ('jedan … jedan …
  jedan'), and the law 11/17 (čl. 5) took 'dva nezavisna eksperta iz oblasti financija' out of it, which would change nothing if others
  could still be appointed. On the other reading, a least number, nothing collides (`no_collision_if_minimum`).
* Who forms the body is BIH-1958; this pair collides whichever ministry does.
* The federal law binds the canton (čl. 3, 58 st. 2); its čl. 58 st. 4 ended only provisions standing on 7. 9. 2006. Two legal orders: neither
  the later nor the special law prevails, and neither yields.
-/

namespace BihLaw.Findings.Bih1959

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

/-- The body: how many members come from each. -/
structure Body where
  federalMinistry : Nat
  cantonalMinistry : Nat
  council : Nat
  mayor : Nat
  independentExpert : Nat
  /-- Savez općina i gradova Federacije Bosne i Hercegovine -/
  association : Nat
  /-- anyone else -/
  other : Nat
  deriving Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/09, 18/11, 11/17", article }

/-- Federal čl. 19 st. 3: "Arbitražno tijelo činit će predstavnici Federalnog ministarstva finansija, kantonalnog ministarstva finansija, općinskog
vijeća i općinskog načelnika/ce, nezavisni ekspert iz oblasti finansija i predstavnik Saveza općina i gradova Federacije Bosne i Hercegovine."
The list says of whom the body consists: each is in it and nobody else. How many representatives of the first four there are is left open.
Conditions: st. 1 (`Valid`). -/
def fbihBody : Norm Request Body :=
  { source := fbih "čl. 19 st. 3"
    enacted := 20060907
    scope := Valid
    deontic := .duty fun _ b => 1 ≤ b.federalMinistry ∧ 1 ≤ b.cantonalMinistry ∧ 1 ≤ b.council ∧ 1 ≤ b.mayor ∧
      b.independentExpert = 1 ∧ b.association = 1 ∧ b.other = 0 }

/-- Cantonal čl. 27 st. 3, as amended by 11/17: "Arbitražno tijelo činit će jedan predstavnik Ministarstva financija Županije, jedan predstavnik
općinskog vijeća, jedan predstavnik općinskog načelnika." Conditions: st. 1 (`Valid`). -/
def cantonBody : Norm Request Body :=
  { source := canton "čl. 27 st. 3"
    enacted := 20170818
    scope := Valid
    deontic := .duty fun _ b => b.cantonalMinistry = 1 ∧ b.council = 1 ∧ b.mayor = 1 ∧
      b.federalMinistry = 0 ∧ b.independentExpert = 0 ∧ b.association = 0 ∧ b.other = 0 }

/-- Every request made in time collides. -/
theorem collide {r : Request} (h : Valid r) : Collide fbihBody cantonBody r := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro b ⟨hf, hc⟩
  have h1 : 1 ≤ b.federalMinistry := hf.1
  have h2 : b.federalMinistry = 0 := hc.2.2.2.1
  omega

/-- The mayor asks for arbitration on the fifth day. -/
def witness : Request := { by_ := .mayor, holdsItEndangers := true, day := 5 }

/-- The witness in words: five days after the budget is adopted, the mayor of a municipality in the canton asks for arbitration. The federal law
puts a representative of the Federal Ministry, an independent expert and a representative of the association in the body; the cantonal law
makes it a body of three without them. -/
theorem conflict : GenuineConflict fbihBody cantonBody :=
  ⟨witness, collide ⟨rfl, by decide, trivial⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not taken: the cantonal list names the least the body must have. -/
def cantonMinimum : Norm Request Body :=
  { cantonBody with deontic := .duty fun _ b => 1 ≤ b.cantonalMinistry ∧ 1 ≤ b.council ∧ 1 ≤ b.mayor }

theorem no_collision_if_minimum (r : Request) : ¬ Collide fbihBody cantonMinimum r :=
  fun hc => hc.2.2 ⟨1, 1, 1, 1, 1, 1, 0⟩
    ⟨⟨by decide, by decide, by decide, by decide, rfl, rfl, rfl⟩, ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih1959
