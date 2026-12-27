import BihLaw.Defeasible

/-!
# BIH-3295, second formalization (MH-2423)

Written from the claim and the articles, before the first module was opened.

ŽZH čl. 137 st. 2: 'Granski kolektivni ugovor zaključuju Vlada Županije, reprezentativna udruga poslodavaca i reprezentativni sindikat
jednog ili više područja djelatnosti osnovani na području županije.' FBiH čl. 138 st. 2: 'Granski kolektivni ugovor zaključuju
reprezentativno udruženje poslodavaca i reprezentativni sindikat … osnovani na teritoriji Federacije odnosno području jednog ili više
kantona.' Both know branch agreements for one canton (ŽZH čl. 136 st. 2, FBiH čl. 137 st. 2). Other rules name the parties for the budget
sector (ŽZH čl. 137 st. 3 and 137a st. 1; FBiH čl. 138 st. 3 and 138a st. 1), for public companies and institutions (137a and 138a st.
2) and for companies with over 50 % of public capital (st. 3): exceptions to both norms.

**Čl. 1 of both laws** ('ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno') is read as reaching special laws and
treaties, not the other general labour law: the federal law writes 'propisom kantona' where it gives way to a canton (čl. 33, 40, 53,
63, 81) and orders the cantons to align their regulations with it (čl. 181); the cantonal law names the federal labour law where it
means it (čl. 160). It is an exception to both norms. If each law yielded to the other the conflict would stand
(`conflict_if_both_yield`).
-/

namespace BihLaw.Findings.Bih3295CrossCheck

/-- A branch collective agreement about to be concluded. -/
structure Case where
  /-- It is for the area of this canton alone. -/
  forThisCanton : Bool
  /-- The employers' association is representative for the activity in the canton. -/
  associationRepresentative : Bool
  /-- The union is representative for the activity in the canton. -/
  unionRepresentative : Bool
  /-- State bodies, courts, public institutions or an activity financed from the budget or a fund. -/
  budgetSector : Bool
  /-- Public companies and institutions founded by the canton, a town or a municipality. -/
  publicFounder : Bool
  /-- Companies with more than 50 % of public capital. -/
  majorityPublicCapital : Bool
  specialLaw : Bool

/-- Who concludes the agreement. -/
structure Parties where
  cantonGovernment : Bool
  association : Bool
  union : Bool
  deriving DecidableEq

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: 'ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno'. A special law or a treaty regulates
the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

def otherParties (budget founder capital : Source) : List (Exception Case) :=
  [{ source := budget, holds := fun s => s.budgetSector = true },
   { source := founder, holds := fun s => s.publicFounder = true },
   { source := capital, holds := fun s => s.majorityPublicCapital = true }]

def Scope (s : Case) : Prop :=
  s.forThisCanton = true ∧ s.associationRepresentative = true ∧ s.unionRepresentative = true

/-- FBiH čl. 138 st. 2: the association and the union conclude the agreement, the two of them. -/
def federal : Norm Case Parties :=
  { source := fbihSrc "čl. 138 st. 2"
    scope := Scope
    exceptions := specialLaw (fbihSrc "čl. 1") ::
      otherParties (fbihSrc "čl. 138 st. 3, čl. 138a st. 1") (fbihSrc "čl. 138a st. 2") (fbihSrc "čl. 138a st. 3")
    deontic := .permission fun _ c => c = { cantonGovernment := false, association := true, union := true } }

/-- ŽZH čl. 137 st. 2: the canton's Government, the association and the union conclude it, all three. -/
def cantonal : Norm Case Parties :=
  { source := zzhSrc "čl. 137 st. 2"
    scope := Scope
    exceptions := specialLaw (zzhSrc "čl. 1") ::
      otherParties (zzhSrc "čl. 137 st. 3, čl. 137a st. 1") (zzhSrc "čl. 137a st. 2") (zzhSrc "čl. 137a st. 3")
    deontic := .duty fun _ c => c.cantonGovernment = true ∧ c.association = true ∧ c.union = true }

def witness : Case :=
  { forThisCanton := true, associationRepresentative := true, unionRepresentative := true, budgetSector := false,
    publicFounder := false, majorityPublicCapital := false, specialLaw := false }

theorem collision : Collide federal cantonal witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, _, rfl, fun h => Bool.noConfusion h.1⟩
  · simp [federal, specialLaw, otherParties, witness]
  · simp [cantonal, specialLaw, otherParties, witness]

/-- The representative association and union of the private metal industry in the canton conclude a branch agreement for the canton
without its Government. The federal law allows it: they are its parties. Under the cantonal law a party is missing. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness, collision, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: in the sectors with parties of their own neither norm applies. -/
theorem no_collision_in_budget_sector (s : Case) (h : s.budgetSector = true) : ¬ Collide federal cantonal s := by
  intro ⟨ha, _, _⟩
  exact ha.2 { source := fbihSrc "čl. 138 st. 3, čl. 138a st. 1", holds := fun s => s.budgetSector = true }
    (by simp [federal, otherParties]) h

/-- Control: if 'drugi zakon' in čl. 1 reached the other labour law in both laws, neither would be settled over the other. -/
theorem conflict_if_both_yield :
    GenuineConflict { federal with yields := fun _ => True } { cantonal with yields := fun _ => True } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inl trivial), fun h => h.2 .express (Or.inl trivial)⟩

end BihLaw.Findings.Bih3295CrossCheck
