import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0821: Deferring the start of compulsory education: only by the competent authorities on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 4) vs in Kanton Sarajevo a 'školski obveznik' may be temporarily released from enrolment in a regular school up to the age of seven on the opinion of the school's enrolment commission, with no request or consent of the parents (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 63 st. 6, čl. 64 st. 1)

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
godina života.' st. 6: 'Na osnovu mišljenja komisije iz člana 64. stav (1) ovog zakona, školski obveznik može se
privremeno osloboditi upisa u redovnu školu, najdalje do navršenih sedam godina života.' čl. 64 st. 1: 'Procjenu zrelosti
djeteta za polazak u osnovnu školu vrši komisija za upis učenika u prvi razred …'; st. 2: the school's director appoints
it each year. čl. 63 st. 4, on the earlier enrolment, asks for the 'pismeni zahtjev roditelja'; st. 6 asks for nothing of
the parents.

Modelling choices.
* Situation: a child living in Kanton Sarajevo and the calendar year `year` whose enrolment is in question: date of
  birth, whether the parents proposed or consented to a deferral, whether a competent education authority allowed it, and
  whether the child was released on the opinion of the school's enrolment commission. The opinion is the act of a named
  body, so a fact of the situation.
* Conduct: whether the child begins compulsory education in `year` (`Bool`).
* Framework čl. 16 st. 2 is read as a cut-off (the reading of the certified BIH-0258, BIH-0289 and BIH-0551): compulsory
  education begins in the first calendar year by whose 1 April the child has turned six (`frameworkYear`).
  It is a duty to begin in that year; st. 4 is its `Exception`, written as an authority's permission given on the
  parents' initiative or with their consent (the consultations and the best-interest test left out, which only narrows
  the framework norm).
* The cantonal norm is a permission: a released child need not be enrolled. It lasts 'najdalje do navršenih sedam godina
  života'; the scope keeps the children who turn seven only after the end of `year`, so that the release covers the whole
  year.
* **The reading.** St. 6 is read as deferring the child's start, the commission judging its maturity 'za polazak u
  osnovnu školu' (čl. 64 st. 1). It could also be read as lifting only the parents' duty to enrol, so that parents who
  want the enrolment still get it. The text does not say which. On that second reading the witness of `conflict`
  (parents who do not agree) hardly arises; `collision_without_authority` is the case that remains: the parents agree
  and keep the child at home, and no competent education authority has allowed it. The school's commission is not such
  an authority (framework čl. 1 st. 16 names the authorities and the schools apart; so the certified BIH-0290).
* The witness of `conflict` grants the authority's permission, because KS does not say who releases the child; the
  collision there rests on the parents alone.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0821

/-- A child in Kanton Sarajevo and the calendar year of the enrolment in question. -/
structure Child where
  /-- The calendar year whose enrolment is in question. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The parents proposed the deferral or consented to it. -/
  parentsAgree : Bool
  /-- A competent education authority (framework čl. 1 st. 16) allowed the deferral. -/
  authorityAllowed : Bool
  /-- The child was released from enrolment on the opinion of the school's commission (KS čl. 63 st. 6). -/
  releasedOnOpinion : Bool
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
… odgođenog početka obaveznog obrazovanja'. -/
def deferralPermitted : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.authorityAllowed = true ∧ c.parentsAgree = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života'.

Conditions encoded: `year` is the year in which the child's compulsory education begins. Exception: st. 4. Compliant: the
child begins in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.year = c.frameworkYear
    exceptions := [deferralPermitted]
    deontic := .duty fun _ begins => begins = true }

/-- KS čl. 63 st. 6: 'Na osnovu mišljenja komisije iz člana 64. stav (1) ovog zakona, školski obveznik može se privremeno
osloboditi upisa u redovnu školu, najdalje do navršenih sedam godina života.'

Conditions encoded: a školski obveznik of `year` (st. 3), released on the commission's opinion, not seven before the end
of `year`. Allowed: the child is not enrolled and does not begin in `year`. -/
def ksRelease : Norm Child Bool :=
  ({ source := ksSource "čl. 63 st. 6"
     applies := fun c => c.obveznik ∧ c.releasedOnOpinion = true ∧ c.year < c.birthYear + 7
     allows := fun _ begins => begins = false } : Permission Child Bool).toNorm

/-- Witness: a child born on 10 January 2020 lives in Sarajevo. The parents want it enrolled in 2026 and do not agree to
a deferral. The school's commission finds it not mature, and on that opinion it is released from enrolment; an education
authority is granted to have allowed the deferral. -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 1, birthDay := 10,
    parentsAgree := false, authorityAllowed := true, releasedOnOpinion := true }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨show witness.year = witness.frameworkYear by decide, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  intro h
  exact Bool.noConfusion h.2

/-- The child is six on 10 January 2026, so under both laws compulsory education begins in 2026. The framework lets the
start be deferred only on the parents' initiative or with their consent, which there is not; Kanton Sarajevo allows the
child to stay out of school in 2026 on the commission's opinion. Different legal orders and no deferring clause:
genuine. -/
theorem conflict : GenuineConflict frameworkStart ksRelease :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, by decide⟩,
    ⟨false, rfl, fun hx => Bool.noConfusion hx⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The collision that remains when the release is read as lifting only the parents' duty: the parents agree and keep the
child at home on the school commission's opinion, and no competent education authority has allowed the deferral. -/
theorem collision_without_authority :
    Collide frameworkStart ksRelease { witness with parentsAgree := true, authorityAllowed := false } := by
  refine ⟨⟨show Child.year _ = Child.frameworkYear _ by decide, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, by decide⟩,
    ⟨false, rfl, fun hx => Bool.noConfusion hx⟩⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  intro h
  exact Bool.noConfusion h.1

/-- Control: where the parents agree and an authority allowed the deferral, the framework norm does not govern. -/
theorem no_collision_permitted :
    ¬ Collide frameworkStart ksRelease { witness with parentsAgree := true } :=
  not_collide_of_defeated_left ⟨deferralPermitted, List.mem_singleton.mpr rfl, rfl, rfl⟩

/-- Control: without a release the cantonal permission does not govern. -/
theorem no_collision_not_released :
    ¬ Collide frameworkStart ksRelease { witness with releasedOnOpinion := false } := by
  intro ⟨_, ⟨⟨_, h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0821
