import BihLaw.Defeasible

/-!
# BIH-1962: decision on a municipality's temporary financing in Unsko-sanski kanton: taken by the council (USK Zakon o lokalnoj samoupravi čl. 58 st. 3) vs by the executive (FBiH Zakon o budžetima čl. 35 st. 2 with čl. 38)

Formalized in MH-1407, together with BIH-1961.

Modelling choices.
* Situation: a municipality or city in the canton and its budget for the coming year. Conduct: the organ that takes the decision on temporary financing. One
  decision is taken ('Odluku … donosi'), so one organ takes it.
* **'Shodno'.** Čl. 38 of the budget law has municipalities apply čl. 35 to 37 'shodno'. Those articles set two organs against each other: the
  Parliament adopts the budget (čl. 35 st. 1), the Government informs it (čl. 36 st. 4) and proposes amendments to it (čl. 37 st. 2). In a
  municipality these are the council (čl. 7 st. 1; 49/06 čl. 13) and the mayor, the executive organ (49/06 čl. 14). So 'Vlada' is the mayor.
* The history of čl. 35 st. 2 confirms it. Until 7/25 it read "Odluku o privremenom finansiranju donosi Parlament", in a municipality the council, as
  the cantonal laws say; and the legislator made an exception ('Izuzetno') so that the mayor of Mostar could take the decision in 2014 and
  2015 (čl. 35a, 35b), which presupposes that čl. 35 st. 2 names the organ of a municipality too. 7/25 (čl. 1) put 'Vlada' in place of
  'Parlament' and left čl. 38 as it was. So the laws agreed until 2025 (`agreed_before_2025`) and collide since.
* The reading not taken: 'shodno' leaves the organ to the law on local self-government. Then nothing collides (`no_collision_if_organ_left_open`).
* A federal and a cantonal law: neither the later nor the special one prevails. Čl. 105 of the budget law ("U slučaju da su odredbe drugih zakona i propisa u
  suprotnosti sa ovim zakonom, primjenjivat će se ovaj zakon") names the norm to apply, but across legal orders that is a finding of
  subordinate illegality, not a settled pair (`docs/method/conflicts.md`, on čl. 113 of the misdemeanour law).
-/

namespace BihLaw.Findings.Bih1962

open BihLaw

/-- A municipality or city in the canton before a new budget year. -/
structure Unit where
  /-- the budget was adopted before the year began -/
  adoptedInTime : Bool
  deriving Repr

/-- The two organs of a municipality or city. -/
inductive Organ where
  | council
  | mayor
  deriving Repr, DecidableEq

/-- The two organs čl. 35 to 37 of the budget law speak of. -/
inductive BudgetLawOrgan where
  | parlament
  | vlada
  deriving Repr, DecidableEq

/-- Čl. 38: "Odredbe člana 32. i čl. od 34. do 37. ovog zakona shodno primjenjuju kantoni, gradovi, općine i vanbudžetski fondovi." The municipal
organ in the place of each. -/
def counterpart : BudgetLawOrgan → Organ
  | .parlament => .council
  | .vlada => .mayor

def budget (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article }

/-- Čl. 35 st. 2 as it stands since 7/25, with čl. 38: "Odluku o privremenom finansiranju donosi Vlada."
Condition (st. 1): "Ukoliko Parlament ne donese budžet prije početka fiskalne godine". -/
def budgetLaw : Norm Unit Organ :=
  { source := budget "čl. 35 st. 2, čl. 38"
    enacted := 20250208
    scope := fun u => u.adoptedInTime = false
    deontic := .duty fun _ o => o = counterpart .vlada }

/-- Cantonal čl. 58 st. 3: "Ako budžet ne bude donesen prije početka godine na koju se odnosi, vijeće će donijeti odluku o privremenom finansiranju
najduže za vrijeme od tri mjeseca." -/
def cantonLaw : Norm Unit Organ :=
  { source := canton "čl. 58 st. 3"
    enacted := 20110528
    scope := fun u => u.adoptedInTime = false
    deontic := .duty fun _ o => o = .council }

/-- Every municipality without a budget at the start of the year is a collision. -/
theorem collide {u : Unit} (h : u.adoptedInTime = false) : Collide budgetLaw cantonLaw u :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    fun _ ho => Organ.noConfusion (ho.1.symm.trans ho.2)⟩

/-- The witness in words: a municipality in the canton reaches the start of 2026 without a budget. The cantonal law has
its council take the decision on temporary financing, the federal budget law its mayor. -/
theorem conflict : GenuineConflict budgetLaw cantonLaw :=
  ⟨⟨false⟩, collide rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Čl. 35 st. 2 until 7/25: "Odluku o privremenom finansiranju donosi Parlament." -/
def budgetLawBefore2025 : Norm Unit Organ :=
  { budgetLaw with enacted := 20140101, deontic := .duty fun _ o => o = counterpart .parlament }

/-- Until 7/25 both laws named the council. -/
theorem agreed_before_2025 (u : Unit) : ¬ Collide budgetLawBefore2025 cantonLaw u :=
  fun hc => hc.2.2 .council ⟨rfl, rfl⟩

/-- The reading not taken: applied 'shodno', čl. 35 st. 2 requires a decision and leaves the organ to the law on local self-government. -/
def budgetLawOrganOpen : Norm Unit Organ :=
  { budgetLaw with deontic := .duty fun _ _ => True }

theorem no_collision_if_organ_left_open (u : Unit) : ¬ Collide budgetLawOrganOpen cantonLaw u :=
  fun hc => hc.2.2 .council ⟨trivial, rfl⟩

end BihLaw.Findings.Bih1962
