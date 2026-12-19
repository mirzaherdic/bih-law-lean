import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0552: Deferring school start: only by the competent authorities on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 4) vs Županija Posavska defers on the proposal of the enrolment commission by decision of the municipal/city education service, without the parents (Zakon o osnovnom školstvu čl. 40 st. 3, 4)

Formalized in MH-600.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života …'. st. 4:
'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim stručnim i nadležnim
institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u
najboljem interesu djeteta.' čl. 1 st. 16 defines 'nadležne obrazovne vlasti' as the organs of government competent for
organising the education system in the cantons (among others) and binds them and the schools to its norms; čl. 59 st. 3:
harmonisation of cantonal laws.

Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24),
čl. 40 st. 1: 'U prvi razred osnovne škole upisuju se djeca koja će do polaska u prvi razred imati punih šest (6)
godina.' st. 2: the child's psychophysical state is established before enrolment by a commission of a doctor, a
psychologist-pedagogue and a teacher. st. 3: 'Ukoliko je dijete školski obveznik, a njegovo postojeće psiho-fizičko
stanje mu ne jamči neometano praćenje programa u prvom razredu, komisija iz stavka 2. ovog članka može predložiti
odlaganje upisa za godinu dana, ukoliko je to u najboljem interesu djeteta.' st. 4: 'Rješenje o odlaganju upisa za
godinu dana donosi Općinsko/Gradsko tijelo uprave nadležno za poslove školstva.' st. 5 starts from the parents'
'zamolba' for an early enrolment; st. 3 and 4 ask for no request or consent of the parents.

Modelling choices.
* Situation: a child in Županija Posavska and the calendar year `year` of the enrolment in question: date of birth,
  whether the parents proposed or consented to the deferral (`parentsInitiativeOrConsent`), whether a competent
  education authority allowed it (`authorityAllowed`), and whether the commission of čl. 40 st. 2 proposed it
  (`commissionProposed`).
* Conduct: whether the child is enrolled in the first grade and begins compulsory education in `year` (`Bool`).
* The framework norm (čl. 16 st. 2, cut-off reading as in BIH-0289 and BIH-0290, certified: the first calendar year by
  whose 1 April the child has turned six) is a duty that a child who has turned six by 1 April of `year`, and was not yet
  six on 1 April of the year before, begins in `year`. St. 4 is its `Exception`, written as an authority's permission
  given on the parents' initiative or with their consent (without the consultation and the best-interest test, which
  only widens it and so narrows the framework norm). Its 'na inicijativu ili uz saglasnost roditelja' read a contrario:
  not without them.
* The cantonal norm: čl. 40 st. 3 with st. 4 is a permission to defer the enrolment of a 'školski obveznik' (a child of
  enrolment age, st. 1: six by the start of the first grade, read as by 31 August of `year`) for one year, on the
  commission's proposal, where its psychophysical state does not guarantee it can follow the programme and the deferral
  is in its best interest. Those two conditions are `OpenTerm`s the theorem takes as determined. The conduct it allows is
  not enrolling in `year`.
* Unlike BIH-0290 (an RS school commission), the deciding body here, the municipal/city service, is an organ of
  government and may well be a 'nadležna obrazovna vlast'. The witness grants that (`authorityAllowed := true`), so the
  conflict rests on the parents' consent alone.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0552

/-- A child in Županija Posavska and the calendar year of the enrolment in question. -/
structure Child where
  year : Nat
  birthYear : Nat
  birthMonth : Nat
  birthDay : Nat
  /-- The parents proposed the deferral or consented to it. -/
  parentsInitiativeOrConsent : Bool
  /-- A competent education authority (framework čl. 1 st. 16) allowed the deferral. -/
  authorityAllowed : Bool
  /-- The commission of ZP čl. 40 st. 2 proposed the deferral (st. 3). -/
  commissionProposed : Bool
  deriving Repr

/-- The child has turned six by the given month and day of the calendar year `y`. -/
def Child.sixByIn (c : Child) (y month day : Nat) : Prop :=
  c.birthYear + 6 < y ∨
    (c.birthYear + 6 = y ∧ (c.birthMonth < month ∨ (c.birthMonth = month ∧ c.birthDay ≤ day)))

instance (c : Child) (y m d : Nat) : Decidable (c.sixByIn y m d) := by unfold Child.sixByIn; infer_instance

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
    article := article }

/-- Framework čl. 16 st. 4, written as an authority's permission on the parents' initiative or with their consent. -/
def deferralPermitted : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.authorityAllowed = true ∧ c.parentsInitiativeOrConsent = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života', on the cut-off reading.

