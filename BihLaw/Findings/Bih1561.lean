import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1561: pay of a judge in Zapadnohercegovački kanton after disciplinary proceedings: never reduced during service (Ustav ŽZH čl. 53 st. 4) vs may be reduced as their consequence (Ustav Federacije BiH čl. V.11 tač. 3, VI.7 tač. 4)

Formalized in MH-1083.

Ustav Županije Zapadnohercegovačke, čl. 53 st. 4: 'Primanja i ostale naknade sudaca neće biti umanjivane tijekom njihove službe na
Županijskom i općinskom sudu.'

Ustav Federacije Bosne i Hercegovine, čl. V.11 tač. 3 (cantonal judges) and, in the same words, čl. VI.7 tač. 4 (municipal judges): 'Plaća i
druge naknade sudiji ne mogu biti umanjeni za vrijeme vršenja sudijske funkcije, osim kao posljedica disciplinskog postupka u
skladu sa zakonom.'

Text of the cantonal Constitution: that of 1996 with its 52 amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: a judge of a cantonal or municipal court of the canton, in service or not, whose pay might be cut; whether the cut would be
  the consequence of disciplinary proceedings, and whether it accords with the law. Conduct: the pay is reduced (`Bool`).
* **What the federal clause says.** It is a ban with a carve-out.
  - The theorem reads 'osim kao posljedica disciplinskog postupka u skladu sa zakonom' as allowing the cut: the clause names the
    case and its conditions, and has no other function; tač. 2 (tač. 3 of čl. VI.7) gives the proceedings to the Council. The same
    step as in BIH-0840.
  - If the clause only stops the federal ban short, the federal Constitution has no norm on the case to collide with the cantonal
    ban, and leaving the pay alone honours both (`no_collision_prohibition_only`).
* **'U skladu sa zakonom'** is a condition of the permission (`underLaw`). The law on the Council, read in MH-1430,
  provides such a measure: a cut of up to 50% for up to a year (Službeni glasnik BiH 25/04 to 50/24, čl. 58 st. 1 tač. c).
* **What the cantonal ban covers.** It has no exception and names none; every reduction during service is under it. Read as aimed
  at general cuts only, not at sanctions, it does not reach the case (`no_collision_if_general_cuts_only`).
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`). That the federal Constitution is higher names the
  norm to apply; it does not remove the defect.
-/

namespace BihLaw.Findings.Bih1561

inductive Court where
  | cantonal
  | municipal
  deriving Repr, DecidableEq

/-- A judge of a court of the canton whose pay might be reduced. -/
structure PayCase where
  court : Court
  /-- The judge is in service. -/
  inService : Bool
  /-- The reduction would be the consequence of disciplinary proceedings. -/
  disciplinary : Bool
  /-- The reduction accords with the law. -/
  underLaw : Bool
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution,
    act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav ŽZH čl. 53 st. 4 (quoted above). Condition encoded: during service ('tijekom njihove službe') in the cantonal or a municipal
court (the situation type). Compliant: the pay is not reduced. -/
def neverReduced : Norm PayCase Bool :=
  { source := cantonal "čl. 53 st. 4"
    scope := fun p => p.inService = true
    deontic := .duty fun _ reduced => reduced = false }

/-- The conditions of the federal carve-out for the judges of `court`: in service, as a consequence of disciplinary proceedings, in
accordance with the law. -/
def carveOut (court : Court) (p : PayCase) : Prop :=
  p.court = court ∧ p.inService = true ∧ p.disciplinary = true ∧ p.underLaw = true

/-- Ustav FBiH čl. V.11 tač. 3 (quoted above), the carve-out read as a permission, for judges of cantonal courts. -/
def reducibleCantonal : Norm PayCase Bool :=
  { source := federal "čl. V.11 tač. 3"
    scope := carveOut .cantonal
    deontic := .permission fun _ reduced => reduced = true }

/-- Ustav FBiH čl. VI.7 tač. 4 (quoted above), the same for judges of municipal courts. -/
def reducibleMunicipal : Norm PayCase Bool :=
  { source := federal "čl. VI.7 tač. 4"
    scope := carveOut .municipal
    deontic := .permission fun _ reduced => reduced = true }

/-- A judge in service, found in disciplinary proceedings to have committed an offence for which the law provides a cut in pay. -/
def sanctioned (court : Court) : PayCase :=
  { court, inService := true, disciplinary := true, underLaw := true }

/-- The sanctioned judge sits in the cantonal court: čl. V.11 tač. 3 allows the cut, čl. 53 st. 4 forbids it. -/
theorem conflict : GenuineConflict neverReduced reducibleCantonal :=
  ⟨sanctioned .cantonal, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a judge of a municipal court, under čl. VI.7 tač. 4. -/
theorem conflict_municipal : GenuineConflict neverReduced reducibleMunicipal :=
  ⟨sanctioned .municipal, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The federal clause read as a ban only: no reduction in service, save in the carved-out case, on which it says nothing. -/
def federalBan : Norm PayCase Bool :=
  { source := federal "čl. V.11 tač. 3"
    scope := fun p => p.court = .cantonal ∧ p.inService = true ∧ ¬ (p.disciplinary = true ∧ p.underLaw = true)
    deontic := .duty fun _ reduced => reduced = false }

/-- Control: on that reading nothing collides; leaving the pay alone honours both. -/
theorem no_collision_prohibition_only (p : PayCase) : ¬ Collide neverReduced federalBan p :=
  fun ⟨_, _, h⟩ => h false ⟨rfl, rfl⟩

/-- Čl. 53 st. 4 read as aimed at general cuts, not at sanctions. -/
def noGeneralCuts : Norm PayCase Bool :=
  { neverReduced with scope := fun p => p.inService = true ∧ p.disciplinary = false }

/-- Control: on that reading the case is outside the cantonal ban. -/
theorem no_collision_if_general_cuts_only (p : PayCase) : ¬ Collide noGeneralCuts reducibleCantonal p :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.2.symm.trans hb.1.2.2.1)

end BihLaw.Findings.Bih1561
