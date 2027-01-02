import BihLaw.Defeasible

/-!
# BIH-4385, second formalization (MH-3966)

Written from the claim and the articles alone. The FBiH law names the allowance for care by another person among the benefits in money (čl. 21
tač. 2), gives it to old and frail persons over 65 (čl. 26 st. 1) and puts it on the cantonal budget (st. 4). Čl. 5 of the cantonal law lists the
benefits in money without it, and čl. 117 st. 1 had the centres end the right of everyone who had it under the earlier text.

Controls: the cantonal list as open; the allowance as 'druga materijalna pomoć' (čl. 5 d); the federal right as one that does not exist
before the canton lays down its conditions (čl. 26 st. 3).
-/

namespace BihLaw.Findings.Bih4385CrossCheck

/-- The body decides on a request for the allowance for care by another person. -/
structure Situation where
  age : Nat
  /-- 'Stara i nemoćna lica'. -/
  oldAndFrail : Bool
  /-- 'Zbog trajnih promjena u zdravstvenom stanju prijeko potrebna pomoć i njega od drugog lica' for the basic needs of life. -/
  careIndispensable : Bool
  /-- A citizen of BiH, not convicted of the offences of FBiH čl. 7 st. 1, without the same right under other rules (čl. 7 st. 1, 2, 4). -/
  notBarred : Bool
  /-- Residence in the canton. -/
  resident : Bool
  /-- Meets every ordinary condition a canton may set under čl. 26 st. 3 (income, findings of the medical commission). -/
  meetsOrdinaryCantonalConditions : Bool
  /-- The canton has laid down conditions and procedure for this right (čl. 26 st. 3). Tuzlanski kanton has none since 7/14. -/
  cantonRegulated : Bool
  deriving Repr, DecidableEq

/-- What the body does. -/
inductive Conduct where
  /-- Award the care allowance of čl. 21 tač. 2. -/
  | award
  | refuse
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

/-- Čl. 26 st. 1: "Novčanu naknadu za pomoć i njegu od drugog lica mogu ostvariti lica iznad 65 godina života, ako su stara i nemoćna lica kojima
je zbog trajnih promjena u zdravstvenom stanju prijeko potrebna pomoć i njega od drugog lica za zadovoljavanje njihovih osnovnih životnih
potreba." St. 4: "Sredstva za ostvarivanje prava iz ovog člana osiguravaju se u budžetu kantona." St. 3 leaves 'uvjeti i postupak' to the canton:
its ordinary conditions are granted here, but not a choice to have no such right, which čl. 19 st. 1, 21 and 26 st. 4 do not give. -/
def federal : Norm Situation Conduct :=
  { source := federalSource "čl. 26 st. 1, 4 with čl. 21 tač. 2"
    scope := fun s => 65 < s.age ∧ s.oldAndFrail = true ∧ s.careIndispensable = true ∧ s.notBarred = true ∧ s.resident = true ∧
      s.meetsOrdinaryCantonalConditions = true
    deontic := .permission fun _ c => c = .award }

/-- Čl. 5: "Novčana i druga materijalna pomoć sastoji se od: a) stalne novčane pomoći; b) novčane pomoći licima sa smetnjama u fizičkom ili
psihičkom razvoju; c) novčane pomoći za djecu oboljelu …; d) druge materijalne pomoći." Read as closed: 'sastoji se od' says what the whole is
made of; čl. 117 st. 1 ends the right of all who had it ('donijeti rješenja o prestanku prava'); čl. 104 st. 1 pays from the cantonal budget
'utvrđene oblike … u skladu sa ovim zakonom'. So no body of the canton may award it, whoever asks. -/
def cantonal : Norm Situation Conduct :=
  { source := cantonSource "čl. 5 with čl. 117 st. 1"
    scope := fun s => s.resident = true
    deontic := .duty fun _ c => c ≠ .award }

/-- A frail resident of 80 whose lasting illness makes care by another person indispensable asks for the allowance today. -/
def witness : Situation :=
  { age := 80, oldAndFrail := true, careIndispensable := true, notBarred := true, resident := true
    meetsOrdinaryCantonalConditions := true, cantonRegulated := false }

theorem federal_scope : federal.scope witness := ⟨by decide, rfl, rfl, rfl, rfl, rfl⟩

theorem collide : Collide federal cantonal witness :=
  ⟨Norm.applies_of_no_exceptions rfl federal_scope, Norm.applies_of_no_exceptions rfl rfl, .award, rfl, fun h => h rfl⟩

/-- **BIH-4385.** The federal law lets the person have the allowance from the cantonal budget; the cantonal law has taken it off the list of
benefits and lets nobody award it. Two legal orders; neither gives way in words. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: čl. 5 as an open list, which refuses nothing, or the allowance as 'druga materijalna pomoć' under d). Not taken: čl. 117 st. 1 ended
the right, and the federal čl. 21 names the care allowance beside 'druga materijalna pomoć'. -/
def cantonalOpen : Norm Situation Conduct := { cantonal with deontic := .duty fun _ _ => True }

theorem no_conflict_if_list_open : ¬ GenuineConflict federal cantonalOpen :=
  fun ⟨_, ⟨_, _, _, _, h⟩, _⟩ => h trivial

/-- Control: no right before the canton regulates it, so that the canton's silence is a duty not carried out (FBiH čl. 103) and no clash of
norms. Čl. 26 st. 3 is read as leaving the canton how the right is used, since the right is named in čl. 21 and given in čl. 26 st. 1; that is an
inference, and no words exclude this other reading. -/
def federalIfRegulated : Norm Situation Conduct :=
  { federal with scope := fun s => federal.scope s ∧ s.cantonRegulated = true }

theorem no_collision_if_canton_must_regulate_first {s : Situation} (h : s.cantonRegulated = false) :
    ¬ GenuineConflictAt federalIfRegulated cantonal s := by
  intro ⟨⟨ha, _⟩, _⟩
  have h1 := ha.1.2
  rw [h] at h1
  cases h1

end BihLaw.Findings.Bih4385CrossCheck
