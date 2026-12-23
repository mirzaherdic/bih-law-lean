import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0820: Earlier start of compulsory education: the competent authorities may allow one year of earlier start, on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs Kanton Sarajevo lets a school enrol, on the parents' written request and, 'Izuzetno', with the opinion of a commission the Ministry appoints, a child who turns six after the end of the calendar year, with no lower limit (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 63 st. 4, 5)

Formalized in MH-812.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez
prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
ukoliko je to u najboljem interesu djeteta.' čl. 1 st. 16: the education authorities of the cantons and the schools
'obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'; čl. 59 st. 3: cantonal laws 'uskladit će
se s odredbama ovog zakona'.

Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (Službene novine Kantona Sarajevo 27/24),
čl. 63 st. 4: 'Škola koja ima odgovarajuće prostorne i kadrovske uvjete može omogućiti upis u školu djetetu koje je
mlađe od utvrđene starosne dobi predviđene za početak obaveznog odgoja i obrazovanja, uz pismeni zahtjev roditelja i ako
škola, nakon što razmotri preporuke komisije za upis učenika u prvi razred …, da mišljenje da je to u najboljem interesu
djeteta.' st. 5: 'Upis djeteta u osnovnu školu iz stava (4) ovog člana može se izvršiti samo ako dijete do kraja
kalendarske godine puni šest godina života. Izuzetno, uz stručno mišljenje komisije koju imenuje Ministarstvo može se
izvršiti upis djeteta koje šest godina života puni poslije kraja kalendarske godine.'

Modelling choices.
* Situation: a child living in Kanton Sarajevo and the calendar year `year` whose enrolment is in question: date of
  birth and the facts of KS čl. 63 st. 4–5 (the school's conditions, the parents' request, the opinions given), and
  whether a competent education authority allowed an earlier start.
* Conduct: whether the child begins compulsory education in `year` (`Bool`).
* Framework čl. 16 st. 2 is read as a cut-off (the reading of the certified BIH-0258, BIH-0289 and BIH-0551): compulsory
  education begins in the first calendar year by whose 1 April the child has turned six (`frameworkYear`).
  Beginning in an earlier year is lawful only under st. 4, the `Exception`, and st. 4 allows 'jednu godinu', the year
  before the framework year. That a start two years early is not allowed rests on st. 2 fixing the start and st. 4
  naming the only departure from it. The consultations and the best-interest test of st. 4 are left out, which only
  narrows the framework norm.
* The cantonal norm is st. 5, second sentence, read with every condition of st. 4, which it extends. The school's and the
  Ministry commission's opinions are acts of named bodies, so facts of the situation. 'Izuzetno' marks the sentence as
  the exception to the first one and names no further condition. The text sets no lower limit of age.
* The witness grants the authority's permission and the parents' request, so the collision is the length of the earlier
  start alone. `collision_same_start_year` repeats it for a child whose start year is the same under both laws, so it
  does not depend on the different cut-off days of BIH-0819.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0820

/-- A child in Kanton Sarajevo and the calendar year of the enrolment in question. -/
structure Child where
  /-- The calendar year whose enrolment is in question. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The parents asked for the enrolment in writing (KS čl. 63 st. 4). -/
  parentsRequested : Bool
  /-- A competent education authority allowed an earlier start (framework čl. 16 st. 4). -/
  authorityAllowed : Bool
  /-- The school has the space and staff conditions (KS čl. 63 st. 4). -/
  schoolConditions : Bool
  /-- The school, having considered its commission's recommendations, gave the opinion that the enrolment is in the
  child's best interest (KS čl. 63 st. 4). -/
  schoolOpinion : Bool
  /-- The commission appointed by the Ministry gave its expert opinion for the enrolment (KS čl. 63 st. 5). -/
  ministryCommissionOpinion : Bool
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
ranijeg … početka obaveznog obrazovanja': the year before the framework year, no earlier one. -/
def oneYearEarlier : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.year + 1 = c.frameworkYear ∧ c.parentsRequested = true ∧ c.authorityAllowed = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života'.

