import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1382: pay of an employee (namještenik) in Županija Posavska suspended because of criminal proceedings: 85 % of the last pay (čl. 56 st. 3, 72) vs the full amount (FBiH Zakon o namještenicima čl. 67 st. 1 tač. 1)

Formalized in MH-1013.

Posavina Zakon o državnim službenicima i namještenicima:
* čl. 56 ('Preventivna suspenzija', as worded by 6/17) st. 1: 'Ako se pokrene kazneni postupak' the head must at once suspend one who is
  in detention; st. 2: the head may suspend on three further grounds. St. 3 tač. a: 'državnom službeniku koji je suspendiran isplaćuje
  se plaća u iznosu od 85% od posljednje isplaćene plaće;'. St. 4: the difference up to the full pay is paid if a final judgment
  acquits and the person returns to work.
* čl. 72: the provisions on, among others, 'plaće i naknade …, prestanak radnog odnosa, stegovnu odgovornost, kazneni postupak'
  'primjenjuju se i na namještenike u tijelima državne službe, ako ovim Zakonom nije drugačije propisano'. Chapter III (employees)
  has no other rule on the matter.

FBiH Zakon o namještenicima (ZN):
* čl. 65: 'Ako se protiv namještenika pokrene krivični postupak u skladu sa članom 64. stav 1. ovog Zakona' (on the same facts as a
  disciplinary breach), the head must suspend at once if the offence was committed in the performance of official duty or the employee
  is in detention; čl. 66: in such proceedings the head may suspend on three further grounds.
* čl. 67 st. 1: 'Prava namještenika u slučaju preventivne suspenzije iz čl. 65. i 66. ovog Zakona su: 1) namještenik koji je suspendovan
  prima puni iznos svoje plaće'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* Čl. 72 does not name suspension. Čl. 56 is read as part of the rules on 'kazneni postupak' (its st. 1 and 2 begin 'Ako se pokrene kazneni
  postupak' and it follows čl. 55 of that title), and its st. 3 tač. a is also a rule on pay, which čl. 72 names too.
* The conduct is the amount the body pays for a month of the suspension, in fening.
* 85 % is a fixed amount, no floor: st. 4 adds the rest only later and only on acquittal, which would be pointless if the body could
  pay it at once.
* 'posljednja isplaćena plaća' and 'svoja plaća' may differ, so both are fields; the pair collides unless 85 % of the one happens to
  equal the other (`collide`). Where the last pay is at most the full pay they always collide (`collide_of_le`).
* A ground both laws know, other than detention and an offence in official duty (e.g. an offence punishable by at least five years), is
  one field, `optionalGround`.
