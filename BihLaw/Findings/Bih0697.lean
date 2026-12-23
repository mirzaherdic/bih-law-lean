import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0697: School-starting age: six by 1 April (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs 5 years and 6 months by 1 March (Zeničko-dobojski kanton, Zakon o osnovnoj školi čl. 5 st. 3, čl. 42 st. 5)

Formalized in MH-747.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez
prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
ukoliko je to u najboljem interesu djeteta.' čl. 1 (its closing paragraphs): the education authorities of the cantons
and the schools 'obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'; čl. 59 st. 3: cantonal
laws 'uskladit će se s odredbama ovog zakona'.

Zakon o osnovnoj školi (Službene novine Zeničko-dobojskog kantona 3/18), čl. 5 st. 3: 'Obavezno obrazovanje počinje u
kalendarskoj godini u kojoj dijete do 1. marta navršava 5 godina i 6 mjeseci života i traje bez prekida …'; čl. 3 st. 1
tač. c defines 'školski obveznik' in the same words. čl. 42 st. 1: the enrolment is in May, from the list of školski
obveznici; st. 5: 'Za upis školskih obveznika … odgovorni su roditelji.' čl. 43 st. 3: 'Od obaveze upisa u redovnu
osnovnu školu može se privremeno osloboditi školski obveznik, na osnovu pismenog zahtjeva roditelja i mišljenja školske
komisije, ukoliko je to u interesu djeteta.' čl. 116 st. 1: a parent who 'ne upiše dijete u osnovnu školu' is fined.

Modelling choices.
* Situation: a child living in Zeničko-dobojski kanton and the calendar year `year` whose enrolment is in question: date
  of birth, whether the education authority allowed an earlier start (framework čl. 16 st. 4), whether the child was
  released from enrolment (ZDK čl. 43 st. 3). Both decisions are facts of the situation.
* Conduct: whether the child begins compulsory education in `year` (`Bool`).
* Both starting rules are read as cut-offs (the reading of the certified BIH-0258, BIH-0289 and BIH-0551): compulsory
  education begins in the first calendar year by whose cut-off day the child has reached the age. Under the framework a
  child whose sixth birthday falls after 1 April of `year` therefore begins in `year + 1`, and beginning in `year` is the
  'jednu godinu ranijeg … početka' of st. 4, lawful only with the authority's permission. St. 4 is written as an
  `Exception` for every permission, without its further conditions, which only narrows the framework norm.
* 5 years and 6 months by 1 March of `year` means born on or before 1 September of `year - 6`; the first such year means
  born after 1 September of `year - 7`.
* ZDK čl. 5 st. 5 ('od šeste do petnaeste godine života (u daljem tekstu: školski obveznici)') describes the nine-year
  span and fixes no calendar year for the start; st. 3 and čl. 3 st. 1 tač. c do. It is not a condition here. St. 4 of
  that article concerns a start earlier still, at the parent's request.
* Binding force: framework čl. 1 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms.
-/

namespace BihLaw.Findings.Bih0697

/-- A child in Zeničko-dobojski kanton and the calendar year of the enrolment in question. -/
structure Child where
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The competent education authority has allowed one year earlier start (framework čl. 16 st. 4). -/
  earlyStartAllowed : Bool
  /-- The child was released for the time being from the duty of enrolment (ZDK čl. 43 st. 3). -/
  released : Bool
  deriving Repr

/-- The child was born on or before the given day. -/
def Child.bornBy (c : Child) (y m d : Nat) : Prop :=
  c.birthYear < y ∨ (c.birthYear = y ∧ (c.birthMonth < m ∨ (c.birthMonth = m ∧ c.birthDay ≤ d)))

instance (c : Child) (y m d : Nat) : Decidable (c.bornBy y m d) := by unfold Child.bornBy; infer_instance

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18",
    article := article }

