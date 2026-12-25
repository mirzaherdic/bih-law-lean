import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1817: pay of a judge in Hercegovačko-neretvanski kanton after a disciplinary measure: never reduced during service (Ustav HNK čl. 63 st. 3, 84) vs may be reduced as a consequence of disciplinary proceedings (Ustav Federacije BiH čl. V.11 tač. 3, VI.7 tač. 4)

Formalized in MH-1333.

Ustav Hercegovačko-neretvanskog kantona:
* čl. 63 st. 3: 'Plaće i druge naknade sudija ne mogu biti umanjene tokom njihove službe u sudu Kantona.'
* čl. 84: 'Plaće i ostale naknade sudija ne mogu biti umanjene tokom službe u općinskim sudovima.'

Ustav Federacije Bosne i Hercegovine, čl. V.11 tač. 3 (cantonal judges) and, in the same words, čl. VI.7 tač. 4 (municipal judges): 'Plaća i
druge naknade sudiji ne mogu biti umanjeni za vrijeme vršenja sudijske funkcije, osim kao posljedica disciplinskog postupka u skladu sa
zakonom.'

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine, čl. 58 st. 1 tač. c: 'Vijeće može izreći jednu ili više sljedećih
disciplinskih mjera: … smanjenje plaće ili naknade za iznos do 50 posto, na period do jedne godine'. The Council's courts include the
'Kantonalne i općinske sudove u Federaciji Bosne i Hercegovine' (čl. 18 tač. f).

Text of the cantonal Constitution: the Assembly's retyped copy with its amendments applied in the corpus, not the gazette pages; the issue
of Amendments XIII to XVIII (2. 8. 2021) is not confirmed.

Modelling choices.
* Situation: a judge of a cantonal or municipal court of the canton, in service or not, whose pay might be cut: whether the cut is a
  measure the Council imposes in disciplinary proceedings, its size in percent and its length in months. Conduct: the pay is reduced
  (`Bool`).
* **'U skladu sa zakonom'** is a condition of the federal carve-out. The law is the state one quoted above: a disciplinary cut accords with
  it up to 50 percent and 12 months. (Čl. 81 st. 1 also lets the pay be stopped after a conviction at first instance; that case is left
  out, which only makes the permission narrower.)
* **What the federal clause says.** It is a ban with a carve-out, read in `conflict` as allowing the cut: it names the case and its
  conditions and has no other function (the step of BIH-0840, BIH-1561). If the clause only stops the federal ban short, the federal
  Constitution has no norm on the case (`no_collision_prohibition_only`). The state law then still allows the cut in words, so the
  cantonal ban collides with it on either reading (`conflict_state_law`).
* **What the cantonal ban covers.** It has no exception; every reduction during service is under it. Read as aimed at general cuts only,
  not at sanctions, it does not reach the case (`no_collision_if_general_cuts_only`).
