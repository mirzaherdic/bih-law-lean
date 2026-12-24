import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1362: who decides the appeal of an employee (namještenik) in Županija Posavska: Posavina čl. 77 st. 1 vs FBiH Zakon o namještenicima čl. 16 st. 1

Formalized in MH-1012. "Posavina" is the Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj,
"ZN" the FBiH Zakon o namještenicima u organima državne službe.

Posavina:
* čl. 76 st. 1: 'Vlada uspostavlja Povjerenstvo državne službe za prizive.'
* čl. 77 st. 1: the Commission 'odlučuje u drugom stupnju o svim prizivima koji se izjave na rješenja rukovoditelja tijela državne službe, …
  i to na zahtjev: a) državnog službenika, namještenika i kandidata za prijem u državnu službu, …'. St. 4 tač. a: its decisions 'su konačne'.
* čl. 20 st. 4 with čl. 72 ('dužnosti i prava'): 15 days from the receipt of the decision. Čl. 67 st. 2: 8 days on admission.

ZN:
* čl. 16 st. 1: 'Protiv rješenja iz stava 2. član 15. ovog Zakona namještenik ima pravo da u roku od 15 dana od dana prijema rješenja izjavi
  žalbu Odboru državne službe za žalbe iz člana 65. Zakona o državnoj službi …, ako ovim Zakonom nije drugačije određeno.' St. 3: that
  Board's decision is final. By čl. 65 of the Zakon o državnoj službi the Government of the Federation sets the Board up.
* Otherwise in ZN: disciplinary decisions and suspension go to the second-instance commission (čl. 59 st. 1, 68 st. 2); admission has its own
  article and period (čl. 22 st. 4, 26), though the same Board.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall.

Modelling choices.
* The situation is one appeal; the conduct is the body that decides it. One body decides at second instance: both laws make its decision the
  last in the administration.
* The Commission exists. The canton's gazette publishes its appointment, last in 8/24 (decision of 17. 6. 2024, term to 21. 9. 2027), after 2/14,
  2/18, 6/19 and 13/23. The model keeps its being set up (čl. 76) as a condition.
* Disciplinary, suspension and admission cases are exceptions of ZN čl. 16, so the pair does not rest on them.
* Bodies: the cantonal and municipal administration bodies (Posavina čl. 1 st. 2, ZN čl. 1), in both norms. The services of Posavina čl. 81
  (the Assembly's staff, attorneys, courts, prosecutors) are left out: there the law applies only 'ako posebnim zakonom nije drugačije
  propisano', which may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in these
  bodies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1362

open BihLaw

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- What the appealed decision is about. -/
inductive Subject where
  /-- Rights, duties and liability from employment (ZN čl. 15): leave, assignment, rating, the end of employment, … -/
  | employmentRights
  /-- A disciplinary decision (ZN čl. 58, 59). -/
  | disciplinary
  /-- Suspension (ZN čl. 68). -/
  | suspension
  /-- Admission by an advertisement (Posavina čl. 67, ZN čl. 22, 26). -/
  | admission
  deriving DecidableEq, Repr

/-- An appeal against a decision of the head of a body. -/
structure Appeal where
  /-- A cantonal or municipal administration body (Posavina čl. 1 st. 2, ZN čl. 1). -/
  administrationBody : Bool
  /-- Lodged by a 'namještenik'. -/
  byEmployee : Bool
  subject : Subject
  /-- Days from the receipt of the decision. -/
  day : Nat
  /-- The Government has set up the cantonal Commission (Posavina čl. 76 st. 1). -/
  commissionSetUp : Bool
  deriving DecidableEq, Repr

/-- The body that decides the appeal. -/
inductive Decider where
  /-- 'Povjerenstvo državne službe za prizive' of the canton -/
  | cantonalCommission
  /-- 'Odbor državne službe za žalbe' of the Federation -/
  | federalBoard
  /-- the second-instance disciplinary commission (ZN čl. 62) -/
  | disciplinaryCommission
  deriving DecidableEq, Repr

/-- Posavina čl. 77 st. 1 with čl. 20 st. 4, 67 st. 2, 72 and 76 (quoted above).

Conditions encoded: a cantonal or municipal body; an employee; the Commission is set up; an appeal in time (15 days, on admission 8).
Compliant: the Commission decides. -/
def cantonal : Norm Appeal Decider :=
  { source := zpSource "čl. 77 st. 1"
    enacted := 20131128
    scope := fun a => a.administrationBody = true ∧ a.byEmployee = true ∧ a.commissionSetUp = true ∧ a.day ≤ 15 ∧
      (a.subject = .admission → a.day ≤ 8)
    deontic := .duty fun _ d => d = .cantonalCommission }

/-- ZN čl. 16 st. 1 'ako ovim Zakonom nije drugačije određeno', with čl. 22 st. 4, 26, 59 st. 1 and 68 st. 2. -/
def otherwiseProvided : Exception Appeal :=
  { source := znSource "čl. 22 st. 4, čl. 26, čl. 59 st. 1, čl. 68 st. 2", holds := fun a => a.subject ≠ .employmentRights }

/-- ZN čl. 16 st. 1 with čl. 1 and 15 (quoted above).

Conditions encoded: a cantonal or municipal body; an employee; an appeal within 15 days; exceptions čl. 22, 26, 59 and 68. Compliant: the
federal Appeals Board decides. -/
def federal : Norm Appeal Decider :=
  { source := znSource "čl. 16 st. 1"
    enacted := 20050816
    scope := fun a => a.administrationBody = true ∧ a.byEmployee = true ∧ a.day ≤ 15
    exceptions := [otherwiseProvided]
    deontic := .duty fun _ d => d = .federalBoard }

/-- Every appeal in time on an employee's rights is a collision once the Commission is set up. -/
theorem collide (a : Appeal) (h : cantonal.scope a) (hs : a.subject = .employmentRights) : Collide cantonal federal a := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, ⟨⟨h.1, h.2.1, h.2.2.2.1⟩, ?_⟩, fun d ⟨h₁, h₂⟩ => Decider.noConfusion (h₁.symm.trans h₂)⟩
  intro e he
  cases he with
  | head => exact fun hn => hn hs
  | tail _ h' => cases h'

/-- Witness: the head of a cantonal body decides on an employee's leave; the employee appeals on day 10. -/
def witness : Appeal :=
  { administrationBody := true, byEmployee := true, subject := .employmentRights, day := 10, commissionSetUp := true }

/-- In the witness čl. 77 gives the appeal to the cantonal Commission, ZN čl. 16 to the federal Board. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, by decide, fun h => Subject.noConfusion h⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: cases for which ZN itself provides otherwise are outside its čl. 16. -/
theorem no_collision_otherwise_provided (a : Appeal) (h : a.subject ≠ .employmentRights) : ¬ Collide cantonal federal a :=
  not_collide_of_defeated_right ⟨otherwiseProvided, List.Mem.head _, h⟩

/-- Control: a late appeal is outside both. -/
theorem no_collision_late (a : Appeal) (h : 15 < a.day) : ¬ Collide cantonal federal a :=
  fun hc => absurd hc.1.1.2.2.2.1 (Nat.not_le_of_lt h)

end BihLaw.Findings.Bih1362
