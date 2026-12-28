import BihLaw.Defeasible

/-!
# BIH-3957 (rejected): author's economic rights when only a grandchild survives: to the child's children (Brčko Zakon o nasljeđivanju čl. 11) vs to Brčko District (čl. 31 with čl. 29)

Formalized in MH-2780 from the corpus text of the Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine (36/17, as adopted, not amended).

* Čl. 8 st. 1: 'Ako ovim zakonom nije drukčije određeno, na osnovu zakona umrlog nasljeđuju: svi njegovi potomci, …'. Čl. 8 st. 4, čl. 22 st. 1: the District inherits if there is no other statutory heir.
* Čl. 11 (quoted below) and čl. 13 st. 1, 2: descendants of a child, or of a parent, who died earlier take 'dio … koji bi … pripao da je nadživio ostavioca'.
* Čl. 29: 'Autorska imovinska prava umrlog nasljeđuju njegova djeca, njegov bračni partner i njegovi roditelji.' Čl. 30: these persons inherit by orders. Čl. 31: without them, the District.

**The reading.** Čl. 11 shares out the estate among the heirs of čl. 8 st. 1: a grandchild is an heir as one of 'svi njegovi potomci'. That circle stands only 'ako ovim zakonom nije drukčije određeno', and čl. 29
to 31 lay down another one for author's economic rights, with its own orders and its own last heir. So čl. 11 does not reach these rights (`ownCircle`), and nothing collides (`not_genuine`).

**Grounds.** This is an inference: the clause stands in čl. 8, not in čl. 11. Čl. 13 lets siblings step into a parent's place in the words of čl. 11; if čl. 11 stood beside čl. 29, so would čl. 13
(`siblings_likewise`), and the short list of čl. 29 would shut out nobody of the kind it leaves out. Compared whole, the order for author's rights is the narrower of the two and prevails (`settled_as_orders`).

**Other readings.** If 'djeca' in čl. 29 takes in whoever stands in a child's place, the grandchild inherits and čl. 31 does not apply: nothing collides either (`no_collision_if_read_into`). Who inherits differs
between the two readings, and the text does not say in so many words. Only čl. 11 and čl. 31 side by side, neither limiting the other, collide (`genuine_if_side_by_side`).
-/

namespace BihLaw.Findings.Bih3957

/-- What is inherited. -/
inductive Asset where
  /-- 'autorska imovinska prava' (čl. 29). -/
  | authorRights
  | other
  deriving DecidableEq, Repr

/-- An inheritance by law. The deceased leaves no relatives other than those named here. -/
structure Case where
  asset : Asset
  /-- a child survives and inherits -/
  child : Bool
  /-- a spouse, or an extramarital partner (čl. 9 st. 1), survives and inherits -/
  spouse : Bool
  /-- a parent survives and inherits -/
  parent : Bool
  /-- a child died before the deceased and left descendants who survive -/
  childLine : Bool
  /-- a parent died before the deceased and left other descendants who survive (siblings and theirs) -/
  parentLine : Bool
  deriving DecidableEq, Repr

/-- Who gets the share that the relative who died earlier would have had (the whole, where nobody else inherits). -/
inductive Taker where
  /-- a child, spouse or parent: 'nasljednik iz člana 29' -/
  | listed
  | grandchild
  | sibling
  | district
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 36/17", article }

/-- Čl. 11 by its own words: 'Dio zaostavštine koji bi pripao ranije umrlom djetetu da je nadživjelo ostavioca nasljeđuju njegova djeca, unučad ostaviočeva, na jednake dijelove, …'.
Condition: a child died earlier and left descendants. Any asset of the estate. -/
def childShareAlone : Norm Case Taker :=
  { source := src "čl. 11"
    scope := fun s => s.childLine = true
    deontic := .duty fun _ t => t = .grandchild }

/-- Čl. 8 st. 1 'Ako ovim zakonom nije drukčije određeno', filled by čl. 29 to 31 for author's economic rights. -/
def ownCircle : Exception Case :=
  { source := src "čl. 8 st. 1, čl. 29"
    holds := fun s => s.asset = .authorRights }

/-- Čl. 11 within the circle of čl. 8 st. 1. -/
def childShare : Norm Case Taker := { childShareAlone with exceptions := [ownCircle] }

/-- Čl. 31: 'Ukoliko nema nasljednika iz člana 29 ovog zakona, autorska imovinska prava postaju vlasništvo Brčko distrikta.' With čl. 29: 'njegova djeca, njegov bračni partner i njegovi roditelji'.
Conditions: author's economic rights; no child, spouse or parent. -/
def district : Norm Case Taker :=
  { source := src "čl. 31"
    scope := fun s => s.asset = .authorRights ∧ s.child = false ∧ s.spouse = false ∧ s.parent = false
    deontic := .duty fun _ t => t = .district }

