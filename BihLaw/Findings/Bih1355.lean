import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1355: appeal of an employee (namještenik) in Kanton 10 against a decision on rights and duties from employment: eight days (K10 čl. 28 st. 4) vs 15 (FBiH Zakon o namještenicima čl. 16 st. 1)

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

FBiH Zakon o upravnom postupku: the first-instance body examines whether an appeal is in time and rejects one that is not (čl. 231 st. 1,
2). K10 čl. 28 st. 3 and ZN čl. 15 st. 3 apply that law to making and serving the decisions on staff, and neither act has other rules on
receiving an appeal. So the head who gave the decision is the first to apply either period; the appellate body follows (st. 4).

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional, and K10 čl. 115 (2014) finishes
the pending cases of employees under ZN, so ZN was applied there after that judgment. Its reasoning (the employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it to
ZN, this pair would fall.

Modelling choices.
* The situation is one appeal by an employee, with the matter of the decision and the day of the appeal; the conduct is whether the
  appeal is taken as filed in time. That the laws also name different bodies is BIH-1363 and is not needed here.
* 'Ako … ovim Zakonom nije određen drugi rok' and 'ako ovim Zakonom nije drugačije određeno' point to other provisions of the same act,
  so they are exceptions, not a clause giving way to the other law.
* A K10 'namještenik' does supplementary work ('dopunski poslovi temeljne djelatnosti') that needs the professional exam (čl. 1 st. 4,
  79, 81); ZN covers supplementary and auxiliary work (čl. 6). `Work` keeps the two apart; the pair meets on the first.
* The claim is limited to the canton's own bodies (K10 čl. 1 st. 1). For local self-government and the other services K10 čl. 1 st. 2
  and čl. 112 apply the law only 'ako posebnim zakonom nije drukčije propisano', so there it may give way to ZN.
* K10 čl. 118 ends the application in the canton of 'drugi propisi koji su u suprotnosti s odredbama ovog Zakona'. It names no federal
  law, and a cantonal law cannot repeal one; it is not a clause by which ZN gives way.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1355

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
  /-- Days from the receipt of the decision to the appeal. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Whether the appeal is taken as filed in time or rejected as late. -/
structure Handling where
  inTime : Bool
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

Conditions encoded: a body of the canton; an employee; the matters with another rule as an exception. Compliant: the appeal is in time
exactly when filed within eight days of receipt. -/
def cantonal : Norm Appeal Handling :=
  { source := k10Source "čl. 28 st. 4"
    enacted := 20140121
    scope := fun a => a.cantonalBody = true ∧ a.work = .supplementary
    exceptions := [cantonalOther]
    deontic := .duty fun a h => h.inTime = true ↔ a.day ≤ 8 }

/-- ZN čl. 16 st. 1 with čl. 1, 6 and 15 st. 2 (quoted above).

Conditions encoded: a body of the canton; an employee; the matters with another rule as an exception. Compliant: the appeal is in time
exactly when filed within 15 days of receipt. -/
def federal : Norm Appeal Handling :=
  { source := znSource "čl. 16 st. 1"
    enacted := 20050816
    scope := fun a => a.cantonalBody = true ∧ (a.work = .supplementary ∨ a.work = .auxiliary)
    exceptions := [federalOther]
    deontic := .duty fun a h => h.inTime = true ↔ a.day ≤ 15 }

theorem applies_cantonal {a : Appeal} (hs : cantonal.scope a) (hm : a.matter = .general) : cantonal.applies a :=
  ⟨hs, by simp [cantonal, cantonalOther, hm]⟩

theorem applies_federal {a : Appeal} (hs : federal.scope a) (hm : a.matter = .general) : federal.applies a :=
  ⟨hs, by simp [federal, federalOther, hm]⟩

/-- Every appeal of an employee in a general matter from day 9 to day 15 collides. -/
theorem collide (a : Appeal) (hs : cantonal.scope a) (hm : a.matter = .general) (hlo : 8 < a.day) (hhi : a.day ≤ 15) :
    Collide cantonal federal a :=
  ⟨applies_cantonal hs hm, applies_federal ⟨hs.1, Or.inl hs.2⟩ hm,
    fun _ ⟨hc, hf⟩ => absurd (hc.1 (hf.2 hhi)) (Nat.not_le_of_lt hlo)⟩

/-- Witness: an employee of a cantonal ministry appeals on day 10 against a decision refusing leave. -/
def witness : Appeal := { cantonalBody := true, work := .supplementary, matter := .general, day := 10 }

/-- In the witness the appeal is late under the cantonal law and in time under ZN; it cannot be both rejected and heard. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl⟩ rfl (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an appeal within eight days is in time under both. -/
theorem no_collision_within_eight (a : Appeal) (h : a.day ≤ 8) : ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc ⟨true⟩ ⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => Nat.le_trans h (by decide), fun _ => rfl⟩⟩

/-- Control: in the matters with a rule of their own (here the end of employment) these two articles do not meet. -/
theorem no_collision_end_of_employment (a : Appeal) (h : a.matter = .endOfEmployment) : ¬ Collide cantonal federal a :=
  not_collide_of_defeated_left ⟨cantonalOther, List.Mem.head _, by simp [cantonalOther, h]⟩

end BihLaw.Findings.Bih1355
