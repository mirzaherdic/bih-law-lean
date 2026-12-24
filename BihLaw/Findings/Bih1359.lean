import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1359: carrying out the end of employment of an employee (namještenik) in Tuzlanski kanton while an appeal is pending: TK čl. 57 st. 3, 85 st. 1 vs FBiH Zakon o namještenicima čl. 71 st. 4

Formalized in MH-1008.

TK Zakon o državnoj službi:
* čl. 57 st. 2: an appeal within 15 days of receiving the decision on dismissal; st. 3: 'Жалба не одлаже извршење рјешења.'
* čl. 85 st. 1: the provisions on civil servants that concern 'престанак радног односа' (among others) 'на одговарајући начин се
  примјењују и на намјештенике …, ако овим законом за намјештенике није другачије прописано'. Chapter IX has no other rule on the effect
  of this appeal (čl. 79 st. 2 is on admission).
* čl. 56 st. 1 tač. х: 'двије узастопно негативне годишње оцјене рада'.

FBiH Zakon o namještenicima (ZN):
* čl. 71 st. 3: an appeal within 15 days; st. 4: 'Izjavljena žalba odlaže izvršenje rješenja, osim u slučajevima iz člana 70. stav (1)
  tačke 4), 9) i 10).'
* čl. 70 st. 1: tač. 4 age and service, tač. 8 two consecutive negative ratings ('na dan konačnog rješenja'), tač. 9 a prison sentence,
  tač. 10 a disciplinary dismissal.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* The situation is one decision ending an employee's employment under appeal; the conduct is whether the head carries it out before the
  appeal is decided.
* 'Не одлаже извршење' lets the head carry the decision out; it is modelled as a permission. Read as a duty to do so it collides too.
* 'На одговарајући начин' adapts the rules to employees; nothing in an employee's post changes the effect of an appeal.
* The three cases of čl. 71 st. 4 are an exception, kept apart from the scope.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1359

open BihLaw

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The ground on which employment ends (ZN čl. 70 st. 1). -/
inductive Ground where
  /-- tač. 4 (TK čl. 56 st. 1 tač. б) -/
  | ageAndService
  /-- tač. 5 (tač. ц) -/
  | lossOfCitizenship
  /-- tač. 8 (tač. х) -/
  | twoNegativeRatings
  /-- tač. 9 (tač. к) -/
  | prison
  /-- tač. 10 (tač. и) -/
  | disciplinary
  /-- tač. 12 (tač. ј) -/
  | falseDocuments
  deriving DecidableEq, Repr

/-- A decision of the head ending an employment. -/
structure Ending where
  /-- A body of the canton, its cities or municipalities. -/
  inCanton : Bool
  /-- 'namještenik' -/
  employee : Bool
  ground : Ground
  /-- Days from the receipt of the decision to the appeal. -/
  appealDay : Nat
  /-- The appeal is not decided yet. -/
  pending : Bool
  deriving DecidableEq, Repr

/-- Whether the head carries the decision out while the appeal is pending. -/
structure Execution where
  carriedOut : Bool
  deriving DecidableEq, Repr

/-- TK čl. 57 st. 3 through čl. 85 st. 1 (quoted above).

Conditions encoded: a body in the canton; an employee; a decision ending the employment; an appeal within 15 days (st. 2), pending.
Allows: carrying the decision out. -/
def cantonal : Norm Ending Execution :=
  { source := tkSource "čl. 57 st. 3"
    enacted := 20210511
    scope := fun e => e.inCanton = true ∧ e.employee = true ∧ e.appealDay ≤ 15 ∧ e.pending = true
    deontic := .permission fun _ x => x.carriedOut = true }

/-- ZN čl. 71 st. 4: 'osim u slučajevima iz člana 70. stav (1) tačke 4), 9) i 10)'. -/
def excepted : Exception Ending :=
  { source := znSource "čl. 71 st. 4"
    holds := fun e => e.ground = .ageAndService ∨ e.ground = .prison ∨ e.ground = .disciplinary }

/-- ZN čl. 71 st. 4 with čl. 1 and 71 st. 3 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; an appeal within 15 days, pending; the three excepted grounds.
Compliant: the decision is not carried out. -/
def federal : Norm Ending Execution :=
  { source := znSource "čl. 71 st. 4"
    enacted := 20050816
    scope := fun e => e.inCanton = true ∧ e.employee = true ∧ e.appealDay ≤ 15 ∧ e.pending = true
    exceptions := [excepted]
    deontic := .duty fun _ x => x.carriedOut = false }

/-- Every timely pending appeal collides, whatever the ground, outside the three excepted ones. -/
theorem collide (e : Ending) (h : cantonal.scope e) (hx : ¬ excepted.holds e) : Collide cantonal federal e := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, ⟨h, ?_⟩, ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩
  intro x hm
  cases hm with
  | head => exact hx
  | tail _ hm => cases hm

/-- Witness: employment ended for two consecutive negative ratings; the employee appeals on day 10; the appeal is pending. -/
def witness : Ending :=
  { inCanton := true, employee := true, ground := .twoNegativeRatings, appealDay := 10, pending := true }

/-- In the witness the cantonal law lets the head carry the decision out; ZN keeps the employee in employment, since negative ratings
are not among its three exceptions. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, by decide, rfl⟩ (by simp [excepted, witness]),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for age, prison or a disciplinary dismissal the appeal delays under neither law. -/
theorem no_collision_excepted (e : Ending) (h : excepted.holds e) : ¬ Collide cantonal federal e :=
  not_collide_of_defeated_right ⟨excepted, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1359
