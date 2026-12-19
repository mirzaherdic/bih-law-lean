import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0551: School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April, one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs Županija Posavska enrols in the first grade every child who is six by the start of the first grade, and parents must enrol it (Zakon o osnovnom školstvu čl. 40 st. 1, čl. 41 st. 1 and 8)

Formalized in MH-600.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez
prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
ukoliko je to u najboljem interesu djeteta.' čl. 1 st. 16: the education authorities of the cantons and the schools
'obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'; čl. 59 st. 3: cantonal laws 'uskladit će
se s odredbama ovog zakona'.

Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24),
čl. 38 st. 1: 'Školska godina počinje 01. rujna, a završava 31. kolovoza sljedeće godine.' čl. 40 st. 1: 'U prvi razred
osnovne škole upisuju se djeca koja će do polaska u prvi razred imati punih šest (6) godina.' st. 3: the enrolment
commission 'može predložiti odlaganje upisa za godinu dana' where the child's psychophysical state does not guarantee it
can follow the programme; st. 4: 'Rješenje o odlaganju upisa za godinu dana donosi Općinsko/Gradsko tijelo uprave
nadležno za poslove školstva.' st. 5: parents may ask for the early enrolment of a child 'koje do 31. kolovoza tekuće
godine ne navršava šest (6) godina života'. čl. 41 st. 1: 'Roditelji, odnosno staratelji, dužni su u propisanom roku
upisati dijete u osnovnu školu'; st. 8: a parent who 'bez opravdanog razloga' does not, 'čini prekršaj' (fine up to
500,00 KM).

Modelling choices.
* Situation: a child living in Županija Posavska and the calendar year `year` whose enrolment (for the school year that
  starts on 1 September of `year`) is in question: date of birth, whether the competent education authority allowed an
  earlier start under framework čl. 16 st. 4 (`earlyStartAllowed`), and whether the municipal/city service has issued a
  rješenje deferring the enrolment under čl. 40 st. 3–4 (`deferralDecided`). Both are decisions in the case, facts of
  the situation; the witness is a case in which neither body made one.
* Conduct: whether the child is enrolled in the first grade and begins compulsory education in the school year that
  starts in `year` (`Bool`).
* Reading of framework čl. 16 st. 2 (the cut-off reading of BIH-0289, certified): compulsory education begins in the
  first calendar year by whose 1 April the child has turned six. For a child whose sixth birthday falls after 1 April of
  `year` that is `year + 1`, so beginning in `year` is the 'jednu godinu ranijeg … početka' of st. 4, lawful only with an
  authority's permission. The framework norm is a duty not to begin in `year`, with st. 4 as its `Exception` (written
  for every permission, without the parents' initiative, the consultation and the best-interest test, which only widens
  the exception and so narrows the framework norm).
* The cantonal norm: čl. 40 st. 1 with čl. 41 st. 1: a duty to enrol in `year` every child who turns six by the start of
  the first grade. 'Do polaska u prvi razred' is read as by 31 August of `year` (the school year starts on 1 September,
  čl. 38 st. 1; st. 5 treats a child not six by 31 August as below the age); a child born on 1 September is left out,
  which only narrows the cantonal norm. The deferral of st. 3–4 is its `Exception`. The misdemeanour's 'bez opravdanog
  razloga' (čl. 41 st. 8) qualifies the fine, not the duty of st. 1.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3, and the cantonal act names the framework law itself (čl. 4
  st. 2, čl. 19 st. 1). Whether the State could bind the cantons in education is a constitutional question this module
  does not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0551

/-- A child in Županija Posavska and the calendar year of the enrolment in question. -/
structure Child where
  /-- The calendar year in which the school year in question starts (1 September). -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The competent education authority has allowed one year earlier start (framework čl. 16 st. 4). -/
  earlyStartAllowed : Bool
  /-- The municipal/city service has issued a rješenje deferring the enrolment for a year (ZP čl. 40 st. 3, 4). -/
  deferralDecided : Bool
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

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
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

/-- ZP čl. 40 st. 3, 4: 'komisija iz stavka 2. ovog članka može predložiti odlaganje upisa za godinu dana …';
'Rješenje o odlaganju upisa za godinu dana donosi Općinsko/Gradsko tijelo uprave nadležno za poslove školstva.' -/
def deferral : Exception Child :=
  { source := zpSource "čl. 40 st. 4"
    holds := fun c => c.deferralDecided = true }

/-- ZP čl. 40 st. 1 with čl. 41 st. 1 (and st. 8): 'U prvi razred osnovne škole upisuju se djeca koja će do polaska u
prvi razred imati punih šest (6) godina.'; 'Roditelji, odnosno staratelji, dužni su u propisanom roku upisati dijete u
osnovnu školu'.

Conditions encoded: the child turns six in `year`, by 31 August (before the first grade starts on 1 September, čl. 38
st. 1). Exception: a rješenje deferring the enrolment (čl. 40 st. 3, 4). Compliant: the child is enrolled in `year`. -/
def zpEnrolment : Norm Child Bool :=
  { source := zpSource "čl. 40 st. 1"
    scope := fun c => c.birthYear + 6 = c.year ∧ c.sixBy 8 31
    exceptions := [deferral]
    deontic := .duty fun _ enrol => enrol = true }

/-- Witness: a child born on 15 May 2020 lives in Orašje. The enrolment for the school year 2026/27 is in question; no
authority has allowed an earlier start, and no rješenje defers the enrolment (the child is fit for school). -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 5, birthDay := 15,
    earlyStartAllowed := false, deferralDecided := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [earlierStartPermitted, witness]

theorem zp_applies : zpEnrolment.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [zpEnrolment, List.mem_singleton] at he
  subst he
  simp [deferral, witness]

/-- In the witness both norms govern. On 1 April 2026 the child is five, so under the framework compulsory education
begins in 2027 and a start in 2026 needs an authority's permission, which there is not. Under the cantonal law the child
is six (15 May 2026) before the first grade starts on 1 September 2026 and must be enrolled for 2026/27; a parent who
waits for 2027 commits an offence (čl. 41 st. 8). No conduct honours both. Different legal orders and no deferring
clause: genuine. -/
theorem conflict : GenuineConflict frameworkStart zpEnrolment :=
  ⟨witness, ⟨framework_applies, zp_applies, fun c ⟨h1, h2⟩ => by
      simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a child born on 15 February 2020 has turned six by 1 April 2026; the framework norm does not govern
(its compulsory education begins in 2026, as the cantonal law enrols it). -/
theorem no_collision_february :
    ¬ Collide frameworkStart zpEnrolment { witness with birthMonth := 2 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h (by decide)

/-- Control: a child born on 15 October 2020 turns six after the first grade starts; the cantonal duty does not
govern it in 2026. -/
theorem no_collision_october :
    ¬ Collide frameworkStart zpEnrolment { witness with birthMonth := 10 } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  revert h; decide

/-- Control: with an authority's permission of an earlier start (framework st. 4) the framework norm does not govern. -/
theorem no_collision_permitted :
    ¬ Collide frameworkStart zpEnrolment { witness with earlyStartAllowed := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall earlierStartPermitted (List.mem_singleton.mpr rfl) rfl

/-- Control: with a rješenje deferring the enrolment (ZP čl. 40 st. 4) the cantonal duty does not govern. -/
theorem no_collision_deferred :
    ¬ Collide frameworkStart zpEnrolment { witness with deferralDecided := true } := by
  intro ⟨_, ⟨_, hall⟩, _⟩
  exact hall deferral (List.mem_singleton.mpr rfl) rfl

end BihLaw.Findings.Bih0551
