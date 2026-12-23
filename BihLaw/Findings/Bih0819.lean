import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0819: School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April, one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs Kanton Sarajevo makes every child who is five and a half by 1 March of the current year a 'školski obveznik', enrols the obveznici in February, obliges the parent to enrol the child and fines a parent who does not (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 63 st. 3, čl. 65 st. 1, čl. 118 st. 4, čl. 133 st. 8)

Formalized in MH-812.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez
prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
ukoliko je to u najboljem interesu djeteta.' čl. 1 st. 16: the education authorities of the cantons and the schools
'obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'; čl. 59 st. 3: cantonal laws 'uskladit će
se s odredbama ovog zakona'.

Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (Službene novine Kantona Sarajevo 27/24),
čl. 63 st. 3: 'Školskim obveznikom redovne osnovne škole smatra se dijete koje do 1. marta tekuće godine navrši pet i po
godina života.' čl. 65 st. 1: 'Upis u redovnu osnovnu školu obavlja se u februaru na osnovu spiskova školskih obveznika
…'. čl. 118 st. 4: 'Roditelj je dužan upisati dijete u školu u skladu sa čl. 63., 65., 66. i 67. ovog zakona …'. čl. 133
st. 8: a parent who 'ne upiše dijete u školu' is fined; st. 3 tač. e: so is a school that does not enrol the obveznici of
its area. čl. 63 st. 6: 'Na osnovu mišljenja komisije iz člana 64. stav (1) ovog zakona, školski obveznik može se
privremeno osloboditi upisa u redovnu školu, najdalje do navršenih sedam godina života.'

Modelling choices.
* Situation: a child living in Kanton Sarajevo and the calendar year `year` whose enrolment is in question: date of
  birth, whether the parents asked for or consented to an earlier start and whether the education authority allowed one
  (framework čl. 16 st. 4), whether the child was released from enrolment (KS čl. 63 st. 6). The decisions are facts of
  the situation.
* Conduct: whether the child begins compulsory education in `year` (`Bool`).
* Framework čl. 16 st. 2 is read as a cut-off (the reading of the certified BIH-0258, BIH-0289 and BIH-0551): compulsory
  education begins in the first calendar year by whose 1 April the child has turned six (`frameworkYear`).
  Beginning in an earlier year is lawful only under st. 4, which is the `Exception`: one year, with the authority's
  permission and the parents' initiative or consent. Its consultations and best-interest test are left out, which only
  widens the exception and narrows the framework norm.
* KS čl. 63 st. 3 is a cut-off too: five and a half by 1 March of `year` means born on or before 1 September of
  `year - 6`. Whether 1 March itself counts moves only the edge day. The duty is stated for the first such year; a child
  already due earlier is left out, which only narrows the cantonal norm.
* KS čl. 63 st. 2 ('od šeste do 15. godine života') describes the band of compulsory education and fixes no calendar year
  for the start; st. 3 does. It is not a condition here. A child who is an obveznik is not 'mlađe od utvrđene starosne
  dobi', so st. 4–5 (earlier enrolment on request) do not reach the witness.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0819

/-- A child in Kanton Sarajevo and the calendar year of the enrolment in question. -/
structure Child where
  /-- The calendar year whose enrolment is in question. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The parents asked for an earlier start or consented to it (framework čl. 16 st. 4). -/
  parentsAgree : Bool
  /-- The competent education authority allowed one year of earlier start (framework čl. 16 st. 4). -/
  earlyStartAllowed : Bool
  /-- The child was temporarily released from enrolment (KS čl. 63 st. 6). -/
  released : Bool
  deriving Repr

/-- The child was born on or before the given day. -/
def Child.bornBy (c : Child) (y m d : Nat) : Prop :=
  c.birthYear < y ∨ (c.birthYear = y ∧ (c.birthMonth < m ∨ (c.birthMonth = m ∧ c.birthDay ≤ d)))

instance (c : Child) (y m d : Nat) : Decidable (c.bornBy y m d) := by unfold Child.bornBy; infer_instance

/-- Framework čl. 16 st. 2: the first calendar year by whose 1 April the child has turned six. -/
def Child.frameworkYear (c : Child) : Nat :=
  if c.bornBy c.birthYear 4 1 then c.birthYear + 6 else c.birthYear + 7

/-- KS čl. 63 st. 3: by 1 March of `year` the child is five and a half, i.e. born on or before 1 September of
`year - 6`. -/
def Child.obveznik (c : Child) : Prop := c.bornBy (c.year - 6) 9 1

