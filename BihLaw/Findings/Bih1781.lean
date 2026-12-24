import BihLaw.Defects

/-!
# BIH-1781 (rejected): the misdemeanour order must state the date of its delivery

Federation of BiH, Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25). Examined in MH-1286.

* čl. 55 st. 1 tač. 5: "Prekršajni nalog izdaje se u pisanoj formi i mora sadržavati sljedeće podatke: … datum izdavanja i datum uručenja kao što
  je određeno u članu 56. stav (3) ovog zakona;"
* čl. 56 st. 1: "Prekršajni nalog sastoji se od originala i najmanje dvije kopije. Original zadržava ovlašteni organ u svojoj evidenciji. Dvije
  kopije uručuju se okrivljenom."
* čl. 56 st. 2: "Prekršajni nalog može se uručiti okrivljenom osobnim uručenjem ili uručenjem putem pošte."

**Why it is no impossible duty.** The candidate took delivery by post as given. It is the body's own choice: čl. 56 st. 2 lets it deliver in
person or by post, for every order. Delivered in person, the order is handed over on a day the body knows and can write into it
(`not_defect`), even on the strictest reading, on which the date must stand in the order when it leaves the body. A duty that rules out one of two
ways open to the addressee is not impossible. Two controls: were post the only way, no conduct would do on that reading (`impossible_if_only_post`);
and if the date may be entered when the order is delivered (on the original the body keeps, čl. 56 st. 1), post does as well
(`post_does_if_entered_on_delivery`).

What remains is the reference to čl. 56 st. 3, which 19/25 removed: LINT-00164.
-/

namespace BihLaw.Findings.Bih1781

open BihLaw

/-- The ways of čl. 56 st. 2. -/
inductive Way where
  | personal
  | post
  deriving DecidableEq, Repr

/-- A misdemeanour order to be delivered; days are counted from any fixed day. -/
structure Order where
  issued : Nat
  /-- days a letter takes to the addressee -/
  transit : Nat
  deriving Repr

/-- What the body does with the order. -/
structure Handling where
  way : Way
  /-- the day the order leaves the body: handed over, or posted -/
  leaves : Nat
  /-- the day the date of delivery is written into it -/
  written : Nat
  deriving Repr

/-- The day of delivery. -/
def delivered (s : Order) (c : Handling) : Nat :=
  match c.way with
  | .personal => c.leaves
  | .post => c.leaves + s.transit

/-- When the date must stand in the order. -/
inductive Reading where
  /-- when it leaves the body: the copies served must hold it (the strictest reading) -/
  | whenItLeaves
  /-- it may be entered at delivery or after -/
  | onDelivery
  deriving DecidableEq, Repr

/-- čl. 55 st. 1 tač. 5 (quoted above). Condition: a misdemeanour order (every one; a letter takes at least a day). Compliant: the order is delivered
in a way `open_` to the body, not before it is issued; the date is written when it is known, not before the delivery; and on `.whenItLeaves`
not after the order has left. -/
def stateDate (r : Reading) (open_ : Way → Prop) : Norm Order Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
        gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 55 st. 1 tač. 5" }
    enacted := 20140814
    scope := fun s => 0 < s.transit
    deontic := .duty fun s c => open_ c.way ∧ s.issued ≤ c.leaves ∧ delivered s c ≤ c.written ∧
      (r = .whenItLeaves → c.written ≤ c.leaves) }

/-- The rejection: čl. 56 st. 2 leaves both ways open, and an order handed over in person can state that day. -/
theorem not_defect : ¬ ImpossibleDuty (stateDate .whenItLeaves fun _ => True) :=
  not_impossibleDuty_of_meetable (n := stateDate .whenItLeaves fun _ => True) rfl fun s _ =>
    ⟨⟨.personal, s.issued, s.issued⟩, trivial, Nat.le_refl _, Nat.le_refl _, fun _ => Nat.le_refl _⟩

/-- What the candidate rested on: were post the only way, no conduct would comply on the strictest reading. -/
theorem impossible_if_only_post : ImpossibleDuty (stateDate .whenItLeaves (· = .post)) := by
  refine (impossibleDuty_iff (n := stateDate .whenItLeaves (· = .post)) rfl).2
    ⟨⟨0, 5⟩, Norm.applies_of_no_exceptions rfl (by decide : 0 < 5), ?_⟩
  intro ⟨way, leaves, written⟩ ⟨hw, _, h1, h2⟩
  have hw' : way = .post := hw
  subst hw'
  have h1' : leaves + 5 ≤ written := h1
  have h2' : written ≤ leaves := h2 rfl
  omega

/-- If the date may be entered at delivery, the duty can be met by post as well. -/
theorem post_does_if_entered_on_delivery : ¬ ImpossibleDuty (stateDate .onDelivery (· = .post)) :=
  not_impossibleDuty_of_meetable (n := stateDate .onDelivery (· = .post)) rfl fun s _ =>
    ⟨⟨.post, s.issued, s.issued + s.transit⟩, rfl, Nat.le_refl _, Nat.le_refl _, fun h => nomatch h⟩

end BihLaw.Findings.Bih1781
