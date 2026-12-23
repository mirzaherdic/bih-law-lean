import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0898: amendment of a detailed plan: may be adopted from three years after the plan (Kanton 10 Zakon o prostornom uređenju čl. 30 st. 3) vs at the earliest five years after it (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 22 st. 4)

Kanton 10 (Hercegbosanska županija): Zakon o prostornom uređenju (ZPU, Narodne novine Hercegbosanske županije 12/14, as published;
no amending act found). Federation: Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine
(Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24). The federal amendments are applied in
`corpus/`, no official consolidation. Formalized in MH-837.

Why FBiH čl. 22 st. 4 reaches the detailed plans of the Županija and its municipalities, although čl. 1 st. 1 speaks of planning 'na
nivou Federacije' and st. 3 of plans 'koje donosi Parlament'.
* st. 3 is newer than st. 4. 85/21 čl. 2 inserted it after st. 2 and renumbered: 'Postojeći st. (3), (4) i (5) postaju st. (4), (5) i
  (6).' Until then the five-year rule followed st. 2, on detailed plans in general ('Obaveza izrade i donošenja detaljnih planova
  uređenja utvrđuje se planskim dokumentima šireg područja'). The insertion did not change its words.
* st. 4 says 'detaljnog plana uređenja' without a limit. Where the article means only some plans it says so: 'koje donosi
  Parlament' (st. 3), 'za područja od značaja za Federaciju' (st. 6).
* st. 5 provides for the detailed plans paid from the cantonal and the municipal budget, so the article is not about the
  Federation's plans only.
