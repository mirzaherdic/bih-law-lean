import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1381: pay of an employee (namještenik) in Unsko-sanski kanton suspended because of criminal proceedings: 50 % of pay (USK Zakon o državnoj službi čl. 63 st. 1, 84 st. 1) vs the full amount (FBiH Zakon o namještenicima čl. 67 st. 1 tač. 1)

Formalized in MH-1011.

USK Zakon o državnoj službi:
* čl. 62 st. 1: the head must suspend at once in five cases: a) criminal proceedings, or proceedings for a severe breach 'koja sadrži
  obilježja bića krivičnog djela', 'počinjena u obavljanju službene dužnosti'; b) either proceedings for an act of corruption; c) criminal
  proceedings for an offence punishable by at least five years; d) detention or restraining measures that affect the work; e) disciplinary
  proceedings for a severe breach that can end the employment, if staying at work could harm the service.
* čl. 63 st. 1: 'Za vrijeme preventivne suspenzije državnom službeniku pripada naknada plaće u iznosu od 50 % plaće isplaćene u mjesecu
  koji je prethodio preventivnoj suspenziji.' St. 3: the 'obustavljeni dio plaće' is paid back if the suspension proves unfounded or
  the proceedings end in the person's favour.
* čl. 84 st. 1: 'Odredbe ovog Zakona o državnim službenicima koje se odnose na … prestanak radnog odnosa, disciplinsku odgovornost,
  krivični postupak, suspenziju, … primjenjuju se i na namještenike u organima državne službe, ako ovim Zakonom nije drugačije
  propisano.' Dio III (employees) has no other rule on the matter.

FBiH Zakon o namještenicima (ZN):
* čl. 65: 'Ako se protiv namještenika pokrene krivični postupak u skladu sa članom 64. stav 1. ovog Zakona' (on the same facts as a
  disciplinary breach), the head must suspend the employee at once if the offence was committed in the performance of official duty or
  the employee is in detention; čl. 66: in such proceedings the head may suspend for an offence punishable by at least five years, for being caught
  in such an offence, or where evidence points to an offence.
* čl. 67 st. 1: 'Prava namještenika u slučaju preventivne suspenzije iz čl. 65. i 66. ovog Zakona su: 1) namještenik koji je suspendovan
  prima puni iznos svoje plaće'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* The conduct is the amount the body pays for a month of the suspension, in fening.
* USK čl. 63 st. 1 sets the amount and is no floor: st. 3 calls the rest 'obustavljeni dio plaće' and pays it back only later and only in
  three cases.
* The month before may have been paid more than the full pay of the month of suspension. The collision needs only that half of it is not the
  full pay (`collide`); the two would be equal only if the month before had brought double pay (`no_collision_double_pay`).
* **Main doubt.** 45/10 (FBiH Zakon o plaćama i naknadama u organima vlasti) čl. 69 ended the application of ZN's 'odredbi … koje se odnose na
  plaće i naknade namještenika', naming no articles. Čl. 67 is read as not among them: it stands in the chapter on disciplinary
  liability, under 'prava namještenika u slučaju preventivne suspenzije', and 45/10 has no rule on suspension that could replace it. The words of
  čl. 69 can be read more widely; then ZN sets no amount and the pair falls (`no_conflict_if_ended`).