* **Main doubt.** 45/10 (FBiH Zakon o plaćama i naknadama u organima vlasti) čl. 69 ended the application of ZN's 'odredbi … koje se odnose na
  plaće i naknade namještenika', naming no articles. Čl. 67 is read as not among them: it stands in the chapter on disciplinary
  liability, under the rights of a suspended person, and 45/10 has no rule on suspension that could replace it. The words of čl. 69 can
  be read more widely; then ZN sets no amount and the pair falls (`no_conflict_if_ended`).
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other ('ako ovim
  Zakonom nije drugačije propisano' in čl. 72 looks only to the cantonal law itself) (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1382

open BihLaw

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- A month of an employee's suspension. -/
structure Month where
  /-- A cantonal or municipal administrative body of the canton (čl. 1 st. 2, ZN čl. 1). -/
  inCanton : Bool
  /-- A 'namještenik' (čl. 1 st. 4, ZN čl. 3). -/
  employee : Bool
  /-- Suspended by a decision of the head. -/
  suspended : Bool
  /-- Criminal proceedings are open. -/
  criminalProceedings : Bool
  /-- They rest on the facts of a disciplinary breach (ZN čl. 64 st. 1). -/
  sameFacts : Bool
  /-- The offence was committed in the performance of official duty (čl. 56 st. 2 tač. c, ZN čl. 65 tač. 1). -/
  offenceInDuty : Bool
  /-- 'u pritvoru' (čl. 56 st. 1, ZN čl. 65 tač. 2) -/
  inDetention : Bool
  /-- A ground of čl. 56 st. 2 tač. a or b that is also one of ZN čl. 66. -/
  optionalGround : Bool
  /-- The last pay paid, in fening. -/
  lastPay : Nat
  /-- The employee's full pay for the month, in fening. -/
  fullPay : Nat
  deriving DecidableEq, Repr

/-- The amount the body pays for the month, in fening. -/
structure Payment where
  paid : Nat
  deriving DecidableEq, Repr

/-- Čl. 56 st. 3 tač. a through čl. 72 (quoted above).

Conditions encoded: a body of the canton; an employee; criminal proceedings; suspended on a ground of čl. 56 st. 1 or 2. Compliant: 85 %
of the last pay paid. -/
def cantonal : Norm Month Payment :=
  { source := zpSource "čl. 56 st. 3, čl. 72"
    enacted := 20131128
    scope := fun m => m.inCanton = true ∧ m.employee = true ∧ m.suspended = true ∧ m.criminalProceedings = true ∧
      (m.offenceInDuty = true ∨ m.inDetention = true ∨ m.optionalGround = true)
    deontic := .duty fun m p => 100 * p.paid = 85 * m.lastPay }

/-- ZN čl. 67 st. 1 tač. 1 with čl. 1, 64 st. 1, 65 and 66 (quoted above).

Conditions encoded: those of the cantonal norm, and proceedings on the facts of a disciplinary breach. Compliant: the full pay. -/
def federal : Norm Month Payment :=
  { source := znSource "čl. 67 st. 1 tač. 1"
    enacted := 20050816
    scope := fun m => m.inCanton = true ∧ m.employee = true ∧ m.suspended = true ∧ m.criminalProceedings = true ∧
      m.sameFacts = true ∧ (m.offenceInDuty = true ∨ m.inDetention = true ∨ m.optionalGround = true)
    deontic := .duty fun m p => p.paid = m.fullPay }

/-- Every suspension both laws reach is a collision unless 85 % of the last pay happens to be the full pay. -/
theorem collide (m : Month) (h : federal.scope m) (hne : 100 * m.fullPay ≠ 85 * m.lastPay) : Collide cantonal federal m := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.1, h.2.2.2.2.2⟩,
    Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro p ⟨h₁, h₂⟩
  have h₁ : 100 * p.paid = 85 * m.lastPay := h₁
  have h₂ : p.paid = m.fullPay := h₂
  omega

/-- So wherever the last pay was positive and no higher than the full pay. -/
theorem collide_of_le (m : Month) (h : federal.scope m) (hpos : 0 < m.lastPay) (hle : m.lastPay ≤ m.fullPay) :
    Collide cantonal federal m :=
  collide m h (by omega)

/-- Witness: an employee of a cantonal body is held in detention for an offence that is also a disciplinary breach; the head suspends the
employee, as both laws order. Last pay and full pay 1.000 KM. -/
def witness : Month :=
  { inCanton := true, employee := true, suspended := true, criminalProceedings := true, sameFacts := true, offenceInDuty := false,
    inDetention := true, optionalGround := false, lastPay := 100000, fullPay := 100000 }

/-- In the witness the body owes 850 KM by the cantonal law and 1.000 KM by ZN: the detained employee is suspended under both articles. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_of_le witness ⟨rfl, rfl, rfl, rfl, rfl, Or.inr (Or.inl rfl)⟩ (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: proceedings on facts that are no disciplinary breach are outside ZN čl. 65 and 66. -/
theorem no_collision_other_facts (m : Month) (h : m.sameFacts = false) : ¬ Collide cantonal federal m :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.2.2.1)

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

end BihLaw.Findings.Bih1382
