import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1347: who may apply to the internal advertisement for a post of an employee (namještenik) in Zapadnohercegovački kanton: ŽZH čl. 21 st. 2 vs FBiH Zakon o namještenicima čl. 21 st. 2

Formalized in MH-1016. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH
Zakon o namještenicima u organima državne službe.

ŽZH:
* čl. 21 st. 2: 'Pravo prijavljivanja na ovaj natječaj imaju namještenici iz tijela državne službe svih razina vlasti u Županiji.' St. 1:
  a vacant post is filled by an internal competition; st. 5: it is carried out as čl. 23 to 26 prescribe, so a commission lists the
  candidates who qualify (čl. 24a st. 2) and the head admits from that list (čl. 25 st. 1).
* čl. 23 st. 1: a post the internal competition does not fill 'se popunjava putem javnog natječaja'. Čl. 57 tač. f: fines the head who
  fills it by admission 'bez objavljivanja javnog natječaja (članak 23.)'.

ZN:
* čl. 21 st. 2: 'Pravo prijavljivanja na ovaj oglas imaju namještenici iz organa državne službe svih nivoa vlasti u Federaciji.'
* čl. 22 st. 2, 3: the commission 'razmatra sve prijave' and lists the candidates who meet all conditions; the head admits from that list.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall. ŽZH čl. 62 ends the application of ZN in the canton; that is the clash of BIH-1341, not a clause
by which ZN gives way.

Modelling choices.
* The situation is one application to the internal advertisement; the conduct is whether the applicant is put among the candidates from whom
  the head may admit.
* Why ŽZH čl. 21 st. 2 excludes others and does not only name who has a right: it defines the circle that makes the competition internal.
  Anyone outside it is to be admitted by the public competition of čl. 23, and admission without one is fined (čl. 57 tač. f). Read
  as leaving the head free to list others, the pair would fall.
* 'U Županiji' takes in the local bodies in the canton. Whether it takes in a federal body's office in the canton is left out: `Origin`
  names only federal bodies outside the canton.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1347

open BihLaw

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- Where the applicant works as an employee. -/
inductive Origin where
  /-- a body of the canton, or of a municipality or city in it -/
  | inCanton
  /-- a body of another canton, or of a municipality or city there -/
  | otherCanton
  /-- a federal body outside the canton -/
  | federalBody
  /-- a body outside the Federation's levels of government, or no body at all -/
  | outside
  deriving DecidableEq, Repr

/-- An application to an internal advertisement. -/
structure Application where
  /-- The post is in an administration body of the canton, its cities or municipalities (ŽZH čl. 1, ZN čl. 1). -/
  bodyInCanton : Bool
  /-- 'upražnjeno radno mjesto' of a 'namještenik', advertised internally (ŽZH čl. 21 st. 1, ZN čl. 21 st. 1) -/
  vacantAdvertised : Bool
  /-- filed while the advertisement is open -/
  inTime : Bool
  /-- meets the conditions of the post the advertisement states (ŽZH čl. 21 st. 4 b), ZN čl. 21 st. 4 tač. 2) -/
  meetsPostConditions : Bool
  origin : Origin
  deriving DecidableEq, Repr

/-- Whether the applicant is put on the list from which the head may admit. -/
structure Listing where
  eligible : Bool
  deriving DecidableEq, Repr

/-- ŽZH čl. 21 st. 2 with čl. 21 st. 5, 23 st. 1 and 24a st. 2 (quoted above).

Conditions encoded: a body in the canton; a vacant post of an employee, advertised internally; an application in time that meets the
conditions of the post. Compliant: the applicant is listed exactly when employed in a body in the canton. -/
def cantonal : Norm Application Listing :=
  { source := zzhSource "čl. 21 st. 2"
    enacted := 20081118
    scope := fun a => a.bodyInCanton = true ∧ a.vacantAdvertised = true ∧ a.inTime = true ∧ a.meetsPostConditions = true
    deontic := .duty fun a l => l.eligible = true ↔ a.origin = .inCanton }

/-- ZN čl. 21 st. 2 with čl. 1 and 22 st. 2 (quoted above).

Conditions encoded: a body in the canton; a vacant post of an employee, advertised internally; an application in time that meets the
conditions of the post. Compliant: the applicant is listed exactly when employed in a body of any level in the Federation. -/
def federal : Norm Application Listing :=
  { source := znSource "čl. 21 st. 2"
    enacted := 20050816
    scope := fun a => a.bodyInCanton = true ∧ a.vacantAdvertised = true ∧ a.inTime = true ∧ a.meetsPostConditions = true
    deontic := .duty fun a l => l.eligible = true ↔ a.origin ≠ .outside }

/-- Every such application from another canton or from a federal body collides. -/
theorem collide (a : Application) (h : cantonal.scope a) (ho : a.origin = .otherCanton ∨ a.origin = .federalBody) :
    Collide cantonal federal a := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro l ⟨hc, hf⟩
  have hc' : l.eligible = true ↔ a.origin = .inCanton := hc
  have hf' : l.eligible = true ↔ a.origin ≠ .outside := hf
  cases ho with
  | inl ho => simp [ho] at hc' hf'; simp [hf'] at hc'
  | inr ho => simp [ho] at hc' hf'; simp [hf'] at hc'

/-- Witness: an employee of a ministry of another canton applies in time to the internal advertisement of a ministry of this canton and
meets the conditions of the post. -/
def witness : Application :=
  { bodyInCanton := true, vacantAdvertised := true, inTime := true, meetsPostConditions := true, origin := .otherCanton }

/-- In the witness ZN puts the applicant on the list, the cantonal law keeps the applicant off it. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, rfl⟩ (Or.inl rfl),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an applicant from a body in the canton is listed under both. -/
theorem no_collision_in_canton (a : Application) (h : a.origin = .inCanton) : ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc ⟨true⟩ ⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => by simp [h], fun _ => rfl⟩⟩

/-- Control: an applicant from outside the Federation's bodies is listed under neither. -/
theorem no_collision_outside (a : Application) (h : a.origin = .outside) : ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc ⟨false⟩ ⟨by simp [h], by simp [h]⟩

end BihLaw.Findings.Bih1347