* Bodies: the administration bodies of the canton itself (USK čl. 1), in both norms. Cities, municipalities and the services of čl. 93 are
  left out: there the cantonal law applies only 'ako posebnim zakonom nije drugačije propisano', which may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in a
  cantonal body (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1381

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- A month of an employee's suspension. -/
structure Month where
  /-- An administration body or organisation of the canton (USK čl. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- A 'namještenik' (USK čl. 2 st. 2, ZN čl. 3). -/
  employee : Bool
  /-- Suspended by a decision of the head. -/
  suspended : Bool
  /-- Criminal proceedings are open. -/
  criminalProceedings : Bool
  /-- They rest on the facts of a disciplinary breach (ZN čl. 64 st. 1). -/
  sameFacts : Bool
  /-- Proceedings for a severe breach of duty are open. -/
  breachProceedings : Bool
  /-- That breach has the features of a criminal offence (USK čl. 62 st. 1 tač. a). -/
  breachIsOffence : Bool
  /-- Committed in the performance of official duty. -/
  inDuty : Bool
  /-- An act with features of corruption (USK čl. 62 st. 1 tač. b). -/
  corruption : Bool
  /-- An offence punishable by at least five years (USK čl. 62 st. 1 tač. c, ZN čl. 66 tač. 1). -/
  fiveYears : Bool
  /-- 'u pritvoru' -/
  inDetention : Bool
  /-- Restraining measures that affect the work (USK čl. 62 st. 1 tač. d). -/
  restrained : Bool
  /-- The breach can end the employment and staying at work could harm the service (USK čl. 62 st. 1 tač. e). -/
  harmful : Bool
  /-- Caught in an offence punishable by at least five years, or evidence points to an offence (ZN čl. 66 tač. 2, 3). -/
  caughtOrEvidence : Bool
  /-- Pay paid in the month before the suspension, in fening. -/
  payBefore : Nat
  /-- The full pay for the month, in fening. -/
  fullPay : Nat
  deriving DecidableEq, Repr

/-- The grounds of USK čl. 62 st. 1. -/
def uskGround (m : Month) : Prop :=
  ((m.criminalProceedings = true ∨ (m.breachProceedings = true ∧ m.breachIsOffence = true)) ∧ m.inDuty = true) ∨
  ((m.criminalProceedings = true ∨ m.breachProceedings = true) ∧ m.corruption = true) ∨
  (m.criminalProceedings = true ∧ m.fiveYears = true) ∨
  (m.inDetention = true ∨ m.restrained = true) ∨
  (m.breachProceedings = true ∧ m.harmful = true)

/-- The grounds of ZN čl. 65 and 66, both only in criminal proceedings on the facts of a disciplinary breach (čl. 64 st. 1). -/
def znGround (m : Month) : Prop :=
  m.criminalProceedings = true ∧ m.sameFacts = true ∧
    (m.inDuty = true ∨ m.inDetention = true ∨ m.fiveYears = true ∨ m.caughtOrEvidence = true)

/-- The amount the body pays for the month, in fening. -/
structure Payment where
  paid : Nat
  deriving DecidableEq, Repr

/-- USK čl. 63 st. 1 through čl. 84 st. 1 (quoted above).

Conditions encoded: a body of the canton; an employee; suspended on a ground of čl. 62 st. 1. Compliant: 50 % of the pay of the month
before (rounded down to a fening). -/
def cantonal : Norm Month Payment :=
  { source := uskSource "čl. 63 st. 1"
    enacted := 20170816
    scope := fun m => m.cantonalBody = true ∧ m.employee = true ∧ m.suspended = true ∧ uskGround m
    deontic := .duty fun m p => p.paid = m.payBefore / 2 }

/-- ZN čl. 67 st. 1 tač. 1 with čl. 1, 64 st. 1, 65 and 66 (quoted above).

Conditions encoded: a body of the canton; an employee; suspended on a ground of čl. 65 or 66. Compliant: the full pay. -/
def federal : Norm Month Payment :=
  { source := znSource "čl. 67 st. 1 tač. 1"
    enacted := 20050816
    scope := fun m => m.cantonalBody = true ∧ m.employee = true ∧ m.suspended = true ∧ znGround m
    deontic := .duty fun m p => p.paid = m.fullPay }

/-- Every suspension both laws reach is a collision, unless half the pay of the month before happens to be the full pay. -/
theorem collide (m : Month) (hc : cantonal.scope m) (hf : federal.scope m) (hp : m.payBefore / 2 ≠ m.fullPay) :
    Collide cantonal federal m :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf, fun _ ⟨h₁, h₂⟩ => hp (h₁.symm.trans h₂)⟩

/-- Witness: criminal proceedings are opened against an employee of a cantonal ministry for forging an entry at work, also a
disciplinary breach; the head suspends the employee, as both laws order. The pay is 1.100 KM a month. -/
def witness : Month :=
  { cantonalBody := true, employee := true, suspended := true, criminalProceedings := true, sameFacts := true,
    breachProceedings := false, breachIsOffence := false, inDuty := true, corruption := false, fiveYears := false,
    inDetention := false, restrained := false, harmful := false, caughtOrEvidence := false, payBefore := 110000, fullPay := 110000 }

/-- In the witness the body owes 550 KM by the cantonal law and 1.100 KM by ZN. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, Or.inl ⟨Or.inl rfl, rfl⟩⟩ ⟨rfl, rfl, rfl, rfl, rfl, Or.inl rfl⟩ (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a suspension in disciplinary proceedings alone is outside ZN čl. 65 and 66. -/
theorem no_collision_disciplinary (m : Month) (h : m.criminalProceedings = false) : ¬ Collide cantonal federal m :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.2.1)

/-- Control: if the month before brought exactly double pay, one amount meets both. -/
theorem no_collision_double_pay (m : Month) (h : m.payBefore = 2 * m.fullPay) : ¬ Collide cantonal federal m := by
  intro ⟨_, _, hc⟩
  refine hc ⟨m.fullPay⟩ ⟨?_, rfl⟩
  show m.fullPay = m.payBefore / 2
  omega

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

end BihLaw.Findings.Bih1381
