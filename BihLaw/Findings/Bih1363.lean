import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1363: who decides the appeal of an employee (namještenik) in Kanton 10: the Appeals Council of the canton's Government (K10 čl. 28 st. 4) vs the federal Appeals Board (FBiH Zakon o namještenicima čl. 16 st. 1)

Formalized in MH-1014. "K10" is the Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji,
"ZN" the FBiH Zakon o namještenicima u organima državne službe.

K10:
* čl. 28 st. 4: against a decision on rights and duties from employment (st. 1, 2) 'državni službenik i namještenik ima pravo u roku od osam (8)
  dana od dana prijema rješenja izjaviti žalbu Žalbenom vijeću Vlade Hercegbosanske županije …, ako za pojedina pitanja ovim Zakonom nije
  određen drugi rok i drugi organ'.
* Matters with a rule of their own (for employees through čl. 98): čl. 46 st. 11 (removal after two negative appraisals), 49 (redundancy),
  67 st. 2 (end of employment, 15 days) and 73 st. 3 (severe breach), all to the federal Appeals Board; 71 st. 3 (light breach), 77 st. 4
  (damage), 86 st. 5 and 90 st. 3 (admission), eight days, to the Council.

ZN:
* čl. 16 st. 1: against such a decision (čl. 15 st. 2) 'namještenik ima pravo da u roku od 15 dana od dana prijema rješenja izjavi žalbu
  Odboru državne službe za žalbe iz člana 65. Zakona o državnoj službi …, ako ovim Zakonom nije drugačije određeno'.
* Other rules: čl. 26 (admission, eight days), 59 (discipline, to the second-instance commission), 68 (suspension, eight days, to that
  commission), 71 st. 3 (end of employment, 15 days). Čl. 69 st. 2 leaves damage to the Zakon o državnoj službi.

