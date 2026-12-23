import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0726: School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April, one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs Bosansko-podrinjski kanton Goražde starts compulsory education in the calendar year in which the child turns six by 1 September, makes parents answer for enrolling every 'школски обвезник' and fines a parent who does not enrol the child (Закон о основном одгоју и образовању čl. 6 st. 1, čl. 70 st. 10, čl. 106 st. 1)

Formalized in MH-760.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez
prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
ukoliko je to u najboljem interesu djeteta.' čl. 1 st. 16: the education authorities of the cantons and the schools
'obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'; čl. 59 st. 3: harmonisation of the
cantonal laws.

Закон о основном одгоју и образовању (Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25), čl. 6
st. 1: 'Обавезно образовање почиње у календарској години у којој дијете до 1. септембра навршава шест година живота и
траје без прекида …, осим у случајевима утврђеним овим Законом.' st. 2: the Ministry 'може на иницијативу или уз
сагласност родитеља … дозволити једну годину ранијег или одгођеног почетка обавезног образовања'; 'У изузетним
случајевима, Министарство може одобрити и двије године одгођеног почетка обавезног образовања.' čl. 49 st. 2: 'Обавезе
уписа у редовну основну школу може се привремено ослободити школски обвезник … на основу захтјева родитеља …'.
čl. 46 st. 1: enrolment is in May, from the list of 'школски обвезници'. čl. 70 st. 10: 'За упис школских обвезника, …
одговорни су родитељи, односно старатељи ученика.' čl. 106 st. 1: a parent who does not enrol the child is fined 100 to
500 KM.

Modelling choices.
* Situation: a child living in the canton and the calendar year `year` whose enrolment is in question: date of birth,
  whether the competent education authority allowed an earlier start under framework čl. 16 st. 4 (`earlyStartAllowed`),
  whether the Ministry allowed a deferral of one or two years under BPK čl. 6 st. 2 (`deferralAllowed`), and whether the
  child was released from enrolment at the parents' request under čl. 49 st. 2 (`released`). All are decisions in the
  case; in the witness none was made.
* Conduct: whether the child is enrolled and begins compulsory education in the school year that starts in `year`.
* Reading of framework čl. 16 st. 2 (the cut-off reading of BIH-0289 and BIH-0551, certified): compulsory education
  begins in the first calendar year by whose 1 April the child has turned six. For a child six after 1 April of `year`
  that is `year + 1`, and beginning in `year` is the 'jednu godinu ranijeg … početka' of st. 4. The BPK sentence uses the
  same words with another date, so it is read the same way.
* st. 4 is an `Exception` written for every permission, without the parents' initiative, the consultation and the
  best-interest test, which only narrows the framework norm.
* 'школски обвезник' is not defined in the BPK act; it is read as the child whose compulsory education begins under
  čl. 6 st. 1.
* 'do 1. aprila' and 'до 1. септембра' are both read as including the day; the witness (15 May) does not depend on it.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0726

/-- A child in Bosansko-podrinjski kanton Goražde and the calendar year of the enrolment in question. -/
structure Child where
  /-- The calendar year in which the school year in question starts. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The competent education authority has allowed one year earlier start (framework čl. 16 st. 4). -/
  earlyStartAllowed : Bool
  /-- The Ministry has allowed a deferred start (BPK čl. 6 st. 2). -/
  deferralAllowed : Bool
  /-- The child is temporarily released from enrolment at the parents' request (BPK čl. 49 st. 2). -/
  released : Bool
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

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25",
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

/-- BPK čl. 6 st. 2: the Ministry may 'дозволити једну годину ранијег или одгођеног почетка обавезног образовања', and
'У изузетним случајевима … и двије године одгођеног почетка'. -/
def deferral : Exception Child :=
  { source := bpkSource "čl. 6 st. 2"
    holds := fun c => c.deferralAllowed = true }

/-- BPK čl. 49 st. 2: 'Обавезе уписа у редовну основну школу може се привремено ослободити школски обвезник нормалног
психофизичког и тјелесног развоја на основу захтјева родитеља и мишљења наставника разредне наставе и
педагога-психолога школе, најдуже до навршених седам, односно осам година живота.' -/
def release : Exception Child :=
  { source := bpkSource "čl. 49 st. 2"
    holds := fun c => c.released = true }

/-- BPK čl. 6 st. 1 with čl. 70 st. 10 (and čl. 106 st. 1): 'Обавезно образовање почиње у календарској години у којој
дијете до 1. септембра навршава шест година живота'; 'За упис школских обвезника … одговорни су родитељи'.

Conditions encoded: the child turns six in `year`, by 1 September. Exceptions: a deferral the Ministry allowed; a
release from enrolment. Compliant: the child is enrolled in `year`. -/
def bpkStart : Norm Child Bool :=
  { source := bpkSource "čl. 6 st. 1"
    scope := fun c => c.birthYear + 6 = c.year ∧ c.sixBy 9 1
    exceptions := [deferral, release]
    deontic := .duty fun _ enrol => enrol = true }

/-- Witness: a child born on 15 May 2020 lives in Goražde. The enrolment for the school year 2026/27 is in question; no
authority has allowed an earlier start, and the parents have asked for no deferral or release. -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 5, birthDay := 15,
    earlyStartAllowed := false, deferralAllowed := false, released := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [earlierStartPermitted, witness]

theorem bpk_applies : bpkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [bpkStart, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with he | he <;> subst he <;> simp [deferral, release, witness]

/-- In the witness both norms govern. On 1 April 2026 the child is five, so under the framework compulsory education
begins in 2027 and a start in 2026 needs an authority's permission, which there is not. Under the cantonal law the child
is six by 1 September 2026, its compulsory education begins in 2026, and parents who wait for 2027 are fined (čl. 106).
No conduct honours both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkStart bpkStart :=
  ⟨witness, ⟨framework_applies, bpk_applies, fun c ⟨h1, h2⟩ => by
      simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a child born on 15 February 2020 is six by 1 April 2026; both laws start its education in 2026. -/
theorem no_collision_february :
    ¬ Collide frameworkStart bpkStart { witness with birthMonth := 2 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h (by decide)

/-- Control: a child born on 15 October 2020 turns six after 1 September 2026; the cantonal duty does not govern. -/
theorem no_collision_october :
    ¬ Collide frameworkStart bpkStart { witness with birthMonth := 10 } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  revert h; decide

/-- Control: with an authority's permission of an earlier start (framework st. 4) the framework norm does not govern. -/
theorem no_collision_permitted :
    ¬ Collide frameworkStart bpkStart { witness with earlyStartAllowed := true } :=
  not_collide_of_defeated_left ⟨earlierStartPermitted, List.mem_singleton.mpr rfl, rfl⟩

/-- Control: with a deferral the Ministry allowed (BPK čl. 6 st. 2) the cantonal duty does not govern. -/
theorem no_collision_deferred :
    ¬ Collide frameworkStart bpkStart { witness with deferralAllowed := true } :=
  not_collide_of_defeated_right ⟨deferral, by simp [bpkStart], rfl⟩

/-- Control: a child released from enrolment (BPK čl. 49 st. 2) is not under the cantonal duty. -/
theorem no_collision_released :
    ¬ Collide frameworkStart bpkStart { witness with released := true } :=
  not_collide_of_defeated_right ⟨release, by simp [bpkStart], rfl⟩

end BihLaw.Findings.Bih0726
