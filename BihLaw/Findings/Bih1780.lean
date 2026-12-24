import BihLaw.Defects

/-!
# BIH-1780: notice to the vehicle owner for an order "uručen u skladu sa članom 56. stav (2) tačka 3)", a point that no longer exists

Federation of BiH, Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25; 19/25 applied in `corpus/`). Formalized in MH-1286.

* čl. 58 st. 3: "U slučaju kada je prekršajni nalog uručen u skladu sa članom 56. stav (2) tačka 3) ovog zakona ovlašteni organ obavijestit će
  vlasnika vozila ličnim uručenjem ili putem pošte da takav prekršajni nalog postaje konačan i izvršan u roku 10 dana od datuma obavještavanja."
* čl. 56 st. 2, as replaced by 19/25 čl. 2: "Prekršajni nalog može se uručiti okrivljenom osobnim uručenjem ili uručenjem putem pošte."

In 63/14 čl. 56 st. 2 had a tačka 3, an order left on the vehicle (`corpus/fbih/zakon-o-prekrsajima/meta.json`, notes on U-18/22 and on
19/25). 19/25 replaced the whole article, with no points and no such way, and left čl. 58 st. 3 as it was.

**The reading.** "uručen u skladu sa članom 56. stav (2) tačka 3)" names a way of delivery that this point provides. The reference works anew for
each order and so takes the article as it reads when the order is delivered, as in BIH-0431. Since 19/25 the paragraph has no
point, so no delivery is in accordance with one (`defect`). It cannot be saved by reading the words as naming one of the two ways left: st. 2
names both in one sentence, and neither concerns a vehicle or its owner; were the reference read so, the rule would live (`live_if_post`).

**Orders from before 19/25.** An order left on a vehicle while 63/14 stood in its first text does meet the condition
(`live_under_first_text`). Those are closed cases of the past; the finding is about the rule since the amendment.
-/

namespace BihLaw.Findings.Bih1780

open BihLaw

/-- Ways of delivering a misdemeanour order. -/
inductive Way where
  /-- "osobnim uručenjem" -/
  | personal
  /-- "uručenjem putem pošte" -/
  | post
  /-- left on the vehicle: only in the first text of čl. 56 -/
  | leftOnVehicle
  deriving DecidableEq, Repr

/-- The texts of čl. 56. -/
inductive Text where
  /-- 63/14 -/
  | first
  /-- as replaced by 19/25 čl. 2 -/
  | since1925
  deriving DecidableEq, Repr

/-- `Point t n w`: in text `t`, čl. 56 st. 2 has a point `n` and it provides the way `w`. For the first text only point 3 is recorded in the
corpus and used. The present st. 2 is one sentence without points. -/
def Point : Text → Nat → Way → Prop
  | .first, n, w => n = 3 ∧ w = .leftOnVehicle
  | .since1925, _, _ => False

/-- A misdemeanour order that has been delivered. -/
structure Order where
  way : Way
  /-- the offence involves a motor vehicle, so there is a "vlasnik vozila" -/
  vehicle : Bool
  deriving Repr

def src : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 58 st. 3" }

/-- čl. 58 st. 3 (quoted above), with `P n w` for "point `n` of čl. 56 st. 2 provides the way `w`". Conditions encoded: the order was delivered
in a way provided by čl. 56 st. 2 tač. 3, and there is a vehicle whose owner is to be notified. No exception is written elsewhere.
Conduct: whether the body notifies the owner. -/
def noticeWith (P : Nat → Way → Prop) : Norm Order Bool :=
  { source := src
    enacted := 20140814
    scope := fun s => P 3 s.way ∧ s.vehicle = true
    deontic := .duty fun _ notified => notified = true }

/-- The rule for orders delivered under text `t` of čl. 56. -/
def notice (t : Text) : Norm Order Bool := noticeWith (Point t)

/-- Since 19/25 čl. 56 st. 2 has no point 3, so no order is delivered in accordance with it. -/
theorem defect : DeadRule (notice .since1925) :=
  fun _ h => h.1

/-- Control: under the first text an order left on a vehicle meets the conditions. -/
theorem live_under_first_text : ¬ DeadRule (notice .first) :=
  not_deadRule_of_scope (s := ⟨.leftOnVehicle, true⟩) ⟨⟨rfl, rfl⟩, rfl⟩

/-- Control: if the reference were read as naming delivery by post, the rule would have cases. -/
theorem live_if_post : ¬ DeadRule (noticeWith fun n w => n = 3 ∧ w = .post) :=
  not_deadRule_of_scope (s := ⟨.post, true⟩) ⟨⟨rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih1780
