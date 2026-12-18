import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0348, cross-check (MH-561)

Second formalization, written without reading `BihLaw.Findings.Bih0348` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 88/07):

* čl. 31 st. 1: "Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u
  predškolskoj ustanovi, obavezni su nakon jedne godine, a prije isteka druge godine neposrednog
  odgojno-obrazovnog rada, položiti stručni ispit."
* čl. 31 st. 2: "Nadležne obrazovne vlasti će pitanje polaganja stručnih ispita regulirati posebnim
  propisom." Read as leaving the details of the examination (programme, commission, procedure) to the
  authorities, within the period st. 1 fixes; not as letting them change that period.
* čl. 3: the education authorities of the "Republici Srpskoj" and the registered preschool institutions
  "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom".

**RS law.** Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25,
59/26):

* čl. 69 st. 1: "Lice sa stečenim visokim obrazovanjem koje je steklo radni staž ili iskustvo u svojoj
  struci u trajanju od šest mjeseci van predškolske ustanove, a nije položilo stručni ispit, može zasnovati
  radni odnos ukoliko ispunjava uslove propisane ovim zakonom."
* čl. 69 st. 2: "Lice iz stava 1. ovog člana dužno je položiti stručni ispit u roku od deset mjeseci od
  dana zasnivanja radnog odnosa u predškolskoj ustanovi, a u protivnom prestaje mu radni odnos."

**The conduct.** Whether the person passes the professional examination, and after how many whole months
of employment (counted from the day of employment).

**Situation.** An educator (or stručni saradnik) with higher education and six months' experience outside a
preschool institution, without the examination, employed in an RS preschool institution for the first
time, who did no direct educational work before and does it from the day of employment without
interruption (so months of direct educational work and months since employment are the same).

**Reading.** "Nakon jedne godine, a prije isteka druge godine" is read as a period: the examination is
passed after the first year of direct educational work and before the end of the second, not earlier. A
reading on which "nakon jedne godine" only says when the duty starts to press, so that an examination
passed earlier is compliant, would leave a conduct honouring both laws (passing within ten months) and
there would be no conflict: this is the reading the proof depends on. "U roku od deset mjeseci" is read as
at most ten months after employment. The person is one who "prvi put zasniva radni odnos u predškolskoj
ustanovi": the six months' experience of RS čl. 69 st. 1 was gained outside such an institution. Neither
law yields to the other.

**Changed after the comparison.** The blind version's witness had worked six months in a primary school,
and `directWorkFromStart` only said direct work runs from the day of employment. Work in a school may be
"neposredni odgojno-obrazovni rad"; if earlier direct educational work counts towards the framework year,
it shifts the period and can leave a time of passing that honours both (the first module's
`no_collision_with_prior_work`). The condition now says the person did no direct educational work before
this employment, and the witness worked six months in a centre for social work, which is not educational
work.
-/

namespace BihLaw.Findings.Bih0348CrossCheck

open BihLaw

/-- A person newly employed in an RS preschool institution. -/
structure Situation where
  /-- an institution registered in BiH for preschool education (Okvirni zakon čl. 3) -/
  registeredPreschool : Bool
  /-- a preschool institution under the RS law -/
  rsPreschool : Bool
  /-- the person is employed as educator, stručni saradnik or saradnik (Okvirni zakon čl. 31 st. 1) -/
  educationalStaff : Bool
  /-- this is the person's first employment in a preschool institution -/
  firstEmploymentInPreschool : Bool
  /-- the person has higher education (RS čl. 69 st. 1) -/
  higherEducation : Bool
  /-- six months' service or experience in the profession outside a preschool institution -/
  sixMonthsOutside : Bool
  /-- the person had not passed the professional examination when employed -/
  noExamYet : Bool
  /-- no direct educational work before this employment; direct educational work runs from the day of
  employment without interruption (so months since employment are months of direct educational work) -/
  directWorkFromStart : Bool
  deriving Repr, DecidableEq

/-- Whether the examination is passed, and after how many whole months since employment. -/
structure Conduct where
  passed : Bool
  months : Nat
  deriving Repr, DecidableEq

def ozpoo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def zpvo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26", article }

/-- Okvirni zakon čl. 31 st. 1: those "koji prvi put zasnivaju radni odnos u predškolskoj ustanovi, obavezni
su nakon jedne godine, a prije isteka druge godine neposrednog odgojno-obrazovnog rada, položiti stručni
ispit." Conditions: a registered preschool institution (čl. 3), educational staff, first employment in a
preschool institution, months counted as months of direct work. Compliance: passed in months 12 to 23. -/
def stateWindow : Norm Situation Conduct :=
  { source := ozpoo "čl. 31 st. 1",
    scope := fun s => s.registeredPreschool = true ∧ s.educationalStaff = true ∧
      s.firstEmploymentInPreschool = true ∧ s.directWorkFromStart = true,
    deontic := .duty fun _ c => c.passed = true ∧ 12 ≤ c.months ∧ c.months < 24 }

/-- RS čl. 69 st. 1-2: the person with higher education and six months' experience outside a preschool
institution, without the examination, "dužno je položiti stručni ispit u roku od deset mjeseci od dana
zasnivanja radnog odnosa". Conditions: an RS preschool institution, employment there, higher education,
six months outside, no examination. Compliance: passed within ten months. -/
def rsTenMonths : Norm Situation Conduct :=
  { source := zpvo "čl. 69 st. 2",
    scope := fun s => s.rsPreschool = true ∧ s.educationalStaff = true ∧ s.higherEducation = true ∧
      s.sixMonthsOutside = true ∧ s.noExamYet = true,
    deontic := .duty fun _ c => c.passed = true ∧ c.months ≤ 10 }

/-- The witness: in 2026 a graduate pedagogue who worked six months in a centre for social work (no
educational work), without the examination, is employed as stručni saradnik in an RS kindergarten (registered for preschool education),
the first employment in a preschool institution, working directly with children from the first day. -/
def witness : Situation :=
  { registeredPreschool := true, rsPreschool := true, educationalStaff := true,
    firstEmploymentInPreschool := true, higherEducation := true, sixMonthsOutside := true,
    noExamYet := true, directWorkFromStart := true }

theorem state_applies : stateWindow.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem rs_applies : rsTenMonths.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- No month is both at least twelve and at most ten. -/
theorem clash : Deontic.Clash stateWindow.deontic rsTenMonths.deontic witness := by
  intro c ⟨⟨_, h12, _⟩, ⟨_, h10⟩⟩
  omega

/-- The examination of a person employed under RS čl. 69: within ten months by the RS law, not before the
end of the first year by Okvirni zakon čl. 31 st. 1. Genuine. -/
theorem conflict : GenuineConflict stateWindow rsTenMonths :=
  ⟨witness, ⟨state_applies, rs_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0348CrossCheck