/-- A writer without a will, spouse or living parent, whose only child died earlier and left a daughter. -/
def writer : Case := ⟨.authorRights, false, false, false, true, false⟩

/-- **The rejection**: where čl. 31 governs, čl. 11 does not. -/
theorem not_genuine : ¬ GenuineConflict childShare district :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨ownCircle, List.Mem.head _, h.1.2.1.1.1⟩) h

/-- Čl. 11 keeps the rest of the writer's estate. -/
theorem keeps_cases : childShare.applies { writer with asset := .other } := by
  refine ⟨rfl, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Asset.noConfusion h
  | tail _ h => cases h

/-! ## The two orders of succession compared whole -/

/-- The general order (čl. 8 to 22): the District takes only if no relative of the circle of čl. 8 st. 1 is left. -/
def generalOrder : Norm Case Taker :=
  { source := src "čl. 8 to 22"
    scope := fun _ => True
    deontic := .duty fun s t => t = .district ↔
      (s.child = false ∧ s.spouse = false ∧ s.parent = false ∧ s.childLine = false ∧ s.parentLine = false) }

/-- The order for author's economic rights (čl. 29 to 31): the District takes if nobody of čl. 29 is left. -/
def authorOrder : Norm Case Taker :=
  { source := src "čl. 29 to 31"
    scope := fun s => s.asset = .authorRights
    deontic := .duty fun s t => t = .district ↔ (s.child = false ∧ s.spouse = false ∧ s.parent = false) }

/-- They differ on the writer's rights. -/
theorem orders_collide : Collide authorOrder generalOrder writer := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, fun t ⟨h, h'⟩ => ?_⟩
  exact Bool.noConfusion (h'.1 (h.2 ⟨rfl, rfl, rfl⟩)).2.2.2.1

/-- *Lex specialis*: the order for author's rights prevails. -/
theorem settled_as_orders : Settled authorOrder generalOrder :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { writer with asset := .other }, trivial, fun h => Asset.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Other readings -/

/-- Čl. 31 if 'djeca' in čl. 29 takes in those who stand in a child's place under čl. 11. -/
def districtAfterLine : Norm Case Taker :=
  { district with scope := fun s => district.scope s ∧ s.childLine = false }

/-- Then the grandchild inherits, and nothing collides. -/
theorem no_collision_if_read_into (s : Case) : ¬ Collide childShareAlone districtAfterLine s :=
  fun h => Bool.noConfusion ((h.1.1 : s.childLine = true).symm.trans h.2.1.1.2)

/-- The reading **not** taken: čl. 11 and čl. 31 side by side. The conditions cross, and the conflict is genuine. -/
theorem genuine_if_side_by_side : GenuineConflict childShareAlone district :=
  ⟨writer,
   ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    fun _ ⟨h, h'⟩ => Taker.noConfusion ((h : _ = Taker.grandchild).symm.trans h')⟩,
   unsettled_within_act_of_incomparable rfl
     (not_moreSpecific_of (t := { writer with asset := .other }) rfl (fun h => Asset.noConfusion h.1))
     (not_moreSpecific_of (t := { writer with childLine := false }) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h))
     (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 13 st. 1, 2 by its own words: the share of a parent who died earlier 'koji bi mu pripao da je nadživio ostavioca' goes to the parent's descendants. Conditions: a parent died earlier and left
descendants; the deceased left none (čl. 12 st. 1, čl. 8 st. 3). -/
def parentShareAlone : Norm Case Taker :=
  { source := src "čl. 13 st. 1 and 2"
    scope := fun s => s.parentLine = true ∧ s.child = false ∧ s.childLine = false
    deontic := .duty fun _ t => t = .sibling }

/-- On that reading a brother or sister, whom čl. 29 leaves out, would claim against čl. 31 in the same way. -/
theorem siblings_likewise : GenuineConflict parentShareAlone district :=
  ⟨⟨.authorRights, false, false, false, false, true⟩,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    fun _ ⟨h, h'⟩ => Taker.noConfusion ((h : _ = Taker.sibling).symm.trans h')⟩,
   unsettled_within_act_of_incomparable rfl
     (not_moreSpecific_of (t := ⟨.other, false, false, false, false, true⟩) ⟨rfl, rfl, rfl⟩ (fun h => Asset.noConfusion h.1))
     (not_moreSpecific_of (t := writer) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
     (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3957
