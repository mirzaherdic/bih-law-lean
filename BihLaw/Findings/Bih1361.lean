import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1361: who decides the appeal of an employee (namještenik) in Tuzlanski kanton: TK čl. 90 st. 3 vs FBiH Zakon o namještenicima čl. 16 st. 1

Formalized in MH-1008.

TK Zakon o državnoj službi:
* čl. 90 st. 3 (inserted by 7/24): 'Влада Кантона ће именовати Жалбено вијеће за намјештенике које ће одлучивати у другом степену о
  правима, дужностима и одговорностима намјештеника из радног односа и у вези с радним односом.'
* čl. 90 st. 4: 'До именовања Жалбеног вијећа за намјештенике, Одбор за жалбе ће поступати у складу са ставом (2) овог члана.'
* čl. 74 st. 5, 79 st. 1: appeals on admission by an internal or public advertisement go to the 'Одбор за жалбе'.

FBiH Zakon o namještenicima (ZN):
* čl. 16 st. 1: 'Protiv rješenja iz stava 2. član 15. ovog Zakona namještenik ima pravo da u roku od 15 dana … izjavi žalbu Odboru
  državne službe za žalbe iz člana 65. Zakona o državnoj službi …, ako ovim Zakonom nije drugačije određeno.' St. 3: that Board's
  decision is final.
* Otherwise in ZN: disciplinary decisions and suspension go to the second-instance commission (čl. 59 st. 1, 68 st. 2), which for
  cantonal, city and municipal bodies the cantonal government appoints (čl. 62 st. 2).

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* The situation is one appeal; the conduct is the body that decides it. One body decides at second instance: both laws make its
  decision the last in the administration.
* The Council must exist: čl. 90 st. 4 leaves the federal Board competent until then (`no_collision_before_council`). The 2024 and 2025
  registers of the canton's gazette and issues 1 to 14/26 show no act on the Council, so the collision may not have arisen yet; čl. 90
  st. 3 orders the appointment, so the situation is one the law itself brings about.
* Disciplinary and suspension cases are exceptions of ZN čl. 16, admission cases exceptions of čl. 90 st. 3.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1361

open BihLaw

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- What the appealed decision is about. -/
inductive Subject where
  /-- Rights, duties and liability from employment (ZN čl. 15): leave, assignment, rating, … -/
  | employmentRights
  /-- A disciplinary decision (ZN čl. 58, 59). -/
  | disciplinary
  /-- Suspension (ZN čl. 68). -/
  | suspension
  /-- Admission by an internal or public advertisement (TK čl. 74, 79; ZN čl. 22, 26). -/
  | admission
  deriving DecidableEq, Repr

/-- An appeal against a decision of the head of a body. -/
structure Appeal where
  /-- A body of the canton, its cities or municipalities. -/
  inCanton : Bool
  /-- Lodged by a 'namještenik'. -/
  byEmployee : Bool
  subject : Subject
  /-- Days from the receipt of the decision. -/
  day : Nat
  /-- The Appeals Council for Employees is appointed (TK čl. 90 st. 3, 4). -/
  councilAppointed : Bool
  deriving DecidableEq, Repr

/-- The body that decides the appeal. -/
inductive Decider where
  /-- 'Жалбено вијеће за намјештенике' of the canton -/
  | cantonalCouncil
  /-- 'Odbor državne službe za žalbe' of the Federation -/
  | federalBoard
  /-- the second-instance disciplinary commission (ZN čl. 62) -/
  | disciplinaryCommission
  deriving DecidableEq, Repr

/-- TK čl. 74 st. 5, 79 st. 1: appeals on admission go to the 'Одбор за жалбе'. -/
def admissionCases : Exception Appeal :=
  { source := tkSource "čl. 74 st. 5, čl. 79 st. 1", holds := fun a => a.subject = .admission }

/-- TK čl. 90 st. 3 with st. 4 (quoted above).

Conditions encoded: a body in the canton; an employee; the Council is appointed; exception čl. 74 and 79. Compliant: the Council
decides. -/
def cantonal : Norm Appeal Decider :=
  { source := tkSource "čl. 90 st. 3"
    enacted := 20240517
    scope := fun a => a.inCanton = true ∧ a.byEmployee = true ∧ a.councilAppointed = true
    exceptions := [admissionCases]
    deontic := .duty fun _ d => d = .cantonalCouncil }

/-- ZN čl. 16 st. 1 'ako ovim Zakonom nije drugačije određeno', with čl. 59 st. 1 and 68 st. 2. -/
def commissionCases : Exception Appeal :=
  { source := znSource "čl. 59 st. 1, čl. 68 st. 2"
    holds := fun a => a.subject = .disciplinary ∨ a.subject = .suspension }

/-- ZN čl. 16 st. 1 with čl. 1 and 15 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; an appeal within 15 days; exceptions čl. 59 and 68. Compliant:
the federal Appeals Board decides. -/
def federal : Norm Appeal Decider :=
  { source := znSource "čl. 16 st. 1"
    enacted := 20050816
    scope := fun a => a.inCanton = true ∧ a.byEmployee = true ∧ a.day ≤ 15
    exceptions := [commissionCases]
    deontic := .duty fun _ d => d = .federalBoard }

/-- Witness: the Council is appointed; the head of a cantonal body decides on an employee's leave; the employee appeals on day 10. -/
def witness : Appeal :=
  { inCanton := true, byEmployee := true, subject := .employmentRights, day := 10, councilAppointed := true }

/-- In the witness čl. 90 st. 3 gives the appeal to the cantonal Council, ZN čl. 16 st. 1 to the federal Board. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, by simp [cantonal, admissionCases, witness]⟩,
    ⟨⟨rfl, rfl, by decide⟩, by simp [federal, commissionCases, witness]⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro d ⟨h₁, h₂⟩
  exact Decider.noConfusion (h₁.symm.trans h₂)

/-- Control: until the Council is appointed the federal Board decides under both laws (čl. 90 st. 4). -/
theorem no_collision_before_council (a : Appeal) (h : a.councilAppointed = false) : ¬ Collide cantonal federal a :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2)

/-- Control: disciplinary and suspension cases are outside ZN čl. 16. -/
theorem no_collision_disciplinary (a : Appeal) (h : a.subject = .disciplinary ∨ a.subject = .suspension) :
    ¬ Collide cantonal federal a :=
  not_collide_of_defeated_right ⟨commissionCases, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1361
