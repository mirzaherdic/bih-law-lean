import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0290: Deferring or advancing school start: only by the competent authorities on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 4) vs by the school's enrolment commission whenever it judges it in the child's best interest, without the parents (RS Zakon o osnovnom vaspitanju i obrazovanju čl. 68 st. 8, 11)

Formalized in MH-536.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života …'. st. 4:
'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim stručnim i nadležnim
institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u
najboljem interesu djeteta.' čl. 1 st. 16 defines 'nadležne obrazovne vlasti' as the organs of government competent
for organising the education system in RS (among others), and binds them and the schools to its norms; čl. 59 st. 3:
harmonisation of entity laws.

Zakon o osnovnom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 81/22, 59/26; 59/26 did not change
čl. 68), čl. 68 st. 6: 'U prvi razred upisuju se djeca koja zaključno sa 31. avgustom tekuće godine navršavaju šest
godina.' st. 7: 'Na zahtjev roditelja, u prvi razred mogu biti upisana i djeca koja do kraja tekuće godine navršavaju
šest godina, ukoliko komisija … procijeni da je dijete spremno za polazak u školu.' st. 8: 'U prvi razred se mogu
upisati i djeca mlađa od šest godina ili se može odgoditi upis, ukoliko komisija za upis djece u prvi razred procijeni
da je to u najboljem interesu djeteta.' st. 10: 'Raniji upis, kao i odgoda upisa mogu biti najduže za jednu školsku
godinu.' st. 11: 'Komisiju za upis djece u prvi razred imenuje direktor škole.' st. 12: three members, the school's
stručni saradnici and a class teacher.

Modelling choices.
* Situation: a child in Republika Srpska and the calendar year `year` of the enrolment in question: date of birth,
  whether the parents proposed or consented to a deferral (`parentsInitiativeOrConsent`), and whether a competent
  education authority (an organ of government, framework čl. 1 st. 16) allowed it (`authorityAllowed`).
* Conduct: whether the child is enrolled in the first grade and begins compulsory education in `year` (`Bool`).
* The framework norm (čl. 16 st. 2, cut-off reading as in BIH-0289: the first calendar year by whose 1 April the child
  has turned six) is a duty that a child who has turned six by 1 April of `year`, and was not yet six on 1 April of the
  year before, begins in `year`. St. 4 is its `Exception`, written as an authority's permission given on the parents'
  initiative or with their consent (without the consultation and the best-interest test, which only widens it and so
  narrows the framework norm).
* The RS norm: st. 8 is a permission to defer the enrolment of a child of enrolment age (st. 6: six by 31 August of
  `year`), conditioned only on the commission's assessment of the child's best interest, an `OpenTerm` the theorem
  takes as determined. St. 8 asks for no request or consent of the parents, unlike st. 7 ('Na zahtjev roditelja'),
  and the commission (appointed by the school director, st. 11) is not an organ of government. The deferral is for one
  school year (st. 10), so the conduct it allows is not enrolling in `year`.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind RS in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0290

/-- A child in Republika Srpska and the calendar year of the enrolment in question. -/
structure Child where
  year : Nat
  birthYear : Nat
  birthMonth : Nat
  birthDay : Nat
  /-- The parents proposed the deferral or consented to it. -/
  parentsInitiativeOrConsent : Bool
  /-- A competent education authority (an organ of government, framework čl. 1 st. 16) allowed the deferral. -/
  authorityAllowed : Bool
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

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o osnovnom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 81/22, 59/26",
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

/-- RS čl. 68 st. 8: 'ukoliko komisija za upis djece u prvi razred procijeni da je to u najboljem interesu
djeteta'. -/
def bestInterest : OpenTerm Child :=
  { term := "ukoliko komisija za upis djece u prvi razred procijeni da je to u najboljem interesu djeteta"
    source := rsSource "čl. 68 st. 8"
    decidedBy := "the school's commission for enrolment in the first grade (RS čl. 68 st. 11, 12)"
    why := "an assessment of the child's best interest; the act gives no criteria" }

/-- RS čl. 68 st. 8 with st. 6 and st. 10: '… ili se može odgoditi upis, ukoliko komisija za upis djece u prvi razred
procijeni da je to u najboljem interesu djeteta.'

Conditions encoded: a child of enrolment age (six by 31 August of `year`, st. 6) and the commission's assessment.
Allowed: deferring the enrolment by one school year, i.e. not enrolling in `year`. -/
def rsDeferral : Norm Child Bool :=
  ({ source := rsSource "čl. 68 st. 8"
     applies := fun c => c.sixByIn c.year 8 31 ∧ bestInterest.Holds c
     allows := fun _ enrol => enrol = false } : Permission Child Bool).toNorm

/-- Witness: a child born on 10 January 2019 lives in Republika Srpska. The parents ask for enrolment in 2025 and do
not consent to a deferral; no organ of government has allowed one. The school's commission assesses a deferral to 2026
as in the child's best interest. -/
def witness : Child :=
  { year := 2025, birthYear := 2019, birthMonth := 1, birthDay := 10,
    parentsInitiativeOrConsent := false, authorityAllowed := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨by decide, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [deferralPermitted, witness]

/-- In the witness both norms govern, once the commission has assessed the deferral as in the child's best interest.
The child turned six on 10 January 2025, so under the framework compulsory education begins in 2025, and a deferral
needs an authority's permission on the parents' initiative or with their consent, which there is not. RS čl. 68 st. 8
allows the commission to defer the enrolment to 2026. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : Determined [bestInterest] witness) : GenuineConflict frameworkStart rsDeferral :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨by decide, h bestInterest (List.mem_singleton.mpr rfl)⟩,
    ⟨false, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where an authority allowed the deferral at the parents' request, the framework norm does not govern. -/
theorem no_collision_with_consent :
    ¬ Collide frameworkStart rsDeferral
      { witness with parentsInitiativeOrConsent := true, authorityAllowed := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall deferralPermitted (List.mem_singleton.mpr rfl) ⟨rfl, rfl⟩

/-- Control: the parents' consent alone does not bring the commission's deferral under framework st. 4: the
commission is not an organ of government. -/
theorem consent_alone_not_enough :
    frameworkStart.applies { witness with parentsInitiativeOrConsent := true } := by
  refine ⟨⟨by decide, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [deferralPermitted, witness]

end BihLaw.Findings.Bih0290