The two bodies: the Council has five members the cantonal Government appoints (K10 čl. 108) and its decisions are final (čl. 109 st. 4);
the Board is founded and appointed by the Government of the Federation (Zakon o državnoj službi u FBiH čl. 65 st. 1, 4) and its decision
on this appeal is final (ZN čl. 16 st. 3).

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional, and K10 čl. 115 (2014) finishes
the pending cases of employees under ZN, so ZN was applied there after that judgment. Its reasoning (the employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it to
ZN, this pair would fall.

Modelling choices.
* The situation is one appeal by an employee, filed within both periods (the periods are BIH-1355); the conduct is which body decides it. One
  appeal has one second-instance decision, final under each law.
* K10 čl. 110: the federal Board and the Council, 'svako u granicama svoje mjerodavnost, sukladno ovom Zakonu' (so printed), decide in second instance on
  the status of civil servants and employees. It is not read as leaving this appeal to the Board: the limits are those of 'ovaj Zakon', which
  gives the Board named matters (čl. 37, 40, 41, 43, 46 st. 11, 49, 67, 73) and this one to the Council by čl. 28 st. 4, for employees by name.
* 'Ako … ovim Zakonom nije određen … drugi organ' and 'ako ovim Zakonom nije drugačije određeno' point to other provisions of the same act,
  so they are exceptions, not a clause giving way to the other law. ZN čl. 15 st. 1 yields to 'drugim propisima' only on who decides in first
  instance.
* A K10 'namještenik' does supplementary work ('dopunski poslovi temeljne djelatnosti') that needs the professional exam (čl. 1 st. 4,
  79, 81); ZN covers supplementary and auxiliary work (čl. 6). `Work` keeps the two apart; the pair meets on the first.
* The claim is limited to the canton's own bodies (K10 čl. 1 st. 1). For local self-government and the other services K10 čl. 1 st. 2
  and čl. 112 apply the law only 'ako posebnim zakonom nije drukčije propisano', so there it may give way to ZN.
* K10 čl. 118 ends the application in the canton of 'drugi propisi koji su u suprotnosti s odredbama ovog Zakona'. It names no federal
  law, and a cantonal law cannot repeal one; it is not a clause by which ZN gives way.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1363

open BihLaw

def k10Source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The work of a post. -/
inductive Work where
  /-- 'dopunski poslovi temeljne (osnovne) djelatnosti': K10 čl. 79 and ZN čl. 6 -/
  | supplementary
  /-- 'poslovi pomoćne djelatnosti': ZN čl. 6; under K10 čl. 81 not a namještenik's -/
  | auxiliary
  /-- any other work, such as a civil servant's -/
  | other
  deriving DecidableEq, Repr

/-- What the decision under appeal is about. -/
inductive Matter where
  /-- leave, pay, assignment and any other right or duty from employment without a rule of its own -/
  | general
  | admission
  | redundancy
  | suspension
  | discipline
  | damage
  | endOfEmployment
  deriving DecidableEq, Repr

/-- An appeal against a decision of the head of the body. -/
structure Appeal where
  /-- An administration body of the canton itself (K10 čl. 1 st. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- The work of the appellant's post. -/
  work : Work
  matter : Matter
  /-- Filed within eight days of receipt, so in time under both laws. -/
  inTimeUnderBoth : Bool
  deriving DecidableEq, Repr

/-- The body that decides the appeal in second instance. -/
inductive Body where
  /-- Žalbeno vijeće Vlade Hercegbosanske županije -/
  | cantonalCouncil
  /-- Odbor državne službe za žalbe -/
  | federalBoard
  deriving DecidableEq, Repr

/-- K10 čl. 46 st. 11, 49, 67 st. 2, 71 st. 3, 73 st. 3, 77 st. 4, 86 st. 5, 90 st. 3: the matters with a rule of their own. The law has
none for the appeal against a suspension (čl. 75, 76), so čl. 28 st. 4 governs it. -/
def cantonalOther : Exception Appeal :=
  { source := k10Source "čl. 46 st. 11, 49, 67 st. 2, 71 st. 3, 73 st. 3, 77 st. 4, 86 st. 5, 90 st. 3",
    holds := fun a => a.matter ≠ .general ∧ a.matter ≠ .suspension }

/-- ZN čl. 26, 59, 68, 69 st. 2, 71 st. 3: the matters with a rule of their own. ZN has none for the appeal against a declared
redundancy (čl. 39), so čl. 16 st. 1 governs it. -/
def federalOther : Exception Appeal :=
  { source := znSource "čl. 26, 59, 68, 69 st. 2, 71 st. 3",
    holds := fun a => a.matter ≠ .general ∧ a.matter ≠ .redundancy }

/-- K10 čl. 28 st. 4 (quoted above).

Conditions encoded: a body of the canton; an employee; an appeal in time; the matters with another rule as an exception. Compliant: the
Council of the cantonal Government decides. -/
def cantonal : Norm Appeal Body :=
  { source := k10Source "čl. 28 st. 4"
    enacted := 20140121
    scope := fun a => a.cantonalBody = true ∧ a.work = .supplementary ∧ a.inTimeUnderBoth = true
    exceptions := [cantonalOther]
    deontic := .duty fun _ b => b = .cantonalCouncil }

/-- ZN čl. 16 st. 1 with čl. 1, 6 and 15 st. 2 (quoted above).

Conditions encoded: a body of the canton; an employee; an appeal in time; the matters with another rule as an exception. Compliant: the
federal Board decides. -/
def federal : Norm Appeal Body :=
  { source := znSource "čl. 16 st. 1"
    enacted := 20050816
    scope := fun a => a.cantonalBody = true ∧ (a.work = .supplementary ∨ a.work = .auxiliary) ∧ a.inTimeUnderBoth = true
    exceptions := [federalOther]
    deontic := .duty fun _ b => b = .federalBoard }

theorem applies_cantonal {a : Appeal} (hs : cantonal.scope a) (hm : a.matter = .general) : cantonal.applies a :=
  ⟨hs, by simp [cantonal, cantonalOther, hm]⟩

theorem applies_federal {a : Appeal} (hs : federal.scope a) (hm : a.matter = .general) : federal.applies a :=
  ⟨hs, by simp [federal, federalOther, hm]⟩

/-- Every appeal in time of an employee in a general matter collides. -/
theorem collide (a : Appeal) (hs : cantonal.scope a) (hm : a.matter = .general) : Collide cantonal federal a :=
  ⟨applies_cantonal hs hm, applies_federal ⟨hs.1, Or.inl hs.2.1, hs.2.2⟩ hm,
    fun _ ⟨hc, hf⟩ => Body.noConfusion (Eq.trans (Eq.symm hc) hf)⟩

/-- Witness: an employee of a cantonal ministry appeals within eight days against a decision refusing leave. -/
def witness : Appeal := { cantonalBody := true, work := .supplementary, matter := .general, inTimeUnderBoth := true }

/-- In the witness the cantonal law gives the appeal to the Council, ZN to the federal Board; one body decides it. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: in the matters with a rule of their own (here the end of employment) these two articles do not meet. -/
theorem no_collision_end_of_employment (a : Appeal) (h : a.matter = .endOfEmployment) : ¬ Collide cantonal federal a :=
  not_collide_of_defeated_left ⟨cantonalOther, List.Mem.head _, by simp [cantonalOther, h]⟩

end BihLaw.Findings.Bih1363
