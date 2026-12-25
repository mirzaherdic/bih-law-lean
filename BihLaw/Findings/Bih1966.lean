import BihLaw.Defeasible

/-!
# BIH-1966: the association's representative in the body that arbitrates over a municipal budget in Unsko-sanski kanton: only if the municipality is a member (USK Zakon o lokalnoj samoupravi čl. 33 st. 3) vs always (FBiH Zakon o principima lokalne samouprave čl. 19 st. 3)

Formalized in MH-1407.

Modelling choices.
* Situation: a request for arbitration over an adopted budget of a municipality or city in the canton, which is or is not a member of the Savez
  općina i gradova Federacije Bosne i Hercegovine. Membership is a choice: units 'mogu formirati saveze' (49/06 čl. 51 st. 1), the
  council decides on joining (49/06 čl. 13 st. 2; USK čl. 21 st. 1 tač. f, 89 st. 4).
* Conduct: the members of the body. 'Čine', 'činit će' say of whom the body consists. So the cantonal clause 'ukoliko je dotična jedinica lokalne
  samouprave član tog Saveza' settles who is in the body of a unit outside the association: the others on the list. If it only said
  when the member is required and left the appointment free otherwise, nothing would collide (`no_collision_if_optional`).
* 'Ukoliko …' is read with the association's representative alone, not with the independent expert before it: 'tog Saveza' refers to the last item.
* The federal law binds the canton (čl. 3, 58 st. 2); its čl. 58 st. 4 ended only provisions standing on 7. 9. 2006. Two legal orders: neither
  the later nor the special law prevails, and neither yields.
-/

namespace BihLaw.Findings.Bih1966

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
  /-- the unit is a member of the Savez općina i gradova Federacije Bosne i Hercegovine -/
  member : Bool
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
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article }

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

/-- The members both lists name without a condition, and nobody from outside the lists. -/
def Common (b : Body) : Prop :=
  1 ≤ b.federalMinistry ∧ 1 ≤ b.cantonalMinistry ∧ 1 ≤ b.council ∧ 1 ≤ b.mayor ∧ b.independentExpert = 1 ∧ b.other = 0

/-- Cantonal čl. 33 st. 3: "Arbitražno tijelo čine predstavnici Federalnog ministarstva finansija, kantonalnog Ministarstva finansija, vijeća i
načelnika te nezavisni ekspert iz oblasti finansija i predstavnik Saveza općina i gradova Federacije Bosne i Hercegovine, ukoliko je dotična
jedinica lokalne samouprave član tog Saveza." Conditions: st. 1 (`Valid`). -/
def cantonBody : Norm Request Body :=
  { source := canton "čl. 33 st. 3"
    enacted := 20110528
    scope := Valid
    deontic := .duty fun r b => Common b ∧ b.association = if r.member then 1 else 0 }

/-- Every request over the budget of a unit outside the association collides. -/
theorem collide {r : Request} (h : Valid r) (hm : r.member = false) : Collide fbihBody cantonBody r := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro b ⟨hf, hc⟩
  have h1 : b.association = 1 := hf.2.2.2.2.2.1
  have h2 : b.association = if r.member then 1 else 0 := hc.2
  rw [hm, h1] at h2
  exact absurd h2 (by decide)

/-- The council of a municipality outside the association asks for arbitration on the sixth day. -/
def witness : Request := { by_ := .council, holdsItEndangers := true, day := 6, member := false }

/-- The witness in words: a municipality in the canton that has not joined the association; its council asks for arbitration six days after the
budget is adopted. The Federal Ministry forms the body under both laws: with a representative of the association under the
federal law, without one under the cantonal law. -/
theorem conflict : GenuineConflict fbihBody cantonBody :=
  ⟨witness, collide ⟨rfl, by decide, trivial⟩ rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A body that meets both lists for a member. -/
def full : Body := ⟨1, 1, 1, 1, 1, 1, 0⟩

/-- For a member of the association the two lists agree. -/
theorem no_collision_for_member {r : Request} (hm : r.member = true) : ¬ Collide fbihBody cantonBody r :=
  fun hc => hc.2.2 full ⟨⟨by decide, by decide, by decide, by decide, rfl, rfl, rfl⟩,
    ⟨by decide, by decide, by decide, by decide, rfl, rfl⟩, by rw [hm]; rfl⟩

/-- The reading not taken: outside the association the representative is not required, but may be appointed. -/
def cantonOptional : Norm Request Body :=
  { cantonBody with deontic := .duty fun r b => Common b ∧ (r.member = true → b.association = 1) }

theorem no_collision_if_optional (r : Request) : ¬ Collide fbihBody cantonOptional r :=
  fun hc => hc.2.2 full ⟨⟨by decide, by decide, by decide, by decide, rfl, rfl, rfl⟩,
    ⟨by decide, by decide, by decide, by decide, rfl, rfl⟩, fun _ => rfl⟩

end BihLaw.Findings.Bih1966
