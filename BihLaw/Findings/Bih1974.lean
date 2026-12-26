import BihLaw.Defeasible

/-!
# BIH-1974: decision on a municipality's temporary financing in Zeničko-dobojski kanton: taken by the council (ZDK Zakon o lokalnoj samoupravi čl. 43 st. 5) vs by the executive (FBiH Zakon o budžetima čl. 35 st. 2 with čl. 38)

Formalized in MH-1412. 'Shodno' is read as in BIH-1962 and BIH-1963 (MH-1407).

Modelling choices.
* Situation: a municipality in the canton and its budget for the coming year. Conduct: the organ that takes the decision on temporary financing. One
  decision is taken ('Odluku … donosi'), so one organ takes it.
* **'Shodno'.** Čl. 38 of the budget law has municipalities apply čl. 35 to 37 'shodno'. Those articles set two organs against each other: the
  Parliament adopts the budget (čl. 35 st. 1), the Government informs it (čl. 36 st. 4) and proposes amendments to it (čl. 37 st. 2). In a
  municipality these are the council (cantonal čl. 22 item 5; 49/06 čl. 13) and the mayor, the executive organ (cantonal čl. 12 st. 2; 49/06
  čl. 14). So 'Vlada' is the mayor.
* Until 7/25 čl. 35 st. 2 read "Odluku o privremenom finansiranju donosi Parlament", in a municipality the council, as the cantonal law says; 7/25
  (čl. 1) put 'Vlada' in place of 'Parlament' and left čl. 38 as it was. So the laws agreed until 2025 (`agreed_before_2025`) and collide since.
* The reading not taken: 'shodno' leaves the organ to the law on local self-government. Then nothing collides (`no_collision_if_organ_left_open`).
* The cantonal st. 5 speaks of the temporary financing of st. 4, which is carried out when the budget could not be adopted 'iz opravdanih razloga'.
  That is an open term, and the conflict rests on it. The federal law has no such condition.
* 'U skladu sa zakonom' in čl. 43 st. 5 says how the council takes the decision. It does not hand the choice of the organ to another law, because
  the same sentence names the organ; so no `yields`. If it did, the pair would be settled (`settled_if_it_yields`).
* Čl. 58 st. 4 of 49/06 did not end the paragraph: 49/06 does not say who takes this decision, so the paragraph is not contrary to it.
* A federal and a cantonal law: neither the later nor the special one prevails. Čl. 105 of the budget law ("U slučaju da su odredbe drugih zakona i propisa u
  suprotnosti sa ovim zakonom, primjenjivat će se ovaj zakon") names the norm to apply, but across legal orders that is a finding of
  subordinate illegality, not a settled pair (`docs/method/conflicts.md`, on čl. 113 of the misdemeanour law).
-/

namespace BihLaw.Findings.Bih1974

open BihLaw

/-- A municipality in the canton before a new budget year. -/
structure Unit where
  /-- the budget was adopted before the year began -/
  adoptedInTime : Bool
  deriving Repr

/-- The two organs of a municipality (cantonal čl. 12). -/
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
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o lokalnoj samoupravi",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/98, 8/00, 2/05", article }

/-- Čl. 35 st. 2 as it stands since 7/25, with čl. 38: "Odluku o privremenom finansiranju donosi Vlada."
Condition (st. 1): "Ukoliko Parlament ne donese budžet prije početka fiskalne godine". -/
def budgetLaw : Norm Unit Organ :=
  { source := budget "čl. 35 st. 2, čl. 38"
    enacted := 20250208
    scope := fun u => u.adoptedInTime = false
    deontic := .duty fun _ o => o = counterpart .vlada }

/-- Cantonal čl. 43 st. 4: "Ako se iz opravdanih razloga godišnji budžet za narednu godinu ne može donijeti". Holds when the reasons for which the
budget could not be adopted in time are justified. -/
def justifiedReasons : OpenTerm Unit :=
  { term := "iz opravdanih razloga"
    source := canton "čl. 43 st. 4"
    decidedBy := "the municipal organ that takes the decision on temporary financing, under the cantonal supervision of the municipality (čl. 50)"
    why := "the law gives no criteria for the reasons" }

/-- Cantonal čl. 43 st. 5: "Odluku o privremenom finansiranju donosi općinsko vijeće u skladu sa zakonom."
Conditions (st. 4): "Ako se iz opravdanih razloga godišnji budžet za narednu godinu ne može donijeti prije početka godine za koju se donosi, vrši se
privremeno finansiranje i to najduže za period od tri mjeseca."
`enacted`: 13/98 was published on 28. 8. 1998 and entered into force on the eighth day (čl. 59); nothing here depends on it. -/
def cantonLaw : Norm Unit Organ :=
  { source := canton "čl. 43 st. 4, 5"
    enacted := 19980905
    scope := fun u => u.adoptedInTime = false ∧ justifiedReasons.Holds u
    deontic := .duty fun _ o => o = .council }

/-- Every municipality without a budget at the start of the year, for justified reasons, is a collision. -/
theorem collide {u : Unit} (h : u.adoptedInTime = false) (hr : justifiedReasons.Holds u) : Collide budgetLaw cantonLaw u :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h, hr⟩,
    fun _ ho => Organ.noConfusion (ho.1.symm.trans ho.2)⟩

/-- A municipality whose budget was not adopted before the year began. -/
def witness : Unit := { adoptedInTime := false }

/-- The witness in words: a municipality in the canton reaches the start of 2026 without a budget, for reasons found justified (say, the
canton's transfers were not known in time). The cantonal law has its council take the decision on temporary financing, the federal budget
law, which asks for no reasons, its mayor. -/
theorem conflict (h : Determined [justifiedReasons] witness) : GenuineConflict budgetLaw cantonLaw :=
  ⟨witness, collide rfl (h _ (List.mem_singleton.2 rfl)),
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

/-- The reading not taken: 'u skladu sa zakonom' gives way to the budget law on the organ too. -/
def cantonLawYielding : Norm Unit Organ :=
  { cantonLaw with yields := fun src => src.act = (budget "").act }

theorem settled_if_it_yields : Settled budgetLaw cantonLawYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1974
