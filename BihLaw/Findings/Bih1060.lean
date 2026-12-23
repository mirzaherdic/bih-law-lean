import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1060: School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April, one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs Srednjobosanski kanton starts compulsory education in the calendar year in which the child turns six by 1 June and makes the parents answer for the enrolment (Zakon o osnovnoj školi čl. 3 st. 2, čl. 37)

Formalized in MH-918. The cantonal act is read in 11/01 with 17/04 applied (corpus `meta.json`); čl. 6–12 and 92–99 are
missing from the source, so nothing here rests on a rule being absent.

Okvirni zakon čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života i traje bez prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja
i uz konsultacije s drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka
obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta.'

SBK čl. 3 st. 1: 'Osnovno obrazovanje je obavezno za svu djecu od šeste do petnaeste godine života.' st. 2: 'Obavezno
školovanje počinje u kalendarskoj godini u kojoj dijete do 1. juna navršava šest godina života …'. st. 4: the Ministry
'na inicijativu ili uz saglasnost roditelja, može dopustiti da obavezno obrazovanje počne jednu godinu ranije ili
kasnije, ako je to u djetetovu interesu'. čl. 33 st. 1–2: enrolment in April, from the municipal list of 'školski
obveznici'. čl. 37: the parents answer for the enrolment.

Modelling choices.
* Situation: a child living in Srednjobosanski kanton and the calendar year `year` whose enrolment is in question: date
  of birth, whether the competent authority allowed an earlier start (framework čl. 16 st. 4), whether the Ministry
  allowed a deferral (SBK čl. 3 st. 4). Both are decisions in the case; the child's interest is the criterion of those
  decisions, and in the witness neither was made.
* Conduct: whether the child begins compulsory education in the school year that starts in `year`.
* Reading of framework čl. 16 st. 2 (the cut-off reading of BIH-0289 and BIH-0551, certified): compulsory education
  begins in the first calendar year by whose 1 April the child has turned six. For a child six after 1 April of `year`
  that is `year + 1`, and beginning in `year` is the 'jednu godinu ranijeg … početka' of st. 4. SBK čl. 3 st. 2 is the
  same sentence with another date, so it is read the same way.
* SBK čl. 3 st. 1 names the ages loosely; st. 2 fixes the start, so st. 1 is not a further condition.
* The exception of st. 4 is written without the parents' initiative, the consultation and the best-interest test, which
  only narrows the framework norm. The permission of an earlier start under SBK čl. 3 st. 4 is the same decision.
* 'do 1. aprila' and 'do 1. juna' are read as including the day; the witness (1 May) does not depend on it.
* The parents' answerability (čl. 37) is quoted for the addressee; no fine on them is claimed.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1060

/-- A child in Srednjobosanski kanton and the calendar year of the enrolment in question. -/
structure Child where
  /-- The calendar year in which the school year in question starts. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The competent education authority has allowed one year earlier start (framework čl. 16 st. 4). -/
  earlyStartAllowed : Bool
  /-- The Ministry has allowed a start deferred by one year on the parents' initiative or with their consent (SBK čl. 3 st. 4). -/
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

def sbkSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04",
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

/-- SBK čl. 3 st. 4: 'Ministarstvo … na inicijativu ili uz saglasnost roditelja, može dopustiti da obavezno obrazovanje
počne jednu godinu ranije ili kasnije, ako je to u djetetovu interesu.' Written for every deferral allowed. -/
def deferral : Exception Child :=
  { source := sbkSource "čl. 3 st. 4"
    holds := fun c => c.deferralAllowed = true }

/-- SBK čl. 3 st. 2 with čl. 37: 'Obavezno školovanje počinje u kalendarskoj godini u kojoj dijete do 1. juna navršava
šest godina života'; 'Za upis školskih obveznika … odgovorni su roditelji, odnosno staratelji učenika.'

Conditions encoded: the child turns six in `year`, by 1 June. Exception: a deferral the Ministry allowed.
Compliant: the child begins in `year`. -/
def sbkStart : Norm Child Bool :=
  { source := sbkSource "čl. 3 st. 2"
    scope := fun c => c.birthYear + 6 = c.year ∧ c.sixBy 6 1
    exceptions := [deferral]
    deontic := .duty fun _ enrol => enrol = true }

/-- Witness: a child born on 1 May 2020 lives in Travnik. The enrolment for the school year 2026/27 is in question; the
parents have asked for nothing and agreed to nothing, and no authority has allowed an earlier or a later start. -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 5, birthDay := 1,
    earlyStartAllowed := false, deferralAllowed := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [earlierStartPermitted, witness]

theorem sbk_applies : sbkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [sbkStart, List.mem_singleton] at he
  subst he
  simp [deferral, witness]

/-- In the witness both norms govern. On 1 April 2026 the child is five, so under the framework compulsory education
begins in 2027 and a start in 2026 needs an authority's permission, which there is not. Under the cantonal law the child
is six by 1 June 2026 and its compulsory schooling begins in 2026. No conduct honours both. Different legal orders and
no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkStart sbkStart :=
  ⟨witness, ⟨framework_applies, sbk_applies, fun c ⟨h1, h2⟩ => by
      simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a child born on 15 February 2020 is six by 1 April 2026; both laws start its education in 2026. -/
theorem no_collision_february :
    ¬ Collide frameworkStart sbkStart { witness with birthMonth := 2 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h (by decide)

/-- Control: a child born on 15 October 2020 turns six after 1 June 2026; the cantonal duty does not govern. -/
theorem no_collision_october :
    ¬ Collide frameworkStart sbkStart { witness with birthMonth := 10 } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  revert h; decide

/-- Control: with an authority's permission of an earlier start (framework st. 4) the framework norm does not govern. -/
theorem no_collision_permitted :
    ¬ Collide frameworkStart sbkStart { witness with earlyStartAllowed := true } :=
  not_collide_of_defeated_left ⟨earlierStartPermitted, List.mem_singleton.mpr rfl, rfl⟩

/-- Control: with a deferral the Ministry allowed (SBK čl. 3 st. 4) the cantonal duty does not govern. -/
theorem no_collision_deferred :
    ¬ Collide frameworkStart sbkStart { witness with deferralAllowed := true } :=
  not_collide_of_defeated_right ⟨deferral, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih1060
