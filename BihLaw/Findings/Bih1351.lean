import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1351: employing an employee (namještenik) for a fixed term in Zapadnohercegovački kanton without a public advertisement: ŽZH čl. 30 st. 3 vs FBiH Zakon o namještenicima čl. 30 st. 7

Formalized in MH-1016. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH
Zakon o namještenicima u organima državne službe.

ŽZH:
* čl. 30 st. 3: 'Izuzetno, prijem namještenika na određeno vrijeme do tri mjeseca, može se izvršiti bez javnog natječaja, zbog potrebe
  žurnog i neodložnog vršenja određenih poslova, uz obvezu istovremenog pokretanja postupka javnog natječaja sukladno sa stavkom (2)
  ovog članka.'
* čl. 30 st. 1: replacing an employee absent for longer; st. 2: the admission follows čl. 23 to 26 (the public competition).

ZN:
* čl. 30 st. 7: 'Postupak prijema namještenika u radni odnos na određeno vrijeme provodi se prema odredbama čl. od 23. do 26. ovog
  Zakona.' Čl. 23 st. 1, 2: the public advertisement; čl. 25 st. 1: the head admits from the list of those who meet it.
* čl. 30 st. 1: extraordinary, temporary or occasional work, 'najduže dvije godine'; st. 6: replacing an absent employee.
* čl. 74 st. 1 tač. 8: fines the head who employs for a fixed term contrary to čl. 30.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall. ŽZH čl. 62 ends the application of ZN in the canton; that is the clash of BIH-1341, not a clause
by which ZN gives way.

Modelling choices.
* The situation is one admission for a fixed term; the conduct is whether the admission is made from the candidates of a public
  advertisement and whether one is started with it.
* 'Potreba žurnog i neodložnog vršenja određenih poslova' is an open term: the head judges it, under inspection. The theorem takes it as a
  hypothesis.
* The competition ŽZH čl. 30 st. 3 has started at the same time comes with the admission and not before it, so it does not meet ZN
  čl. 25 st. 1, by which the head admits from the list of those who meet the advertisement.
* St. 3 can be read as a ground of its own or as an exception for the replacements of st. 1. The witness is a replacement, so the conflict
  holds on both.
* ZN has no exception for urgency. Čl. 29 (the next candidate of an earlier advertisement) and čl. 38 (a trainee) are admissions of
  another kind, outside the situation: here a person is newly admitted for a fixed term.
* ZN čl. 23 st. 1 begins 'ako se … ne može popuniti putem internog oglasa'. Čl. 30 st. 7 sends to čl. 23 to 26 and not to čl. 21 and 22,
  so the procedure is the public advertisement. On the stricter reading the witness is a case where the internal one failed too
  (`internalFailed`, a condition of the federal norm, as in BIH-1348).
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1351

open BihLaw

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The admission of a person as an employee for a fixed term. -/
structure Admission where
  /-- An administration body of the canton, its cities or municipalities (ŽZH čl. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- The work is that of a 'namještenik' (ŽZH čl. 3, 6; ZN čl. 3, 6). -/
  employeePost : Bool
  /-- to replace an absent employee (ŽZH čl. 30 st. 1, ZN čl. 30 st. 6) -/
  replacement : Bool
  /-- extraordinary, temporary or occasional work, or a temporary rise in work (ZN čl. 30 st. 1) -/
  temporaryWork : Bool
  /-- length of the employment in months -/
  months : Nat
  /-- 'ne može popuniti putem internog oglasa' (ZN čl. 23 st. 1) -/
  internalFailed : Bool
  deriving DecidableEq, Repr

structure Procedure where
  /-- The person is admitted from the candidates of a public advertisement. -/
  afterPublicAdvertisement : Bool
  /-- A public advertisement is started at the time of the admission. -/
  advertisingStarted : Bool
  deriving DecidableEq, Repr

/-- ŽZH čl. 30 st. 3: the urgent work. -/
def urgentWork : OpenTerm Admission :=
  { term := "zbog potrebe žurnog i neodložnog vršenja određenih poslova"
    source := zzhSource "čl. 30 st. 3"
    decidedBy := "the head of the body, under administrative inspection and court review"
    why := "the law gives no criteria for which work is urgent and cannot wait" }

/-- ŽZH čl. 30 st. 3 (quoted above).

Conditions encoded: a body in the canton; an employee; at most three months; urgent work (open term). Allows: the admission without a
public advertisement, one being started at the same time. -/
def cantonal : Norm Admission Procedure :=
  { source := zzhSource "čl. 30 st. 3"
    enacted := 20081118
    scope := fun a => a.inCanton = true ∧ a.employeePost = true ∧ a.months ≤ 3 ∧ urgentWork.Holds a
    deontic := .permission fun _ p => p.afterPublicAdvertisement = false ∧ p.advertisingStarted = true }

/-- ZN čl. 30 st. 7 with st. 1 and 6, čl. 1, 23 st. 1 and 25 st. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; a fixed term, to replace someone or for temporary work of at most
two years; the internal advertisement failed. Compliant: admission from the candidates of a public advertisement. -/
def federal : Norm Admission Procedure :=
  { source := znSource "čl. 30 st. 7"
    enacted := 20050816
    scope := fun a => a.inCanton = true ∧ a.employeePost = true ∧
      (a.replacement = true ∨ (a.temporaryWork = true ∧ a.months ≤ 24)) ∧ a.internalFailed = true
    deontic := .duty fun _ p => p.afterPublicAdvertisement = true }

/-- Every admission the cantonal permission covers collides, when it is one of the fixed-term admissions ZN knows. -/
theorem collide (a : Admission) (h : cantonal.scope a) (hg : a.replacement = true ∨ a.temporaryWork = true)
    (hi : a.internalFailed = true) : Collide cantonal federal a :=
  ⟨Norm.applies_of_no_exceptions rfl h,
    Norm.applies_of_no_exceptions rfl
      ⟨h.1, h.2.1, hg.elim Or.inl (fun ht => Or.inr ⟨ht, Nat.le_trans h.2.2.1 (by decide)⟩), hi⟩,
    ⟨false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩

/-- Witness: an employee of a cantonal ministry is on long sick leave, nobody answered an internal advertisement, the work cannot wait,
and the head admits a person from outside for three months. -/
def witness : Admission :=
  { inCanton := true, employeePost := true, replacement := true, temporaryWork := false, months := 3, internalFailed := true }

/-- If the work in the witness is urgent within čl. 30 st. 3, the cantonal law lets the head admit the person while the competition is
only being started; ZN asks for an admission from the candidates of a public advertisement. -/
theorem conflict (h : Determined [urgentWork] witness) : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, by decide, h _ (by simp)⟩ (Or.inl rfl) rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: beyond three months the cantonal law allows nothing without a competition. -/
theorem no_collision_beyond_three_months (a : Admission) (h : 3 < a.months) : ¬ Collide cantonal federal a :=
  fun hc => absurd hc.1.1.2.2.1 (Nat.not_le_of_lt h)

/-- Control: nor does it when the work is not urgent. -/
theorem no_collision_not_urgent (a : Admission) (h : ¬ urgentWork.Holds a) : ¬ Collide cantonal federal a :=
  fun hc => h hc.1.1.2.2.2

end BihLaw.Findings.Bih1351