Conditions encoded: the child has turned six by 1 April of `year` and had not by 1 April of `year - 1`. Exception:
st. 4. Compliant: the child begins in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.sixByIn c.year 4 1 ∧ ¬ c.sixByIn (c.year - 1) 4 1
    exceptions := [deferralPermitted]
    deontic := .duty fun _ enrol => enrol = true }

/-- ZP čl. 40 st. 3: 'njegovo postojeće psiho-fizičko stanje mu ne jamči neometano praćenje programa u prvom
razredu'. -/
def notFit : OpenTerm Child :=
  { term := "njegovo postojeće psiho-fizičko stanje mu ne jamči neometano praćenje programa u prvom razredu"
    source := zpSource "čl. 40 st. 3"
    decidedBy := "the enrolment commission of ZP čl. 40 st. 2 (a doctor, a psychologist-pedagogue and a teacher), \
      then the municipal/city service in its rješenje (st. 4)"
    why := "an assessment of the child's psychophysical state; the act leaves the criteria to the Ministry's \
      Pravilnik o upisu (st. 6), which is not in corpus" }

/-- ZP čl. 40 st. 3: 'ukoliko je to u najboljem interesu djeteta'. -/
def bestInterest : OpenTerm Child :=
  { term := "ukoliko je to u najboljem interesu djeteta"
    source := zpSource "čl. 40 st. 3"
    decidedBy := "the enrolment commission of ZP čl. 40 st. 2, then the municipal/city service (st. 4)"
    why := "an assessment of the child's best interest; the act gives no criteria" }

/-- ZP čl. 40 st. 3 with st. 4 and st. 1: 'Ukoliko je dijete školski obveznik, a njegovo postojeće psiho-fizičko stanje
mu ne jamči neometano praćenje programa u prvom razredu, komisija … može predložiti odlaganje upisa za godinu dana,
ukoliko je to u najboljem interesu djeteta.'; 'Rješenje o odlaganju upisa za godinu dana donosi Općinsko/Gradsko tijelo
uprave nadležno za poslove školstva.'

Conditions encoded: a child of enrolment age (six by 31 August of `year`, st. 1), the commission's proposal, and the two
assessments. Allowed: deferring the enrolment by one year, i.e. not enrolling in `year`. -/
def zpDeferral : Norm Child Bool :=
  ({ source := zpSource "čl. 40 st. 3"
     applies := fun c => c.sixByIn c.year 8 31 ∧ c.commissionProposed = true ∧
       notFit.Holds c ∧ bestInterest.Holds c
     allows := fun _ enrol => enrol = false } : Permission Child Bool).toNorm

/-- Witness: a child born on 10 January 2020 lives in Odžak. The parents ask for enrolment for 2026/27 and do not
consent to a deferral. The commission finds that the child's psychophysical state does not guarantee it can follow the
first-grade programme and proposes a deferral in its best interest; the municipal service (granted here to be a
competent education authority) defers the enrolment to 2027. -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 1, birthDay := 10,
    parentsInitiativeOrConsent := false, authorityAllowed := true, commissionProposed := true }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨by decide, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [deferralPermitted, witness]

/-- In the witness both norms govern, once the commission has assessed the child's state and best interest so. The
child turned six on 10 January 2026, so under the framework compulsory education begins in 2026, and a deferral needs an
authority's permission on the parents' initiative or with their consent; the parents gave neither. ZP čl. 40 st. 3, 4
allow the municipal service to defer the enrolment to 2027 all the same. Different legal orders and no deferring clause:
genuine. -/
theorem conflict (h : Determined [notFit, bestInterest] witness) :
    GenuineConflict frameworkStart zpDeferral :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, h notFit (by simp), h bestInterest (by simp)⟩,
    ⟨false, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the parents asked for or consented to the deferral the authority allowed, the framework norm does
not govern. -/
theorem no_collision_with_consent :
    ¬ Collide frameworkStart zpDeferral { witness with parentsInitiativeOrConsent := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall deferralPermitted (List.mem_singleton.mpr rfl) ⟨rfl, rfl⟩

/-- Control: a child born on 10 January 2019 was six by 1 April 2025; in 2026 the framework norm (the start year) does
not govern it. -/
theorem no_collision_older :
    ¬ Collide frameworkStart zpDeferral { witness with birthYear := 2019 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h (by decide)

end BihLaw.Findings.Bih0552
