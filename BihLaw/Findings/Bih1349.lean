import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1349: employing an employee (namještenik) for a fixed term in Županija Posavska without a public advertisement: Posavina čl. 35 st. 4, 72 vs FBiH Zakon o namještenicima čl. 30 st. 7

Formalized in MH-1012. "Posavina" is the Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj,
"ZN" the FBiH Zakon o namještenicima u organima državne službe.

Posavina:
* čl. 35 st. 1: fixed-term employment to replace an absent person or for 'vanrednih, privremenih ili povremenih poslova ili poslova čiji se
  obujam privremeno povećao', at most two years; st. 2: by public competition.
* čl. 35 st. 4: 'Iznimno, prijem državnog službenika u radni odnos na određeno vrijeme do tri mjeseca može se obaviti bez javnog natječaja u
  slučaju kada se zbog žurnog i neodložnog obavljanja određenih poslova nije mogao blagovremeno provesti javni natječaj i taj radni odnos
  se ne može produžiti bez provođenja javnog natječaja.'
* čl. 72: the provisions on 'radni odnos na određeno vrijeme' apply to employees too, 'ako ovim Zakonom nije drugačije propisano'. The part on
  employees has no rule of its own on fixed terms. Čl. 2 st. 2 allows employment without a competition where the law expressly says so.

ZN:
* čl. 30 st. 1: fixed-term employment for extraordinary, temporary or occasional work or a temporary increase of it, 'najduže dvije godine';
  st. 6: to replace an absent employee.
* čl. 30 st. 7: 'Postupak prijema namještenika u radni odnos na određeno vrijeme provodi se prema odredbama čl. od 23. do 26. ovog Zakona.'
  Čl. 23: public advertisement; čl. 25 st. 1: the head admits 'sa liste kandidata koji ispunjavaju sve uvjete javnog oglasa'.
* čl. 74 st. 1 tač. 8: fines fixed-term employment contrary to čl. 30.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall.

Modelling choices.
* The situation is one fixed-term admission; the conduct is whether it follows a public advertisement.
* 'Žurno i neodložno obavljanje određenih poslova', for which the competition could not be held in time, is an open term: the head judges it.
  ZN knows no such exception, so the term stands in the cantonal norm only.
* Čl. 35 st. 4 is an exception to st. 2, so it keeps the grounds of st. 1; the two grounds agree with ZN čl. 30 st. 1 and 6.
* ZN čl. 30 st. 7 sends to čl. 23 to 26 and not to čl. 21 and 22, so the internal advertisement of čl. 21 is no condition. Čl. 23 st. 1 speaks of
  a post the internal advertisement could not fill; were that stage required for fixed terms too, an admission with nothing published would
  still be contrary to čl. 30 st. 7.
* Čl. 30 st. 7 could be read as the procedure to follow only once a post is advertised. It says without limit that the admission is carried
  out by those articles, and čl. 25 lets the head choose only from the list of the public advertisement.
* Bodies: the cantonal and municipal administration bodies (Posavina čl. 1 st. 2, ZN čl. 1), in both norms. The services of Posavina čl. 81
  (the Assembly's staff, attorneys, courts, prosecutors) are left out: there the law applies only 'ako posebnim zakonom nije drugačije
  propisano', which may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in these
  bodies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1349

open BihLaw

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- Why a person is employed for a fixed term (Posavina čl. 35 st. 1, ZN čl. 30 st. 1, 6). -/
inductive Ground where
  /-- To replace an absent employee. -/
  | replacement
  /-- Extraordinary, temporary or occasional work, or a temporary increase of it. -/
  | temporaryWork
  | other
  deriving DecidableEq, Repr

/-- One admission of an employee to a fixed-term employment. -/
structure Admission where
  /-- A cantonal or municipal administration body (Posavina čl. 1 st. 2, ZN čl. 1). -/
  administrationBody : Bool
  /-- The post is one of a 'namještenik'. -/
  employeePost : Bool
  ground : Ground
  /-- Length in months. -/
  months : Nat
  /-- An earlier admission under čl. 35 st. 4 is prolonged. -/
  prolongation : Bool
  deriving DecidableEq, Repr

/-- Whether the person is admitted from the candidates of a public advertisement. -/
structure Procedure where
  publicAdvertisement : Bool
  deriving DecidableEq, Repr

/-- Posavina čl. 35 st. 4: the work is so urgent that the competition could not be held in time. -/
def urgent : OpenTerm Admission :=
  { term := "zbog žurnog i neodložnog obavljanja određenih poslova nije mogao blagovremeno provesti javni natječaj"
    source := zpSource "čl. 35 st. 4"
    decidedBy := "the head of the body, under the supervision of the cantonal administrative inspector (čl. 80a)"
    why := "the law gives no measure of urgency and no list of the work it means" }

/-- Posavina čl. 35 st. 4 through čl. 72 (quoted above).

Conditions encoded: a cantonal or municipal body; an employee's post; a ground of st. 1; at most three months; no prolongation; urgent
work. Allows: admission without a public advertisement. -/
def cantonal : Norm Admission Procedure :=
  { source := zpSource "čl. 35 st. 4, čl. 72"
    enacted := 20131128
    scope := fun a => a.administrationBody = true ∧ a.employeePost = true ∧ a.ground ≠ .other ∧ a.months ≤ 3 ∧
      a.prolongation = false ∧ urgent.Holds a
    deontic := .permission fun _ p => p.publicAdvertisement = false }

/-- ZN čl. 30 st. 7 with čl. 1, 23 and 25 st. 1 (quoted above).

Conditions encoded: a cantonal or municipal body; a fixed-term admission of an employee, on any ground and for any length. Compliant: the
person is admitted from a public advertisement. -/
def federal : Norm Admission Procedure :=
  { source := znSource "čl. 30 st. 7"
    enacted := 20050816
    scope := fun a => a.administrationBody = true ∧ a.employeePost = true
    deontic := .duty fun _ p => p.publicAdvertisement = true }

/-- Every admission čl. 35 st. 4 allows is a collision. -/
theorem collide (a : Admission) (h : cantonal.scope a) : Collide cantonal federal a :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1⟩,
    ⟨false⟩, rfl, fun hf => Bool.noConfusion hf⟩

/-- Witness: an employee of a cantonal ministry falls ill; the head employs a person from outside in their place for three months. -/
def witness : Admission :=
  { administrationBody := true, employeePost := true, ground := .replacement, months := 3, prolongation := false }

/-- If the head finds the work so urgent that a competition could not be held in time, the cantonal law lets the head admit the person with
nothing published; ZN wants the admission to follow a public advertisement, urgent or not. -/
theorem conflict (h : Determined [urgent] witness) : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, by decide, by decide, rfl, h _ (List.Mem.head _)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for more than three months the cantonal law too has no exception from the competition. -/
theorem no_collision_longer (a : Admission) (h : 3 < a.months) : ¬ Collide cantonal federal a :=
  fun hc => absurd hc.1.1.2.2.2.1 (Nat.not_le_of_lt h)

/-- Control: nor for a prolongation. -/
theorem no_collision_prolongation (a : Admission) (h : a.prolongation = true) : ¬ Collide cantonal federal a :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.2.2.1)

end BihLaw.Findings.Bih1349