On the other reading (st. 4 only for the plans of st. 3) there is no collision; `no_collision_if_parliament_only` shows what the
finding rests on.

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`).
* Neither text yields. FBiH čl. 116a obliges the assemblies to harmonise their laws and does not say which norm applies until they do.

Modelling choices.
* The situation: the Assembly or council has a proposed amendment of its detailed plan before it. The conduct: whether it adopts it.
* Time is counted in whole months on one calendar; three years are 36 months, five years 60. The witness is a year away from both
  limits, so nothing turns on how the last day is counted.
* 'Može se donijeti najranije tri godina nakon' is read as its words say: from then on the amendment may be adopted. The act's other
  conditions for an amendment stay conditions of that permission: the decision to proceed (čl. 36 st. 1), the procedure (čl. 36
  st. 5, čl. 44), and an initiative no earlier than three years after the plan entered into force (čl. 45 st. 3).
* The witness follows the full procedure for making the plan, so this conflict does not depend on the shortened one (BIH-0899).
-/

namespace BihLaw.Findings.Bih0898

open BihLaw

/-- The body that adopted the detailed plan and decides on its amendment. -/
inductive Adopter where
  /-- Parlament Federacije (FBiH čl. 22 st. 3); never under the cantonal act. -/
  | parliament
  /-- Skupština Županije. -/
  | assembly
  /-- Općinsko vijeće. -/
  | council
  deriving DecidableEq, Repr

/-- Kinds of planning documents (ZPU čl. 16; FBiH čl. 6 st. 2). -/
inductive PlanKind where
  /-- Prostorni plan (any). -/
  | spatialPlan
  | urbanPlan
  | zoningPlan
  | regulationPlan
  | urbanProject
  /-- Plan parcelacije (ZPU čl. 16 tač. c only). -/
  | parcellationPlan
  deriving DecidableEq, Repr

/-- The detailed plans: zoning plan, regulation plan, urban project, in both acts (ZPU čl. 16 tač. b; FBiH čl. 6 st. 2 tač. 3). -/
def PlanKind.detailed : PlanKind → Bool
  | .zoningPlan | .regulationPlan | .urbanProject => true
  | _ => false

/-- A proposed amendment of an adopted plan, before the body that decides on it. Moments are months on one calendar. -/
structure Proposal where
  adopter : Adopter
  kind : PlanKind
  /-- The plan was adopted. -/
  planAdopted : Nat
  /-- The plan entered into force. -/
  planInForce : Nat
  /-- The initiative for the amendment was started (ZPU čl. 45). -/
  initiative : Nat
  /-- The body decides on the amendment. -/
  now : Nat
  /-- The decision to proceed to the amendment was adopted (ZPU čl. 36 st. 1). -/
  decided : Bool
  /-- The amendment was prepared by the procedure the act provides (ZPU čl. 36 st. 5, čl. 44). -/
  procedureFollowed : Bool
  deriving Repr

/-- What the body does. -/
structure Decision where
  /-- It adopts the amendment now. -/
  adopts : Bool
  deriving DecidableEq, Repr

/-- ZPU čl. 30 st. 3: "Izmjena detaljnog plana prostornog uređenja može se donijeti najranije tri godina nakon donošenja detaljnog
plana." čl. 36 st. 1: "Prije pristupanja izradi ili izmjeni dokumenta prostornog uređenja Skupština Županije, odnosno općinsko
vijeće donosi odluku o pristupanju izradi ili izmjeni dokumenta prostornog uređenja." čl. 45 st. 3: "Najraniji rok za pokretanje
inicijative za izmjenu planskog dokumenta je tri godine od dana stupanja na snagu tog planskog dokumenta."

Conditions encoded: a detailed plan of the Županija or a municipality; three years since its adoption; the initiative at least three
years after its entry into force; the decision to proceed; the act's procedure followed. Allowed: adopting the amendment. -/
def fromThreeYears : Norm Proposal Decision :=
  ({ source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o prostornom uređenju",
                 gazette := "Narodne novine Hercegbosanske županije 12/14", article := "čl. 30 st. 3" }
     applies := fun s => s.adopter ≠ .parliament ∧ s.kind.detailed = true ∧ s.planAdopted + 36 ≤ s.now ∧
       s.planInForce + 36 ≤ s.initiative ∧ s.decided = true ∧ s.procedureFollowed = true
     allows := fun _ c => c.adopts = true } : Permission Proposal Decision).toNorm

/-- FBiH čl. 22 st. 4: "Izmjena detaljnog plana uređenja može se donijeti najranije pet godina nakon donošenja detaljnog plana."

Conditions encoded: a detailed plan, whichever body adopted it (see the module's comment). Compliant: the amendment is adopted only
once five years have passed since the plan's adoption. -/
def fromFiveYears : Norm Proposal Decision :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 22 st. 4" }
    scope := fun s => s.kind.detailed = true
    deontic := .duty fun s c => c.adopts = true → s.planAdopted + 60 ≤ s.now }

/-- Every case of ZPU čl. 30 st. 3 before the end of the fifth year is a collision. -/
theorem collide_of (s : Proposal) (h : fromThreeYears.scope s) (h5 : s.now < s.planAdopted + 60) :
    Collide fromThreeYears fromFiveYears s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h.2.1,
    ⟨⟨true⟩, rfl, fun hc => Nat.not_le.mpr h5 (hc rfl)⟩⟩

/-- Witness: a municipal regulation plan, in force a month after its adoption; initiative in month 38, the vote in month 48. -/
def witness : Proposal :=
  { adopter := .council, kind := .regulationPlan, planAdopted := 0, planInForce := 1, initiative := 38, now := 48,
    decided := true, procedureFollowed := true }

/-- The witness in words: a municipal council in Kanton 10 adopted a regulation plan. A little over three years after its entry into
force an amendment is initiated; the council decides to proceed, the full procedure is followed, and four years after the plan's
adoption the amendment is put to the vote. ZPU čl. 30 st. 3 lets the council adopt it, since three years have passed. FBiH čl. 22
st. 4 lets an amendment of a detailed plan be adopted at the earliest after five years, so the council may not. The norms are of two
legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict fromThreeYears fromFiveYears :=
  ⟨witness, collide_of witness ⟨by decide, rfl, by decide, by decide, rfl, rfl⟩ (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: once five years have passed since the plan's adoption the two laws agree. -/
theorem no_collision_after_five_years (s : Proposal) (h : s.planAdopted + 60 ≤ s.now) :
    ¬ Collide fromThreeYears fromFiveYears s :=
  fun ⟨_, _, _, _, hn⟩ => hn (fun _ => h)

/-- Control: in the first three years the cantonal act does not allow the amendment either. -/
theorem no_collision_first_three_years (s : Proposal) (h : s.now < s.planAdopted + 36) :
    ¬ Collide fromThreeYears fromFiveYears s :=
  fun hc => Nat.not_le.mpr h hc.1.1.2.2.1

/-- FBiH čl. 22 st. 4 on the reading not taken: only for the detailed plans the Parliament adopts (st. 3). -/
def fromFiveYearsParliamentOnly : Norm Proposal Decision :=
  { fromFiveYears with scope := fun s => s.kind.detailed = true ∧ s.adopter = .parliament }

/-- On that reading nothing collides: the cantonal act does not govern the Parliament's plans. -/
theorem no_collision_if_parliament_only (s : Proposal) : ¬ Collide fromThreeYears fromFiveYearsParliamentOnly s :=
  fun hc => hc.1.1.1 hc.2.1.1.2

end BihLaw.Findings.Bih0898