Conditions encoded: `year` is before the year in which the child's compulsory education begins. Exception: st. 4.
Compliant: the child does not begin in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.year < c.frameworkYear
    exceptions := [oneYearEarlier]
    deontic := .duty fun _ begins => begins = false }

/-- KS čl. 63 st. 5, second sentence, with st. 4: 'Izuzetno, uz stručno mišljenje komisije koju imenuje Ministarstvo može
se izvršiti upis djeteta koje šest godina života puni poslije kraja kalendarske godine.'

Conditions encoded: the child is below the starting age (st. 3, 4) and turns six after the end of `year`; the school has
the conditions; the parents' written request; the school's opinion; the opinion of the Ministry's commission. Allowed:
the child is enrolled and begins in `year`. -/
def ksEarlyEnrolment : Norm Child Bool :=
  ({ source := ksSource "čl. 63 st. 5"
     applies := fun c => ¬ c.obveznik ∧ c.year < c.birthYear + 6 ∧ c.schoolConditions = true ∧
       c.parentsRequested = true ∧ c.schoolOpinion = true ∧ c.ministryCommissionOpinion = true
     allows := fun _ begins => begins = true } : Permission Child Bool).toNorm

/-- Witness: a child born on 15 May 2021 lives in Sarajevo. The parents ask in writing for enrolment in 2026; the school
has the conditions and finds it in the child's best interest, the commission appointed by the Ministry agrees, and the
education authority is granted to have allowed an earlier start. -/
def witness : Child :=
  { year := 2026, birthYear := 2021, birthMonth := 5, birthDay := 15, parentsRequested := true,
    authorityAllowed := true, schoolConditions := true, schoolOpinion := true, ministryCommissionOpinion := true }

/-- Every child whose framework year is more than one year away is under the framework duty, whatever was allowed. -/
theorem framework_applies_of_two_years (c : Child) (h : c.year + 1 < c.frameworkYear) :
    frameworkStart.applies c := by
  refine ⟨show c.year < c.frameworkYear by omega, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  intro hx
  have := hx.1
  omega

/-- The child turns six on 15 May 2027, after 1 April, so under the framework compulsory education begins in 2028 and may
be allowed in 2027 at the earliest. It turns six after the end of 2026, so Kanton Sarajevo allows its enrolment in 2026,
aged five. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkStart ksEarlyEnrolment :=
  ⟨witness, ⟨framework_applies_of_two_years _ (by decide),
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl, rfl, rfl⟩,
    ⟨true, rfl, fun hx => Bool.noConfusion hx⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision for a child born on 15 October 2021, who is due in 2028 under both laws (in Kanton Sarajevo it is
five and a half on 15 April 2027, after 1 March): the start in 2026 is two years early under either. -/
theorem collision_same_start_year :
    Collide frameworkStart ksEarlyEnrolment { witness with birthMonth := 10 } :=
  ⟨framework_applies_of_two_years _ (by decide),
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl, rfl, rfl⟩,
    ⟨true, rfl, fun hx => Bool.noConfusion hx⟩⟩

/-- Control: a child born on 15 January 2021 also turns six after the end of 2026, but its framework year is 2027; the
start in 2026 is one year early, which st. 4 lets the authority allow. -/
theorem no_collision_one_year :
    ¬ Collide frameworkStart ksEarlyEnrolment { witness with birthMonth := 1 } :=
  not_collide_of_defeated_left ⟨oneYearEarlier, List.mem_singleton.mpr rfl, by decide, rfl, rfl⟩

/-- Control: without the opinion of the Ministry's commission the cantonal sentence does not govern. -/
theorem no_collision_without_opinion :
    ¬ Collide frameworkStart ksEarlyEnrolment { witness with ministryCommissionOpinion := false } := by
  intro ⟨_, ⟨⟨_, _, _, _, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0820
