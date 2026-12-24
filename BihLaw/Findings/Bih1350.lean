import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1350: employing an employee (namještenik) for a fixed term in Kanton 10 without a public advertisement: K10 čl. 93 st. 3 vs FBiH Zakon o namještenicima čl. 30 st. 7

Formalized in MH-1014. "K10" is the Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji,
"ZN" the FBiH Zakon o namještenicima u organima državne službe.

K10:
* čl. 93 st. 3: 'Iznimno, prijem namještenika u radni odnos na određeno vrijeme do tri mjeseca može se izvršiti bez javnog oglasa u
  slučaju kada se zbog žurnog i neodložnog vršenja određenih poslova nije mogao pravodobno provesti javni oglas i taj radni odnos se ne
  može produžiti bez provođenja javnog natječaja.' St. 4: such employment 'ni na koji način se ne može ponoviti'.
* čl. 93 st. 1, 2: replacing an absent employee, by the ordinary procedures. Čl. 3 st. 2: employment without a public advertisement only
  where the law expressly provides.

ZN:
* čl. 30 st. 7: 'Postupak prijema namještenika u radni odnos na određeno vrijeme provodi se prema odredbama čl. od 23. do 26. ovog
  Zakona.' Čl. 23 st. 1, 2: the public advertisement, in at least three daily newspapers.
* čl. 30 st. 1: extraordinary, temporary or occasional work, 'najduže dvije godine'; st. 6: replacing an absent employee.
* čl. 74 st. 1 tač. 8: fines the head who employs for a fixed term contrary to čl. 30.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional, and K10 čl. 115 (2014) finishes
the pending cases of employees under ZN, so ZN was applied there after that judgment. Its reasoning (the employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it to
ZN, this pair would fall.

Modelling choices.
* The situation is one admission for a fixed term; the conduct is whether a public advertisement comes before it.
* 'Žurno i neodložno vršenje određenih poslova', because of which the advertisement could not be carried out in time, is an open term:
  the head judges it, under inspection. The theorem takes it as a hypothesis.
* ZN has no exception for urgency. Čl. 38 st. 1 (a trainee who passed the exam) and čl. 29 (the next candidate of an earlier
  advertisement) are admissions of another kind, outside the situation: here a person is newly admitted for a fixed term.
* Čl. 23 st. 1 begins 'ako se … ne može popuniti putem internog oglasa'. Čl. 30 st. 7 sends the admission for a fixed term to čl. 23 to 26
  and not to čl. 21 and 22, so the procedure is the public advertisement.
* A K10 'namještenik' does supplementary work ('dopunski poslovi temeljne djelatnosti') that needs the professional exam (čl. 1 st. 4,
  79, 81); ZN covers supplementary and auxiliary work (čl. 6). `Work` keeps the two apart; the pair meets on the first.
* The claim is limited to the canton's own bodies (K10 čl. 1 st. 1). For local self-government and the other services K10 čl. 1 st. 2
  and čl. 112 apply the law only 'ako posebnim zakonom nije drukčije propisano', so there it may give way to ZN.
* K10 čl. 118 ends the application in the canton of 'drugi propisi koji su u suprotnosti s odredbama ovog Zakona'. It names no federal
  law, and a cantonal law cannot repeal one; it is not a clause by which ZN gives way.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1350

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

/-- The admission of a person as an employee for a fixed term. -/
structure Admission where
  /-- An administration body of the canton itself (K10 čl. 1 st. 1, ZN čl. 1). -/
  cantonalBody : Bool
  work : Work
  /-- to replace an absent employee (K10 čl. 93 st. 1, ZN čl. 30 st. 6) -/
  replacement : Bool
  /-- extraordinary, temporary or occasional work, or a temporary rise in work (ZN čl. 30 st. 1) -/
  temporaryWork : Bool
  /-- length of the employment in months -/
  months : Nat
  /-- repeats or extends an employment made without a public advertisement (K10 čl. 93 st. 3, 4) -/
  repeated : Bool
  deriving DecidableEq, Repr

/-- Whether a public advertisement is carried out before the admission. -/
structure Procedure where
  publicAdvertisement : Bool
  deriving DecidableEq, Repr

/-- K10 čl. 93 st. 3: the urgent work for which the advertisement could not be carried out in time. -/
def urgentWork : OpenTerm Admission :=
  { term := "zbog žurnog i neodložnog vršenja određenih poslova nije mogao pravodobno provesti javni oglas"
    source := k10Source "čl. 93 st. 3"
    decidedBy := "the head of the body, under administrative inspection and court review"
    why := "the law gives no criteria for which work is urgent and cannot wait" }

/-- K10 čl. 93 st. 3, 4 (quoted above).

Conditions encoded: a body of the canton; an employee; at most three months; urgent work (open term); no repetition or extension.
Allows: the admission with no public advertisement. -/
def cantonal : Norm Admission Procedure :=
  { source := k10Source "čl. 93 st. 3"
    enacted := 20140121
    scope := fun a => a.cantonalBody = true ∧ a.work = .supplementary ∧ a.months ≤ 3 ∧ a.repeated = false ∧ urgentWork.Holds a
    deontic := .permission fun _ p => p.publicAdvertisement = false }

/-- ZN čl. 30 st. 7 with st. 1 and 6, čl. 1, 6 and 23 (quoted above).

Conditions encoded: a body of the canton; an employee; a fixed term, to replace someone or for temporary work of at most two years.
Compliant: a public advertisement is carried out. -/
def federal : Norm Admission Procedure :=
  { source := znSource "čl. 30 st. 7"
    enacted := 20050816
    scope := fun a => a.cantonalBody = true ∧ (a.work = .supplementary ∨ a.work = .auxiliary) ∧
      (a.replacement = true ∨ (a.temporaryWork = true ∧ a.months ≤ 24))
    deontic := .duty fun _ p => p.publicAdvertisement = true }

/-- Every admission the cantonal permission covers collides, when it is one of the fixed-term admissions ZN knows. -/
theorem collide (a : Admission) (h : cantonal.scope a) (hg : a.replacement = true ∨ a.temporaryWork = true) :
    Collide cantonal federal a :=
  ⟨Norm.applies_of_no_exceptions rfl h,
    Norm.applies_of_no_exceptions rfl
      ⟨h.1, Or.inl h.2.1, hg.elim Or.inl (fun ht => Or.inr ⟨ht, Nat.le_trans h.2.2.1 (by decide)⟩)⟩,
    ⟨false⟩, rfl, fun h => Bool.noConfusion h⟩

/-- Witness: an employee of a cantonal ministry falls ill, the work cannot wait, and the head admits a person for two months. -/
def witness : Admission :=
  { cantonalBody := true, work := .supplementary, replacement := true, temporaryWork := false, months := 2, repeated := false }

/-- If the work in the witness is urgent within čl. 93 st. 3, the cantonal law lets the head admit the person with nothing published;
ZN asks for the public advertisement. -/
theorem conflict (h : Determined [urgentWork] witness) : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, by decide, rfl, h _ (by simp)⟩ (Or.inl rfl),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: beyond three months the cantonal law allows nothing without an advertisement. -/
theorem no_collision_beyond_three_months (a : Admission) (h : 3 < a.months) : ¬ Collide cantonal federal a :=
  fun hc => absurd hc.1.1.2.2.1 (Nat.not_le_of_lt h)

/-- Control: nor does it when the work is not urgent. -/
theorem no_collision_not_urgent (a : Admission) (h : ¬ urgentWork.Holds a) : ¬ Collide cantonal federal a :=
  fun hc => h hc.1.1.2.2.2.2

end BihLaw.Findings.Bih1350
