import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1606 (rejected): period of a zoning plan in Bosansko-podrinjski kanton: tied to the full realisation of the planned uses (FBiH decree čl. 56c) vs at most five years (BPK law čl. 23 st. 3)

Rejected in MH-1171. Decree: Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata, Službene novine Federacije BiH 63/04, 50/07, 84/10.
BPK law: Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26.

* Decree čl. 56c st. 1: 'Zoning plan je detaljni planski dokument sa periodom za koji se donosi vezanim za ukupnu realizaciju planiranih
  namjena.' St. 2: 'Period iz stava 1. ovog člana ne može biti duži od perioda za koji je donesen plan šireg područja, …'
* BPK law čl. 23 st. 3: 'Provedbeni planovi su tehničko-regulativni planski dokumenti … Rade se za kraći vremenski period, do 5 godina.
  Po pravilu provedbeni plan prestaje važiti njegovim provođenjem.'

**Why the finding is rejected.** St. 1 says what the period is set by reference to. It gives no length and does not say the period equals,
or is no shorter than, the time the uses need; st. 2 lets it be shorter, since the wider plan's period caps it whatever the uses need. The
only number in čl. 56c is that ceiling, and two ceilings do not clash. The period is fixed in the decision to start the plan (BPK law čl. 23
st. 4 and čl. 38 st. 2), before the plan's uses are worked out, so they are planned for the period. The clause is used so elsewhere: the
Zeničko-dobojski law repeats it word for word (čl. 36 st. 3 and 4) and in the same act has detailed plans, zoning plans named among them,
made 'za vremenski period do deset godina' (čl. 24 st. 1 and 4). The BPK law itself keeps the two apart: the period is up to five years, and
the plan as a rule ceases when it has been carried out (čl. 23 st. 3). A plan that takes the realisation as its measure and runs for the
shorter of 5 years and the wider plan's period honours both (`compatible`).

**What the rejection rests on.** If 'vezanim za' meant 'equal to', uses that need 10 years under a wider plan of twenty would collide with
the cap, and the conflict would be genuine, norms of two legal orders (`conflict_if_equal`). The article does not say so.
-/

namespace BihLaw.Findings.Bih1606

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
  /-- The period of the wider plan, in years. -/
  wider : Nat
  wider_pos : 0 < wider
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

/-- BPK law čl. 23 st. 3 (quoted above). Condition: a detailed plan of any kind in the canton. Compliant: a period of at most five years. -/
def law : Norm Plan Setting :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
        act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
        article := "čl. 23 st. 3" }
    scope := fun p => p.inCanton = true
    deontic := .duty fun _ c => c.years ≤ 5 }

/-- Whatever the uses need, some period of at least a year honours both. -/
theorem compatible (p : Plan) : ∃ c : Setting, 0 < c.years ∧
    (c.tiedToRealisation = true ∧ c.years ≤ p.wider) ∧ c.years ≤ 5 :=
  ⟨{ years := min 5 p.wider, tiedToRealisation := true }, Nat.lt_min.2 ⟨by decide, p.wider_pos⟩,
    ⟨rfl, Nat.min_le_right _ _⟩, Nat.min_le_left _ _⟩

theorem no_collision (p : Plan) : ¬ Collide decree law p :=
  fun ⟨_, _, h⟩ => let ⟨c, _, h₁, h₂⟩ := compatible p; h c ⟨h₁, h₂⟩

/-- The rejection of BIH-1606. -/
theorem not_genuine : ¬ GenuineConflict decree law :=
  fun ⟨p, hg⟩ => no_collision p hg.1

/-- The candidate's case: a zoning plan under a wider plan of twenty years, its uses needing 10 years. -/
def witness : Plan :=
  { kind := .zoning, inCanton := true, wider := 20, wider_pos := by decide, realisation := 10 }

/-- Both norms govern the witness (the rejection is not vacuous). -/
theorem both_apply : decree.applies witness ∧ law.applies witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl⟩

/-- Čl. 56c on the reading **not** taken: the period equals the years the uses need. -/
def decreeEqual : Norm Plan Setting :=
  { decree with deontic := .duty fun p c => c.years = p.realisation ∧ c.years ≤ p.wider }

/-- What the rejection rests on: on that reading the witness needs 10 years by the decree and gets at most 5 by the law. -/
theorem conflict_if_equal : GenuineConflict decreeEqual law := by
  refine ⟨witness, ⟨both_apply.1, both_apply.2, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have e : c.years = 10 := h₁.1
  have l : c.years ≤ 5 := h₂
  omega

end BihLaw.Findings.Bih1606
