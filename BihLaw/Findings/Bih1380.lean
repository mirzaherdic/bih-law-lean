import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1380: pay of an employee (namještenik) in Tuzlanski kanton suspended because of criminal proceedings: half the basic pay (TK čl. 67 st. 1, 85 st. 1) vs the full amount (FBiH Zakon o namještenicima čl. 67 st. 1 tač. 1)

Formalized in MH-1009.

TK Zakon o državnoj službi:
* čl. 65: the head must suspend at once if criminal proceedings are opened for an offence committed in the performance of official duty,
  or the person is in detention (st. 1), and may suspend on further grounds (st. 2). Čl. 66: suspension in disciplinary proceedings.
* čl. 67 st. 1: 'У случају суспензије у смислу чланова 65. и 66. овог закона државном службенику припада накнада плате у висини ½
  основне плате исплаћене у мјесецу који је претходио суспензији.' St. 2: the difference to the full basic pay is owed if the
  proceedings end in the person's favour.
* čl. 85 st. 1: the provisions on civil servants that concern, among others, 'дисциплинску одговорност, дисциплински поступак и
  суспензију' 'на одговарајући начин се примјењују и на намјештенике у органима државне службе, ако овим законом за намјештенике
  није другачије прописано'. Chapter IX (employees) has no other rule on the matter.
* TK Zakon o plaćama i naknadama u organima vlasti čl. 27 st. 3 names the suspension of a 'državnog službenika i namještenika' under čl. 65 and
  66 and sends to čl. 67: the canton itself reads čl. 67 as covering employees.

FBiH Zakon o namještenicima (ZN):
* čl. 65: 'Ako se protiv namještenika pokrene krivični postupak u skladu sa članom 64. stav 1. ovog Zakona' (on the same facts as a
  disciplinary breach), the head must suspend the employee at once if the offence was committed in the performance of official duty or
  the employee is in detention; čl. 66: in such proceedings the head may suspend on three further grounds.
* čl. 67 st. 1: 'Prava namještenika u slučaju preventivne suspenzije iz čl. 65. i 66. ovog Zakona su: 1) namještenik koji je suspendovan
  prima puni iznos svoje plaće'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* The conduct is the amount the body pays for a month of the suspension, in fening.
* TK čl. 67 st. 1 sets the amount and is no floor: st. 2 adds the rest only later and only in two cases, which would be pointless if the
  body could pay it at once.
* The basic pay of the month before is positive and at most the full pay ('osnovna plaća' with its supplements): a fact about the
  amounts, put in the situation type.
* **Main doubt.** 45/10 (FBiH Zakon o plaćama i naknadama u organima vlasti) čl. 69 ended the application of ZN's 'odredbi … koje se odnose na
  plaće i naknade namještenika', naming no articles. Čl. 67 is read as not among them: it stands in the chapter on disciplinary
  liability, under 'prava namještenika u slučaju preventivne suspenzije', and 45/10 has no rule on suspension that could replace it. The words of
  čl. 69 can be read more widely; then ZN sets no amount and the pair falls (`no_conflict_if_ended`).
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1380

