import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1364: who decides the appeal of an employee (namještenik) in Zapadnohercegovački kanton: ŽZH čl. 16 st. 1, 3 vs FBiH Zakon o namještenicima čl. 16 st. 1

Formalized in MH-1016. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH
Zakon o namještenicima u organima državne službe.

ŽZH:
* čl. 16 st. 1: 'Protiv rješenja iz članka 15. stavak (2) ovog Zakona namještenik ima pravo da u roku od 15 dana od dana prijema rješenja
  izjavi priziv Odboru državne službe za prizive reguliranom u Zakonu o državnim službenicima …, ako ovim Zakonom nije drugačije
  određeno.' St. 3: that board's decision is final.
* Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (16/08, 7/09, 8/12, 8/13), the act meant (čl. 6
  st. 1): čl. 73 st. 1: 'Vlada Županije uspostavlja Odbor državne službe za prizive'; čl. 84 st. 5: 'Do uspostavljanja i početka rada
  Odbora za prizive, poslove iz nadležnosti Odbora obavljat će Povjerenstvo za prizive državne službe Županije.'
* Rules of their own: čl. 26 (admission), 51 (discipline, by the Zakon o državnim službenicima), 52 st. 2 (damage), 54 st. 3 (end of
  employment).

ZN:
* čl. 16 st. 1: 'Protiv rješenja iz stava 2. član 15. ovog Zakona namještenik ima pravo da u roku od 15 dana … izjavi žalbu Odboru
  državne službe za žalbe iz člana 65. Zakona o državnoj službi …, ako ovim Zakonom nije drugačije određeno.' St. 3: that Board's
  decision is final. The FBiH Zakon o državnoj službi čl. 65 st. 1: 'Vlada Federacije osniva Odbor državne službe za žalbe'.
* Rules of their own: čl. 26 (admission), 59 (discipline) and 68 (suspension), to the second-instance commission, 69 st. 2 (damage),
  71 st. 3 (end of employment).

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall. ŽZH čl. 62 ends the application of ZN in the canton; that is the clash of BIH-1341, not a clause
by which ZN gives way.

Modelling choices.
* The situation is one appeal; the conduct is the body that decides it. One body decides at second instance: both laws make its
  decision final.
* Whether the cantonal board has been set up is not known here, and does not matter: until then a commission of the canton decides
  (`boardWorking`), never the federal Board.
* 'Ako ovim Zakonom nije drugačije određeno' points in each law to other provisions of the same act, so these are exceptions, not a clause
  giving way to the other law. Admission and the end of employment have articles of their own; those name the same two boards, so the
  clash is there too, outside this theorem.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1364

open BihLaw

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- What the decision under appeal is about. -/
inductive Matter where
  /-- leave, assignment, appraisal and any other right or duty from employment without a rule of its own -/
  | general
  | admission
  | suspension
  | discipline
  | damage
  | endOfEmployment
  deriving DecidableEq, Repr

/-- An appeal against a decision of the head of a body. -/
structure Appeal where
  /-- An administration body of the canton, its cities or municipalities (ŽZH čl. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- Lodged by a 'namještenik'. -/
  byEmployee : Bool
  matter : Matter
  /-- Days from the receipt of the decision. -/
  day : Nat
  /-- The canton's 'Odbor državne službe za prizive' is set up and working. -/
  boardWorking : Bool
  deriving DecidableEq, Repr

/-- The body that decides the appeal. -/
inductive Decider where
  /-- 'Odbor državne službe za prizive' of the canton -/
  | cantonalBoard
  /-- 'Povjerenstvo za prizive državne službe Županije', until the board works -/
  | cantonalCommission
  /-- 'Odbor državne službe za žalbe' of the Federation -/
  | federalBoard
  deriving DecidableEq, Repr

/-- ŽZH čl. 26, 51, 52 st. 2, 54 st. 3: the matters with a rule of their own. -/
def cantonalOther : Exception Appeal :=
  { source := zzhSource "čl. 26, 51, 52 st. 2, 54 st. 3", holds := fun a => a.matter ≠ .general }

/-- ŽZH čl. 16 st. 1 with st. 3, and čl. 73 st. 1 and 84 st. 5 of the canton's Zakon o državnim službenicima (quoted above).

Conditions encoded: a body in the canton; an employee; an appeal within 15 days; the matters with another rule as an exception.
Compliant: the canton's board decides, or its commission until the board works. -/
def cantonal : Norm Appeal Decider :=
  { source := zzhSource "čl. 16 st. 1"
    enacted := 20081118
    scope := fun a => a.inCanton = true ∧ a.byEmployee = true ∧ a.day ≤ 15
    exceptions := [cantonalOther]
    deontic := .duty fun a d =>
      (a.boardWorking = true ∧ d = .cantonalBoard) ∨ (a.boardWorking = false ∧ d = .cantonalCommission) }

/-- ZN čl. 26, 59, 68, 69 st. 2, 71 st. 3: the matters with a rule of their own. -/
def federalOther : Exception Appeal :=
  { source := znSource "čl. 26, 59, 68, 69 st. 2, 71 st. 3", holds := fun a => a.matter ≠ .general }

/-- ZN čl. 16 st. 1 with čl. 1 and 15 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; an appeal within 15 days; the matters with another rule as an
exception. Compliant: the federal Appeals Board decides. -/
def federal : Norm Appeal Decider :=
  { source := znSource "čl. 16 st. 1"
    enacted := 20050816
    scope := fun a => a.inCanton = true ∧ a.byEmployee = true ∧ a.day ≤ 15
    exceptions := [federalOther]
    deontic := .duty fun _ d => d = .federalBoard }

/-- Every appeal of an employee in time and in a general matter collides, whether or not the cantonal board works yet. -/
theorem collide (a : Appeal) (hs : cantonal.scope a) (hm : a.matter = .general) : Collide cantonal federal a := by
  refine ⟨⟨hs, by simp [cantonal, cantonalOther, hm]⟩, ⟨hs, by simp [federal, federalOther, hm]⟩, ?_⟩
  intro d ⟨hc, hf⟩
  have hf' : d = .federalBoard := hf
  cases hc with
  | inl h => exact Decider.noConfusion (h.2.symm.trans hf')
  | inr h => exact Decider.noConfusion (h.2.symm.trans hf')

/-- Witness: the head of a cantonal body decides on an employee's leave; the employee appeals on day 10; the cantonal board works. -/
def witness : Appeal :=
  { inCanton := true, byEmployee := true, matter := .general, day := 10, boardWorking := true }

/-- In the witness ŽZH čl. 16 gives the appeal to the canton's board, ZN čl. 16 st. 1 to the federal one. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, by decide⟩ rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: disciplinary cases are outside both articles. -/
theorem no_collision_disciplinary (a : Appeal) (h : a.matter = .discipline) : ¬ Collide cantonal federal a :=
  not_collide_of_defeated_right ⟨federalOther, List.Mem.head _, by simp [federalOther, h]⟩

end BihLaw.Findings.Bih1364
