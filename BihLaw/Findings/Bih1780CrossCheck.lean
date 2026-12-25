import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-1780, cross-check (MH-1584)

Second formalization, written without reading `BihLaw.Findings.Bih1780` or the finding's explanation (`docs/method/cross-check.md`), from the
claim in MH-1584 and the text in `corpus/fbih/zakon-o-prekrsajima/` (63/14 with 19/25 applied by the project; see its `meta.json`).

**The texts** (Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25):

* čl. 58 st. 3: 'U slučaju kada je prekršajni nalog uručen u skladu sa članom 56. stav (2) tačka 3) ovog zakona ovlašteni organ obavijestit će
  vlasnika vozila ličnim uručenjem ili putem pošte da takav prekršajni nalog postaje konačan i izvršan u roku 10 dana od datuma obavještavanja.'
* čl. 56 as replaced by 19/25 čl. 2: st. 1 (the original and two copies); st. 2: 'Prekršajni nalog može se uručiti okrivljenom osobnim
  uručenjem ili uručenjem putem pošte.' There is no list and no further paragraph.
* čl. 56 st. 2 before 19/25: 'na bilo koji od sljedećih načina: 1) ličnim uručenjem, 2) uručenjem putem pošte ili 3) pričvršćivanjem ili
  ostavljanjem prekršajnog naloga na sigurnom i vidljivom mjestu na motornom vozilu …' (the Government's page of 63/14, read in MH-1584).

**The dead rule.** The condition of st. 3 is that the order was delivered in accordance with point 3 of čl. 56 st. 2. A delivery is in accordance
with a point only if the provision has that point and the way used is the one it names. The present st. 2 has no points (`points = []`).

**Readings.**

* *The reference is to the law as it stands* ('ovog zakona'). It is not read as keeping the replaced text alive. 19/25 has five articles and no
  transitional rule (čl. 5 is its entry into force), so nothing extends the old point 3 to orders delivered after 22. 3. 2025.
* *Orders left on a vehicle before that day* were delivered under the old point 3; the old rule is live for them (`live_before_19_25`). The
  situations here are orders delivered under the present čl. 56.
* *The two ways of st. 2 are not numbered*; even counted as points 1 and 2 there is no third (`dead_if_counted`), so the result does not rest on
  how the sentence is counted.
* *Čl. 18 st. 2* now applies the chapter of the criminal procedure law on service of documents. That is delivery under another law, not
  'u skladu sa članom 56. stav (2) tačka 3)', so it cannot meet the condition.
-/

namespace BihLaw.Findings.Bih1780CrossCheck

open BihLaw

/-- How an order reaches the accused. -/
inductive Way where
  | inPerson
  | byPost
  /-- fixed to or left on the motor vehicle -/
  | leftOnVehicle
  /-- any other way, e.g. one of the criminal procedure law (čl. 18 st. 2) -/
  | other
  deriving DecidableEq, Repr

/-- A misdemeanour order that has been delivered. -/
structure DeliveredOrder where
  way : Way
  deriving DecidableEq, Repr

/-- What the authority does about the owner of the vehicle. -/
structure Notice where
  /-- 'ličnim uručenjem ili putem pošte' -/
  inPersonOrByPost : Bool
  /-- the days, from the notice, after which it says the order becomes final and enforceable -/
  finalAfterDays : Nat

/-- Delivered in accordance with point `n` of a paragraph whose numbered points are `points`. -/
def UnderPoint (points : List Way) (n : Nat) (o : DeliveredOrder) : Prop :=
  1 ≤ n ∧ points[n - 1]? = some o.way

/-- The numbered points of čl. 56 st. 2 as it stands: none. -/
def points56 : List Way := []

/-- The same two ways, if one counts them as points. -/
def points56Counted : List Way := [.inPerson, .byPost]

/-- The points of čl. 56 st. 2 before 19/25. -/
def points56Before : List Way := [.inPerson, .byPost, .leftOnVehicle]

/-- čl. 58 st. 3, for a given content of čl. 56 st. 2. Condition: the order was delivered in accordance with its point 3. -/
def noticeSt3 (points : List Way) : Norm DeliveredOrder Notice :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 58 st. 3" }
    scope := UnderPoint points 3
    deontic := .duty fun _ c => c.inPersonOrByPost = true ∧ c.finalAfterDays = 10 }

/-- No order is delivered in accordance with point 3 of čl. 56 st. 2, which has no point 3. -/
theorem defect : DeadRule (noticeSt3 points56) := by
  intro o ⟨_, h⟩
  simp [points56] at h

theorem dead_if_counted : DeadRule (noticeSt3 points56Counted) := by
  intro o ⟨_, h⟩
  simp [points56Counted] at h

/-- Before 19/25 the rule governed an order left on the vehicle. -/
theorem live_before_19_25 : ¬ DeadRule (noticeSt3 points56Before) :=
  not_deadRule_of_scope (s := { way := .leftOnVehicle }) ⟨by decide, rfl⟩

end BihLaw.Findings.Bih1780CrossCheck