* The federal exception for one reduction by a law (Ustav FBiH čl. IX.11f) is spent and not modelled.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`). Cantonal constitutions must conform to the federal one
  (Ustav FBiH čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom'): that names the norm to apply, it does not remove the
  defect.
-/

namespace BihLaw.Findings.Bih1817

inductive Court where
  | cantonal
  | municipal
  deriving Repr, DecidableEq

/-- A judge of a court of the canton whose pay might be reduced. -/
structure PayCase where
  court : Court
  /-- The judge is in service. -/
  inService : Bool
  /-- The reduction is a measure the Council imposes in disciplinary proceedings. -/
  disciplinary : Bool
  /-- The size of the reduction, in percent of the pay. -/
  percent : Nat
  /-- How long it lasts, in months. -/
  months : Nat
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- A provision of the state law on the Council. -/
def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24",
    article }

/-- Ustav HNK čl. 63 st. 3 (quoted above). Conditions encoded: during service, in the cantonal court. Compliant: the pay is not
reduced. -/
def neverReducedCantonal : Norm PayCase Bool :=
  { source := cantonal "čl. 63 st. 3"
    scope := fun p => p.court = .cantonal ∧ p.inService = true
    deontic := .duty fun _ reduced => reduced = false }

/-- Ustav HNK čl. 84 (quoted above). Conditions encoded: during service, in a municipal court. Compliant: the pay is not reduced. -/
def neverReducedMunicipal : Norm PayCase Bool :=
  { source := cantonal "čl. 84"
    scope := fun p => p.court = .municipal ∧ p.inService = true
    deontic := .duty fun _ reduced => reduced = false }

/-- A disciplinary cut within the limits of čl. 58 st. 1 tač. c of the state law. -/
def lawfulMeasure (p : PayCase) : Prop :=
  p.disciplinary = true ∧ p.percent ≤ 50 ∧ p.months ≤ 12

/-- Ustav FBiH čl. V.11 tač. 3 (quoted above), the carve-out read as a permission. Conditions encoded: a judge of a cantonal court, in
service; a consequence of disciplinary proceedings, in accordance with the law. -/
def reducibleCantonal : Norm PayCase Bool :=
  { source := federal "čl. V.11 tač. 3"
    scope := fun p => p.court = .cantonal ∧ p.inService = true ∧ lawfulMeasure p
    deontic := .permission fun _ reduced => reduced = true }

/-- Ustav FBiH čl. VI.7 tač. 4 (quoted above), the same for judges of municipal courts. -/
def reducibleMunicipal : Norm PayCase Bool :=
  { source := federal "čl. VI.7 tač. 4"
    scope := fun p => p.court = .municipal ∧ p.inService = true ∧ lawfulMeasure p
    deontic := .permission fun _ reduced => reduced = true }

/-- The state law, čl. 58 st. 1 tač. c (quoted above). Conditions encoded: a disciplinary measure of the Council of at most 50 percent and
one year, for a judge in service in either kind of court (čl. 18 tač. f). Permitted: the pay is reduced. -/
def councilMeasure : Norm PayCase Bool :=
  { source := stateLaw "čl. 58 st. 1 tač. c"
    scope := fun p => p.inService = true ∧ lawfulMeasure p
    deontic := .permission fun _ reduced => reduced = true }

/-- A judge in service whose pay the Council cuts by 30 percent for six months as a disciplinary measure. -/
def sanctioned (court : Court) : PayCase :=
  { court, inService := true, disciplinary := true, percent := 30, months := 6 }

theorem sanctioned_lawful (court : Court) : lawfulMeasure (sanctioned court) :=
  ⟨rfl, by show 30 ≤ 50; decide, by show 6 ≤ 12; decide⟩

/-- The sanctioned judge sits in the cantonal court: čl. V.11 tač. 3 allows the cut, čl. 63 st. 3 forbids it. -/
theorem conflict : GenuineConflict neverReducedCantonal reducibleCantonal :=
  ⟨sanctioned .cantonal, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, sanctioned_lawful _⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a judge of a municipal court: čl. VI.7 tač. 4 allows the cut, čl. 84 forbids it. -/
theorem conflict_municipal : GenuineConflict neverReducedMunicipal reducibleMunicipal :=
  ⟨sanctioned .municipal, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, sanctioned_lawful _⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The state law allows the same cut in words, so čl. 63 st. 3 collides with it however the federal carve-out is read. -/
theorem conflict_state_law : GenuineConflict neverReducedCantonal councilMeasure :=
  ⟨sanctioned .cantonal, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, sanctioned_lawful _⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The federal clause read as a ban only: no reduction in service, save in the carved-out case, on which it says nothing. -/
def federalBan : Norm PayCase Bool :=
  { source := federal "čl. V.11 tač. 3"
    scope := fun p => p.court = .cantonal ∧ p.inService = true ∧ ¬ lawfulMeasure p
    deontic := .duty fun _ reduced => reduced = false }

/-- Control: on that reading the two constitutions do not collide; leaving the pay alone honours both. -/
theorem no_collision_prohibition_only (p : PayCase) : ¬ Collide neverReducedCantonal federalBan p :=
  fun ⟨_, _, h⟩ => h false ⟨rfl, rfl⟩

/-- Čl. 63 st. 3 read as aimed at general cuts, not at sanctions. -/
def noGeneralCuts : Norm PayCase Bool :=
  { neverReducedCantonal with scope := fun p => p.court = .cantonal ∧ p.inService = true ∧ p.disciplinary = false }

/-- Control: on that reading the case is outside the cantonal ban. -/
theorem no_collision_if_general_cuts_only (p : PayCase) : ¬ Collide noGeneralCuts reducibleCantonal p :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.2.2.symm.trans hb.1.2.2.1)

end BihLaw.Findings.Bih1817
