import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0727: Deferring the start of compulsory education by two years: compulsory education begins in the calendar year in which the child turns six by 1 April, and the competent authorities may allow one year of earlier or deferred start (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs the Ministry of Bosansko-podrinjski kanton Goražde 'У изузетним случајевима … може одобрити и двије године одгођеног почетка обавезног образовања', and a child may be released from enrolment up to the age of seven or eight (Закон о основном одгоју и образовању čl. 6 st. 2, čl. 49 st. 2)

Formalized in MH-760.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez
prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
ukoliko je to u najboljem interesu djeteta.' čl. 1 st. 16: the education authorities of the cantons and the schools
'obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'; čl. 59 st. 3: harmonisation of the
cantonal laws.

Закон о основном одгоју и образовању (Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25), čl. 6
st. 1: 'Обавезно образовање почиње у календарској години у којој дијете до 1. септембра навршава шест година живота …'.
st. 2: 'На приједлог комисије за упис, Министарство … може на иницијативу или уз сагласност родитеља и уз консултације с
другим стручним и надлежним институцијама, дозволити једну годину ранијег или одгођеног почетка обавезног образовања,
уколико је то у најбољем интересу дјетета. У изузетним случајевима, Министарство може одобрити и двије године одгођеног
почетка обавезног образовања.'

Modelling choices.
* Situation: a child who has not yet begun compulsory education, and the calendar year `year` in which it is asked
  whether the child must begin; the deferral the Ministry approved, in years, and how it came about (the commission's
  proposal, the parents' initiative or consent, the consultations).
* Conduct: whether the child begins compulsory education in the school year that starts in `year`.
* `dueYear`: the first calendar year by whose cut-off day the child has turned six (the cut-off reading of BIH-0289 and
  BIH-0551, certified), for 1 April (framework) and 1 September (BPK). The witness was born in January, so the two agree
  and the collision is not the one of BIH-0726.
* The framework norm is the duty of čl. 16 st. 2: a child whose year has come begins. St. 4 is its `Exception` and, by
  its own words 'jednu godinu', removes the duty for one year only, the due year itself. That a second year is not
  allowed needs no reading a contrario of st. 4: the duty of st. 2 stands wherever no exception reaches. The exception
  is written for every deferral with the parents' initiative or consent, without the consultation and best-interest
  conditions, which only narrows the framework norm.
* The second sentence of BPK čl. 6 st. 2 is a permission. It is read with the conditions of the first sentence, whose
  deferral it extends (proposal, parents, consultations, best interest); without them the permission is only wider.
  'У изузетним случајевима' and 'у најбољем интересу дјетета' are open terms, decided by the Ministry.
* čl. 49 st. 2 (release from enrolment 'најдуже до навршених седам, односно осам година живота') may be a second route;
  its 'односно осам' is unclear, and the theorem does not use it.
* Not modelled: education in a special school (framework čl. 19 st. 2, BPK čl. 50 st. 1). Framework čl. 5 st. 2 (the
  interpretation most beneficial to the child, 'u slučaju sukoba prava') is not read as widening the single year of
  st. 4, which already weighs the child's best interest.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0727

/-- A child in Bosansko-podrinjski kanton Goražde who has not begun compulsory education, and the calendar year in
question. -/
structure Child where
  /-- The calendar year in which the school year in question starts. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The deferral the competent authority (in the canton, the Ministry) approved, in years; 0 for none. -/
  deferralYears : Nat
  /-- The enrolment commission proposed it (BPK čl. 6 st. 2). -/
  commissionProposed : Bool
  /-- It was approved on the parents' initiative or with their consent. -/
  parentsAgree : Bool
  /-- Other professional and competent institutions were consulted. -/
  consulted : Bool
  deriving Repr

/-- The first calendar year by whose `month`/`day` (included) the child has turned six. -/
def Child.dueYear (c : Child) (month day : Nat) : Nat :=
  if c.birthMonth < month ∨ (c.birthMonth = month ∧ c.birthDay ≤ day) then c.birthYear + 6 else c.birthYear + 7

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

/-- BPK čl. 6 st. 2, second sentence. -/
def exceptionalCase : OpenTerm Child :=
  { term := "У изузетним случајевима"
    source := bpkSource "čl. 6 st. 2"
    decidedBy := "the cantonal Ministry approving the deferral, under court review"
    why := "the law gives no criterion for an exceptional case" }

/-- BPK čl. 6 st. 2, first sentence. -/
def bestInterest : OpenTerm Child :=
  { term := "уколико је то у најбољем интересу дјетета"
    source := bpkSource "čl. 6 st. 2"
    decidedBy := "the cantonal Ministry approving the deferral, on the enrolment commission's proposal, under court review"
    why := "what is best for the child is an assessment of the single case" }

/-- Framework čl. 16 st. 4: '… na inicijativu ili uz saglasnost roditelja … mogu dozvoliti jednu godinu ranijeg ili
odgođenog početka obaveznog obrazovanja …'. A deferral, of whatever approved length, lifts the duty for one year: the
year in which the child was due. -/
def oneYearDeferral : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.year = c.dueYear 4 1 ∧ 1 ≤ c.deferralYears ∧ c.parentsAgree = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života'.

Conditions encoded: the child has not begun, and the year in which it is six by 1 April has come. Exception: st. 4.
Compliant: the child begins in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.dueYear 4 1 ≤ c.year
    exceptions := [oneYearDeferral]
    deontic := .duty fun _ begins => begins = true }

/-- BPK čl. 6 st. 2: 'У изузетним случајевима, Министарство може одобрити и двије године одгођеног почетка обавезног
образовања.'

Conditions encoded: the Ministry approved two years, on the commission's proposal, with the parents' initiative or
consent, after consultations, in the child's best interest and in an exceptional case; `year` is one of the two years
from the cantonal due year (čl. 6 st. 1). Allowed: the child does not begin in `year`. -/
def bpkTwoYears : Norm Child Bool :=
  ({ source := bpkSource "čl. 6 st. 2"
     applies := fun c => c.deferralYears = 2 ∧ c.commissionProposed = true ∧ c.parentsAgree = true ∧
       c.consulted = true ∧ bestInterest.Holds c ∧ exceptionalCase.Holds c ∧
       c.dueYear 9 1 ≤ c.year ∧ c.year < c.dueYear 9 1 + 2
     allows := fun _ begins => begins = false } : Permission Child Bool).toNorm

/-- Witness: a child born on 10 January 2020 lives in Goražde. Under both laws it was due to begin in 2026. At the
parents' request, on the commission's proposal and after consultations, the Ministry approved two years of deferral.
The question is whether it must begin in 2027. -/
def witness : Child :=
  { year := 2027, birthYear := 2020, birthMonth := 1, birthDay := 10, deferralYears := 2,
    commissionProposed := true, parentsAgree := true, consulted := true }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨show witness.dueYear 4 1 ≤ witness.year by decide, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  intro h
  exact absurd h.1 (by decide)

/-- If the Ministry determines the case to be exceptional and the deferral to be in the child's best interest (`h`),
both norms govern the witness: BPK allows the child not to begin in 2027, the second deferred year; the framework
required a start in 2026, lets one year be deferred, and so requires the start in 2027. Different legal orders, no
deferring clause: genuine. -/
theorem conflict (h : Determined [bestInterest, exceptionalCase] witness) :
    GenuineConflict frameworkStart bpkTwoYears :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h _ (by simp),
      h _ (by simp), by decide, by decide⟩,
    ⟨false, rfl, fun hx => Bool.noConfusion hx⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: in 2026, the first deferred year, the framework's own st. 4 lifts the duty. -/
theorem no_collision_first_year :
    ¬ Collide frameworkStart bpkTwoYears { witness with year := 2026 } :=
  not_collide_of_defeated_left ⟨oneYearDeferral, List.mem_singleton.mpr rfl, by decide, by decide, rfl⟩

/-- Control: with a deferral of one year the BPK sentence on two years does not govern. -/
theorem no_collision_one_year :
    ¬ Collide frameworkStart bpkTwoYears { witness with deferralYears := 1 } := by
  intro ⟨_, ⟨⟨h, _⟩, _⟩, _⟩
  revert h; decide

end BihLaw.Findings.Bih0727
