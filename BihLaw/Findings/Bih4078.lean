import BihLaw.Defeasible

/-!
# BIH-4078: who decides the appeal against the Fund's decision on a person's insured status: the Department of Health (Brčko Zakon o zdravstvenom osiguranju čl. 45 st. 4) vs a second instance within the Fund (čl. 53)

Formalized in MH-3551.

* Čl. 45 st. 2: a person whom the employer has not registered may ask the Fund 'da im odredi status osiguranog lica'. St. 3: 'Ako Fond zdravstvenog osiguranja ne prihvati podnesenu prijavu ili utvrdi status osiguranog lica po nekom drugom osnovu, o tome donosi
  pismeno rješenje'. St. 4: 'Protiv rješenja iz stava 3 ovog člana može se podnijeti žalba Odjelu za zdravstvo.' St. 5: an administrative dispute against the decision on the appeal.
* Čl. 53 st. 1: 'Zbog zaštite prava iz ovog zakona, osiguraniku se u Fondu zdravstvenog osiguranja, obezbjeđuje dvostepenost rješavanja u postupku koji je pokrenuo.' St. 2: 'Drugostepeno rješenje Fonda zdravstvenog osiguranja je konačno i protiv njega se može pokrenuti
  upravni spor pred Osnovnim sudom Distrikta.'

**Who is an 'osiguranik'**: čl. 6 st. 2 gives that name to everyone in čl. 18, and čl. 18 st. 1 t. 1 lists the employed, whether registered or not.

**Priority: the result depends on how the two rules are compared, and no words decide.**
* Compared whole, the conditions cross: čl. 45 also covers decisions on an employer's application, čl. 53 every other proceeding an insured person starts (`conflict`).
* Compared only on what čl. 45 says about proceedings the insured person started, it is the narrower rule and prevails (`settled_if_compared_by_own_proceedings`).

**A third reading** removes the collision: both articles only open a remedy, and the insured person chooses (`no_collision_if_choice`). Against it: each describes the one second instance, and the decision of the Fund's is final.

The law on administrative procedure (čl. 11 and 210: the Appeals Commission) does not decide the pair: čl. 54 of this law applies it only 'ukoliko ovim zakonom nije drugačije propisano'.
-/

namespace BihLaw.Findings.Bih4078

open BihLaw

/-- What a first-instance decision of the Fund is about. -/
inductive Subject where
  /-- it does not accept an application for insurance (čl. 45 st. 3, first case) -/
  | applicationRefused
  /-- it determines the insured status on another ground (čl. 45 st. 3, second case) -/
  | statusOnOtherGround
  /-- any other right under the law (compensation, travel costs, treatment elsewhere) -/
  | otherRight
  deriving DecidableEq, Repr

/-- A written first-instance decision of the Fund, against which an appeal was lodged in time. -/
structure Decision where
  subject : Subject
  /-- the proceedings were started by a person listed in čl. 18 ('osiguranik', čl. 6 st. 2), not by the employer or the Fund -/
  startedByInsured : Bool
  deriving Repr

/-- The conduct: who decides the appeal. -/
inductive Body where
  | departmentOfHealth
  | fundSecondInstance
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 14/24", article := article }

/-- Čl. 45 st. 4 with st. 3 (quoted above). Condition: a decision of either kind named in st. 3, whoever started the proceedings. Compliant: the Department decides the appeal. -/
def appealToDepartment : Norm Decision Body :=
  { source := src "čl. 45 st. 4"
    scope := fun d => d.subject = .applicationRefused ∨ d.subject = .statusOnOtherGround
    deontic := .duty fun _ c => c = Body.departmentOfHealth }

/-- Čl. 53 st. 1 and 2 (quoted above). Condition: proceedings the insured person started, about any right under the law. Compliant: the Fund's second instance decides. -/
def secondInstanceInFund : Norm Decision Body :=
  { source := src "čl. 53 st. 1"
    scope := fun d => d.startedByInsured = true
    deontic := .duty fun _ c => c = .fundSecondInstance }

/-- An employee whose employer did not register them asked the Fund for the status (čl. 45 st. 2); the Fund determined it on another ground. -/
def witness : Decision := { subject := .statusOnOtherGround, startedByInsured := true }

/-- The Fund refuses an application filed by the employer. -/
def employersCase : Decision := { subject := .applicationRefused, startedByInsured := false }

/-- The Fund decides an insured person's request about another right. -/
def otherCase : Decision := { subject := .otherRight, startedByInsured := true }

theorem other_not_in_cl45 : ¬ appealToDepartment.scope otherCase :=
  fun h => h.elim (fun h => Subject.noConfusion h) (fun h => Subject.noConfusion h)

theorem collide : Collide appealToDepartment secondInstanceInFund witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Body.noConfusion (h.1.symm.trans h.2)⟩

/-- The employee appeals. Čl. 45 st. 4 sends this appeal to the Department, because the decision determines the status on another ground; čl. 53 keeps it in the Fund, because an insured person started the proceedings. One appeal has one second instance. -/
theorem conflict : GenuineConflict appealToDepartment secondInstanceInFund :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := employersCase) (Or.inl rfl) (fun h => Bool.noConfusion h))
    (not_moreSpecific_of (t := otherCase) rfl other_not_in_cl45)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- What čl. 45 st. 4 says about proceedings an insured person started, taken alone. -/
def appealToDepartmentOwn : Norm Decision Body :=
  { appealToDepartment with scope := fun d => appealToDepartment.scope d ∧ d.startedByInsured = true }

/-- Control: compared on the insured person's own proceedings alone, the two still collide, but čl. 45 is the narrower rule and prevails: the appeal goes to the Department. -/
theorem settled_if_compared_by_own_proceedings :
    Collide appealToDepartmentOwn secondInstanceInFund witness ∧ Settled appealToDepartmentOwn secondInstanceInFund :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, collide.2⟩,
    settled_specialis_within_act rfl rfl rfl
      ⟨fun _ h => h.2, otherCase, rfl, fun h => other_not_in_cl45 h.1⟩
      (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: if each article only opens a remedy and the insured person chooses, nothing collides. -/
theorem no_collision_if_choice (d : Decision) :
    ¬ Collide { appealToDepartment with deontic := .permission fun _ c => c = Body.departmentOfHealth }
      { secondInstanceInFund with deontic := .permission fun _ c => c = Body.fundSecondInstance } d :=
  fun h => h.2.2

end BihLaw.Findings.Bih4078