open BihLaw

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- A month of an employee's suspension. -/
structure Month where
  /-- A body of the canton, its cities or municipalities (TK čl. 2 st. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- A 'namještenik' (TK čl. 2 st. 3, ZN čl. 3). -/
  employee : Bool
  /-- Suspended by a decision of the head. -/
  suspended : Bool
  /-- Criminal proceedings are open. -/
  criminalProceedings : Bool
  /-- They rest on the facts of a disciplinary breach (ZN čl. 64 st. 1). -/
  sameFacts : Bool
  /-- The offence was committed in the performance of official duty. -/
  offenceInDuty : Bool
  /-- 'u pritvoru' -/
  inDetention : Bool
  /-- One of the grounds on which the head may suspend by TK čl. 65 st. 2 and also by ZN čl. 66. -/
  optionalGround : Bool
  /-- Disciplinary proceedings for a severe breach, the head finding that staying at work could harm the service (TK čl. 66). -/
  disciplinaryGround : Bool
  /-- Basic pay paid in the month before the suspension, in fening. -/
  basicPay : Nat
  /-- The full pay for the month, in fening. -/
  fullPay : Nat
  basicPay_pos : 0 < basicPay
  basicPay_le : basicPay ≤ fullPay

/-- The amount the body pays for the month, in fening. -/
structure Payment where
  paid : Nat
  deriving DecidableEq, Repr

/-- TK čl. 67 st. 1 through čl. 85 st. 1 (quoted above).

Conditions encoded: a body in the canton; an employee; suspended on a ground of čl. 65 or 66. Compliant: half the basic pay of the month
before. -/
def cantonal : Norm Month Payment :=
  { source := tkSource "čl. 67 st. 1"
    enacted := 20170518
    scope := fun m => m.inCanton = true ∧ m.employee = true ∧ m.suspended = true ∧
      ((m.criminalProceedings = true ∧ m.offenceInDuty = true) ∨ m.inDetention = true ∨ m.optionalGround = true ∨
        m.disciplinaryGround = true)
    deontic := .duty fun m p => 2 * p.paid = m.basicPay }

/-- ZN čl. 67 st. 1 tač. 1 with čl. 1, 64 st. 1, 65 and 66 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; suspended in criminal proceedings on the facts of a disciplinary
breach, on a ground of čl. 65 or 66. Compliant: the full pay. -/
def federal : Norm Month Payment :=
  { source := znSource "čl. 67 st. 1 tač. 1"
    enacted := 20050816
    scope := fun m => m.inCanton = true ∧ m.employee = true ∧ m.suspended = true ∧ m.criminalProceedings = true ∧
      m.sameFacts = true ∧ (m.offenceInDuty = true ∨ m.inDetention = true ∨ m.optionalGround = true)
    deontic := .duty fun m p => p.paid = m.fullPay }

/-- Every suspension both laws reach is a collision, whatever the amounts. -/
theorem collide (m : Month) (h : federal.scope m) : Collide cantonal federal m := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.1, ?_⟩, Norm.applies_of_no_exceptions rfl h, ?_⟩
  · rcases h.2.2.2.2.2 with hd | hd | hd
    · exact Or.inl ⟨h.2.2.2.1, hd⟩
    · exact Or.inr (Or.inl hd)
    · exact Or.inr (Or.inr (Or.inl hd))
  · intro p ⟨h₁, h₂⟩
    have h₁ : 2 * p.paid = m.basicPay := h₁
    have h₂ : p.paid = m.fullPay := h₂
    have := m.basicPay_pos
    have := m.basicPay_le
    omega

/-- Witness: criminal proceedings are opened against an employee of a cantonal body for forging an entry at work, also a disciplinary
breach; the head suspends the employee, as both laws order. Basic pay 1.000 KM, full pay 1.100 KM. -/
def witness : Month :=
  { inCanton := true, employee := true, suspended := true, criminalProceedings := true, sameFacts := true, offenceInDuty := true,
    inDetention := false, optionalGround := false, disciplinaryGround := false, basicPay := 100000, fullPay := 110000,
    basicPay_pos := by decide, basicPay_le := by decide }

/-- In the witness the body owes 500 KM by the cantonal law and 1.100 KM by ZN. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, rfl, rfl, Or.inl rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a suspension in disciplinary proceedings alone is outside ZN čl. 65 and 66. -/
theorem no_collision_disciplinary (m : Month) (h : m.criminalProceedings = false) : ¬ Collide cantonal federal m :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.2.1)

/-- The reading not followed: 45/10 čl. 69 ended the application of ZN čl. 67 st. 1 tač. 1 as well. -/
def ended : Exception Month :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article := "čl. 69" }
    holds := fun _ => True }

/-- On that reading there is no conflict in any case. -/
theorem no_conflict_if_ended : ¬ GenuineConflict cantonal { federal with exceptions := [ended] } :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨ended, List.Mem.head _, trivial⟩) h

end BihLaw.Findings.Bih1380
