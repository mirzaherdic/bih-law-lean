import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0289: School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April, one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs RS enrols every child who turns six by 31 August, and fines a parent who does not enrol (RS Zakon o osnovnom vaspitanju i obrazovanju čl. 68 st. 6, čl. 67 st. 2, čl. 196)

Formalized in MH-536.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez
prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
ukoliko je to u najboljem interesu djeteta.' čl. 1 st. 16: the competent education authorities of RS and the schools
'obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'; čl. 59 st. 3: harmonisation of entity
laws within six months.

Zakon o osnovnom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 81/22, 59/26; 59/26 did not change the
cited articles), čl. 68 st. 1: 'Upis djece u prvi razred obavlja se u aprilu i maju tekuće godine.' st. 6: 'U prvi razred
upisuju se djeca koja zaključno sa 31. avgustom tekuće godine navršavaju šest godina.' st. 8: 'U prvi razred se mogu
upisati i djeca mlađa od šest godina ili se može odgoditi upis, ukoliko komisija za upis djece u prvi razred procijeni
da je to u najboljem interesu djeteta.' čl. 67 st. 2: 'Roditelji su dužni da u propisanom roku upišu dijete u školu …'.
čl. 196: 'Novčanom kaznom od 100 KM do 500 KM kazniće se za prekršaj roditelj ako ne upiše dijete u osnovnu školu …'.

Modelling choices.
* Situation: a child living in Republika Srpska and the calendar year `year` whose enrolment (April–May) is in
  question: the child's date of birth, whether the competent education authority has allowed an earlier start under
  framework čl. 16 st. 4 (`earlyStartAllowed`), and whether the school's enrolment commission has assessed a deferral
  under RS čl. 68 st. 8 (`commissionDeferred`). Both are decisions in the case, facts of the situation; the open
  'najbolji interes djeteta' is the criterion of those decisions, and the witness is a case in which neither body made
  one.
* Conduct: whether the child is enrolled in the first grade and begins compulsory education in the school year that
  starts in `year` (`Bool`).
* Reading of framework čl. 16 st. 2 (the cut-off reading): compulsory education begins in the first calendar year by
  whose 1 April the child has turned six, as the Brčko law uses the same words (čl. 48 st. 4 'djeca koja do 1. aprila
  tekuće godine navršavaju šest godina'). For a child whose sixth birthday falls after 1 April of `year` that is
  `year + 1`, so beginning in `year` is the 'jednu godinu ranijeg … početka' of st. 4, lawful only with an authority's
  permission. The framework norm is therefore a duty not to begin in `year`, with st. 4 as its `Exception` (written for
  every permission, without the consultation and the best-interest test, which only narrows the framework norm).
* The RS norm: st. 6 with čl. 67 st. 2 and čl. 196: a duty to enrol in `year` every child who turns six by 31 August of
  `year`; st. 8 (deferral by the commission) is its `Exception`.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind RS in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0289

/-- A child in Republika Srpska and the calendar year of the enrolment in question. -/
structure Child where
  /-- The calendar year whose April–May enrolment is in question. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The competent education authority has allowed one year earlier start (framework čl. 16 st. 4). -/
  earlyStartAllowed : Bool
  /-- The school's enrolment commission has assessed a deferral in the child's best interest (RS čl. 68 st. 8). -/
  commissionDeferred : Bool
  deriving Repr

/-- The child has turned six by the given month and day of `year` (both days included). -/
def Child.sixBy (c : Child) (month day : Nat) : Prop :=
  c.birthYear + 6 < c.year ∨
    (c.birthYear + 6 = c.year ∧ (c.birthMonth < month ∨ (c.birthMonth = month ∧ c.birthDay ≤ day)))

instance (c : Child) (m d : Nat) : Decidable (c.sixBy m d) := by unfold Child.sixBy; infer_instance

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

/-- Framework čl. 16 st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja … mogu dozvoliti
jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta.' Written
for every permission of an earlier start. -/
def earlierStartPermitted : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.earlyStartAllowed = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života', on the cut-off reading.

Conditions encoded: the child turns six in `year`, after 1 April, so its compulsory education begins in `year + 1`.
Exception: an authority's permission of an earlier start (st. 4). Compliant: the child does not begin in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.birthYear + 6 = c.year ∧ ¬ c.sixBy 4 1
    exceptions := [earlierStartPermitted]
    deontic := .duty fun _ enrol => enrol = false }

/-- RS čl. 68 st. 8: 'U prvi razred se mogu upisati i djeca mlađa od šest godina ili se može odgoditi upis, ukoliko
komisija za upis djece u prvi razred procijeni da je to u najboljem interesu djeteta.' -/
def commissionDeferral : Exception Child :=
  { source := rsSource "čl. 68 st. 8"
    holds := fun c => c.commissionDeferred = true }

/-- RS čl. 68 st. 6 with čl. 67 st. 2 and čl. 196: 'U prvi razred upisuju se djeca koja zaključno sa 31. avgustom
tekuće godine navršavaju šest godina.'; 'Roditelji su dužni da u propisanom roku upišu dijete u školu'.

Conditions encoded: the child turns six in `year`, by 31 August. Exception: a deferral the commission assessed (st. 8).
Compliant: the child is enrolled in `year`. -/
def rsEnrolment : Norm Child Bool :=
  { source := rsSource "čl. 68 st. 6"
    scope := fun c => c.birthYear + 6 = c.year ∧ c.sixBy 8 31
    exceptions := [commissionDeferral]
    deontic := .duty fun _ enrol => enrol = true }

/-- Witness: a child born on 15 May 2019 lives in Banja Luka. The enrolment of April–May 2025 is in question; no
authority has allowed an earlier start and the commission has assessed no deferral. -/
def witness : Child :=
  { year := 2025, birthYear := 2019, birthMonth := 5, birthDay := 15,
    earlyStartAllowed := false, commissionDeferred := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [earlierStartPermitted, witness]

theorem rs_applies : rsEnrolment.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [rsEnrolment, List.mem_singleton] at he
  subst he
  simp [commissionDeferral, witness]

/-- In the witness both norms govern. On 1 April 2025 the child is five, so under the framework compulsory education
begins in 2026 and a start in 2025 needs an authority's permission, which there is not. Under the RS law the child turns
six by 31 August 2025 and must be enrolled in April or May 2025; a parent who waits for 2026 commits an offence
(čl. 196). No conduct honours both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkStart rsEnrolment :=
  ⟨witness, ⟨framework_applies, rs_applies, fun c ⟨h1, h2⟩ => by
      simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a child born on 15 February 2019 has turned six by 1 April 2025; the framework norm does not govern
(its compulsory education begins in 2025, as the RS law enrols it). -/
theorem no_collision_february :
    ¬ Collide frameworkStart rsEnrolment { witness with birthMonth := 2 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h (by decide)

/-- Control: a child born on 15 October 2019 turns six after 31 August 2025; the RS duty does not govern it. -/
theorem no_collision_october :
    ¬ Collide frameworkStart rsEnrolment { witness with birthMonth := 10 } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  revert h; decide

/-- Control: with an authority's permission of an earlier start (framework st. 4) the framework norm does not govern. -/
theorem no_collision_permitted :
    ¬ Collide frameworkStart rsEnrolment { witness with earlyStartAllowed := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall earlierStartPermitted (List.mem_singleton.mpr rfl) rfl

end BihLaw.Findings.Bih0289
