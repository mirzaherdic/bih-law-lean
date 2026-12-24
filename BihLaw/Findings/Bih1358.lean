import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1358: admitting an employee (namještenik) for a fixed term in Unsko-sanski kanton while another candidate's appeal is pending: USK čl. 42 st. 7, 79 vs FBiH Zakon o namještenicima čl. 26 st. 2, 30 st. 7

Formalized in MH-1010. "USK" is the Zakon o državnoj službi u Unsko-sanskom kantonu, "ZN" the FBiH Zakon o namještenicima u organima
državne službe.

USK:
* čl. 42 st. 7: 'Žalba protiv rješenja o prijemu u državnu službu na određeno vrijeme ne odgađa izvršenje rješenja.' St. 1: temporary or
  urgent work, 'najduže do godinu dana'; st. 2: replacing an absent civil servant.
* čl. 79: 'Odredba člana 42. ovog Zakona o prijemu državnog službenika u radni odnos na određeno vrijeme shodno se primjenjuje i na
  namještenike.'
* For posts of employees filled by the general public advertisement the appeal, within eight days, delays the decision (čl. 74 st. 4), and
  the employee starts once it is final (čl. 77 st. 3).

ZN:
* čl. 26 st. 1: a candidate not admitted may appeal within eight days; st. 2: 'Žalba iz stava 1. ovog člana zadržava izvršenje rješenja o
  prijemu u radni odnos.' Čl. 25 st. 3: the employee starts work once the decision is final.
* čl. 30 st. 7: 'Postupak prijema namještenika u radni odnos na određeno vrijeme provodi se prema odredbama čl. od 23. do 26. ovog
  Zakona.' St. 1: temporary work, 'najduže dvije godine'; st. 6: replacing an absent employee.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall.

Modelling choices.
* The situation is one decision admitting an employee, under appeal by another candidate; the conduct is whether the admitted person
  starts work before the appeal is decided.
* 'Ne odgađa izvršenje' lets the head carry the decision out; it is modelled as a permission. Read as a duty to do so it collides too
  (`collide_as_duty`).
* USK čl. 79 names čl. 42 without exception, so st. 7 is the canton's rule for fixed-term employees and čl. 74 st. 4 and 77 st. 3 stay for
  the others. Were 'shodno' read to put čl. 74 st. 4 in the place of st. 7, there would be no collision; the text gives no sign of it.
* Čl. 42 sets no period for the appeal; the eight days of USK čl. 74 st. 4 (and 28 st. 4) and ZN čl. 26 st. 1 agree.
* The claim is limited to the canton's own administration bodies (USK čl. 1). For cities, municipalities and other services USK čl. 93
  applies the law only 'ako posebnim zakonom nije drugačije propisano', so there it may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1358

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- A decision admitting an employee, appealed by a candidate not admitted. -/
structure Admission where
  /-- An administration body of the canton itself (USK čl. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- The post is one of a 'namještenik'. -/
  employeePost : Bool
  /-- 'na određeno vrijeme' -/
  fixedTerm : Bool
  /-- To replace an absent employee (USK čl. 42 st. 2, ZN čl. 30 st. 6). -/
  replacement : Bool
  /-- Otherwise: temporary work (USK čl. 42 st. 1, ZN čl. 30 st. 1), for so many months. -/
  months : Nat
  /-- Days from the receipt of the notice to the appeal. -/
  appealDay : Nat
  /-- The appeal is not decided yet. -/
  pending : Bool
  deriving DecidableEq, Repr

/-- Whether the admitted person starts work while the appeal is pending. -/
structure Execution where
  carriedOut : Bool
  deriving DecidableEq, Repr

/-- USK čl. 42 st. 7 through čl. 79 (quoted above).

Conditions encoded: a body of the canton; an employee's post; a fixed term, to replace someone or for at most a year; an appeal within
eight days, pending. Allows: carrying the decision out. -/
def cantonal : Norm Admission Execution :=
  { source := uskSource "čl. 42 st. 7"
    enacted := 20170816
    scope := fun a => a.cantonalBody = true ∧ a.employeePost = true ∧ (a.fixedTerm = true ∧ (a.replacement = true ∨ a.months ≤ 12)) ∧
      a.appealDay ≤ 8 ∧ a.pending = true
    deontic := .permission fun _ x => x.carriedOut = true }

/-- ZN čl. 26 st. 2 with čl. 1, 26 st. 1 and 30 st. 7 (quoted above).

Conditions encoded: a body of the canton; an employee's post; permanent, or for a fixed term to replace someone or for at
most two years; an appeal within eight days, pending. Compliant: the decision is not carried out. -/
def federal : Norm Admission Execution :=
  { source := znSource "čl. 26 st. 2"
    enacted := 20050816
    scope := fun a => a.cantonalBody = true ∧ a.employeePost = true ∧
      (a.fixedTerm = false ∨ a.replacement = true ∨ a.months ≤ 24) ∧ a.appealDay ≤ 8 ∧ a.pending = true
    deontic := .duty fun _ x => x.carriedOut = false }

/-- The federal rule governs every admission the cantonal one does. -/
theorem scope_federal {a : Admission} (h : cantonal.scope a) : federal.scope a :=
  ⟨h.1, h.2.1, Or.inr (h.2.2.1.2.elim Or.inl fun hm => Or.inr (Nat.le_trans hm (by decide))), h.2.2.2⟩

/-- Every fixed-term admission of the cantonal rule under appeal collides. -/
theorem collide (a : Admission) (h : cantonal.scope a) : Collide cantonal federal a :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl (scope_federal h), ⟨true⟩, rfl,
    fun h => Bool.noConfusion h⟩

/-- Witness: a cantonal body admits an employee for a year; another candidate appeals on day 3; the appeal is pending. -/
def witness : Admission :=
  { cantonalBody := true, employeePost := true, fixedTerm := true, replacement := false, months := 12, appealDay := 3, pending := true }

/-- In the witness the cantonal law lets the chosen person start on day 5; ZN holds the decision back until the Board decides. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, ⟨rfl, Or.inr (by decide)⟩, by decide, rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading of 'ne odgađa izvršenje': the head must carry the decision out. -/
def cantonalDuty : Norm Admission Execution :=
  { cantonal with deontic := .duty fun _ x => x.carriedOut = true }

/-- On that reading the two collide in the same cases. -/
theorem collide_as_duty (a : Admission) (h : cantonal.scope a) : Collide cantonalDuty federal a :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl (scope_federal h),
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2)⟩

/-- Control: for a permanent post the cantonal rule of čl. 42 st. 7 does not apply (there čl. 74 st. 4 delays too). -/
theorem no_collision_permanent (a : Admission) (h : a.fixedTerm = false) : ¬ Collide cantonal federal a :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.1.1)

end BihLaw.Findings.Bih1358