/-- Framework čl. 16 st. 4: the authorities 'na inicijativu ili uz saglasnost roditelja … mogu dozvoliti jednu godinu
ranijeg ili odgođenog početka obaveznog obrazovanja'. -/
def earlierStartPermitted : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.earlyStartAllowed = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života'.

Conditions encoded: the child turns six in `year`, after 1 April, so its compulsory education begins in `year + 1`.
Exception: st. 4. Compliant: the child does not begin in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.birthYear + 6 = c.year ∧ ¬ c.bornBy (c.year - 6) 4 1
    exceptions := [earlierStartPermitted]
    deontic := .duty fun _ begins => begins = false }

/-- ZDK čl. 43 st. 3: 'Od obaveze upisa … može se privremeno osloboditi školski obveznik, na osnovu pismenog zahtjeva
roditelja i mišljenja školske komisije, ukoliko je to u interesu djeteta.' -/
def release : Exception Child :=
  { source := zdkSource "čl. 43 st. 3"
    holds := fun c => c.released = true }

/-- ZDK čl. 5 st. 3 (with čl. 3 st. 1 tač. c and čl. 42 st. 5): 'Obavezno obrazovanje počinje u kalendarskoj godini u
kojoj dijete do 1. marta navršava 5 godina i 6 mjeseci života'; 'Za upis školskih obveznika … odgovorni su roditelji.'

Conditions encoded: `year` is the first year by whose 1 March the child is 5 years and 6 months old. Exception: a
release (čl. 43 st. 3). Compliant: the child begins in `year`. -/
def zdkStart : Norm Child Bool :=
  { source := zdkSource "čl. 5 st. 3"
    scope := fun c => c.bornBy (c.year - 6) 9 1 ∧ ¬ c.bornBy (c.year - 7) 9 1
    exceptions := [release]
    deontic := .duty fun _ begins => begins = true }

/-- Witness: a child born on 15 May 2020 lives in Zenica; the enrolment of May 2026 is in question. The parents asked
for nothing: no earlier start was allowed and no release given. -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 5, birthDay := 15,
    earlyStartAllowed := false, released := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [earlierStartPermitted, witness]

theorem zdk_applies : zdkStart.applies witness := by
  refine ⟨⟨by decide, by decide⟩, ?_⟩
  intro e he
  simp only [zdkStart, List.mem_singleton] at he
  subst he
  simp [release, witness]

/-- On 1 March 2026 the child is 5 years and 9 months old, so under the ZDK law compulsory education begins in 2026 and
the parents must enrol it. On 1 April 2026 it is not yet six, so under the framework compulsory education begins in 2027,
and a start in 2026 needs a permission nobody asked for or gave. No conduct honours both. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkStart zdkStart :=
  ⟨witness, ⟨framework_applies, zdk_applies, fun c ⟨h1, h2⟩ => by
      simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a child born on 15 February 2020 is six by 1 April 2026; both laws start it in 2026. -/
theorem no_collision_february :
    ¬ Collide frameworkStart zdkStart { witness with birthMonth := 2 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h (by decide)

/-- Control: a child born on 15 October 2020 is not 5 years and 6 months old by 1 March 2026; both laws start it in
2027. -/
theorem no_collision_october :
    ¬ Collide frameworkStart zdkStart { witness with birthMonth := 10 } := by
  intro ⟨_, ⟨⟨h, _⟩, _⟩, _⟩
  revert h; decide

/-- Control: with the authority's permission of an earlier start the framework norm does not govern. -/
theorem no_collision_permitted :
    ¬ Collide frameworkStart zdkStart { witness with earlyStartAllowed := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall earlierStartPermitted (List.mem_singleton.mpr rfl) rfl

/-- Control: a child released from enrolment (ZDK čl. 43 st. 3) is outside the cantonal duty. -/
theorem no_collision_released :
    ¬ Collide frameworkStart zdkStart { witness with released := true } := by
  intro ⟨_, ⟨_, hall⟩, _⟩
  exact hall release (List.mem_singleton.mpr rfl) rfl

end BihLaw.Findings.Bih0697
