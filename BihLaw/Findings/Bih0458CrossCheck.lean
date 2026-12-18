import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0458, cross-check (MH-590)

Second formalization, written without reading `BihLaw.Findings.Bih0458` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26),
which governs health care "na području Županije Posavske" (čl. 1):

* čl. 40 st. 1: "Zdravstvenom ustanovom upravlja Upravno vijeće."
* čl. 40 st. 2 (as replaced by 13/19 čl. 11; "Grada," inserted by 7/26 čl. 14): "Upravno vijeće zdravstvene
  ustanove u nadležnosti Županije, Grada, odnosno Općine ima 3 - 5 članova i čine ga predstavnici: osnivača 1 - 3
  (jedan do tri) člana, zdravstvenih djelatnika ustanove 1 (jedan) član, Županijskog ministarstva 1 (jedan) član."
* čl. 133b (inserted by 1/13 čl. 9): boards appointed before the law's entry into force "a čiji su sastavi u
  suprotnosti sa odredbama ovoga Zakona" are to be re-advertised within 90 days. It confirms that the composition
  rule binds existing boards; it is a transitional duty of 1/13 and adds no condition to čl. 40 st. 2.

*Reading.* The board has three groups and only three: one to three representatives of the founder, exactly one
of the institution's health workers, exactly one of the cantonal ministry. So exactly one member represents the
staff, and no member represents other professional staff.

**Federal law.** Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), which governs
health care "na teritoriji Federacije Bosne i Hercegovine" (čl. 1), čl. 64 st. 4: "Upravni odbor zdravstvene
ustanove u svojini kantona ima pet članova i čine ga predstavnici: • osnivača - tri člana, od kojih jedan mora biti
u ime kantonalnog ministarstva, • stručnih radnika zdravstvenih ustanova - dva člana, od kojih jedan mora biti iz
reda zdravstvenih radnika."

*Reading.* Five members: three for the founder (the cantonal ministry's member among them) and two for the
professional staff, at least one of them a health worker. Whether "jedan" means exactly one or at least one does
not matter here: the clash is in the number of staff representatives (one against two). Čl. 64 st. 17 ("ako ovim
zakonom nije drugačije određeno") is about the manner of election, recall and term, not the composition.

**Same situation.** A health institution owned by Županija Posavska (a canton of the Federation) is "u svojini
kantona" and "u nadležnosti Županije". Both laws are in force (the cantonal text with 13/19 and 7/26 applied).

**Priority.** Two legal orders (the canton and the Federation): specialis, posterior and an `overrides` clause
do not reach across them, and neither text yields to the other (čl. 40 st. 2 has no 'ako federalnim zakonom nije
drugačije određeno'; st. 3's "sukladno važećim propisima Federacije" concerns appointment, not composition).

**Conduct.** The composition of the board, by whom each member represents.
-/

namespace BihLaw.Findings.Bih0458CrossCheck

open BihLaw

structure Situation where
  /-- a health institution on the territory of Županija Posavska (so also of the Federation) -/
  healthInstitutionInPosavina : Bool
  /-- owned by the canton, Županija Posavska (FBiH čl. 64 st. 4 "u svojini kantona") -/
  ownedByCanton : Bool
  /-- in the competence of the Županija, a Grad or an Općina (ZP čl. 40 st. 2 "u nadležnosti Županije, Grada,
  odnosno Općine") -/
  inCantonalOrLocalCompetence : Bool
  deriving Repr, DecidableEq

/-- Members of the board, counted by whom they represent. -/
structure Conduct where
  /-- representatives of the founder, other than a member on behalf of the cantonal ministry -/
  founder : Nat
  /-- members on behalf of the cantonal ministry (ZP: "Županijskog ministarstva"; FBiH: the founder's member "u
  ime kantonalnog ministarstva") -/
  ministry : Nat
  /-- representatives of the institution's health workers -/
  healthWorkers : Nat
  /-- representatives of other professional staff (non-health professional workers, or staff of other health
  institutions) -/
  otherStaff : Nat
  deriving Repr, DecidableEq

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- ZP čl. 40 st. 2: "… ima 3 - 5 članova i čine ga predstavnici: osnivača 1 - 3 (jedan do tri) člana,
zdravstvenih djelatnika ustanove 1 (jedan) član, Županijskog ministarstva 1 (jedan) član." Conditions: a health
institution in the Županija in the competence of the Županija, a Grad or an Općina. Duty: that composition (the
total of 3 to 5 follows). -/
def cantonalBoard : Norm Situation Conduct :=
  { source := zp "čl. 40 st. 2",
    scope := fun s => s.healthInstitutionInPosavina = true ∧ s.inCantonalOrLocalCompetence = true,
    deontic := .duty fun _ c => 1 ≤ c.founder ∧ c.founder ≤ 3 ∧ c.healthWorkers = 1 ∧ c.ministry = 1 ∧
      c.otherStaff = 0 }

/-- FBiH čl. 64 st. 4: "Upravni odbor zdravstvene ustanove u svojini kantona ima pet članova …: osnivača - tri
člana, od kojih jedan mora biti u ime kantonalnog ministarstva, stručnih radnika zdravstvenih ustanova - dva
člana, od kojih jedan mora biti iz reda zdravstvenih radnika." Conditions: a health institution in the Federation
owned by a canton. Duty: that composition. -/
def federalBoard : Norm Situation Conduct :=
  { source := fbih "čl. 64 st. 4",
    scope := fun s => s.healthInstitutionInPosavina = true ∧ s.ownedByCanton = true,
    deontic := .duty fun _ c => c.founder + c.ministry = 3 ∧ 1 ≤ c.ministry ∧
      c.healthWorkers + c.otherStaff = 2 ∧ 1 ≤ c.healthWorkers }

/-- A health institution founded and owned by Županija Posavska (e.g. a cantonal hospital or dom zdravlja). -/
def witness : Situation :=
  { healthInstitutionInPosavina := true, ownedByCanton := true, inCantonalOrLocalCompetence := true }

theorem cantonal_applies : cantonalBoard.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem federal_applies : federalBoard.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- One staff representative against two: no board meets both. -/
theorem clash : Deontic.Clash cantonalBoard.deontic federalBoard.deontic witness := by
  intro c ⟨⟨_, _, h1, _, h2⟩, ⟨_, _, h3, _⟩⟩
  omega

/-- Two legal orders, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled cantonalBoard federalBoard ∧ ¬ Settled federalBoard cantonalBoard :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The board of a health institution owned by Županija Posavska: the cantonal law wants exactly one
representative of the institution's health workers and no other staff representative (čl. 40 st. 2); the federal
law wants two representatives of the professional staff (čl. 64 st. 4). No board honours both. Canton and
Federation, neither yielding: genuine. -/
theorem conflict : GenuineConflict cantonalBoard federalBoard :=
  ⟨witness, ⟨cantonal_applies, federal_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- The two can agree on everything but the staff: the five-member board 2 founder + 1 ministry + 1 health
worker + 1 other staff meets the federal law, and fails the cantonal one only by the second staff member. -/
theorem federal_board_example :
    (match federalBoard.deontic with
      | .duty f => f witness ⟨2, 1, 1, 1⟩
      | .permission _ => False) := by
  simp only [federalBoard]; decide

/-- An institution not owned by the canton (a municipal one) is outside čl. 64 st. 4. -/
theorem no_collision_municipal :
    ¬ Collide cantonalBoard federalBoard { witness with ownedByCanton := false } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0458CrossCheck