instance (c : Child) : Decidable c.obveznik := by unfold Child.obveznik; infer_instance

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24",
    article := article }

/-- Framework čl. 16 st. 4: the authorities, 'na inicijativu ili uz saglasnost roditelja …, mogu dozvoliti jednu godinu
ranijeg … početka obaveznog obrazovanja'. -/
def earlierStart : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.year + 1 = c.frameworkYear ∧ c.parentsAgree = true ∧ c.earlyStartAllowed = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života'.

Conditions encoded: `year` is before the year in which the child's compulsory education begins. Exception: st. 4.
Compliant: the child does not begin in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.year < c.frameworkYear
    exceptions := [earlierStart]
    deontic := .duty fun _ begins => begins = false }

/-- KS čl. 63 st. 6: 'školski obveznik može se privremeno osloboditi upisa u redovnu školu'. -/
def release : Exception Child :=
  { source := ksSource "čl. 63 st. 6"
    holds := fun c => c.released = true }

/-- KS čl. 63 st. 3 with čl. 65 st. 1 and čl. 118 st. 4: 'Školskim obveznikom redovne osnovne škole smatra se dijete koje
do 1. marta tekuće godine navrši pet i po godina života.'; 'Roditelj je dužan upisati dijete u školu u skladu sa čl. 63.,
65., 66. i 67. ovog zakona'.

Conditions encoded: `year` is the first year by whose 1 March the child is five and a half. Exception: a release (čl. 63
st. 6). Compliant: the child is enrolled and begins in `year`. -/
def ksEnrolment : Norm Child Bool :=
  { source := ksSource "čl. 63 st. 3"
    scope := fun c => c.obveznik ∧ ¬ c.bornBy (c.year - 7) 9 1
    exceptions := [release]
    deontic := .duty fun _ begins => begins = true }

/-- Witness: a child born on 15 May 2020 lives in Sarajevo; the enrolment of February 2026 is in question. The parents
ask for nothing, no earlier start was allowed, and the child, found mature, was not released. -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 5, birthDay := 15,
    parentsAgree := false, earlyStartAllowed := false, released := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨show witness.year < witness.frameworkYear by decide, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  intro h
  exact Bool.noConfusion h.2.1

theorem ks_applies : ksEnrolment.applies witness := by
  refine ⟨⟨by decide, by decide⟩, ?_⟩
  intro e he
  simp only [ksEnrolment, List.mem_singleton] at he
  subst he
  intro h
  exact Bool.noConfusion h

/-- The child was five and a half on 15 November 2025, so in Kanton Sarajevo it is a školski obveznik of 2026 and the
parents must enrol it. On 1 April 2026 it is not yet six, so under the framework compulsory education begins in 2027, and
a start in 2026 needs a permission nobody asked for or gave. No conduct honours both. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkStart ksEnrolment :=
  ⟨witness, ⟨framework_applies, ks_applies, fun c ⟨h1, h2⟩ => by
      simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a child born on 15 February 2020 is six by 1 April 2026; both laws start it in 2026. -/
theorem no_collision_february :
    ¬ Collide frameworkStart ksEnrolment { witness with birthMonth := 2 } := by
  intro ⟨⟨h, _⟩, _⟩
  exact absurd (show Child.year _ < Child.frameworkYear _ from h) (by decide)

/-- Control: a child born on 15 October 2020 is not five and a half by 1 March 2026; both laws start it in 2027. -/
theorem no_collision_october :
    ¬ Collide frameworkStart ksEnrolment { witness with birthMonth := 10 } := by
  intro ⟨_, ⟨⟨h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: with the parents' consent and the authority's permission the framework norm does not govern. -/
theorem no_collision_permitted :
    ¬ Collide frameworkStart ksEnrolment { witness with parentsAgree := true, earlyStartAllowed := true } :=
  not_collide_of_defeated_left ⟨earlierStart, List.mem_singleton.mpr rfl, by decide, rfl, rfl⟩

/-- Control: a child released from enrolment (KS čl. 63 st. 6) is outside the cantonal duty. -/
theorem no_collision_released :
    ¬ Collide frameworkStart ksEnrolment { witness with released := true } := by
  intro ⟨_, ⟨_, hall⟩, _⟩
  exact hall release (List.mem_singleton.mpr rfl) rfl

end BihLaw.Findings.Bih0819
