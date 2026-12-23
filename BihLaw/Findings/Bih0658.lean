import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0658: School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April, one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs Tuzlanski kanton starts compulsory education in the calendar year in which the child turns six by 1 September and fines a parent who does not enrol it (Zakon o osnovnom odgoju i obrazovanju čl. 6 st. 2, čl. 27 st. 1, čl. 135)

Formalized in MH-733.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez
prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
ukoliko je to u najboljem interesu djeteta.' čl. 1 st. 16: the education authorities of the cantons and the schools
'obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'; čl. 59 st. 3: harmonisation of the
cantonal laws.

Закон о основном одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, with its amendments
to 5/25), čl. 6 st. 2: 'Обавезно образовање почиње у календарској години у којој дијете до 1. септембра навршава шест
година живота и траје до навршене петнаесте године живота.' čl. 5 st. 1: 'Школски обвезник је дијете које у
календарској години до 1. септембра наврши шест година живота …'. st. 3 of čl. 6: 'Министарство може на захтјев родитеља
… дозволити ранији почетак … односно једну годину одгођеног почетка обавезног образовања, уколико је то у најбољем
интересу дјетета.' čl. 27 st. 1: 'Родитељи су обавезни уписати своје дијете у школу …'. čl. 49 st. 3: enrolment in a
regular school is in March. čl. 135: a parent who does not enrol the child is fined 200 to 1.000 KM.

Modelling choices.
* Situation: a child living in Tuzlanski kanton and the calendar year `year` whose enrolment is in question: date of
  birth, whether the competent education authority allowed an earlier start under framework čl. 16 st. 4
  (`earlyStartAllowed`), and whether the Ministry allowed a deferral under TK čl. 6 st. 3 (`deferralAllowed`). Both are
  decisions in the case; the open 'најбољи интерес дјетета' is the criterion of those decisions, and in the witness
  neither was made.
* Conduct: whether the child is enrolled and begins compulsory education in the school year that starts in `year`.
* Reading of framework čl. 16 st. 2 (the cut-off reading of BIH-0289 and BIH-0551, certified): compulsory education
  begins in the first calendar year by whose 1 April the child has turned six. For a child six after 1 April of `year`
  that is `year + 1`, and beginning in `year` is the 'jednu godinu ranijeg … početka' of st. 4. The TK sentence uses the
  same words with another date, so it is read the same way.
* st. 4 is an `Exception` written for every permission, without the parents' initiative, the consultation and the
  best-interest test, which only narrows the framework norm.
* 'do 1. aprila' and 'до 1. септембра' are both read as including the day; the witness (15 May) does not depend on it.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0658

/-- A child in Tuzlanski kanton and the calendar year of the enrolment in question. -/
structure Child where
  /-- The calendar year in which the school year in question starts. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The competent education authority has allowed one year earlier start (framework čl. 16 st. 4). -/
  earlyStartAllowed : Bool
  /-- The Ministry has allowed a start deferred by one year at the parents' request (TK čl. 6 st. 3). -/
  deferralAllowed : Bool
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

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25",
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

/-- TK čl. 6 st. 3: 'Министарство може на захтјев родитеља … дозволити … једну годину одгођеног почетка обавезног
образовања, уколико је то у најбољем интересу дјетета.' -/
def deferral : Exception Child :=
  { source := tkSource "čl. 6 st. 3"
    holds := fun c => c.deferralAllowed = true }

/-- TK čl. 6 st. 2 with čl. 27 st. 1 (and čl. 135): 'Обавезно образовање почиње у календарској години у којој дијете до
1. септембра навршава шест година живота'; 'Родитељи су обавезни уписати своје дијете у школу'.

Conditions encoded: the child turns six in `year`, by 1 September. Exception: a deferral the Ministry allowed.
Compliant: the child is enrolled in `year`. -/
def tkStart : Norm Child Bool :=
  { source := tkSource "čl. 6 st. 2"
    scope := fun c => c.birthYear + 6 = c.year ∧ c.sixBy 9 1
    exceptions := [deferral]
    deontic := .duty fun _ enrol => enrol = true }

/-- Witness: a child born on 15 May 2020 lives in Tuzla. The enrolment for the school year 2026/27 is in question; no
authority has allowed an earlier start, and the parents have asked for no deferral. -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 5, birthDay := 15,
    earlyStartAllowed := false, deferralAllowed := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [earlierStartPermitted, witness]

theorem tk_applies : tkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [tkStart, List.mem_singleton] at he
  subst he
  simp [deferral, witness]

/-- In the witness both norms govern. On 1 April 2026 the child is five, so under the framework compulsory education
begins in 2027 and a start in 2026 needs an authority's permission, which there is not. Under the cantonal law the child
is six by 1 September 2026, its compulsory education begins in 2026, and parents who wait for 2027 are fined (čl. 135).
No conduct honours both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkStart tkStart :=
  ⟨witness, ⟨framework_applies, tk_applies, fun c ⟨h1, h2⟩ => by
      simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a child born on 15 February 2020 is six by 1 April 2026; both laws start its education in 2026. -/
theorem no_collision_february :
    ¬ Collide frameworkStart tkStart { witness with birthMonth := 2 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h (by decide)

/-- Control: a child born on 15 October 2020 turns six after 1 September 2026; the cantonal duty does not govern. -/
theorem no_collision_october :
    ¬ Collide frameworkStart tkStart { witness with birthMonth := 10 } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  revert h; decide

/-- Control: with an authority's permission of an earlier start (framework st. 4) the framework norm does not govern. -/
theorem no_collision_permitted :
    ¬ Collide frameworkStart tkStart { witness with earlyStartAllowed := true } :=
  not_collide_of_defeated_left ⟨earlierStartPermitted, List.mem_singleton.mpr rfl, rfl⟩

/-- Control: with a deferral the Ministry allowed (TK čl. 6 st. 3) the cantonal duty does not govern. -/
theorem no_collision_deferred :
    ¬ Collide frameworkStart tkStart { witness with deferralAllowed := true } :=
  not_collide_of_defeated_right ⟨deferral, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih0658
