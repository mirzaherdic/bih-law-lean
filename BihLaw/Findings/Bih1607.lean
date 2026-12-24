import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1607 (rejected): period of a zoning plan in Tuzlanski kanton: tied to the full realisation of the planned uses (FBiH decree čl. 56c) vs five to ten years (TK law čl. 25 st. 3)

Rejected in MH-1171. Decree: Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata, Službene novine Federacije BiH 63/04, 50/07, 84/10.
TK law: Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26.

* Decree čl. 56c st. 1: 'Zoning plan je detaljni planski dokument sa periodom za koji se donosi vezanim za ukupnu realizaciju planiranih
  namjena.' St. 2: 'Period iz stava 1. ovog člana ne može biti duži od perioda za koji je donesen plan šireg područja, …'
* TK law čl. 25 st. 3: 'Detaljni planski dokumenti su tehničko-regulativni planski dokumenti … Rade se za vremenski period od pet do deset godina.'

**Why the finding is rejected.** St. 1 says what the period is set by reference to. It gives no length and does not say the period equals,
or is no shorter than, the time the uses need; st. 2 lets it be shorter, since the wider plan's period caps it whatever the uses need. The
only number in čl. 56c is that ceiling, and two ceilings do not clash. The period is fixed in the decision to start the plan (TK law čl. 25
st. 4 and čl. 41 st. 2), before the plan's uses are worked out, so they are planned for the period. The clause is used so elsewhere: the
Zeničko-dobojski law repeats it word for word (čl. 36 st. 3 and 4) and in the same act has detailed plans, zoning plans named among them,
made 'za vremenski period do deset godina' (čl. 24 st. 1 and 4). The TK law also lets a detailed plan be extended until a new one is adopted
(čl. 50a st. 3), so uses not yet realised do not lose their plan. A plan that takes the realisation as its measure and runs for the shorter
of 10 years and the wider plan's period honours both (`compatible`).

**What the rejection rests on.** If 'vezanim za' meant 'equal to', uses that need 15 years under a wider plan of twenty would collide with
the cap, and the conflict would be genuine, norms of two legal orders (`conflict_if_equal`). The article does not say so.
-/

namespace BihLaw.Findings.Bih1607

inductive PlanKind where
  | zoning
  | regulation
  | urbanProject
  deriving Repr, DecidableEq

/-- A detailed planning document whose period is to be set. -/
structure Plan where
  kind : PlanKind
  /-- Made for an area of the canton. -/
  inCanton : Bool
  /-- The period of the wider plan, in years; at least ten, since development plans are made for ten to twenty years (TK law čl. 25
  st. 2: 'Rade se za vremenski period od 10 do 20 godina'). -/
  wider : Nat
  wider_ge : 10 ≤ wider
  /-- The years the planned uses need to be fully realised, as estimated. -/
  realisation : Nat

/-- How the period is set. -/
structure Setting where
  /-- The period, in years. -/
  years : Nat
  /-- The realisation of the planned uses is what the period is set by reference to. -/
  tiedToRealisation : Bool
  deriving Repr, DecidableEq

def decreeSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata",
    gazette := "Službene novine Federacije BiH 63/04, 50/07, 84/10", article := "čl. 56c st. 1–2" }

/-- Decree čl. 56c st. 1–2 (quoted above). Condition: a zoning plan (at every level of planning, čl. 1). Compliant: the period is set by
reference to the realisation of the uses and is not longer than the wider plan's. -/
def decree : Norm Plan Setting :=
  { source := decreeSource
    scope := fun p => p.kind = .zoning
    deontic := .duty fun p c => c.tiedToRealisation = true ∧ c.years ≤ p.wider }

/-- TK law čl. 25 st. 3 (quoted above). Condition: a detailed plan of any kind in the canton. Compliant: a period of five to ten years. -/
def law : Norm Plan Setting :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law,
        act := "Zakon o prostornom uređenju i građenju",
        gazette := "Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26",
        article := "čl. 25 st. 3" }
    scope := fun p => p.inCanton = true
    deontic := .duty fun _ c => 5 ≤ c.years ∧ c.years ≤ 10 }

/-- Whatever the uses need, some period of at least a year honours both. -/
theorem compatible (p : Plan) : ∃ c : Setting, 0 < c.years ∧
    (c.tiedToRealisation = true ∧ c.years ≤ p.wider) ∧ (5 ≤ c.years ∧ c.years ≤ 10) :=
  ⟨{ years := min 10 p.wider, tiedToRealisation := true }, Nat.lt_min.2 ⟨by decide, Nat.lt_of_lt_of_le (by decide) p.wider_ge⟩,
    ⟨rfl, Nat.min_le_right _ _⟩, ⟨Nat.le_min.2 ⟨by decide, Nat.le_trans (by decide) p.wider_ge⟩, Nat.min_le_left _ _⟩⟩

theorem no_collision (p : Plan) : ¬ Collide decree law p :=
  fun ⟨_, _, h⟩ => let ⟨c, _, h₁, h₂⟩ := compatible p; h c ⟨h₁, h₂⟩

/-- The rejection of BIH-1607. -/
theorem not_genuine : ¬ GenuineConflict decree law :=
  fun ⟨p, hg⟩ => no_collision p hg.1

/-- The candidate's case: a zoning plan under a wider plan of twenty years, its uses needing 15 years. -/
def witness : Plan :=
  { kind := .zoning, inCanton := true, wider := 20, wider_ge := by decide, realisation := 15 }

/-- Both norms govern the witness (the rejection is not vacuous). -/
theorem both_apply : decree.applies witness ∧ law.applies witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl⟩

/-- Čl. 56c on the reading **not** taken: the period equals the years the uses need. -/
def decreeEqual : Norm Plan Setting :=
  { decree with deontic := .duty fun p c => c.years = p.realisation ∧ c.years ≤ p.wider }

/-- What the rejection rests on: on that reading the witness needs 15 years by the decree and gets at most 10 by the law. -/
theorem conflict_if_equal : GenuineConflict decreeEqual law := by
  refine ⟨witness, ⟨both_apply.1, both_apply.2, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have e : c.years = 15 := h₁.1
  have l : c.years ≤ 10 := h₂.2
  omega

end BihLaw.Findings.Bih1607
