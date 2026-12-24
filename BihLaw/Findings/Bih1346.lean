import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1346: who may apply to the internal advertisement for a post of an employee (namještenik) in Kanton 10: K10 čl. 85 st. 3 vs FBiH Zakon o namještenicima čl. 21 st. 2

Formalized in MH-1014. "K10" is the Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji,
"ZN" the FBiH Zakon o namještenicima u organima državne službe.

K10:
* čl. 85 st. 3: 'Pravo prijavljivanja na ovaj oglas imaju namještenici iz tijela državne službe u Županiji.' St. 1: a vacant post is first
  filled by an internal advertisement; čl. 86 st. 2, 4: a commission lists the candidates who qualify and the head admits from that list.
* čl. 3 st. 2: 'Upošljavanje … bez javnog natječaja odnosno javnog oglasa moguće je samo u slučajevima i prema uvjetima izričito
  propisanim ovim Zakonom.' Čl. 113 st. 1 a), e) fines the head who acts contrary to čl. 3 or fills a post contrary to čl. 82–85.

ZN:
* čl. 21 st. 2: 'Pravo prijavljivanja na ovaj oglas imaju namještenici iz organa državne službe svih nivoa vlasti u Federaciji.'
* čl. 22 st. 2, 3: the commission 'razmatra sve prijave' and lists the candidates who meet all conditions; the head admits from that list.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional, and K10 čl. 115 (2014) finishes
the pending cases of employees under ZN, so ZN was applied there after that judgment. Its reasoning (the employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it to
ZN, this pair would fall.

Modelling choices.
* The situation is one application to the internal advertisement; the conduct is whether the applicant is put among the candidates from whom
  the head may admit.
* Why čl. 85 st. 3 excludes others and does not only name who has a right: an admission by internal advertisement is an employment without
  a public one, which čl. 3 st. 2 allows only under the conditions the law expressly lays down, and st. 3 is one of them.
* 'U Županiji' takes in the local bodies in the canton. Whether it takes in a federal body's office in the canton is left out: `Origin`
  names only federal bodies outside the canton.
* A K10 'namještenik' does supplementary work ('dopunski poslovi temeljne djelatnosti') that needs the professional exam (čl. 1 st. 4,
  79, 81); ZN covers supplementary and auxiliary work (čl. 6). `Work` keeps the two apart; the pair meets on the first.
* The claim is limited to the canton's own bodies (K10 čl. 1 st. 1). For local self-government and the other services K10 čl. 1 st. 2
  and čl. 112 apply the law only 'ako posebnim zakonom nije drukčije propisano', so there it may give way to ZN.
* K10 čl. 118 ends the application in the canton of 'drugi propisi koji su u suprotnosti s odredbama ovog Zakona'. It names no federal
  law, and a cantonal law cannot repeal one; it is not a clause by which ZN gives way.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1346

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

/-- Where the applicant works as an employee. -/
inductive Origin where
  /-- a body of Kanton 10, or of a municipality or city in it -/
  | inKanton10
  /-- a body of another canton, or of a municipality or city there -/
  | otherCanton
  /-- a federal body outside Kanton 10 -/
  | federalBody
  /-- a body outside the Federation's levels of government, or no body at all -/
  | outside
  deriving DecidableEq, Repr

/-- An application to an internal advertisement. -/
structure Application where
  /-- The post is in an administration body of the canton itself (K10 čl. 1 st. 1, ZN čl. 1). -/
  cantonalBody : Bool
  work : Work
  /-- 'upražnjeno radno mjesto namještenika', advertised internally (K10 čl. 85 st. 1, ZN čl. 21 st. 1) -/
  vacantAdvertised : Bool
  /-- filed while the advertisement is open -/
  inTime : Bool
  /-- meets the conditions of the post the advertisement states (K10 čl. 85 st. 5 b), 86 st. 2; ZN čl. 21 st. 4 tač. 2, 22 st. 2) -/
  meetsPostConditions : Bool
  origin : Origin
  deriving DecidableEq, Repr

/-- Whether the applicant is put on the list from which the head may admit. -/
structure Listing where
  eligible : Bool
  deriving DecidableEq, Repr

/-- K10 čl. 85 st. 3 with čl. 3 st. 2 and 86 st. 2 (quoted above).

Conditions encoded: a body of the canton; a vacant post of an employee, advertised internally; an application in time that meets the
conditions of the post. Compliant: the applicant is listed exactly when employed in a body in the canton. -/
def cantonal : Norm Application Listing :=
  { source := k10Source "čl. 85 st. 3"
    enacted := 20140121
    scope := fun a => a.cantonalBody = true ∧ a.work = .supplementary ∧ a.vacantAdvertised = true ∧ a.inTime = true ∧
      a.meetsPostConditions = true
    deontic := .duty fun a l => l.eligible = true ↔ a.origin = .inKanton10 }

/-- ZN čl. 21 st. 2 with čl. 1, 6 and 22 st. 2 (quoted above).

Conditions encoded: a body of the canton; a vacant post of an employee, advertised internally; an application in time that meets the
conditions of the post. Compliant: the applicant is listed exactly when employed in a body of any level in the Federation. -/
def federal : Norm Application Listing :=
  { source := znSource "čl. 21 st. 2"
    enacted := 20050816
    scope := fun a => a.cantonalBody = true ∧ (a.work = .supplementary ∨ a.work = .auxiliary) ∧ a.vacantAdvertised = true ∧
      a.inTime = true ∧ a.meetsPostConditions = true
    deontic := .duty fun a l => l.eligible = true ↔ a.origin ≠ .outside }

/-- Every application the cantonal law governs from another canton or from a federal body collides. -/
theorem collide (a : Application) (h : cantonal.scope a) (ho : a.origin = .otherCanton ∨ a.origin = .federalBody) :
    Collide cantonal federal a := by
  refine ⟨Norm.applies_of_no_exceptions rfl h,
    Norm.applies_of_no_exceptions rfl ⟨h.1, Or.inl h.2.1, h.2.2.1, h.2.2.2.1, h.2.2.2.2⟩, ?_⟩
  intro l ⟨hc, hf⟩
  have hc' : l.eligible = true ↔ a.origin = .inKanton10 := hc
  have hf' : l.eligible = true ↔ a.origin ≠ .outside := hf
  cases ho with
  | inl ho => simp [ho] at hc' hf'; simp [hf'] at hc'
  | inr ho => simp [ho] at hc' hf'; simp [hf'] at hc'

/-- Witness: an employee of a ministry of another canton applies in time to the internal advertisement of a Kanton 10 ministry and
meets the conditions of the post. -/
def witness : Application :=
  { cantonalBody := true, work := .supplementary, vacantAdvertised := true, inTime := true, meetsPostConditions := true,
    origin := .otherCanton }

/-- In the witness ZN puts the applicant on the list, the cantonal law keeps the applicant off it. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, rfl, rfl⟩ (Or.inl rfl),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an applicant from a body in the canton is listed under both. -/
theorem no_collision_in_canton (a : Application) (h : a.origin = .inKanton10) : ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc ⟨true⟩ ⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => by simp [h], fun _ => rfl⟩⟩

/-- Control: an applicant from outside the Federation's bodies is listed under neither. -/
theorem no_collision_outside (a : Application) (h : a.origin = .outside) : ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc ⟨false⟩ ⟨by simp [h], by simp [h]⟩

end BihLaw.Findings.Bih1346
